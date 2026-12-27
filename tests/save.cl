// Compare the final short block, including its last byte, and refuse
// both a truncated file and any extra bytes after the expected EOF.
unverified proc checkKraReadback(url) uses [msg1,msg2,msg,classOf,kraCheckWrite,store32] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",1048593);
    [msg1,classOf] var chunk = msg1(classOf("NSMutableData"),"dataWithLength:",1048576);
    [msg2,data,url] if (!msg2(data,"writeToURL:atomically:",url,1)) { [] return 0; }
    [msg2,classOf,url] var handle = msg2(classOf("NSFileHandle"),"fileHandleForReadingFromURL:error:",url,0);
    [handle] if (!handle) { [] return 0; }
    [msg,handle] var fd = msg(handle,"fileDescriptor");
    [msg,chunk] var p = msg(chunk,"mutableBytes");
    [p,kraCheckWrite,fd,data] var ok = p && kraCheckWrite(fd,data,p);
    [store32,msg,data] store32(msg(data,"mutableBytes"),1048589,16777216);
    [ok,kraCheckWrite,fd,data,p] ok = ok && !kraCheckWrite(fd,data,p);
    [msg1,data] msg1(data,"setLength:",1048592);
    [ok,kraCheckWrite,fd,data,p] ok = ok && !kraCheckWrite(fd,data,p);
    [msg1,data] msg1(data,"setLength:",1048594);
    [ok,kraCheckWrite,fd,data,p] ok = ok && !kraCheckWrite(fd,data,p);
    [msg1,handle] msg1(handle,"closeAndReturnError:",0);
    [ok,msg2,msg,classOf,url] return ok && msg2(msg(classOf("NSFileManager"),"defaultManager"),"removeItemAtURL:error:",url,0);
}

// Simulate another writer replacing the destination after the final
// preflight. The exchange must put that exact external inode back.
unverified proc checkKraExchange(url,other,external,data) uses [msg,msg1,msg2,classOf,abiCall,symbol,projectIdentity,kraExchange,readProjectFile] {
    [msg1,classOf] var work = msg1(classOf("NSMutableData"),"dataWithLength:",2528);
    [msg,work] var old = msg(work,"mutableBytes");
    [old,msg2,data,other] if (!old || !msg2(data,"writeToURL:atomically:",other,1)) { [] return 0; }
    [abiCall,symbol,msg,url,old] var path = abiCall(symbol("realpath"),msg(url,"fileSystemRepresentation"),old+480,0,0,0,0,0);
    [abiCall,symbol,msg,other,old] var temp = abiCall(symbol("realpath"),msg(other,"fileSystemRepresentation"),old+1504,0,0,0,0,0);
    [path,temp,abiCall,symbol,old,msg2,external,url] if (!path || !temp || abiCall(symbol("lstat"),path,old,0,0,0,0,0) ||
        abiCall(symbol("lstat"),temp,old+160,0,0,0,0,0) || !msg2(external,"writeToURL:atomically:",url,1)) { [] return 0; }
    [projectIdentity,url] var winner = projectIdentity(url);
    [kraExchange,path,temp,old,msg1,winner,projectIdentity,url,data,readProjectFile,other,abiCall,symbol] return
        kraExchange(path,temp,old,old+160,old+320)== -2 && msg1(winner,"isEqualToData:",projectIdentity(url)) &&
        msg1(data,"isEqualToData:",readProjectFile(other)) && !abiCall(symbol("unlink"),temp,0,0,0,0,0,0);
}

