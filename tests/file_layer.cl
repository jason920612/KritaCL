// Headless fixtures. All paths belong to the isolated test directory.
buffer linkedTestRoot[1];
unverified proc sampleURL(name) uses [msg2,linkedTestRoot,ns] {
    [msg2,linkedTestRoot,ns,name] return msg2(linkedTestRoot[0],"URLByAppendingPathComponent:isDirectory:",ns(name),0);
}

unverified proc sampleFiles(manager) uses [msg,sampleURL,msg4,msg3,abiCall,symbol,utf] {
    [msg,sampleURL] var large = msg(sampleURL("large.png"),"path");
    [msg4,manager,sampleURL,msg3,large,abiCall,symbol,msg,utf] return msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",sampleURL("folder.png"),0,0,0) &&
        msg3(manager,"createFileAtPath:contents:attributes:",large,0,0) &&
        !abiCall(symbol("truncate"),msg(large,"fileSystemRepresentation"),150994945,0,0,0,0,0) &&
        !abiCall(symbol("mkfifo"),msg(sampleURL("fifo.png"),"fileSystemRepresentation"),384,0,0,0,0,0) &&
        !abiCall(symbol("symlink"),utf("moved.JPEG"),msg(sampleURL("fake.png"),"fileSystemRepresentation"),0,0,0,0,0) &&
        !abiCall(symbol("symlink"),utf("."),msg(sampleURL("alias"),"fileSystemRepresentation"),0,0,0,0,0);
}

unverified proc sampleBitmap(p,w,h,format) uses [snapshot,encodeBitmap,releaseImage] {
    [snapshot,p,w,h] var image = snapshot(p,w,h);
    [image] if (!image) { [] return 0; }
    [encodeBitmap,image,format] var data = encodeBitmap(image,format);
    [releaseImage,image] releaseImage(image);
    [data] return data;
}
unverified proc sampleColor(color,format) uses [memAlloc,store32,sampleBitmap,memFree] {
    [memAlloc] var p = memAlloc(96);
    [p] if (!p) { [] return 0; }
    [] var i = 0;
    [i] while (i<96) { [store32,p,i,color] store32(p,i,color); [i] i = i+4; }
    [sampleBitmap,p,format] var data = sampleBitmap(p,8,3,format);
    [memFree,p] memFree(p);
    [data] return data;
}
unverified proc sampleCRC(data) uses [oraSelectionCRC,msg] {
    [oraSelectionCRC,msg,data] return oraSelectionCRC(msg(data,"bytes"),msg(data,"length"));
}
unverified proc sampleFaults(data,xml,device) uses [msg1,classOf,msg,store32,rasterFileLimit,copyMem,utf,oraSelectionCRC,linkedRestoreMeta] {
    [linkedRestoreMeta,data,xml,device] if (linkedRestoreMeta(data,1,xml,device) || linkedRestoreMeta(data,0,xml+1,device) ||
        linkedRestoreMeta(data,0,xml,device+1) || linkedRestoreMeta(data,65534,xml,device)) { [] return 2; }
    [] var mode = 0;
    [mode] while (mode<12) {
        [msg1,classOf,data] var bad = msg1(classOf("NSMutableData"),"dataWithData:",data);
        [msg,bad] var q = msg(bad,"mutableBytes");
        [msg,bad] var end = msg(bad,"length")-4;
        [mode] if (mode==0) { [store32,q] store32(q,0,0); }
        [mode] if (mode==1) { [store32,q] store32(q,24,2); }
        [mode] if (mode==2) { [store32,q] store32(q,28,2); }
        [mode] if (mode==3) { [store32,q] store32(q,32,0); }
        [mode] if (mode==4) { [store32,q,rasterFileLimit] store32(q,32,rasterFileLimit()+1); }
        [mode] if (mode==5) { [store32,q] store32(q,40,4294967295); }
        [mode] if (mode==6) { [store32,q] store32(q,44,0); }
        [mode] if (mode==7) { [store32,q] store32(q,44,4294967295); }
        [mode] if (mode==8) { [copyMem,q,utf] copyMem(q+44,utf("../z"),4); }
        [mode] if (mode==9) { [store32,q] store32(q,36,1); }
        [mode] if (mode<9) { [store32,q,end,oraSelectionCRC] store32(q,end,oraSelectionCRC(q,end)); }
        [mode] if (mode==10) { [msg1,bad,end] msg1(bad,"setLength:",end+3); }
        [mode] if (mode==11) { [msg1,bad,end] msg1(bad,"setLength:",end+5); }
        [bad,xml,device,linkedRestoreMeta] if (linkedRestoreMeta(bad,0,xml,device)) { [mode] return 3+mode; }
        [mode] mode = mode+1;
    }
    [] return 0;
}

