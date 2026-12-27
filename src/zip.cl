// ZIP32 for KRA and OpenRaster. Keep mimetype first and uncompressed at
// offset 38. No data descriptors, disk extraction or temporary ZIP files.
buffer zipCrc[1];
// When portable previews plus original pixels exceed the archive budget,
// the writer can retry with unbaked paint and coverage-only records.
// Set this flag solely for size failures, never for failed encoding.
buffer zipOverBudget[1];

// Keep the manifest limit identical for writing, inflation and parsing.
// A hundred escaped names and per-layer mask records can exceed 32 KiB.
unverified proc oraStackLimit() uses [] { [] return 2097152; }

// Keep the former 45 MiB + header budget for legacy masks with baked
// originals. Larger images use the original PNG plus byte coverage.
unverified proc zipMaskLimit() uses [] { [] return 47185948; }
// A native KRA pixelselection has 8-bit tiles with per-tile framing.
unverified proc zipKraMaskLimit() uses [] { [] return 37748736; }

// Both encoder and decoder use the same ceiling before allocating an
// extra compression or inflation buffer. Only ORA has raw RGBA16.
unverified proc rasterZipLimit(key,kra) uses [msg1,ns,oraStackLimit,maxPlaneBytes,zipMaskLimit,zipKraMaskLimit,rasterFileLimit] {
    [kra,msg1,key,ns] if (!kra && msg1(key,"isEqualToString:",ns("stack.xml"))) { [oraStackLimit] return oraStackLimit(); }
    [kra,msg1,key,ns] if (!kra && msg1(key,"isEqualToString:",ns("KritaCL/source.rgba16"))) { [maxPlaneBytes] return 2*maxPlaneBytes(); }
    [kra,msg1,key,ns] if (!kra && msg1(key,"isEqualToString:",ns("KritaCL/selection.bin"))) { [maxPlaneBytes] return maxPlaneBytes()/4+36; }
    // 32 framing bytes, at most 4104 geometry bytes and a FILE record
    // with a 255-byte basename. Charged to the ordinary archive budget.
    [kra,msg1,key,ns] if (!kra && msg1(key,"hasPrefix:",ns("KritaCL/generated/"))) { [] return 4439; }
    [kra,msg1,key,ns] if (!kra && msg1(key,"hasPrefix:",ns("KritaCL/colorize/"))) { [maxPlaneBytes] return maxPlaneBytes()+20; }
    [msg1,key,ns] if (msg1(key,"hasPrefix:",ns("KritaCL/opacity/"))) { [zipMaskLimit] return zipMaskLimit(); }
    [msg1,key,ns] if (msg1(key,"hasSuffix:",ns(".pixelselection"))) { [zipKraMaskLimit] return zipKraMaskLimit(); }
    [kra,msg1,key,ns] if (kra==1 && !msg1(key,"isEqualToString:",ns("mergedimage.png"))) { [] return 8388608; }
    [rasterFileLimit] return rasterFileLimit();
}

// libz compress2 emits an RFC 1950 wrapper around raw DEFLATE. With no
// preset dictionary, skip its 2-byte header and final 4-byte Adler-32.
// ZIP supplies its own CRC-32 over the original data. Reserve the first
// 8 scratch bytes for zlib's input/output count. Capping the wrapped
// result at the input length makes unhelpful compression fall back to
// STORE, with no second allocation. Skip PNG and tiny records entirely.
unverified proc zipDeflate(data,size) uses [msg,load32,msg1,classOf,store64,abiCall,symbol,load64] {
    [size] if (size<128) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [load32,p] if (load32(p,0)==1196314761 && load32(p,4)==169478669) { [] return 0; }
    [msg1,classOf,size] var scratch = msg1(classOf("NSMutableData"),"dataWithLength:",size+8);
    [msg,scratch] var q = msg(scratch,"mutableBytes");
    [q] if (!q) { [] return 0; }
    [store64,q,size] store64(q,size);
    [abiCall,symbol,q,p,size] if (abiCall(symbol("compress2"),q+8,q,p,size,6,0,0)) { [] return 0; }
    [load64,q] var length = load64(q);
    [load32,q] var cmf = load32(q,8)%256;
    [load32,q] var flags = load32(q,8)/256%256;
    [length,size,cmf,flags] if (length<=6 || length>size || cmf%16!=8 || cmf>120 ||
        flags/32%2 || (cmf*256+flags)%31) { [] return 0; }
    [scratch] return scratch;
}

