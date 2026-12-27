// Only explicit linkedPick and linkedRefresh actions accept a
// request to decode an external source. Display names decoded from an archive do
// not grant permission to read any path, even when absolute.
//
// Validate text without resolving aliases, expanding ~, invoking a URL
// parser or touching the filesystem. 0 basename, 1 absolute POSIX path.
// Return 1 PNG, 2 JPEG, 0 invalid. Lengths are in UTF-8 bytes.
unverified proc linkedFormat(path,full) uses [msg1,ns,msg,abiCall,symbol] {
    [path,full] if (!path || (full!=0 && full!=1)) { [] return 0; }
    [msg1,path] var n = msg1(path,"lengthOfBytesUsingEncoding:",4);
    [n,full,msg1,path,ns] if (n<5 || n>(full ? 1023 : 255) || msg1(path,"hasPrefix:",ns("/"))!=full) { [] return 0; }
    [msg,path] var text = msg(path,"UTF8String");
    [text,abiCall,symbol,n] if (!text || abiCall(symbol("strlen"),text,0,0,0,0,0,0)!=n) { [] return 0; }
    [msg,path] var i = msg(path,"length");
    [i] while (i>0) {
        [i] i = i-1;
        [msg1,path,i] var c = msg1(path,"characterAtIndex:",i);
        [c] if (c<32 || (c>=127 && c<=159) || c==92 || c==58 || (c>=8232 && c<=8238) ||
            (c>=8294 && c<=8297)) { [] return 0; }
    }
    [msg1,path,ns] var parts = msg1(path,"componentsSeparatedByString:",ns("/"));
    [msg,parts] var count = msg(parts,"count");
    [full,count] if ((!full && count!=1) || count<=full) { [] return 0; }
    [full] i = full;
    [i,count] while (i<count) {
        [msg1,parts,i] var piece = msg1(parts,"objectAtIndex:",i);
        [msg1,piece] var size = msg1(piece,"lengthOfBytesUsingEncoding:",4);
        [size,msg1,piece,ns] if (!size || size>255 || msg1(piece,"isEqualToString:",ns(".")) || msg1(piece,"isEqualToString:",ns(".."))) { [] return 0; }
        [i] i = i+1;
    }
    [msg,path] var ext = msg(msg(path,"pathExtension"),"lowercaseString");
    [msg1,ext,ns] return msg1(ext,"isEqualToString:",ns("png")) ? 1 :
        msg1(ext,"isEqualToString:",ns("jpg")) || msg1(ext,"isEqualToString:",ns("jpeg")) ? 2 : 0;
}

// Darwin arm64 stat fields, as for KRA save verification. Ignore atime.
// Compare path and handle identity plus nanosecond timestamps and length.
unverified proc linkedSame(a,b) uses [load64] {
    [load64,a,b] return load64(a)==load64(b) && load64(a+8)==load64(b+8) &&
        load64(a+48)==load64(b+48) && load64(a+56)==load64(b+56) &&
        load64(a+64)==load64(b+64) && load64(a+72)==load64(b+72) && load64(a+96)==load64(b+96);
}

unverified proc linkedReadFD(fd,path,before,tmp) uses [abiCall,symbol,linkedSame,load64,rasterFileLimit,msg1,classOf,msg] {
    [abiCall,symbol,fd,tmp,linkedSame,before] if (abiCall(symbol("fstat"),fd,tmp,0,0,0,0,0) || !linkedSame(before,tmp)) { [] return -5; }
    [load64,before] var n = load64(before+96);
    [n] if (n<12) { [] return -4; }
    [n,rasterFileLimit] if (n>rasterFileLimit()) { [] return -3; }
    [msg1,classOf,n] var data = msg1(classOf("NSMutableData"),"dataWithLength:",n+1);
    [msg,data] var dst = msg(data,"mutableBytes");
    [dst] if (!dst) { [] return -6; }
    [abiCall,symbol,fd,dst,n,tmp,linkedSame,before,path] if (abiCall(symbol("read"),fd,dst,n+1,0,0,0,0)!=n ||
        abiCall(symbol("fstat"),fd,tmp,0,0,0,0,0) || !linkedSame(before,tmp) ||
        abiCall(symbol("lstat"),path,tmp,0,0,0,0,0) || !linkedSame(before,tmp)) { [] return -5; }
    [msg1,data,n] msg1(data,"setLength:",n);
    [data] return data;
}