// A verified save never loads an archive into the active document.
// The private folder makes leaked staging files observable.
unverified proc checkKraVerified(base) uses [checkKraReadback,setPaperTransparent,transparentPaper,checkKraExchange,msg,msg1,msg2,msg4,classOf,ns,newCanvas,afterOpen,saveKRA,readProjectFile,projectIdentity,folderCreate,shapeDraw,opacityCommand,opacityExit,kraArchivePass,oraArchive,writeKraVerified,store32,projectDirty,paintUndo,paintRedo,abiCall,symbol,loadKRA,slotMap,layerSlot,folderCount,load32,layerPointer,rasterOffset] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg1,base,ns] var dir = msg1(base,"URLByAppendingPathComponent:",ns("verified"));
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("專案.kra"));
    [msg1,dir,ns] var other = msg1(dir,"URLByAppendingPathComponent:",ns("other.kra"));
    [msg4,manager,dir,newCanvas] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0) ||
        newCanvas(65,7)!=1) { [] return 3601; }
    [afterOpen] afterOpen(9,900,580);
    [checkKraReadback,other,saveKRA,url] if (!checkKraReadback(other) || !saveKRA(url)) { [] return 3602; }
    [readProjectFile,url] var initialData = readProjectFile(url);
    [projectIdentity,url] var identity = projectIdentity(url);
    [identity,folderCreate,shapeDraw,opacityCommand,opacityExit] if (!identity || !folderCreate() ||
        !shapeDraw(8,57,0,64,6,0,255,100) || !opacityCommand(1) || !opacityExit()) { [] return 3603; }
    [kraArchivePass] var data = kraArchivePass(2);
    [msg1,classOf,data] var damaged = msg1(classOf("NSMutableData"),"dataWithData:",data);
    [data,damaged] if (!data || !damaged) { [] return 3604; }
    [store32,msg,damaged] store32(msg(damaged,"mutableBytes"),38,0);
    [writeKraVerified,url,identity,damaged,oraArchive,kraArchivePass] if (writeKraVerified(url,damaged,identity)!= -1 ||
        writeKraVerified(url,oraArchive(),identity)!= -1 || writeKraVerified(url,kraArchivePass(0),identity)!= -1) { [] return 3605; }
    [msg1,initialData,readProjectFile,url,projectIdentity,identity,projectDirty] if (!msg1(initialData,"isEqualToData:",readProjectFile(url)) ||
        !msg1(identity,"isEqualToData:",projectIdentity(url)) || !projectDirty()) { [] return 3606; }
    // A second name for the same inode would silently fork the project.
    [msg,url] var path = msg(url,"fileSystemRepresentation");
    [msg,other] var alias = msg(other,"fileSystemRepresentation");
    [abiCall,symbol,path,alias,writeKraVerified,url,data,identity] if (abiCall(symbol("link"),path,alias,0,0,0,0,0) ||
        writeKraVerified(url,data,identity)!= -2 || abiCall(symbol("unlink"),alias,0,0,0,0,0,0)) { [] return 3607; }
    // Removal, a symlink and an external atomic rewrite of identical
    // bytes must all preserve the external file and leave history live.
    [abiCall,symbol,path,alias,writeKraVerified,url,data,identity] if (abiCall(symbol("rename"),path,alias,0,0,0,0,0) ||
        writeKraVerified(url,data,identity)!= -2 || abiCall(symbol("symlink"),alias,path,0,0,0,0,0) ||
        writeKraVerified(url,data,identity)!= -2) { [] return 3608; }
    [msg1,initialData,readProjectFile,other,abiCall,symbol,path,alias] if (!msg1(initialData,"isEqualToData:",readProjectFile(other)) ||
        abiCall(symbol("unlink"),path,0,0,0,0,0,0) || abiCall(symbol("rename"),alias,path,0,0,0,0,0)) { [] return 3609; }
    [msg2,initialData,url,writeKraVerified,data,identity,msg1,readProjectFile] if (!msg2(initialData,"writeToURL:atomically:",url,1) ||
        writeKraVerified(url,data,identity)!= -2 || !msg1(initialData,"isEqualToData:",readProjectFile(url))) { [] return 3610; }
    [checkKraExchange,url,other,initialData,data] if (!checkKraExchange(url,other,initialData,data)) { [] return 3615; }
    [projectIdentity,url] identity = projectIdentity(url);
    [writeKraVerified,url,data,identity] if (writeKraVerified(url,data,identity)!=1) { [] return 3611; }
    [msg1,data,readProjectFile,url,identity,projectIdentity,projectDirty,paintUndo,paintRedo] if (!msg1(data,"isEqualToData:",readProjectFile(url)) ||
        msg1(identity,"isEqualToData:",projectIdentity(url)) || !projectDirty() || !paintUndo() || !paintRedo()) { [] return 3612; }
    [msg,msg2,manager,dir] if (msg(msg2(manager,"contentsOfDirectoryAtPath:error:",msg(dir,"path"),0),"count")!=1) { [] return 3613; }
    [loadKRA,url,slotMap,layerSlot,folderCount,load32,layerPointer,rasterOffset] if (!loadKRA(url) || !slotMap(layerSlot(0)) ||
        folderCount()!=1 || load32(layerPointer(0),rasterOffset(62,2))!=4278190335) { [] return 3614; }
    [setPaperTransparent] setPaperTransparent(1);
    [writeKraVerified,url,kraArchivePass,projectIdentity,loadKRA,transparentPaper] if (
        writeKraVerified(url,kraArchivePass(2),projectIdentity(url))!=1 || !loadKRA(url) || !transparentPaper()) { [] return 3616; }
    [] return 0;
}

unverified proc testSave() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,msg1,msg4,checkKraVerified,msg2,put,num,checkKraSaveFlow] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 1; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg4,manager,base] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",base,0,0,0)) { [] return 2; }
    [checkKraVerified,base] var status = checkKraVerified(base);
    [status] if (!status) { [checkKraSaveFlow,base] status = checkKraSaveFlow(base); }
    [msg2,manager,base] msg2(manager,"removeItemAtURL:error:",base,0);
    [msg,pool] msg(pool,"drain");
    [status] if (status) { [put] put("KRA save test failed "); [num,status] num(status); [put] put("\n"); [] return 1; }
    [put] put("KRA write verification, conflicts, atomic replacement and cleanup OK\n");
    [] return 0;
}

