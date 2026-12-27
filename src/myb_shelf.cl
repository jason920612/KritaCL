// Retain only the immutable list and the serialized bytes that produced
// it. No file or resource path from an imported preset is ever followed.
buffer mybShelf[3]; // NSArray, NSData, localized result code

unverified proc mybShelfURL() uses [msg,classOf,msg2,msg1,ns,msg4] {
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg,msg2,fm] var root = msg(msg2(fm,"URLsForDirectory:inDomains:",14,1),"firstObject");
    [msg1,root,ns] var dir = msg1(root,"URLByAppendingPathComponent:",ns("KritaCL"));
    [dir,msg4,fm] if (!dir || !msg4(fm,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,1,0,0)) { [] return 0; }
    [msg1,dir,ns] return msg1(dir,"URLByAppendingPathComponent:",ns("MyPaint-v1.plist"));
}

unverified proc mybNotice(code) uses [mybShelf] {
    [mybShelf,code] mybShelf[2] = code;
    [] return 0;
}
unverified proc mybMessage() uses [mybShelf,ns,tr] {
    [mybShelf] var code = mybShelf[2];
    [code] if (code==1) { [ns,tr] return ns(tr("已匯入筆刷及預覽。","Imported the brush and its preview.")); }
    [code] if (code==2) { [ns,tr] return ns(tr("已匯入筆刷。未找到選用的 _prev.png 預覽。","Imported the brush without an optional _prev.png preview.")); }
    [code] if (code==3) { [ns,tr] return ns(tr("已匯入筆刷，略過無效或過大的預覽。PNG 上限為 2 MiB、1024 × 1024 像素。","Imported the brush. Skipped the invalid or oversized preview. PNG limits are 2 MiB and 1024 × 1024 pixels.")); }
    [code] if (code==4) { [ns,tr] return ns(tr("已沿用庫中同名且內容相同的筆刷。","Reused the identical brush already in the library.")); }
    [code] if (code==5) { [ns,tr] return ns(tr("同名筆刷的內容不同，已保留原筆刷。請將 .myb 另存新檔名再匯入。","A different brush has this name. The original was kept. Save the .myb under another name and import it again.")); }
    [code] if (code==6) { [ns,tr] return ns(tr("請選擇有名稱且不含控制字元的 .myb 檔案。","Choose a named .myb file without control characters.")); }
    [code] if (code==7) { [ns,tr] return ns(tr("無法讀取 .myb，檔案可能損毀、格式不支援或超過 1 MiB。","Cannot read the .myb file. It may be damaged, unsupported or larger than 1 MiB.")); }
    [code] if (code==8) { [ns,tr] return ns(tr("無法讀取 MyPaint 筆刷庫，可能已損毀或超過 32 MiB。未覆寫原檔。","The MyPaint library is unreadable, damaged or larger than 32 MiB. The file was left untouched.")); }
    [code] if (code==9) { [ns,tr] return ns(tr("MyPaint 筆刷庫已達 256 支上限。","The MyPaint library has reached its 256-brush limit.")); }
    [code] if (code==10) { [ns,tr] return ns(tr("新增後會超過筆刷庫的 32 MiB 上限。","This brush would exceed the 32 MiB library limit.")); }
    [code] if (code==11) { [ns,tr] return ns(tr("筆刷庫已變更，請重新載入。","The library has changed. Reload it and try again.")); }
    [code] if (code==12) { [ns,tr] return ns(tr("無法寫入 MyPaint 筆刷庫，原有筆刷未變更。","Could not save the MyPaint library. Existing brushes were left untouched.")); }
    [code] if (code==13) { [ns,tr] return ns(tr("筆刷已從庫中移除，原始檔未變更。","Removed the brush from the library. Its source file was left untouched.")); }
    [code] if (code==14) { [ns,tr] return ns(tr("找不到要移除的筆刷。","Could not find the brush to remove.")); }
    [ns,tr] return ns(tr("MyPaint 筆刷庫已就緒。","The MyPaint library is ready."));
}
unverified proc mybAdopt(list,data,code) uses [mybShelf,msg] {
    [msg,list] var next = msg(list,"retain");
    [msg,data] var bytes = msg(data,"retain");
    [msg,mybShelf] msg(mybShelf[0],"release");
    [msg,mybShelf] msg(mybShelf[1],"release");
    [mybShelf,next] mybShelf[0] = next;
    [mybShelf,bytes] mybShelf[1] = bytes;
    [mybShelf,code] mybShelf[2] = code;
    [] return 1;
}
unverified proc mybShelfClear() uses [mybAdopt] { [mybAdopt] return mybAdopt(0,0,0); }
unverified proc mybCount() uses [msg,mybShelf] { [msg,mybShelf] return msg(mybShelf[0],"count"); }
unverified proc mybEntry(id) uses [mybCount,mybShelf,msg1] {
    [id,mybCount,mybShelf,msg1] return id>0 && id<=mybCount() ? msg1(mybShelf[0],"objectAtIndex:",id-1) : 0;
}
unverified proc mybTitle(id) uses [kpText,mybEntry] { [kpText,mybEntry,id] return kpText(mybEntry(id),"name"); }
unverified proc mybSource(id) uses [kpData,mybEntry] { [kpData,mybEntry,id] return kpData(mybEntry(id),"source"); }
unverified proc mybPicture(id) uses [kpData,mybEntry] { [kpData,mybEntry,id] return kpData(mybEntry(id),"picture"); }