// Cocoa presents macOS temporary locations as /var and /tmp. Use their
// physical prefixes for explicitly selected paths. Do not canonicalize
// arbitrary user symlinks, and never call this for archive-only hints.
unverified proc linkedFSPath(path) uses [msg1,ns,msg] {
    [msg1,path,ns] if (msg1(path,"hasPrefix:",ns("/var/")) || msg1(path,"hasPrefix:",ns("/tmp/"))) {
        [msg1,ns,path] path = msg1(ns("/private"),"stringByAppendingString:",path);
    }
    [msg,path] return msg(path,"fileSystemRepresentation");
}

// A preflight stat avoids opening devices. O_NONBLOCK keeps an unexpected
// pipe from hanging a refresh. O_NOFOLLOW_ANY rejects intermediate links
// too. Darwin flags: O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW_ANY.
unverified proc linkedOpen(fs,info) uses [abiCall,symbol,load32] {
    [fs,abiCall,symbol] if (!fs || abiCall(symbol("strlen"),fs,0,0,0,0,0,0)>1023) { [] return -1; }
    [abiCall,symbol,fs,info,load32] if (abiCall(symbol("lstat"),fs,info,0,0,0,0,0) || load32(info,4)/4096%16!=8) { [] return -2; }
    [abiCall,symbol,fs] var fd = abiCall(symbol("open"),fs,553648132,0,0,0,0,0);
    [fd] return fd<0 || fd>2147483647 ? -2 : fd;
}

unverified proc linkedRead(path) uses [msg,msg1,classOf,linkedOpen,linkedReadFD,abiCall,symbol,linkedFSPath] {
    [msg,msg1,classOf] var info = msg(msg1(classOf("NSMutableData"),"dataWithLength:",320),"mutableBytes");
    [info] if (!info) { [] return -6; }
    [path,linkedFSPath] var fs = linkedFSPath(path);
    [linkedOpen,fs,info] var fd = linkedOpen(fs,info);
    [fd] if (fd<0) { [fd] return fd; }
    [linkedReadFD,fd,fs,info] var result = linkedReadFD(fd,fs,info,info+160);
    [abiCall,symbol,fd] if (abiCall(symbol("close"),fd,0,0,0,0,0,0)) { [] return -5; }
    [result] return result;
}

// Ensure ImageIO's tolerance for a damaged PNG does not authorize a
// partial reload. Refuse APNG, even with a single animation frame.
unverified proc linkedSwap(word) uses [] {
    [word] return word%256*16777216+word/256%256*65536+word/65536%256*256+word/16777216;
}
unverified proc linkedPNG(p,n) uses [load32,linkedSwap,oraSelectionCRC] {
    [n,load32,p,linkedSwap] if (n<45 || load32(p,0)!=1196314761 || load32(p,4)!=169478669 ||
        load32(p,12)!=1380206665 || linkedSwap(load32(p,8))!=13) { [] return 0; }
    [] var at = 8;
    [at,n] while (at+12<=n) {
        [linkedSwap,load32,p,at] var size = linkedSwap(load32(p,at));
        [load32,p,at] var tag = load32(p,at+4);
        [size,n,at,tag,oraSelectionCRC,p,linkedSwap,load32] if (size>n-at-12 || tag==1280598881 || tag==1280598886 || tag==1413571686 ||
            oraSelectionCRC(p+at+4,size+4)!=linkedSwap(load32(p,at+size+8))) { [] return 0; }
        [at,size] at = at+size+12;
        [tag] if (tag==1145980233) { [at,n,size] return at==n && !size; }
    }
    [] return 0;
}

// Copy the path hint. Source length, CRC and session trust are immutable.
// A newly decoded candidate also owns pixels and their canvas dimensions
// until linkedTakePixels hands them off. Installed metadata owns no raster.
unverified proc linkedMake(path,pixels,size,crc,trusted) uses [memAlloc,msg,memFree,store64,docWidth,docHeight] {
    [memAlloc] var ref = memAlloc(56);
    [ref] if (!ref) { [] return 0; }
    [msg,path] var name = msg(path,"copy");
    [name] if (!name) { [memFree,ref] memFree(ref); [] return 0; }
    [store64,ref,name] store64(ref,name);
    [store64,ref,pixels] store64(ref+8,pixels);
    [store64,ref,size] store64(ref+16,size);
    [store64,ref,crc] store64(ref+24,crc);
    [store64,ref,trusted] store64(ref+32,trusted);
    [store64,ref,pixels,docWidth] store64(ref+40,pixels ? docWidth() : 0);
    [store64,ref,pixels,docHeight] store64(ref+48,pixels ? docHeight() : 0);
    [ref] return ref;
}

// Transfer the pixel allocation exactly once. A stale candidate remains
// owned by the ref and is freed by linkedDrop if the canvas changed.
unverified proc linkedTakePixels(ref) uses [linkedPixels,load64,docWidth,docHeight,store64] {
    [linkedPixels,ref] var ptr = linkedPixels(ref);
    [ptr,load64,ref,docWidth,docHeight] if (!ptr || load64(ref+40)!=docWidth() || load64(ref+48)!=docHeight()) { [] return 0; }
    [store64,ref] store64(ref+8,0);
    [ptr] return ptr;
}

