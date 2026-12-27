// Compare both original paint planes, including the covered lower layer,
// the rendered image and the feathered selection after a rollback or load.
unverified proc swapDraftBytes() uses [docWidth,docHeight,docBytes,layerCount,layerActive,layerOpacity,selectMap,selectionWeight,msg,msg2,classOf,layerRead,paper,tileReleaseViews] {
    [docWidth,docHeight,layerCount,layerActive,layerOpacity,selectMap,selectionWeight] if (
        docWidth()!=577 || docHeight()!=521 || layerCount()!=2 || layerActive()!=1 ||
        layerOpacity(1)!=100 || !selectMap[0] || selectionWeight(80,80)!=255 || selectionWeight(0,0)) { [] return 0; }
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [docBytes] var bytes = docBytes();
    [msg2,data,layerRead,bytes] msg2(data,"appendBytes:length:",layerRead(0),bytes);
    [msg2,data,layerRead,bytes] msg2(data,"appendBytes:length:",layerRead(1),bytes);
    [msg2,data,paper,bytes] msg2(data,"appendBytes:length:",paper[0],bytes);
    [msg2,data,selectMap,bytes] msg2(data,"appendBytes:length:",selectMap[0],bytes/4);
    [tileReleaseViews] tileReleaseViews(-1);
    [data] return data;
}

// Test the old fd before any other code opens a new file. Darwin may
// return the 32-bit error value zero-extended to the native register.
unverified proc swapDraftClosed(handle) uses [abiCall,symbol] {
    [abiCall,symbol,handle] var flags = abiCall(symbol("fcntl"),handle-1,1,0,0,0,0,0);
    [flags] return flags== -1 || flags==4294967295;
}

unverified proc swapDraftReject(other,priorFrame,handle) uses [swapState,swapDiskTiles,load64,revision,historyCursor,swapError,swapFileFail,loadORA,swapTakeError,swapDraftClosed,savedFileMatches,projectDirty,msg1,swapDraftBytes,paintRedo,layerOpacity,paintUndo,paintDirty] {
    [swapState] var store = swapState[0];
    [swapDiskTiles] var used = swapDiskTiles();
    [revision] var id = revision[0];
    [revision] var saved = revision[1];
    [revision] var next = revision[2];
    [historyCursor] var cursor = historyCursor[0];
    [historyCursor] var steps = historyCursor[1];
    [used,steps,historyCursor,swapError] if (!used || !steps || historyCursor[2]!=1 || swapError()) { [] return 0; }
    // The first incoming block is already on disk when the next write
    // fails. Both the old descriptor and its contents must still work.
    [swapFileFail] swapFileFail(2,0);
    [loadORA,other,swapTakeError] if (loadORA(other) || swapTakeError()!=3) { [] return 0; }
    [swapState,store,load64,handle,swapDraftClosed,swapDiskTiles,used] if (swapState[7] ||
        swapState[0]!=store || load64(store)!=handle || swapDraftClosed(handle) || swapDiskTiles()!=used) { [] return 0; }
    [revision,id,saved,next,historyCursor,cursor,steps,projectDirty,savedFileMatches] if (
        revision[0]!=id || revision[1]!=saved || revision[2]!=next || historyCursor[0]!=cursor ||
        historyCursor[1]!=steps || historyCursor[2]!=1 || !projectDirty() || !savedFileMatches()) { [] return 0; }
    [msg1,priorFrame,swapDraftBytes,paintRedo,layerOpacity,paintUndo,paintDirty,revision,id] return
        msg1(priorFrame,"isEqualToData:",swapDraftBytes()) && paintRedo() && layerOpacity(1)==53 &&
        paintUndo() && paintUndo() && !paintDirty() && paintRedo() && revision[0]==id &&
        msg1(priorFrame,"isEqualToData:",swapDraftBytes());
}

