// The tests deliberately use a fresh private directory. Never resolve
// the production Application Support URL or look up a saved selection.
unverified proc mybFileTest(base,shelf,source) uses [msg1,ns,mybShelfLoad,mybCount,mybTitle,mybSource,mybPicture,mybImport,msg2,msg,classOf,store32,oraPNG,snapshot,mybMessage,mybShelfClear,mybDecode,mybSafePicture,readBoundedFile] {
    [mybShelfLoad,shelf,mybCount,mybTitle,mybSource,mybPicture] if (!mybShelfLoad(shelf) || mybCount() ||
        mybTitle(0) || mybSource(-1) || mybPicture(1)) { [] return 1201; }
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathComponent:",ns("風 Reed.MYB"));
    [msg1,base,ns] var preview = msg1(base,"URLByAppendingPathComponent:",ns("風 Reed_prev.png"));
    [msg1,classOf] var image = msg1(classOf("NSMutableData"),"dataWithLength:",64);
    [msg,image] var ptr = msg(image,"mutableBytes");
    [store32,ptr] store32(ptr,20,4279805280);
    [oraPNG,snapshot,ptr] var png = oraPNG(snapshot(ptr,4,4));
    [msg2,source,url,png,preview] if (!msg2(source,"writeToURL:atomically:",url,1) || !msg2(png,"writeToURL:atomically:",preview,1)) { [] return 1202; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [mybImport,url,shelf] var id = mybImport(url,shelf);
    [msg,pool] msg(pool,"drain");
    [id,mybCount,msg1,mybTitle,ns,mybSource,source,mybSafePicture,png,mybPicture,msg,mybMessage] if (id!=1 || mybCount()!=1 ||
        !msg1(mybTitle(1),"isEqualToString:",ns("風 Reed")) || !msg1(mybSource(1),"isEqualToData:",source) ||
        !msg1(mybSafePicture(png),"isEqualToData:",mybPicture(1)) || !msg(mybMessage(),"length")) { [] return 1203; }
    [msg1,base,ns] var alias = msg1(base,"URLByAppendingPathComponent:",ns("風 reed.myb"));
    [msg2,source,alias,mybImport,shelf,mybCount] if (!msg2(source,"writeToURL:atomically:",alias,1) ||
        mybImport(alias,shelf)!=1 || mybCount()!=1) { [] return 1204; }
    [readBoundedFile,shelf] var before = readBoundedFile(shelf,33554432);
    [msg1,ns] var other = msg1(ns("{\"version\":3,\"settings\":{\"opaque\":{\"base_value\":0.5,\"inputs\":{}}}}"),"dataUsingEncoding:",4);
    [mybDecode,other,msg2,alias,mybImport,shelf,mybCount,msg1,before,readBoundedFile] if (!mybDecode(other) ||
        !msg2(other,"writeToURL:atomically:",alias,1) || mybImport(alias,shelf) || mybCount()!=1 ||
        !msg1(before,"isEqualToData:",readBoundedFile(shelf,33554432))) { [] return 1205; }
    [msg1,base,ns] var bare = msg1(base,"URLByAppendingPathComponent:",ns("Plain.myb"));
    [msg2,source,bare,mybImport,shelf,mybPicture] if (!msg2(source,"writeToURL:atomically:",bare,1) ||
        mybImport(bare,shelf)!=2 || mybPicture(2)) { [] return 1206; }
    [mybMessage] var missing = mybMessage();
    [msg1,base,ns] var broken = msg1(base,"URLByAppendingPathComponent:",ns("Broken.myb"));
    [msg1,base,ns] var badPreview = msg1(base,"URLByAppendingPathComponent:",ns("Broken_prev.png"));
    [msg2,source,broken,badPreview,mybImport,shelf,mybPicture,msg1,missing,mybMessage] if (!msg2(source,"writeToURL:atomically:",broken,1) ||
        !msg2(source,"writeToURL:atomically:",badPreview,1) || mybImport(broken,shelf)!=3 || mybPicture(3) ||
        msg1(missing,"isEqualToString:",mybMessage())) { [] return 1207; }
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,fm,url,preview] if (!msg2(fm,"removeItemAtURL:error:",url,0) || !msg2(fm,"removeItemAtURL:error:",preview,0)) { [] return 1208; }
    [mybShelfClear] mybShelfClear();
    [msg,classOf] pool = msg(classOf("NSAutoreleasePool"),"new");
    [mybShelfLoad,shelf] var loaded = mybShelfLoad(shelf);
    [msg,pool] msg(pool,"drain");
    [loaded,mybCount,mybSource,mybDecode,mybPicture,msg1,mybTitle,ns,source] if (!loaded || mybCount()!=3 ||
        !mybDecode(mybSource(1)) || !mybPicture(1) || !msg1(mybSource(1),"isEqualToData:",source) ||
        !msg1(mybTitle(2),"isEqualToString:",ns("Plain")) || mybPicture(3) || mybTitle(4) || mybSource(0)) { [] return 1209; }
    [] return 0;
}
unverified proc checkMybShelf() uses [msg,msg1,msg2,msg4,ns,classOf,mybFileTest,mybRemoveTest,mybFailureTest,mybListTest,mybShelfClear] {
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg,msg1,fm,classOf] var base = msg1(msg(fm,"temporaryDirectory"),"URLByAppendingPathComponent:",msg(msg(classOf("NSUUID"),"UUID"),"UUIDString"));
    [msg4,fm,base] if (!msg4(fm,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",base,0,0,0)) { [] return 1200; }
    [msg1,base,ns] var shelf = msg1(base,"URLByAppendingPathComponent:",ns("Test.plist"));
    [msg1,ns] var source = msg1(ns("{\"version\":3,\"settings\":{\"opaque\":{\"base_value\":1,\"inputs\":{}}}}"),"dataUsingEncoding:",4);
    [mybFileTest,base,shelf,source] var result = mybFileTest(base,shelf,source);
    [result] if (!result) { [mybRemoveTest,base,shelf,source] result = mybRemoveTest(base,shelf,source); }
    [result] if (!result) { [mybFailureTest,base,shelf,source] result = mybFailureTest(base,shelf,source); }
    [result] if (!result) { [mybListTest,base,shelf,source] result = mybListTest(base,shelf,source); }
    [mybShelfClear] mybShelfClear();
    [msg2,fm,base] if (!msg2(fm,"removeItemAtURL:error:",base,0)) { [] return 1299; }
    [result] return result;
}
unverified proc mybFailureTest(base,shelf,source) uses [msg,msg1,msg2,msg3,ns,classOf,mybImport,mybShelfLoad,mybCount,mybTitle,mybSource,readBoundedFile,mybSafePicture,oraPNG,snapshot] {
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathComponent:",ns("Another.myb"));
    [msg1,base,ns] var wrong = msg1(base,"URLByAppendingPathComponent:",ns("Another.txt"));
    [msg1,ns] var junk = msg1(ns("broken bytes"),"dataUsingEncoding:",4);
    [msg2,source,wrong,mybImport,shelf,junk,url] if (!msg2(source,"writeToURL:atomically:",wrong,1) || mybImport(wrong,shelf) ||
        !msg2(junk,"writeToURL:atomically:",url,1) || mybImport(url,shelf)) { [] return 1210; }
    [msg3,ns] var padded = msg3(ns("{\"version\":3,\"settings\":{\"opaque\":{\"base_value\":1,\"inputs\":{}}}}"),
        "stringByPaddingToLength:withString:startingAtIndex:",1048577,ns(" "),0);
    [msg2,msg1,padded,url,mybImport,shelf,mybCount] if (!msg2(msg1(padded,"dataUsingEncoding:",4),"writeToURL:atomically:",url,1) ||
        mybImport(url,shelf) || mybCount()!=3) { [] return 1211; }
    [msg1,classOf] var pixels = msg1(classOf("NSMutableData"),"dataWithLength:",4100);
    [oraPNG,snapshot,msg,pixels] var wide = oraPNG(snapshot(msg(pixels,"mutableBytes"),1025,1));
    [wide,mybSafePicture] if (!wide || mybSafePicture(wide)) { [] return 1212; }
    // Damage the file after a successful load. A cached valid list
    // must never authorize replacing a now unreadable destination.
    [msg2,source,url,junk,shelf,mybImport,mybShelfLoad,mybCount,msg1,readBoundedFile,mybTitle,ns] if (!msg2(source,"writeToURL:atomically:",url,1) ||
        !msg2(junk,"writeToURL:atomically:",shelf,1) || mybImport(url,shelf) || mybShelfLoad(shelf) ||
        mybCount()!=3 || !msg1(mybTitle(1),"isEqualToString:",ns("風 Reed")) || !msg1(junk,"isEqualToData:",readBoundedFile(shelf,128))) { [] return 1213; }
    [msg2,msg,classOf,shelf,mybShelfLoad,mybImport,url,msg1,mybSource,source] if (!msg2(msg(classOf("NSData"),"data"),"writeToURL:atomically:",shelf,1) ||
        mybShelfLoad(shelf) || mybImport(url,shelf) || !msg1(mybSource(2),"isEqualToData:",source)) { [] return 1214; }
    [msg1,msg,classOf,shelf] var empty = msg1(msg(classOf("NSFileManager"),"defaultManager"),"contentsAtPath:",msg(shelf,"path"));
    [empty,msg] return empty && !msg(empty,"length") ? 0 : 1215;
}

unverified proc mybListTest(base,shelf,source) uses [msg,msg1,msg2,classOf,ns,kpNum,kpSet,mybShelfLoad,mybCount,mybImport,mybSource,mybPicture,mybRemove] {
    [msg,classOf] var root = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var list = msg(classOf("NSMutableArray"),"array");
    [kpNum,root] kpNum(root,"version",1);
    [kpSet,root,list] kpSet(root,"presets",list);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathComponent:",ns("Another.myb"));
    [] var i = 0;
    [i] while (i<256) {
        [msg,classOf] var entry = msg(classOf("NSMutableDictionary"),"dictionary");
        [kpSet,entry,msg,msg1,classOf,i] kpSet(entry,"name",msg(msg1(classOf("NSNumber"),"numberWithInteger:",i),"stringValue"));
        [kpSet,entry,source] kpSet(entry,"source",source);
        [msg1,list,entry] msg1(list,"addObject:",entry);
        [i] i = i+1;
    }
    [msg2,root,shelf,mybShelfLoad,mybCount,mybImport,url,msg1,mybSource,source] if (!msg2(root,"writeToURL:atomically:",shelf,1) ||
        !mybShelfLoad(shelf) || mybCount()!=256 || mybImport(url,shelf) || !msg1(mybSource(256),"isEqualToData:",source)) { [] return 1216; }
    [msg1,base,ns] var duplicate = msg1(base,"URLByAppendingPathComponent:",ns("255.myb"));
    [msg2,source,duplicate,mybImport,shelf,mybCount] if (!msg2(source,"writeToURL:atomically:",duplicate,1) ||
        mybImport(duplicate,shelf)!=256 || mybCount()!=256) { [] return 1217; }
    [msg1,list,msg] msg1(list,"addObject:",msg(list,"firstObject"));
    [msg2,root,shelf,mybShelfLoad,mybRemove] if (!msg2(root,"writeToURL:atomically:",shelf,1) ||
        mybRemove(1,shelf) || mybShelfLoad(shelf)) { [] return 1218; }
    [msg1,list] msg1(list,"removeObjectAtIndex:",1);
    [msg2,root,shelf,mybShelfLoad] if (!msg2(root,"writeToURL:atomically:",shelf,1) || mybShelfLoad(shelf)) { [] return 1219; }
    [msg,list] msg(list,"removeLastObject");
    [kpSet,msg,list,source] kpSet(msg(list,"firstObject"),"picture",source);
    [msg2,root,shelf,mybShelfLoad,mybImport,url,mybCount,mybPicture] if (!msg2(root,"writeToURL:atomically:",shelf,1) ||
        mybShelfLoad(shelf) || mybImport(url,shelf) || mybCount()!=256 || mybPicture(1)) { [] return 1220; }
    [] return 0;
}

unverified proc mybRemoveTest(base,shelf,source) uses [msg,msg1,ns,mybRemove,mybCount,mybMessage,mybShelfClear,mybShelfLoad,mybTitle,mybPicture,readBoundedFile,mybImport] {
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathComponent:",ns("Plain.myb"));
    [mybRemove,shelf,mybCount] if (mybRemove(0,shelf) || mybRemove(4,shelf) || mybCount()!=3) { [] return 1221; }
    [mybRemove,shelf,mybCount,msg,mybMessage] if (!mybRemove(2,shelf) || mybCount()!=2 || !msg(mybMessage(),"length")) { [] return 1222; }
    [mybShelfClear] mybShelfClear();
    [mybShelfLoad,shelf,mybCount,mybPicture,msg1,mybTitle,ns,source,readBoundedFile,url] if (!mybShelfLoad(shelf) ||
        mybCount()!=2 || !mybPicture(1) || !msg1(mybTitle(2),"isEqualToString:",ns("Broken")) ||
        !msg1(source,"isEqualToData:",readBoundedFile(url,1048576))) { [] return 1223; }
    [mybImport,url,shelf] if (mybImport(url,shelf)!=3) { [] return 1224; }
    [msg1,base,ns] var single = msg1(base,"URLByAppendingPathComponent:",ns("Single.plist"));
    [mybImport,url,single,mybRemove,mybCount] if (mybImport(url,single)!=1 || !mybRemove(1,single) || mybCount()) { [] return 1225; }
    [mybShelfClear] mybShelfClear();
    [mybShelfLoad,single,mybCount,shelf] if (!mybShelfLoad(single) || mybCount() || !mybShelfLoad(shelf) || mybCount()!=3) { [] return 1226; }
    [] return 0;
}
