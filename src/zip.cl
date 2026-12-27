// A bounded ZIP32 writer for the small set of ASCII paths in OpenRaster.
// PNG data is already compressed. STORE also keeps mimetype at offset 38
// with no data descriptor or extra fields, as required by OpenRaster.
buffer zipCrc[1];

unverified proc zipEntry(output,directory,name,data) uses [zipCrc,library,symbol,msg,ns,msg1,classOf,abiCall,store32] {
    [zipCrc] if (!zipCrc[0]) {
        [library] if (!library("/usr/lib/libz.1.dylib")) { [] return 0; }
        [zipCrc,symbol] zipCrc[0] = symbol("crc32");
    }
    [msg1,ns,name] var path = msg1(ns(name),"dataUsingEncoding:",4);
    [msg,path] var n = msg(path,"length");
    [msg,data] var size = msg(data,"length");
    [msg,output] var offset = msg(output,"length");
    [n,size,offset] if (n<1 || n>255 || size<1 || size>33554432 || offset+n+size+30>268435456) { [] return 0; }
    [abiCall,zipCrc,msg,data,size] var crc = abiCall(zipCrc[0],0,msg(data,"bytes"),size,0,0,0,0);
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
    [store32,p] store32(p,10,2162688);
    [store32,p,crc] store32(p,14,crc);
    [store32,p,size] store32(p,18,size);
    [store32,p,size] store32(p,22,size);
    [store32,p,n] store32(p,26,n);
    [store32,q] store32(q,0,33639248);
    [store32,q] store32(q,4,1310740);
    [store32,q] store32(q,12,2162688);
    [store32,q,crc] store32(q,16,crc);
    [store32,q,size] store32(q,20,size);
    [store32,q,size] store32(q,24,size);
    [store32,q,n] store32(q,28,n);
    [store32,q,offset] store32(q,42,offset);
    [msg1,output,localHeader] msg1(output,"appendData:",localHeader);
    [msg1,output,path] msg1(output,"appendData:",path);
    [msg1,output,data] msg1(output,"appendData:",data);
    [msg1,directory,centralHeader] msg1(directory,"appendData:",centralHeader);
    [msg1,directory,path] msg1(directory,"appendData:",path);
    [msg,output,offset,n,size] return msg(output,"length")==offset+30+n+size;
}

unverified proc zipFinish(output,directory,count) uses [msg1,classOf,msg,store32] {
    [count] if (count<1 || count>65535) { [] return 0; }
    [msg1,classOf] var trailer = msg1(classOf("NSMutableData"),"dataWithLength:",22);
    [msg,trailer] var p = msg(trailer,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [msg,output] var start = msg(output,"length");
    [msg,directory] var size = msg(directory,"length");
    [start,size] if (start+size+22>268435456) { [] return 0; }
    [store32,p] store32(p,0,101010256);
    [store32,p,count] store32(p,8,count*65537);
    [store32,p,size] store32(p,12,size);
    [store32,p,start] store32(p,16,start);
    [msg1,output,directory] msg1(output,"appendData:",directory);
    [msg1,output,trailer] msg1(output,"appendData:",trailer);
    [msg,output,start,size] return msg(output,"length")==start+size+22;
}
