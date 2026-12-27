// Krita brush presets are PNG files. Treat the thumbnail and its text
// chunks as untrusted independently, even inside an already verified ZIP.
// The offsets below are for z_stream on Darwin arm64 (LP64). One bounded
// inflate serves zlib-wrapped PNG text and raw ZIP DEFLATE. Require both
// the end marker and consumption of every input byte.
unverified proc kppInflate(p,n,limit,raw) uses [msg,msg1,classOf,memAlloc,memFree,store32,store64,load64,abiCall,symbol] {
    [p,n,limit] if (!p || n<1 || limit<0 || limit>33554432) { [] return 0; }
    [msg1,classOf,limit] var outData = msg1(classOf("NSMutableData"),"dataWithLength:",limit+1);
    [msg,outData] var dst = msg(outData,"mutableBytes");
    [dst] if (!dst) { [] return 0; }
    [memAlloc] var stream = memAlloc(112);
    [stream] if (!stream) { [] return 0; }
    [store64,stream,p] store64(stream,p);
    [store32,stream,n] store32(stream,8,n);
    [store64,stream,dst] store64(stream+24,dst);
    [store32,stream,limit] store32(stream,32,limit+1);
    [abiCall,symbol] var version = abiCall(symbol("zlibVersion"),0,0,0,0,0,0,0);
    [abiCall,symbol,stream,raw,version] var ok =
        !abiCall(symbol("inflateInit2_"),stream,raw ? -15 : 15,version,112,0,0,0);
    [] var bytes = 0;
    [ok] if (ok) {
        [abiCall,symbol,stream,load64,n] ok = abiCall(symbol("inflate"),stream,4,0,0,0,0,0)==1 && load64(stream+16)==n;
        [load64,stream] bytes = load64(stream+40);
        [abiCall,symbol,stream] abiCall(symbol("inflateEnd"),stream,0,0,0,0,0,0);
    }
    [memFree,stream] memFree(stream);
    [ok,bytes,limit] if (!ok || bytes>limit) { [] return 0; }
    [msg1,outData,bytes] msg1(outData,"setLength:",bytes);
    [outData] return outData;
}

unverified proc kppString(p,n,encoding) uses [msg,msg3,classOf,abiCall,symbol] {
    [p,n,abiCall,symbol] if (!p || n<1 || abiCall(symbol("memchr"),p,0,n,0,0,0,0)) { [] return 0; }
    [msg,msg3,classOf,p,n,encoding] return msg(msg3(msg(classOf("NSString"),"alloc"),
        "initWithBytes:length:encoding:",p,n,encoding),"autorelease");
}

// PNG's tEXt/zTXt fields use Latin-1. Accept UTF-8 presets written by
// other applications as well. iTXt text and translations are UTF-8 only.
// All calls are inside a PNG chunk whose four CRC bytes pad byte loads.
unverified proc kppText(tag,p,n,fields) uses [abiCall,symbol,kppString,load32,oraIs,kppInflate,msg,msg1,msg2] {
    [symbol] var zero = symbol("memchr");
    [abiCall,zero,p,n] var keyEnd = abiCall(zero,p,0,n,0,0,0,0);
    [keyEnd,p] if (keyEnd<=p || keyEnd-p>79) { [] return 0; }
    [kppString,p,keyEnd] var key = kppString(p,keyEnd-p,5);
    [key] if (!key) { [] return 0; }
    [keyEnd] var pos = keyEnd+1;
    [p,n] var end = p+n;
    [tag] var compressed = tag==1951945850;
    [tag] if (tag==1951945833) {
        [pos,end,load32] if (pos+2>end || load32(pos,0)%65536>1) { [] return 0; }
        [load32,pos] compressed = load32(pos,0)%256;
        [pos] pos = pos+2;
        // Language tag and translated keyword are both NUL terminated.
        [abiCall,zero,pos,end] var stop = abiCall(zero,pos,0,end-pos,0,0,0,0);
        [stop] if (!stop) { [] return 0; }
        [stop] pos = stop+1;
        [abiCall,zero,pos,end] stop = abiCall(zero,pos,0,end-pos,0,0,0,0);
        [stop,pos,kppString] if (!stop || (stop>pos && !kppString(pos,stop-pos,4))) { [] return 0; }
        [stop] pos = stop+1;
    } else {
        [compressed] if (compressed) {
            [pos,end,load32] if (pos>=end || load32(pos,0)%256) { [] return 0; }
            [pos] pos = pos+1;
        }
    }
    [oraIs,key] var preset = oraIs(key,"preset");
    [preset,oraIs,key] if (!preset && !oraIs(key,"version")) { [] return 1; }
    [msg1,fields,key] if (msg1(fields,"objectForKey:",key)) { [] return 0; }
    [preset] var limit = preset ? 2097152 : 32;
    [end,pos] var size = end-pos;
    [compressed] if (compressed) {
        [kppInflate,pos,size,limit] var expanded = kppInflate(pos,size,limit,0);
        [msg,expanded] pos = msg(expanded,"bytes");
        [msg,expanded] size = msg(expanded,"length");
    }
    [size,limit] if (size<1 || size>limit) { [] return 0; }
    [kppString,pos,size] var text = kppString(pos,size,4);
    [text,tag] if (!text && tag!=1951945833) { [kppString,pos,size] text = kppString(pos,size,5); }
    [text] if (!text) { [] return 0; }
    [msg2,fields,text,key] msg2(fields,"setObject:forKey:",text,key);
    [] return 1;
}