unverified proc zipEntry(output,directory,name,data) uses [rasterRejected,rasterZipLimit,projectFileLimit,zipOverBudget,zipCrc,library,symbol,msg,ns,msg1,msg2,classOf,abiCall,store32,zipDeflate,load64] {
    [zipCrc] if (!zipCrc[0]) {
        [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
        [zipCrc,symbol] zipCrc[0] = symbol("crc32");
    }
    [msg1,ns,name] var path = msg1(ns(name),"dataUsingEncoding:",4);
    [msg,path] var n = msg(path,"length");
    [msg,data] var size = msg(data,"length");
    [msg,output] var offset = msg(output,"length");
    [offset] if (!offset) { [zipOverBudget] zipOverBudget[0] = 0; }
    [rasterZipLimit,ns,name] var limit = rasterZipLimit(ns(name),0);
    [size,limit] if (size>limit) { [rasterRejected,name] return rasterRejected(name=="stack.xml" ? 6 : 5); }
    [n,size] if (n<1 || n>255 || size<1) { [] return 0; }
    [abiCall,zipCrc,msg,data,size] var crc = abiCall(zipCrc[0],0,msg(data,"bytes"),size,0,0,0,0);
    [offset,name,zipDeflate,data,size] var compressed = offset && name!="mimetype" ? zipDeflate(data,size) : 0;
    [compressed] var method = compressed ? 8 : 0;
    [compressed,load64,msg,size] var packed = compressed ? load64(msg(compressed,"bytes"))-6 : size;
    [offset,n,packed,projectFileLimit] if (offset+n+packed+30>projectFileLimit()) {
        [zipOverBudget] zipOverBudget[0] = 1;
        [] return 0;
    }
    [classOf] var bufferClass = classOf("NSMutableData");
    [msg1,bufferClass] var localHeader = msg1(bufferClass,"dataWithLength:",30);
    [msg1,bufferClass] var centralHeader = msg1(bufferClass,"dataWithLength:",46);
    [msg,localHeader] var p = msg(localHeader,"mutableBytes");
    [msg,centralHeader] var q = msg(centralHeader,"mutableBytes");
    [p,q] if (!p || !q) { [] return 0; }
    // Little-endian words. Paired 16-bit fields include a zero neighbour.
    // Fixed DOS date 1980-01-01, so identical inputs yield identical headers.
    [store32,p] store32(p,0,67324752);
    [store32,p] store32(p,4,20);
    [store32,p,method] store32(p,8,method);
    [store32,p] store32(p,10,2162688);
    [store32,p,crc] store32(p,14,crc);
    [store32,p,packed] store32(p,18,packed);
    [store32,p,size] store32(p,22,size);
    [store32,p,n] store32(p,26,n);
    [store32,q] store32(q,0,33639248);
    [store32,q] store32(q,4,1310740);
    [store32,q,method] store32(q,8,method*65536);
    [store32,q] store32(q,12,2162688);
    [store32,q,crc] store32(q,16,crc);
    [store32,q,packed] store32(q,20,packed);
    [store32,q,size] store32(q,24,size);
    [store32,q,n] store32(q,28,n);
    [store32,q,offset] store32(q,42,offset);
    [msg1,output,localHeader] msg1(output,"appendData:",localHeader);
    [msg1,output,path] msg1(output,"appendData:",path);
    [compressed] if (compressed) {
        [msg2,output,msg,compressed,packed] msg2(output,"appendBytes:length:",msg(compressed,"bytes")+10,packed);
    } else {
        [msg1,output,data] msg1(output,"appendData:",data);
    }
    [msg1,directory,centralHeader] msg1(directory,"appendData:",centralHeader);
    [msg1,directory,path] msg1(directory,"appendData:",path);
    [msg,output,offset,n,packed] return msg(output,"length")==offset+30+n+packed;
}

unverified proc zipFinish(output,directory,count) uses [zipOverBudget,msg1,classOf,msg,store32,load32,projectFileLimit] {
    // The all-ones entry count is reserved for ZIP64.
    [count] if (count<1 || count>=65535) { [] return 0; }
    [msg1,classOf] var trailer = msg1(classOf("NSMutableData"),"dataWithLength:",22);
    [msg,trailer] var p = msg(trailer,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [msg,output] var start = msg(output,"length");
    [msg,directory] var size = msg(directory,"length");
    // Count uncompressed bytes as well, matching the bounded ZIP reader.
    [msg,directory] var entries = msg(directory,"bytes");
    [] var at = 0;
    [] var expanded = 0;
    [] var records = 0;
    [at,size] while (at<size) {
        [at,size] if (at+46>size) { [] return 0; }
        [records] records = records+1;
        [expanded,load32,entries,at] expanded = expanded+load32(entries,at+24);
        [at,load32,entries] at = at+46+load32(entries,at+28)%65536;
    }
    [at,size,records,count] if (at!=size || records!=count) { [] return 0; }
    [start,size,expanded,projectFileLimit] if (start+size+22>projectFileLimit() || expanded>projectFileLimit()) {
        [zipOverBudget] zipOverBudget[0] = 1;
        [] return 0;
    }
    [store32,p] store32(p,0,101010256);
    [store32,p,count] store32(p,8,count*65537);
    [store32,p,size] store32(p,12,size);
    [store32,p,start] store32(p,16,start);
    [msg1,output,directory] msg1(output,"appendData:",directory);
    [msg1,output,trailer] msg1(output,"appendData:",trailer);
    [msg,output,start,size] return msg(output,"length")==start+size+22;
}