// Write/read a small ZIP with a normal ORA layer and a separate record.
// No external URL reaches this function, even when the source exists.
unverified proc sampleArchive(ref,pixels) uses [msg1,ns,sampleBitmap,linkedPixels,sampleCRC,linkedRecord,msg,sampleFaults,classOf,zipEntry,zipFinish,msg2,oraUnpack,readImage,memAlloc,docBytes,placeRaster,linkedRefresh,abiCall,symbol,linkedDrop,releaseImage,sampleURL,linkedRestoreMeta,linkedTrusted,linkedExists,linkedTakePixels,linkedPath,memFree] {
    [msg1,ns] var xml = msg1(ns("<?xml version='1.0'?><image version='0.0.6' w='16' h='10'><stack><layer name='File' src='data/layer0.png'/></stack></image>"),"dataUsingEncoding:",4);
    [sampleBitmap,pixels] var device = sampleBitmap(pixels,16,10,4);
    [device] if (!device) { [] return 40; }
    [sampleCRC,xml] var a = sampleCRC(xml);
    [sampleCRC,device] var b = sampleCRC(device);
    [linkedRecord,ref,a,b] var meta = linkedRecord(ref,0,a,b,0);
    [linkedRecord,ref,a,b] var path = linkedRecord(ref,0,a,b,1);
    [meta,path,msg] if (!meta || !path || msg(meta,"length")>=msg(path,"length")) { [] return 41; }
    [sampleFaults,meta,a,b] var err = sampleFaults(meta,a,b);
    [err] if (err) { [err] return 50+err; }
    [msg,classOf] var bytes = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [zipEntry,bytes,dir,msg1,ns,xml,device,meta,zipFinish,msg2,sampleURL] if (!zipEntry(bytes,dir,"mimetype",msg1(ns("image/openraster"),"dataUsingEncoding:",4)) ||
        !zipEntry(bytes,dir,"stack.xml",xml) || !zipEntry(bytes,dir,"data/layer0.png",device) ||
        !zipEntry(bytes,dir,"KritaCL/generated/0.bin",meta) || !zipFinish(bytes,dir,4) ||
        !msg2(bytes,"writeToURL:atomically:",sampleURL("safe.ora"),1)) { [] return 42; }
    [oraUnpack,bytes] var items = oraUnpack(bytes);
    [items] if (!items) { [] return 43; }
    [msg1,items,ns] var saved = msg1(items,"objectForKey:",ns("KritaCL/generated/0.bin"));
    [msg1,items,ns] var png = msg1(items,"objectForKey:",ns("data/layer0.png"));
    [readImage,png] var image = readImage(png,0);
    [image] if (!image) { [] return 44; }
    [] var i = 0;
    [i] while (i<2) {
        [memAlloc,docBytes] var plane = memAlloc(docBytes());
        [plane,placeRaster,image] if (!plane || !placeRaster(plane,image,0)) { [] return 45; }
        [linkedRestoreMeta,i,path,saved,sampleCRC,msg1,items,ns,png] var restored = linkedRestoreMeta(i ? path : saved,0,sampleCRC(msg1(items,"objectForKey:",ns("stack.xml"))),sampleCRC(png));
        [restored,linkedTrusted,linkedExists,linkedRefresh,linkedPixels,linkedTakePixels,msg1,linkedPath,i,ref,msg,linkedRecord,a,b,path,saved,abiCall,symbol,plane,pixels,docBytes] if (!restored || linkedTrusted(restored) || linkedExists(restored)!= -1 || linkedRefresh(restored)!= -7 ||
            linkedPixels(restored) || linkedTakePixels(restored) ||
            !msg1(linkedPath(restored),"isEqualToString:",i ? linkedPath(ref) : msg(linkedPath(ref),"lastPathComponent")) ||
            !msg1(linkedRecord(restored,0,a,b,i),"isEqualToData:",i ? path : saved) ||
            !msg1(linkedRecord(restored,0,a,b,0),"isEqualToData:",saved) ||
            abiCall(symbol("memcmp"),plane,pixels,docBytes(),0,0,0,0)) { [] return 46; }
        [linkedDrop,restored] linkedDrop(restored);
        [memFree,plane] memFree(plane);
        [i] i = i+1;
    }
    [releaseImage,image] releaseImage(image);
    [] return 0;
}
unverified proc samplePaths() uses [linkedPick,msg1,classOf,ns,linkedFormat,msg,abiCall,symbol,linkedFSPath,utf] {
    [abiCall,symbol,linkedFSPath,ns,utf] if (abiCall(symbol("strcmp"),linkedFSPath(ns("/var/sub/x.png")),utf("/private/var/sub/x.png"),0,0,0,0,0) ||
        abiCall(symbol("strcmp"),linkedFSPath(ns("/tmp/y.jpg")),utf("/private/tmp/y.jpg"),0,0,0,0,0) ||
        abiCall(symbol("strcmp"),linkedFSPath(ns("/tmpfile/z.png")),utf("/tmpfile/z.png"),0,0,0,0,0)) { [] return 70; }
    [linkedPick,msg1,classOf,ns] if (linkedPick(0) || linkedPick(msg1(classOf("NSURL"),"URLWithString:",ns("https://example.invalid/test.png")))!= -1 ||
        linkedPick(msg1(classOf("NSURL"),"URLWithString:",ns("file://remote.invalid/test.png")))!= -1) { [] return 71; }
    [linkedFormat,ns] if (linkedFormat(ns("x.PNG"),0)!=1 || linkedFormat(ns("/dir/a.jpeg"),1)!=2 ||
        linkedFormat(ns("../up.png"),0) || linkedFormat(ns("/dir/../up.png"),1) || linkedFormat(ns("//dir/a.png"),1) ||
        linkedFormat(ns("x/hidden.png"),0) || linkedFormat(ns("/dir/x.svg"),1) || linkedFormat(ns("bad\nfile.png"),0)) { [] return 72; }
    [msg,classOf] var name = msg(classOf("NSMutableString"),"string");
    [] var i = 0;
    [i] while (i<251) { [msg1,name,ns] msg1(name,"appendString:",ns("a")); [i] i = i+1; }
    [msg1,name,ns] var maxName = msg1(name,"stringByAppendingString:",ns(".png"));
    [msg1,name,ns] var tooLong = msg1(name,"stringByAppendingString:",ns("x.png"));
    [linkedFormat,maxName,tooLong] if (!linkedFormat(maxName,0) || linkedFormat(tooLong,0)) { [] return 73; }
    [msg,classOf] var prefix = msg(classOf("NSMutableString"),"string");
    [] i = 0;
    [i] while (i<3) {
        [msg1,prefix,ns] msg1(prefix,"appendString:",ns("/"));
        [msg1,prefix,maxName] msg1(prefix,"appendString:",maxName);
        [i] i = i+1;
    }
    [msg1,prefix,ns] msg1(prefix,"appendString:",ns("/"));
    [msg1,prefix,maxName] var atLimit = msg1(prefix,"stringByAppendingString:",msg1(maxName,"substringFromIndex:",1));
    [msg1,prefix,maxName] var over = msg1(prefix,"stringByAppendingString:",maxName);
    [msg1,atLimit,linkedFormat,over] if (msg1(atLimit,"lengthOfBytesUsingEncoding:",4)!=1023 || !linkedFormat(atLimit,1) || linkedFormat(over,1)) { [] return 74; }
    [] return 0;
}
unverified proc sampleSource() uses [sampleURL,sampleColor,msg2,linkedPick,load32,linkedPixels,linkedRefresh,sampleArchive,msg,classOf,msg1,store32,linkedDrop,abiCall,symbol,docBytes,linkedTakePixels,linkedTrusted,linkedExists,linkedPath,setExtent,linkedRecord,restoreExtent,memFree] {
    [sampleURL] var url = sampleURL("雲 海.png");
    [sampleColor] var red = sampleColor(4294901760,4);
    [sampleColor] var blue = sampleColor(4278190335,4);
    [sampleColor] var jpeg = sampleColor(4278255360,3);
    [red,blue,jpeg,msg2,url] if (!red || !blue || !jpeg || !msg2(red,"writeToURL:atomically:",url,1)) { [] return 10; }
    [linkedPick,url] var first = linkedPick(url);
    [first] if (first<=0) { [first] return 100-first; }
    [linkedTakePixels,first] var pixels = linkedTakePixels(first);
    [pixels,linkedTakePixels,first,linkedPixels,linkedTrusted,linkedExists,msg1,linkedPath,msg,url] if (!pixels || linkedTakePixels(first) || linkedPixels(first) || !linkedTrusted(first) ||
        linkedExists(first)!=1 || !msg1(linkedPath(first),"isEqualToString:",msg(url,"path"))) { [] return 9; }
    [load32,pixels] if (load32(pixels,0) || load32(pixels,320)!=4294901760) { [] return 11; }
    [msg2,blue,url] if (!msg2(blue,"writeToURL:atomically:",url,1)) { [] return 12; }
    [linkedRefresh,first] var second = linkedRefresh(first);
    [second,load32,linkedPixels,pixels] if (second<=0 || load32(linkedPixels(second),320)!=4278190335 || load32(pixels,320)!=4294901760) { [] return 13; }
    [sampleArchive,first,pixels] var err = sampleArchive(first,pixels);
    [err] if (err) { [err] return err; }
    [msg2,msg,classOf,url,linkedRefresh,first,linkedExists] if (!msg2(msg(classOf("NSFileManager"),"defaultManager"),"removeItemAtURL:error:",url,0) || linkedExists(first) || linkedRefresh(first)!= -2) { [] return 14; }
    [sampleArchive,first,pixels] err = sampleArchive(first,pixels);
    [err] if (err) { [err] return err; }
    [msg1,classOf,blue] var bad = msg1(classOf("NSMutableData"),"dataWithData:",blue);
    [store32,msg,bad] store32(msg(bad,"mutableBytes"),32,0);
    [msg2,bad,url,linkedRefresh,first] if (!msg2(bad,"writeToURL:atomically:",url,1) || linkedRefresh(first)!= -4) { [] return 15; }
    [msg2,jpeg,url,linkedRefresh,first] if (!msg2(jpeg,"writeToURL:atomically:",url,1) || linkedRefresh(first)!= -4) { [] return 16; }
    [sampleURL] var other = sampleURL("moved.JPEG");
    [msg2,jpeg,other] if (!msg2(jpeg,"writeToURL:atomically:",other,1)) { [] return 17; }
    [linkedPick,other] var third = linkedPick(other);
    [third,load32,linkedPixels,second,pixels] if (third<=0 || load32(linkedPixels(third),320)/16777216!=255 ||
        load32(pixels,320)!=4294901760 || load32(linkedPixels(second),320)!=4278190335) { [] return 18; }
    // Switch to a truncated JPEG repeatedly, then restore. No leaked fd
    // should prevent the last load, even with a low per-process limit.
    [msg1,classOf,jpeg] var damaged = msg1(classOf("NSMutableData"),"dataWithData:",jpeg);
    [msg1,damaged,msg] msg1(damaged,"setLength:",msg(damaged,"length")-1);
    [msg2,damaged,other] if (!msg2(damaged,"writeToURL:atomically:",other,1)) { [] return 21; }
    [] var i = 0;
    [i] while (i<80) {
        [linkedRefresh,third] if (linkedRefresh(third)!= -4) { [] return 22; }
        [i] i = i+1;
    }
    [msg2,jpeg,other] if (!msg2(jpeg,"writeToURL:atomically:",other,1)) { [] return 23; }
    [linkedRefresh,third] var again = linkedRefresh(third);
    [again,abiCall,symbol,linkedPixels,third,docBytes] if (again<=0 || abiCall(symbol("memcmp"),linkedPixels(again),linkedPixels(third),docBytes(),0,0,0,0)) { [] return 24; }
    // A pending decode may not be transferred to a differently sized
    // canvas. Its owner still releases the unclaimed plane.
    [setExtent] var token = setExtent(8,8);
    [token,linkedTakePixels,again,linkedPixels,linkedRecord,first] if (!token || linkedTakePixels(again) || !linkedPixels(again) || linkedRecord(again,0,0,0,0) ||
        !linkedRecord(first,0,0,0,0)) { [] return 25; }
    [restoreExtent,token] restoreExtent(token);
    [linkedDrop,again] linkedDrop(again);
    [linkedDrop,third] linkedDrop(third);
    [linkedDrop,second] linkedDrop(second);
    [linkedDrop,first] linkedDrop(first);
    [load32,pixels] if (load32(pixels,320)!=4294901760) { [] return 26; }
    [memFree,pixels] memFree(pixels);
    [linkedPick,sampleURL] if (linkedPick(sampleURL("fifo.png"))!= -2 || linkedPick(sampleURL("fake.png"))!= -2 ||
        linkedPick(sampleURL("alias/moved.JPEG"))!= -2 ||
        linkedPick(sampleURL("folder.png"))!= -2 || linkedPick(sampleURL("large.png"))!= -3) { [] return 19; }
    [] return 0;
}