// Decode only the image chunks. ImageIO must not expand unrelated
// embedded profiles or text metadata behind the container's back.
unverified proc kppPreview(data,w,h) uses [abiCall,symbol,scaledRaster,releaseImage] {
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [scaledRaster,source,w,h] var image = scaledRaster(source,w>h ? w : h);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [abiCall,symbol,image,w,h] var ok = abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==w &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==h;
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc kppChunkName(tag) uses [] {
    [] var i = 0;
    [i] while (i<4) {
        [tag] var c = tag%256;
        [c,i] if ((c<65 || c>90) && (i==2 || c<97 || c>122)) { [] return 0; }
        [tag] tag = tag/256;
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc kppReadPNG(data,metadata) uses [kppChunkName,msg,msg1,msg2,classOf,ns,completeRaster,load32,exportSwap,animationBits,oraSelectionCRC,kppText,validAnimationStream,kppPreview,oraIs] {
    [msg,data] var n = msg(data,"length");
    [n,metadata,completeRaster,data] if (n<57 || n>(metadata ? 8388608 : 33554432) || !completeRaster(data,n)) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [load32,p] if (load32(p,0)!=1196314761 || load32(p,8)!=218103808 || load32(p,12)!=1380206665) { [] return 0; }
    [exportSwap,load32,p] var w = exportSwap(load32(p,16));
    [exportSwap,load32,p] var h = exportSwap(load32(p,20));
    [animationBits,p] var bits = animationBits(p);
    [metadata] var limit = metadata ? 2048 : 4096;
    [bits,w,h,limit] if (!bits || w<1 || h<1 || w>limit || h>limit) { [] return 0; }
    [msg,classOf] var fields = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var stream = msg(classOf("NSMutableData"),"data");
    [msg2,classOf,p] var image = msg2(classOf("NSMutableData"),"dataWithBytes:length:",p,8);
    [load32,p] var color = load32(p,24)/256%256;
    [] var palette = 0;
    [] var alpha = 0;
    [] var phase = 0;
    [] var at = 8;
    [] var chunks = 0;
    [at,n] while (at+12<=n) {
        [chunks] chunks = chunks+1;
        [exportSwap,load32,p,at] var size = exportSwap(load32(p,at));
        [load32,p,at] var tag = load32(p,at+4);
        [chunks,at,size,n,oraSelectionCRC,p,exportSwap,load32] if (chunks>4096 || at+12+size>n ||
            oraSelectionCRC(p+at+4,size+4)!=exportSwap(load32(p,at+size+8))) { [] return 0; }
        [tag] var keep = tag==1380206665 || tag==1413563465 || tag==1163152464 || tag==1145980233;
        [keep,tag,at,kppChunkName] if (!kppChunkName(tag) || (!keep && !(tag/32%2)) || tag==1280598881 || tag==1413571686 ||
            tag==1280598886 || (tag==1380206665 && at!=8)) { [] return 0; }
        [tag] if (tag==1163152464) {
            [palette,alpha,phase,color,size] if (palette || alpha || phase || !color || color==4 || !size || size>768 || size%3) { [] return 0; }
            [size] palette = size/3;
            [color,palette,bits] if (color==3 && palette>(bits==1 ? 2 : bits==2 ? 4 : bits==4 ? 16 : 256)) { [] return 0; }
        }
        [tag] if (tag==1397641844) {
            [alpha,phase,color,size,palette] if (alpha || phase || color>3 || !size ||
                (color==3 ? size>palette : size!=(color ? 6 : 2))) { [] return 0; }
            [] alpha = 1;
            [] keep = 1;
        }
        [keep] if (keep) { [msg2,image,p,at,size] msg2(image,"appendBytes:length:",p+at,size+12); }
        [tag] if (tag==1413563465) {
            [phase] if (phase==2) { [] return 0; }
            [] phase = 1;
            [msg2,stream,p,at,size] msg2(stream,"appendBytes:length:",p+at+8,size);
        } else {
            [phase] if (phase) { [] phase = 2; }
            [metadata,tag] if (metadata && (tag==1951945833 || tag==1951942004 || tag==1951945850)) {
                [kppText,tag,p,at,size,fields] if (!kppText(tag,p+at+8,size,fields)) { [] return 0; }
            }
        }
        [at,size] at = at+size+12;
        [tag] if (tag==1145980233) {
            [at,n,size,phase,color,palette] if (at!=n || size || !phase || (color==3 && !palette)) { [] return 0; }
            [validAnimationStream,stream,w,bits,h,kppPreview,image] if (!validAnimationStream(stream,1+(w*bits+7)/8,h) ||
                !kppPreview(image,w,h)) { [] return 0; }
            [metadata] if (!metadata) { [image] return image; }
            [msg1,fields,ns] var version = msg1(fields,"objectForKey:",ns("version"));
            [oraIs,version] if (!oraIs(version,"2.2") && !oraIs(version,"5.0")) { [] return 0; }
            // The preset reader handles XML and legacy CDATA repairs.
            [msg1,fields,ns] return msg1(fields,"objectForKey:",ns("preset"));
        }
    }
    [] return 0;
}

unverified proc kppXML(data) uses [classOf,msg,kppReadPNG] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,kppReadPNG,data] var text = msg(kppReadPNG(data,1),"retain");
    [msg,pool] msg(pool,"drain");
    [msg,text] return msg(text,"autorelease");
}

// A resource decoder may use the sanitized standalone PNG directly.
// The image, palette and transparency are intact, ancillary metadata
// and duplicate compressed streams are never passed on to ImageIO.
unverified proc kppSafePNG(data) uses [classOf,msg,kppReadPNG] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,kppReadPNG,data] var image = msg(kppReadPNG(data,0),"retain");
    [msg,pool] msg(pool,"drain");
    [msg,image] return msg(image,"autorelease");
}