// Borrowed NSString. An untrusted archive hint is for display only.
unverified proc linkedPath(ref) uses [load64] {
    [ref,load64] return ref>0 ? load64(ref) : 0;
}
unverified proc linkedTrusted(ref) uses [load64] {
    [ref,load64] return ref>0 && load64(ref+32)==1;
}

// Explicit availability check. Never probe a path recovered from a file.
// -1 unchecked, 0 unavailable, 1 ordinary readable file. No pixel read.
unverified proc linkedExists(ref) uses [linkedTrusted,msg,msg1,classOf,linkedOpen,linkedPath,abiCall,symbol,linkedSame,linkedFSPath] {
    [linkedTrusted,ref] if (!linkedTrusted(ref)) { [] return -1; }
    [msg,msg1,classOf] var info = msg(msg1(classOf("NSMutableData"),"dataWithLength:",320),"mutableBytes");
    [info] if (!info) { [] return 0; }
    [linkedOpen,linkedPath,ref,info,linkedFSPath] var fd = linkedOpen(linkedFSPath(linkedPath(ref)),info);
    [fd] if (fd<0) { [] return 0; }
    [abiCall,symbol,fd,info,linkedSame] var ok = !abiCall(symbol("fstat"),fd,info+160,0,0,0,0,0) && linkedSame(info,info+160);
    [abiCall,symbol,fd,ok] return !abiCall(symbol("close"),fd,0,0,0,0,0,0) && ok;
}

unverified proc linkedDecode(path) uses [linkedFormat,linkedRead,msg,completeRaster,linkedPNG,load32,oraSelectionCRC,readImage,rasterLimitIssue,memAlloc,docBytes,placeRaster,releaseImage,linkedMake,memFree] {
    [linkedFormat,path] var kind = linkedFormat(path,1);
    [kind] if (!kind) { [] return -1; }
    [linkedRead,path] var data = linkedRead(path);
    [data] if (data<=0) { [data] return data; }
    [msg,data] var p = msg(data,"bytes");
    [msg,data] var n = msg(data,"length");
    [completeRaster,data,n,kind,linkedPNG,p,load32] if (!completeRaster(data,n) || (kind==1 ? !linkedPNG(p,n) : load32(p,0)%65536!=55551)) { [] return -4; }
    [oraSelectionCRC,p,n] var crc = oraSelectionCRC(p,n);
    [crc] if (crc<0) { [] return -6; }
    [readImage,data] var image = readImage(data,1);
    [image] if (!image) { [rasterLimitIssue] return rasterLimitIssue[0] ? -3 : -4; }
    [memAlloc,docBytes] var pixels = memAlloc(docBytes());
    [pixels,placeRaster,image] var ok = pixels && placeRaster(pixels,image,0);
    [releaseImage,image] releaseImage(image);
    [ok,linkedMake,path,pixels,n,crc] var ref = ok ? linkedMake(path,pixels,n,crc,1) : 0;
    [ref] if (ref) { [ref] return ref; }
    [memFree,pixels] memFree(pixels);
    [] return -6;
}
unverified proc linkedStage(path) uses [msg,classOf,rasterLimitIssue,linkedDecode] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [rasterLimitIssue] var issue = rasterLimitIssue[0];
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [linkedDecode,path] var result = linkedDecode(path);
    [rasterLimitIssue,issue] rasterLimitIssue[0] = issue;
    [msg,pool] msg(pool,"drain");
    [result] return result;
}

// Caller supplies the NSOpenPanel URL only in response to a user action.
unverified proc linkedPick(url) uses [msg,msg1,ns,linkedStage] {
    [url] if (!url) { [] return 0; }
    [msg,url] var server = msg(url,"host");
    [msg,url,server,msg1,ns] if (!msg(url,"isFileURL") || msg(url,"baseURL") || msg(url,"fragment") ||
        msg(url,"query") || msg(url,"password") || msg(url,"user") || msg(url,"port") ||
        (msg(server,"length") && !msg1(server,"isEqualToString:",ns("localhost")))) { [] return -1; }
    [linkedStage,msg,url] return linkedStage(msg(url,"path"));
}
unverified proc linkedRefresh(ref) uses [linkedStage,linkedTrusted,linkedPath] {
    [ref,linkedTrusted] if (!linkedTrusted(ref)) { [] return -7; }
    [linkedStage,ref,linkedPath] return linkedStage(linkedPath(ref));
}