// Exercise exactly what Save does, without accepting any modal fallback.
// A failed open or a recovery snapshot must not replace the binding.
unverified proc checkKraSaveFlow(dir) uses [msg1,ns,createCanvas,renameLayer,layerAdd,saveKRA,loadKRA,afterOpen,kraBound,projectFile,kraEditRisks,savedFileMatches,sameKraDestination,projectDirty,readProjectFile,shapeDraw,draftWrite,updateSavedProject,fileOperation,paintUndo,paintRedo,load32,layerPointer,rasterOffset,kraCheckArchive,kraArchivePass,selectBox,msg,kraSaveWarnings,resetSelection,adjustAdd,adjustSaveCopy,abiCall,symbol,msg2,saveORA,bindSavedProject,loadORA] {
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("保存測試.kra"));
    [msg1,dir,ns] var other = msg1(dir,"URLByAppendingPathComponent:",ns("moved.kra"));
    [msg1,dir,ns] var ora = msg1(dir,"URLByAppendingPathComponent:",ns("complete.ora"));
    [createCanvas,renameLayer,ns,layerAdd,saveKRA,url,loadKRA] if (createCanvas(67,45,1)!=1 || !renameLayer(ns("底色")) || !layerAdd() ||
        !renameLayer(ns("Test top")) || !saveKRA(url) || !loadKRA(url)) { [] return 3621; }
    [afterOpen] afterOpen(12,900,580);
    [kraBound,projectFile,kraEditRisks,savedFileMatches,sameKraDestination,url,other,projectDirty] if (!kraBound() || projectFile[3] || kraEditRisks() || !savedFileMatches() ||
        !sameKraDestination(url) || sameKraDestination(other) || projectDirty()) { [] return 3622; }
    [readProjectFile,url] var old = readProjectFile(url);
    [shapeDraw,projectDirty,draftWrite,dir,loadKRA,other,kraBound,projectFile,savedFileMatches,kraEditRisks] if (!shapeDraw(8,55,30,66,44,0,16711680,100) || !projectDirty() || !draftWrite(dir) ||
        loadKRA(other) || !kraBound() || projectFile[3] || !savedFileMatches() || kraEditRisks()) { [] return 3623; }
    [updateSavedProject,savedFileMatches,kraBound,msg1,old,readProjectFile,url] if (updateSavedProject()!=1 || !savedFileMatches() || !kraBound() ||
        msg1(old,"isEqualToData:",readProjectFile(url))) { [] return 3624; }
    [fileOperation,projectDirty,paintUndo,paintRedo,loadKRA,projectFile,kraBound,load32,layerPointer,rasterOffset] if (fileOperation(7)!=1 || projectDirty() || !paintUndo() || !projectDirty() ||
        !paintRedo() || projectDirty() || !loadKRA(projectFile[0]) || !kraBound() || projectFile[3] ||
        load32(layerPointer(1),rasterOffset(60,32))!=4294901760) { [] return 3625; }
    [afterOpen] afterOpen(12,900,580);
    [readProjectFile,url] var painted = readProjectFile(url);
    [shapeDraw,kraCheckArchive,kraArchivePass,painted,selectBox,updateSavedProject,msg,kraSaveWarnings,msg1,readProjectFile,url] if (!shapeDraw(8,1,1,19,14,0,255,100) || !kraCheckArchive(kraArchivePass(2)) ||
        kraCheckArchive(painted) || !selectBox(0,0,8,7) || updateSavedProject()!= -3 ||
        !msg(kraSaveWarnings(-3),"length") || !msg1(painted,"isEqualToData:",readProjectFile(url))) { [] return 3626; }
    [resetSelection] resetSelection();
    [adjustAdd,updateSavedProject,adjustSaveCopy,url,projectDirty,msg1,painted,readProjectFile,paintUndo,kraEditRisks] if (!adjustAdd(2,0,0,0) || updateSavedProject()!= -3 || adjustSaveCopy(11,url) ||
        !projectDirty() || !msg1(painted,"isEqualToData:",readProjectFile(url)) || !paintUndo() ||
        kraEditRisks()) { [] return 3627; }
    [msg,url] var path = msg(url,"fileSystemRepresentation");
    [msg,other] var to = msg(other,"fileSystemRepresentation");
    [abiCall,symbol,path,to,sameKraDestination,other,url,updateSavedProject,projectDirty,msg1,painted,readProjectFile] if (abiCall(symbol("rename"),path,to,0,0,0,0,0) || !sameKraDestination(other) ||
        !sameKraDestination(url) || updateSavedProject()!= -2 || !projectDirty() ||
        !msg1(painted,"isEqualToData:",readProjectFile(other))) { [] return 3628; }
    [msg2,painted,url,updateSavedProject,sameKraDestination,other,saveORA,ora,bindSavedProject,kraBound,fileOperation,projectDirty,loadORA,projectFile,msg1,readProjectFile] if (!msg2(painted,"writeToURL:atomically:",url,1) || updateSavedProject()!= -2 ||
        !sameKraDestination(other) || !saveORA(ora) || !bindSavedProject(ora) || kraBound() ||
        !sameKraDestination(url) || !sameKraDestination(other) ||
        fileOperation(7)!=1 || projectDirty() || !loadORA(ora) || projectFile[0] || sameKraDestination(url) ||
        !msg1(painted,"isEqualToData:",readProjectFile(url))) { [] return 3629; }
    [] return 0;
}