unverified proc kppValidPNG(data) uses [classOf,msg,kppReadPNG] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [kppReadPNG,data] var ok = kppReadPNG(data,0)!=0;
    [msg,pool] msg(pool,"drain");
    [ok] return ok;
}

// A bundle never extracts into the filesystem. Still require a single
// unambiguous relative path for each member, including explicit folders.
// The central directory's following record or EOCD pads byte loads.
unverified proc kppPath(p,n) uses [load32,kppString] {
    [n] if (n<1 || n>1024) { [] return 0; }
    [] var start = 0;
    [] var i = 0;
    [i,n] while (i<=n) {
        [i,n,load32,p] var c = i==n ? 47 : load32(p,i)%256;
        [c] if (c<32 || c==127 || c==92 || c==58) { [] return 0; }
        [c] if (c==47) {
            [i,start] var size = i-start;
            [size,load32,p,start] if (size<1 || size>255 || (size==1 && load32(p,start)%256==46) ||
                (size==2 && load32(p,start)%65536==11822)) { [] return 0; }
            [i] start = i+1;
            [start,n] if (start==n) { [kppString,p,n] return kppString(p,n,4); }
        }
        [i] i = i+1;
    }
    [kppString,p,n] return kppString(p,n,4);
}

// Compare both ZIP32 records, including the optional post-data descriptor.
// No encryption, alternate codecs, spanning or ZIP64. Return the exact
// byte following this local record, or zero if the two headers disagree.
unverified proc kppZipEnd(p,i,begin) uses [load32,abiCall,symbol] {
    [load32,p,i] var at = load32(p,i+42);
    [load32,p,i] var coding = load32(p,i+8);
    [coding] var flags = coding%65536;
    [coding] var method = coding/65536;
    [method,flags,at,begin,load32,p,coding] if ((method && method!=8) || flags%2 || flags/16%128 || flags>=4096 ||
        at+30>begin || load32(p,at)!=67324752 || load32(p,at+6)!=coding) { [] return 0; }
    [load32,p,i] var length = load32(p,i+28)%65536;
    [load32,p,at] var names = load32(p,at+26);
    [load32,p,i] var packed = load32(p,i+20);
    [load32,p,i] var size = load32(p,i+24);
    [at,length,names,packed] var next = at+30+length+names/65536+packed;
    [names,length,next,begin,packed,size,method,abiCall,symbol,p,at,i] if (names%65536!=length || next>begin ||
        (!method && packed!=size) || abiCall(symbol("memcmp"),p+at+30,p+i+46,length,0,0,0,0)) { [] return 0; }
    [load32,p,i] var crc = load32(p,i+16);
    [flags] if (flags/8%2) {
        [next,begin] if (next+12>begin) { [] return 0; }
        [load32,p,next] if (load32(p,next)==134695760) { [next] next = next+4; }
        [next,begin,load32,p,crc,packed,size] if (next+12>begin || load32(p,next)!=crc ||
            load32(p,next+4)!=packed || load32(p,next+8)!=size) { [] return 0; }
        [next] next = next+12;
        [load32,p,at] if (!load32(p,at+14) && !load32(p,at+18) && !load32(p,at+22)) { [next] return next; }
    }
    [load32,p,at,crc,packed,size,next] return load32(p,at+14)==crc && load32(p,at+18)==packed &&
        load32(p,at+22)==size ? next : 0;
}