// The zero-length sentinel represents ENOENT only. readBoundedFile
// rejects real empty files, directories, symbolic links and short reads.
unverified proc mybExisting(url) uses [msg,msg1,msg2,classOf,qvec,load64,ns,readBoundedFile] {
    [msg1,url,classOf,msg] if (!msg1(url,"isKindOfClass:",classOf("NSURL")) || !msg(url,"isFileURL")) { [] return 0; }
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [qvec] var slot = qvec(0,0,0,0);
    [msg2,fm,msg,url,slot] if (!msg2(fm,"attributesOfItemAtPath:error:",msg(url,"path"),slot)) {
        [load64,slot] var error = load64(slot);
        [msg,error] var code = msg(error,"code");
        [code,msg1,msg,error,ns] if ((code==4 || code==260) && msg1(msg(error,"domain"),"isEqualToString:",ns("NSCocoaErrorDomain"))) {
            [msg,classOf] return msg(classOf("NSData"),"data");
        }
        [] return 0;
    }
    [readBoundedFile,url] return readBoundedFile(url,33554432);
}

unverified proc mybValidTitle(name) uses [msg1,msg,classOf,ns] {
    [msg,name,msg1,ns] if (!msg(name,"length") || msg(name,"length")>255 || msg1(name,"containsString:",ns("/"))) { [] return 0; }
    [msg1,name,msg,classOf] var parts = msg1(name,"componentsSeparatedByCharactersInSet:",msg(classOf("NSCharacterSet"),"controlCharacterSet"));
    [msg,parts,msg1,name,classOf] return msg(parts,"count")==1 && msg(msg1(name,"stringByTrimmingCharactersInSet:",
        msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet")),"length")>0;
}

// Keep a single static image without ancillary metadata. Check bounds
// before validating the chunk CRCs, stream length and decoded raster.
unverified proc mybSafePicture(data) uses [msg,load32,exportSwap,kppSafePNG] {
    [msg,data] var size = msg(data,"length");
    [size] if (size<57 || size>2097152) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [p,exportSwap,load32] if (!p || exportSwap(load32(p,16))>1024 || exportSwap(load32(p,20))>1024) { [] return 0; }
    [kppSafePNG,data] return kppSafePNG(data);
}

unverified proc mybRecords(data) uses [msg,msg1,msg4,classOf,mybShelf,kpObj,kpText,kpData,mybValidTitle,kpFind,mybDecode,mybSafePicture] {
    [data] if (!data) { [] return 0; }
    [msg,data] if (!msg(data,"length")) { [msg,classOf] return msg(classOf("NSArray"),"array"); }
    [mybShelf,msg1,data] if (mybShelf[1] && msg1(data,"isEqualToData:",mybShelf[1])) { [mybShelf] return mybShelf[0]; }
    [msg4,classOf,data] var root = msg4(classOf("NSPropertyListSerialization"),"propertyListWithData:options:format:error:",data,0,0,0);
    [msg1,root,classOf,msg] if (!msg1(root,"isKindOfClass:",classOf("NSDictionary")) || msg(root,"count")!=2) { [] return 0; }
    [kpObj,root] var version = kpObj(root,"version");
    [kpObj,root] var list = kpObj(root,"presets");
    [msg1,version,classOf,msg,list] if (!msg1(version,"isKindOfClass:",classOf("NSNumber")) ||
        version==msg1(classOf("NSNumber"),"numberWithBool:",1) || !msg1(version,"isEqualToNumber:",msg1(classOf("NSNumber"),"numberWithInteger:",1)) ||
        !msg1(list,"isKindOfClass:",classOf("NSArray")) || msg(list,"count")>256) { [] return 0; }
    [msg,classOf] var checked = msg(classOf("NSMutableArray"),"array");
    [] var i = 0;
    [] var total = 0;
    [i,msg,list] while (i<msg(list,"count")) {
        [msg1,list,i] var entry = msg1(list,"objectAtIndex:",i);
        [msg1,entry,classOf] if (!msg1(entry,"isKindOfClass:",classOf("NSDictionary"))) { [] return 0; }
        [kpText,entry] var name = kpText(entry,"name");
        [kpData,entry] var source = kpData(entry,"source");
        [kpData,entry] var png = kpData(entry,"picture");
        [total,msg,source,png] total = total+msg(source,"length")+msg(png,"length");
        [msg,entry,png,source,total,mybValidTitle,name,kpFind,checked] if (msg(entry,"count")!=(png ? 3 : 2) ||
            !source || msg(source,"length")>1048576 || total>33554432 || !mybValidTitle(name) || kpFind(checked,name)>=0) { [] return 0; }
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [mybDecode,source,png,msg1,mybSafePicture] var valid = mybDecode(source) && (!png || msg1(mybSafePicture(png),"isEqualToData:",png));
        [msg,pool] msg(pool,"drain");
        [valid] if (!valid) { [] return 0; }
        [msg1,checked,entry] msg1(checked,"addObject:",entry);
        [i] i = i+1;
    }
    [list] return list;
}

unverified proc mybShelfLoad(url) uses [mybExisting,mybRecords,mybAdopt,mybNotice] {
    [mybExisting,url] var data = mybExisting(url);
    [mybRecords,data] var list = mybRecords(data);
    [list,mybAdopt,data,mybNotice] return list ? mybAdopt(list,data,0) : mybNotice(8);
}

// Never publish the candidate list until its atomic write succeeds.
unverified proc mybWrite(next,shelfURL,before,code) uses [msg,msg1,msg2,msg4,classOf,kpSet,kpNum,mybNotice,mybExisting,mybAdopt] {
    [msg,classOf] var root = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpNum,root] kpNum(root,"version",1);
    [kpSet,root,next] kpSet(root,"presets",next);
    [msg4,classOf,root] var data = msg4(classOf("NSPropertyListSerialization"),"dataWithPropertyList:format:options:error:",root,200,0,0);
    [data] if (!data) { [mybNotice] return mybNotice(12); }
    [msg,data] if (msg(data,"length")>33554432) { [mybNotice] return mybNotice(10); }
    [mybExisting,shelfURL] var current = mybExisting(shelfURL);
    [current,msg1,before] if (!current || !msg1(before,"isEqualToData:",current)) { [mybNotice] return mybNotice(11); }
    [msg2,data,shelfURL] if (!msg2(data,"writeToURL:atomically:",shelfURL,1)) { [mybNotice] return mybNotice(12); }
    [mybAdopt,next,data,code] return mybAdopt(next,data,code);
}

// A one-based ID only describes the exact list shown by the picker.
// Refuse a stale removal and leave active-brush updates to the caller.
unverified proc mybRemove(id,shelfURL) uses [mybEntry,mybNotice,msg1,classOf,mybShelf,msg,mybWrite] {
    [mybEntry,id] if (!mybEntry(id)) { [mybNotice] return mybNotice(14); }
    [msg1,classOf,mybShelf] var next = msg1(classOf("NSMutableArray"),"arrayWithArray:",mybShelf[0]);
    [msg1,next,id] msg1(next,"removeObjectAtIndex:",id-1);
    [mybWrite,msg,next,shelfURL,mybShelf] return mybWrite(msg(msg(next,"copy"),"autorelease"),shelfURL,mybShelf[1],13);
}

// Read the destination even when no library was loaded at startup.
unverified proc mybImportFile(url,shelfURL) uses [msg,msg1,msg2,classOf,ns,mybNotice,mybValidTitle,readBoundedFile,mybDecode,mybExisting,mybRecords,kpFind,kpData,mybAdopt,mybSafePicture,kpSet,mybWrite] {
    [msg1,url,classOf,msg,ns] if (!msg1(url,"isKindOfClass:",classOf("NSURL")) || !msg(url,"isFileURL") ||
        !msg1(msg(msg(url,"pathExtension"),"lowercaseString"),"isEqualToString:",ns("myb"))) { [mybNotice] return mybNotice(6); }
    [msg,url] var base = msg(msg(url,"lastPathComponent"),"stringByDeletingPathExtension");
    [msg,base] var name = msg(base,"precomposedStringWithCanonicalMapping");
    [mybValidTitle,name] if (!mybValidTitle(name)) { [mybNotice] return mybNotice(6); }
    [readBoundedFile,url] var source = readBoundedFile(url,1048576);
    [source,mybDecode] if (!source || !mybDecode(source)) { [mybNotice] return mybNotice(7); }
    [mybExisting,shelfURL] var before = mybExisting(shelfURL);
    [mybRecords,before] var list = mybRecords(before);
    [list] if (!list) { [mybNotice] return mybNotice(8); }
    [kpFind,list,name] var prior = kpFind(list,name);
    [prior] if (prior>=0) {
        [msg1,source,kpData,list,prior] if (!msg1(source,"isEqualToData:",kpData(msg1(list,"objectAtIndex:",prior),"source"))) {
            [mybNotice] return mybNotice(5);
        }
        [mybAdopt,list,before] mybAdopt(list,before,4);
        [prior] return prior+1;
    }
    [msg,list] if (msg(list,"count")>=256) { [mybNotice] return mybNotice(9); }
    [msg1,msg,url,base,ns] var sibling = msg1(msg(url,"URLByDeletingLastPathComponent"),"URLByAppendingPathComponent:",msg1(base,"stringByAppendingString:",ns("_prev.png")));
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,fm,msg,sibling] var found = msg2(fm,"attributesOfItemAtPath:error:",msg(sibling,"path"),0);
    [found,mybSafePicture,readBoundedFile,sibling] var png = found ? mybSafePicture(readBoundedFile(sibling,2097152)) : 0;
    // Binary plists can share identical objects. Bound the sum of the
    // unshared records too, just as on the next application launch.
    [msg,source,png] var total = msg(source,"length")+msg(png,"length");
    [] var i = 0;
    [i,msg,list] while (i<msg(list,"count")) {
        [msg1,list,i] var item = msg1(list,"objectAtIndex:",i);
        [total,msg,kpData,item] total = total+msg(kpData(item,"source"),"length")+msg(kpData(item,"picture"),"length");
        [i] i = i+1;
    }
    [total] if (total>33554432) { [mybNotice] return mybNotice(10); }
    [msg,classOf] var entry = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpSet,entry,name] kpSet(entry,"name",name);
    [kpSet,entry,source] kpSet(entry,"source",source);
    [png] if (png) { [kpSet,entry,msg,png] kpSet(entry,"picture",msg(msg(png,"copy"),"autorelease")); }
    [msg1,list,msg,entry] var next = msg1(list,"arrayByAddingObject:",msg(msg(entry,"copy"),"autorelease"));
    [mybWrite,next,shelfURL,before,png,found,msg] return mybWrite(next,shelfURL,before,png ? 1 : found ? 3 : 2) ? msg(next,"count") : 0;
}
unverified proc mybImport(url,shelfURL) uses [msg,classOf,mybImportFile] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [mybImportFile,url,shelfURL] var result = mybImportFile(url,shelfURL);
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