unverified proc swapDraftReplace(dir,other) uses [swapDraftBytes,draftTickAt,recovery,draftMatches,msg,readProjectFile,swapState,load64,swapDraftReject,msg1,draftRelease,loadORA,swapDraftClosed,docWidth,docHeight,layerCount,swapDiskTiles,load32,layerRead,newCanvas,firstDraft,restoreDraft,projectDirty] {
    [swapDraftBytes] var priorFrame = swapDraftBytes();
    [priorFrame,draftTickAt,dir,recovery,draftMatches,swapState] if (!priorFrame || draftTickAt(1,dir) ||
        draftTickAt(recovery[1],dir)!=1 || !draftMatches(recovery[0]) || !swapState[0]) { [] return 0; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [readProjectFile,draft] var copy = readProjectFile(draft);
    [load64,swapState] var handle = load64(swapState[0]);
    [copy,swapDraftReject,other,priorFrame,handle,draftMatches,draft,msg1,readProjectFile] if (!copy ||
        !swapDraftReject(other,priorFrame,handle) || !draftMatches(draft) ||
        !msg1(copy,"isEqualToData:",readProjectFile(draft))) { [] return 0; }
    // Relinquish the in-memory reference as a prior session would. The
    // scratch store must never own or remove the marked recovery ORA.
    [draftRelease] draftRelease();
    [loadORA,other,swapDraftClosed,handle,docWidth,docHeight,layerCount,swapDiskTiles,load32,layerRead] if (
        !loadORA(other) || !swapDraftClosed(handle) || docWidth()!=513 || docHeight()!=585 ||
        layerCount()!=1 || !swapDiskTiles() || load32(layerRead(0),0)!=4278190335) { [] return 0; }
    [load64,swapState] handle = load64(swapState[0]);
    [newCanvas,swapDraftClosed,handle,swapState,swapDiskTiles,msg1,copy,readProjectFile,draft] if (
        newCanvas(32,16)!=1 || !swapDraftClosed(handle) || swapState[0] || swapDiskTiles() ||
        !msg1(copy,"isEqualToData:",readProjectFile(draft))) { [] return 0; }
    [restoreDraft,firstDraft,dir,projectDirty,draftMatches,draft,swapDiskTiles,msg1,priorFrame,swapDraftBytes] return
        restoreDraft(firstDraft(dir)) && projectDirty() && draftMatches(draft) && swapDiskTiles()>0 &&
        msg1(priorFrame,"isEqualToData:",swapDraftBytes());
}

// Complete a captured stroke before changing scanline stride for a
// different file. On failure both the native plane and the composite
// must return to the old revision, including its lower-right corner.
unverified proc swapRejectPendingOpen(other) uses [paintDown,swapFileFail,loadORA,swapTakeError,revision,paintDirty,swapDraftBytes,msg1,savedFileMatches] {
    [swapDraftBytes] var before = swapDraftBytes();
    [revision] var id = revision[0];
    [before,paintDown] if (!before || !paintDown(450,450,2,333,100,0)) { [] return 0; }
    [swapFileFail] swapFileFail(1,0);
    [loadORA,other,swapTakeError,revision,id,paintDirty,savedFileMatches,msg1,before,swapDraftBytes] return
        !loadORA(other) && swapTakeError()==3 && revision[0]==id && !paintDirty() &&
        savedFileMatches() && msg1(before,"isEqualToData:",swapDraftBytes());
}

unverified proc swapDraftFixture(dir) uses [resetSelection,swapRejectPendingOpen,msg,msg1,ns,newCanvas,afterOpen,historyConfigure,swapConfigure,bucket,saveORA,layerAdd,bindSavedProject,paintSaved,markProjectSaved,shapeDraw,layerSetOpacity,paintUndo,selectBox,selectFeather,swapDraftReplace] {
    [msg1,dir,ns] var other = msg1(dir,"URLByAppendingPathComponent:",ns("替換作品.ora"));
    [msg1,dir,ns] var project = msg1(dir,"URLByAppendingPathComponent:",ns("目前作品.ora"));
    [newCanvas] if (newCanvas(513,585)!=1) { [] return 0; }
    [afterOpen] afterOpen(9,900,580);
    [historyConfigure,swapConfigure,msg,dir,bucket,saveORA,other] if (
        !historyConfigure(12,480) || !swapConfigure(1,16,msg(dir,"fileSystemRepresentation")) ||
        !bucket(0,0,255,100) || !saveORA(other)) { [] return 0; }
    [newCanvas,bucket,layerAdd,saveORA,project,bindSavedProject] if (newCanvas(577,521)!=1 ||
        !bucket(0,0,65280,100) || !layerAdd() || !bucket(0,0,16711680,100) ||
        !saveORA(project) || !bindSavedProject(project)) { [] return 0; }
    [paintSaved] paintSaved();
    [markProjectSaved] markProjectSaved();
    [selectBox,selectFeather,swapRejectPendingOpen,other,resetSelection] if (!selectBox(8,8,560,510) ||
        !selectFeather(2) || !swapRejectPendingOpen(other) || !resetSelection()) { [] return 0; }
    [shapeDraw,layerSetOpacity,paintUndo,selectBox,selectFeather,swapDraftReplace,dir,other] return
        shapeDraw(8,22,33,270,230,0,16776960,100) && layerSetOpacity(53) && paintUndo() &&
        selectBox(8,8,340,310) && selectFeather(2) && swapDraftReplace(dir,other);
}

// All project, draft and scratch files use this one private directory.
unverified proc testSwapRecovery() uses [recovery,msg,msg1,msg2,msg4,classOf,ns,swapTakeError,swapFileFail,swapDraftFixture,draftRelease,newCanvas,swapConfigure] {
    [recovery] if (recovery[0]) { [] return 0; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var uuid = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,ns,uuid] var name = msg1(ns("KritaCL 暫存 "),"stringByAppendingString:",uuid);
    [msg1,msg,manager,name] var dir = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",name);
    [msg4,manager,dir] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 0; }
    [swapTakeError] swapTakeError();
    [swapFileFail] swapFileFail(0,0);
    [swapDraftFixture,dir] var ok = swapDraftFixture(dir);
    [swapFileFail] swapFileFail(0,0);
    [draftRelease] draftRelease();
    [newCanvas,swapConfigure] var reset = newCanvas(32,16)==1 && swapConfigure(256,0,0);
    [msg2,manager,dir,reset,ok] return msg2(manager,"removeItemAtURL:error:",dir,0) && reset && ok;
}