unverified proc kppZipTable(p,begin,end,count) uses [msg,classOf,msg1,msg2,ns,load32,kppPath,kppZipEnd] {
    [msg,classOf] var paths = msg(classOf("NSMutableArray"),"array");
    [msg,classOf] var names = msg(classOf("NSMutableSet"),"set");
    [msg,classOf] var offsets = msg(classOf("NSMutableDictionary"),"dictionary");
    [classOf] var numClass = classOf("NSNumber");
    [begin] var i = begin;
    [] var total = 0;
    [] var j = 0;
    [j,count] while (j<count) {
        [i,end,load32,p] if (i+46>end || load32(p,i)!=33639248 || load32(p,i+34)%65536) { [] return 0; }
        [load32,p,i] var namesize = load32(p,i+28);
        [namesize] var length = namesize%65536;
        [load32,p,i,length,namesize] var after = i+46+length+namesize/65536+load32(p,i+32)%65536;
        [after,end] if (after>end) { [] return 0; }
        [kppPath,p,i,length] var path = kppPath(p+i+46,length);
        [path] if (!path) { [] return 0; }
        [msg1,path,ns] var dir = msg1(path,"hasSuffix:",ns("/"));
        [load32,p,i] var type = load32(p,i+38)/268435456;
        [load32,p,i] var size = load32(p,i+24);
        [total,size] total = total+size;
        [size,total,type,dir] if (size>33554432 || total>268435456 ||
            (type && type!=(dir ? 4 : 8)) || (dir && size)) { [] return 0; }
        [msg,path] var canonical = msg(msg(path,"precomposedStringWithCanonicalMapping"),"lowercaseString");
        [dir] if (dir) { [msg1,canonical,msg] canonical = msg1(canonical,"substringToIndex:",msg(canonical,"length")-1); }
        [msg1,names,canonical] if (!canonical || msg1(names,"containsObject:",canonical)) { [] return 0; }
        [msg1,names,canonical] msg1(names,"addObject:",canonical);
        [msg1,paths,path] msg1(paths,"addObject:",path);
        [kppZipEnd,p,i,begin] var next = kppZipEnd(p,i,begin);
        [msg1,numClass,load32,p,i] var local = msg1(numClass,"numberWithInteger:",load32(p,i+42));
        [next,msg1,offsets,local] if (!next || msg1(offsets,"objectForKey:",local)) { [] return 0; }
        [msg2,offsets,msg1,numClass,next,local] msg2(offsets,"setObject:forKey:",msg1(numClass,"numberWithInteger:",next),local);
        [after] i = after;
        [j] j = j+1;
    }
    [i,end] if (i!=end) { [] return 0; }
    // A complete chain from byte zero to the central directory rules
    // out overlaps, unindexed payloads and duplicate descriptor aliases.
    [] i = 0;
    [j] while (j) {
        [msg,msg1,offsets,numClass,i] i = msg(msg1(offsets,"objectForKey:",msg1(numClass,"numberWithInteger:",i)),"integerValue");
        [i] if (!i) { [] return 0; }
        [j] j = j-1;
    }
    [i,begin,paths] return i==begin ? paths : 0;
}

