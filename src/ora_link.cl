// Shared ORA generated-layer header. Fields are u32 little-
// endian: tag, canvas width, height, bottom-up logical layer ordinal,
// stack.xml CRC, encoded embedded layer PNG CRC. Supply the latter two
// from verified ZIP members. The final u32 is CRC of all previous bytes.
// No external file access, alias resolution, or URL construction here.
unverified proc linkedHeaderValid(rank,xml,device) uses [] {
    [rank,xml,device] return rank>=0 && rank<=65533 && xml>=0 && xml<=4294967295 && device>=0 && device<=4294967295;
}
unverified proc linkedHeader(p,tag,rank,xml,device) uses [store32,docWidth,docHeight] {
    [store32,p,tag] store32(p,0,tag);
    [store32,p,docWidth] store32(p,4,docWidth());
    [store32,p,docHeight] store32(p,8,docHeight());
    [store32,p,rank] store32(p,12,rank);
    [store32,p,xml] store32(p,16,xml);
    [store32,p,device] store32(p,20,device);
    [] return 1;
}
unverified proc linkedCheck(p,n,tag,rank,xml,device) uses [linkedHeaderValid,load32,docWidth,docHeight,oraSelectionCRC] {
    [p,n,linkedHeaderValid,rank,xml,device,load32,tag,docWidth,docHeight,oraSelectionCRC] return p && n>=28 && linkedHeaderValid(rank,xml,device) && load32(p,0)==tag &&
        load32(p,4)==docWidth() && load32(p,8)==docHeight() && load32(p,12)==rank &&
        load32(p,16)==xml && load32(p,20)==device && load32(p,n-4)==oraSelectionCRC(p,n-4);
}

// FILE + hint policy, format, source length, source CRC, UTF-8 byte
// count, filename or absolute path. User opts in to storing a full path.
// Trust is never serialized. A source CRC describes the snapshot only.
unverified proc linkedRecord(ref,rank,xml,device,full) uses [linkedHeaderValid,load64,docWidth,docHeight,linkedPixels,msg,linkedFormat,rasterFileLimit,msg1,classOf,linkedHeader,store32,copyMem,oraSelectionCRC,linkedPath] {
    [ref,linkedHeaderValid,rank,xml,device,load64,docWidth,docHeight,linkedPixels] if (ref<=0 || !linkedHeaderValid(rank,xml,device) ||
        (linkedPixels(ref) && (load64(ref+40)!=docWidth() || load64(ref+48)!=docHeight()))) { [] return 0; }
    [full,ref,msg,linkedPath] var name = full ? linkedPath(ref) : msg(linkedPath(ref),"lastPathComponent");
    [linkedFormat,name,full] var kind = linkedFormat(name,full);
    [load64,ref] var size = load64(ref+16);
    [load64,ref] var crc = load64(ref+24);
    [kind,size,rasterFileLimit,crc] if (!kind || size<12 || size>rasterFileLimit() || crc<0 || crc>4294967295) { [] return 0; }
    [msg1,name] var n = msg1(name,"lengthOfBytesUsingEncoding:",4);
    [msg1,classOf,n] var data = msg1(classOf("NSMutableData"),"dataWithLength:",n+48);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [linkedHeader,p,rank,xml,device] linkedHeader(p,1162627398,rank,xml,device);
    [store32,p,full] store32(p,24,full);
    [store32,p,kind] store32(p,28,kind);
    [store32,p,size] store32(p,32,size);
    [store32,p,crc] store32(p,36,crc);
    [store32,p,n] store32(p,40,n);
    [copyMem,p,msg,name,n] copyMem(p+44,msg(name,"UTF8String"),n);
    [oraSelectionCRC,p,n] var sum = oraSelectionCRC(p,n+44);
    [sum] if (sum<0) { [] return 0; }
    [store32,p,n,sum] store32(p,n+44,sum);
    [data] return data;
}

// The caller separately validates and installs the ordinary layer PNG.
// Restoring the description creates a detached ref with no session trust.
unverified proc linkedRestoreMeta(data,rank,xml,device) uses [msg,linkedCheck,load32,rasterFileLimit,msg3,classOf,linkedFormat,msg1,abiCall,symbol,linkedMake] {
    [msg,data] var length = msg(data,"length");
    [length] if (length<53 || length>1071) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [linkedCheck,p,length,rank,xml,device] if (!linkedCheck(p,length,1162627398,rank,xml,device)) { [] return 0; }
    [load32,p] var full = load32(p,24);
    [load32,p] var kind = load32(p,28);
    [load32,p] var size = load32(p,32);
    [load32,p] var n = load32(p,40);
    [length,n,full,kind,size,rasterFileLimit] if (length!=48+n || full>1 || kind<1 || kind>2 || size<12 || size>rasterFileLimit()) { [] return 0; }
    [msg,msg3,classOf,p,n] var path = msg(msg3(msg(classOf("NSString"),"alloc"),"initWithBytes:length:encoding:",p+44,n,4),"autorelease");
    [path,linkedFormat,full,kind,msg1,n,abiCall,symbol,msg,p] if (!path || linkedFormat(path,full)!=kind || msg1(path,"lengthOfBytesUsingEncoding:",4)!=n ||
        abiCall(symbol("memcmp"),msg(path,"UTF8String"),p+44,n,0,0,0,0)) { [] return 0; }
    [linkedMake,path,size,load32,p] return linkedMake(path,0,size,load32(p,36),0);
}