unverified proc testLinked() uses [cocoaInit,graphicsInit,setExtent,msg,classOf,samplePaths,sampleSource,put,num,msg2,msg4,linkedTestRoot,sampleFiles] {
    [cocoaInit,graphicsInit,setExtent] if (!cocoaInit() || !graphicsInit() || !setExtent(16,10)) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,manager,msg2,classOf] var parent = msg2(classOf("NSURL"),"fileURLWithPath:isDirectory:",msg(manager,"currentDirectoryPath"),1);
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg2,parent,token] var dir = msg2(parent,"URLByAppendingPathComponent:isDirectory:",token,1);
    [dir,msg4,manager] if (!dir || !msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 4; }
    [linkedTestRoot,dir] linkedTestRoot[0] = dir;
    [sampleFiles,manager,samplePaths] var status = sampleFiles(manager) ? samplePaths() : 5;
    [status] if (!status) { [sampleSource] status = sampleSource(); }
    [linkedTestRoot] linkedTestRoot[0] = 0;
    [msg2,manager,dir,status] if (!msg2(manager,"removeItemAtURL:error:",dir,0) && !status) { [] status = 6; }
    [put] put("File layer result ");
    [num,status] num(status);
    [put] put("\n");
    [status] if (!status) { [put] put("PNG, JPEG, 80 failed reloads followed by replacement, private & full path ORA, cached reopen, path limits and rollback OK\n"); }
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