unverified proc kppZipData(p,i) uses [load32,kppInflate,msg,msg2,classOf,oraSelectionCRC] {
    [load32,p,i] var at = load32(p,i+42);
    [load32,p,at] var names = load32(p,at+26);
    [p,at,names] var src = p+at+30+names%65536+names/65536;
    [load32,p,i] var size = load32(p,i+24);
    [load32,p,i,kppInflate,src,size,msg2,classOf] var data = load32(p,i+8)/65536 ?
        kppInflate(src,load32(p,i+20),size,1) : msg2(classOf("NSData"),"dataWithBytes:length:",src,size);
    [data,msg,size,oraSelectionCRC,load32,p,i] return data && msg(data,"length")==size &&
        oraSelectionCRC(msg(data,"bytes"),size)==load32(p,i+16) ? data : 0;
}

unverified proc kppManifest(data) uses [msg,kppString,msg1,ns,msg3,classOf,oraIs] {
    [msg,data] var size = msg(data,"length");
    [size] if (size<1 || size>4194304) { [] return 0; }
    [kppString,msg,data,size] var text = kppString(msg(data,"bytes"),size,4);
    [text,msg1,ns] if (!text || msg1(text,"containsString:",ns("<!DOCTYPE")) || msg1(text,"containsString:",ns("<!ENTITY"))) { [] return 0; }
    [msg3,msg,classOf,text] var doc = msg(msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithXMLString:options:error:",text,524288,0),"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [oraIs,msg,root] return oraIs(msg(root,"localName"),"manifest") &&
        oraIs(msg(root,"URI"),"urn:oasis:names:tc:opendocument:xmlns:manifest:1.0");
}

unverified proc kppReadBundle(data) uses [msg,load32,kppZipTable,classOf,msg1,msg2,kppZipData,ns,kppManifest] {
    [msg,data] var n = msg(data,"length");
    [n] if (n<98 || n>134217728) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [n] var end = n-22;
    [end,n,load32,p] while (end>=76 && n-end<=65557 && load32(p,end)!=101010256) { [end] end = end-1; }
    [end,n,load32,p] if (end<76 || n-end>65557 || load32(p,end+4) || load32(p,end+18)/65536!=n-end-22) { [] return 0; }
    [load32,p,end] var count = load32(p,end+8)%65536;
    [load32,p,end] var begin = load32(p,end+16);
    [count,load32,p,end,begin] if (!count || count>4096 || load32(p,end+8)!=count*65537 ||
        begin<30 || begin+load32(p,end+12)!=end) { [] return 0; }
    [kppZipTable,p,begin,end,count] var paths = kppZipTable(p,begin,end,count);
    [paths] if (!paths) { [] return 0; }
    [msg,classOf] var files = msg(classOf("NSMutableDictionary"),"dictionary");
    [begin] var i = begin;
    [] var j = 0;
    [j,count] while (j<count) {
        [msg1,paths,j] var path = msg1(paths,"objectAtIndex:",j);
        [kppZipData,p,i] var member = kppZipData(p,i);
        [member] if (!member) { [] return 0; }
        [msg1,path,ns] if (!msg1(path,"hasSuffix:",ns("/"))) { [msg2,files,member,path] msg2(files,"setObject:forKey:",member,path); }
        [load32,p,i] var names = load32(p,i+28);
        [i,names,load32,p] i = i+46+names%65536+names/65536+load32(p,i+32)%65536;
        [j] j = j+1;
    }
    [msg1,files,ns] var mime = msg1(files,"objectForKey:",ns("mimetype"));
    [mime,msg1,ns] if (mime && !msg1(mime,"isEqualToData:",msg1(ns("application/x-krita-resourcebundle"),"dataUsingEncoding:",4))) { [] return 0; }
    [kppManifest,msg1,files,ns] return kppManifest(msg1(files,"objectForKey:",ns("META-INF/manifest.xml"))) ? files : 0;
}

unverified proc kppBundle(data) uses [msg,classOf,oraSelectionCRC,kppReadBundle] {
    [oraSelectionCRC] if (oraSelectionCRC(0,0)<0) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,kppReadBundle,data] var files = msg(kppReadBundle(data),"retain");
    [msg,pool] msg(pool,"drain");
    [msg,files] return msg(files,"autorelease");
}
