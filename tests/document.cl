// Full application, real paint engine, real on-disk archive, no UI mocks.
// Compare every byte of the reloaded planes and their flattened result.
unverified proc samePlane(a,b) uses [abiCall,symbol] {
    [a,b,abiCall,symbol] return a && b && !abiCall(symbol("memcmp"),a,b,3840000,0,0,0,0);
}

unverified proc testStackIO(url,saved) uses [paintDown,paintMove,paintUp,layerAdd,shapeDraw,layerSetOpacity,layerSetMode,layerToggleLock,layerToggle,layerSelect,layerShift,layerActive,layerCount,selectBox,filterLayer,copyMem,state,layerPointer,saveORA,paintSaved,paintDirty,paintUndo,paintRedo,fileOperation,loadORA,selection,layerOpacity,layerMode,layerLock,layerVisible,samePlane,nudge] {
    [paintDown,paintMove,paintUp] if (!paintDown(32,61,14,16711680,50,0) || !paintMove(91,98) || !paintUp()) { [] return 2; }
    [layerAdd,shapeDraw] if (!layerAdd() || !shapeDraw(8,32,72,70,115,0,255,100)) { [] return 3; }
    [layerSetOpacity,layerSetMode,layerToggleLock] if (!layerSetOpacity(43) || !layerSetMode(1) || !layerToggleLock(1)) { [] return 4; }
    [layerAdd,shapeDraw,layerToggle] if (!layerAdd() || !shapeDraw(9,60,68,91,119,3,65280,100) || !layerToggle(2)) { [] return 5; }
    [layerAdd,layerShift,layerActive] if (!layerAdd() || !layerShift(-1) || layerActive()!=2) { [] return 6; }
    [selectBox,shapeDraw,nudge] if (!selectBox(70,60,200,200) || !shapeDraw(7,65,55,100,99,6,255,100) ||
        !nudge(1,10)) { [] return 7; }
    [filterLayer,layerSelect,paintDirty] if (!filterLayer(0) || !layerSelect(1) || !paintDirty()) { [] return 8; }
    [] var i = 0;
    [i] while (i<4) {
        [copyMem,saved,i,layerPointer] copyMem(saved+3840000*i,layerPointer(i),3840000);
        [i] i = i+1;
    }
    [copyMem,saved,state] copyMem(saved+15360000,state[9],3840000);
    [saveORA,url,paintSaved,paintDirty] if (!saveORA(url) || !paintSaved() || paintDirty()) { [] return 9; }
    [paintUndo,paintDirty,paintRedo] if (!paintUndo() || !paintDirty() || !paintRedo() || paintDirty()) { [] return 10; }
    [fileOperation,layerCount,paintUndo,selection] if (fileOperation(9)!=1 || layerCount()!=1 || paintUndo() || selection[0]) { [] return 11; }
    [paintDown,paintUp] if (!paintDown(900,390,80,16711680,100,0) || !paintUp()) { [] return 12; }
    [loadORA,url,paintDirty,paintUndo,layerCount,layerActive] if (!loadORA(url) || paintDirty() || paintUndo() ||
        layerCount()!=4 || layerActive()!=1) { [] return 13; }
    [layerOpacity,layerMode,layerLock,layerVisible] if (layerOpacity(1)!=43 || layerMode(1)!=1 || !layerLock(1) ||
        layerVisible(3) || !layerVisible(2)) { [] return 14; }
    [] i = 0;
    [i] while (i<4) {
        [samePlane,saved,i,layerPointer] if (!samePlane(saved+3840000*i,layerPointer(i))) { [i] return 15+i; }
        [i] i = i+1;
    }
    [samePlane,saved,state] if (!samePlane(saved+15360000,state[9])) { [] return 19; }
    [] return 0;
}

unverified proc testDocument() uses [cocoaInit,msg,msg1,msg2,classOf,graphicsInit,paintInit,controlInit,memAlloc,memFree,ns,testStackIO,put,num,testExtendedStack,testTimeline,testMaskGroup,testProjectIO,testRecovery,msg4,checkExtents,checkRasterFiles,checkLayerNames,checkStandaloneSVG,checkDeepIO,checkTipIO,checkDeepSafety,checkTransparency,checkHolds,checkAPNG,checkAnimationRead,checkAnimationOpen,checkDraftSafety,checkProjectFile,checkMirrorView,checkBlends,checkVisibilityCache] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 1; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [memAlloc] var ptr = memAlloc(19200000);
    [ptr] if (!ptr) { [] return 1; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [testStackIO,url,ptr] var status = testStackIO(url,ptr);
    [status] if (!status) { [testExtendedStack,url] status = testExtendedStack(url); }
    [status] if (!status) { [testTimeline] status = testTimeline(); }
    [status] if (!status) { [testMaskGroup,url] status = testMaskGroup(url); }
    [status] if (!status) { [testProjectIO,url] status = testProjectIO(url); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [status] if (!status) {
        [msg4,manager,base] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",base,0,0,0)) { [] return 80; }
        [testRecovery,base] status = testRecovery(base);
        [status] if (!status) { [checkDraftSafety,base] status = checkDraftSafety(base); }
        [status] if (!status) { [checkProjectFile,base] status = checkProjectFile(base); }
        [msg2,manager,base] msg2(manager,"removeItemAtURL:error:",base,0);
    }
    [status] if (!status) { [checkExtents,url] status = checkExtents(url); }
    [status] if (!status) { [checkRasterFiles,url] status = checkRasterFiles(url); }
    [status] if (!status) { [checkLayerNames,url] status = checkLayerNames(url); }
    [status] if (!status) { [checkStandaloneSVG,url] status = checkStandaloneSVG(url); }
    [status] if (!status) { [checkDeepIO,url] status = checkDeepIO(url); }
    [status] if (!status) { [checkTipIO,url] status = checkTipIO(url); }
    [status] if (!status) { [checkDeepSafety,url] status = checkDeepSafety(url); }
    [status] if (!status) { [checkTransparency,url] status = checkTransparency(url); }
    [status] if (!status) { [checkHolds,url] status = checkHolds(url); }
    [status] if (!status) { [checkAPNG,url] status = checkAPNG(url); }
    [status] if (!status) { [checkAnimationRead,url] status = checkAnimationRead(url); }
    [status] if (!status) { [checkAnimationOpen,url] status = checkAnimationOpen(url); }
    [status] if (!status) { [checkMirrorView,url] status = checkMirrorView(url); }
    [status] if (!status) { [checkBlends,url] status = checkBlends(url); }
    [status] if (!status) { [checkVisibilityCache] status = checkVisibilityCache(); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [memFree,ptr] memFree(ptr);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Document round trip, history and pixel identity OK\n"); }
    else { [put] put("Document test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}

// Reused slots have to restore their hidden pixels when an insert and
// the preceding merge are undone. Also exercise the maximum stack depth.
unverified proc testExtendedStack(url) uses [fileOperation,paintDown,paintUp,layerDuplicate,layerSetOpacity,layerMergeDown,layerPointer,load32,layerAdd,paintUndo,layerCount,layerFlatten,layerActive,layerSetMode,saveORA,loadORA,saveKRA,loadKRA,layerMode,layerOpacity,layerSelect,layerToggle,layerVisible] {
    [fileOperation,paintDown,paintUp] if (fileOperation(9)!=1 || !paintDown(0,0,8,16711680,100,0) || !paintUp()) { [] return 40; }
    [layerDuplicate,layerSetOpacity,load32,layerPointer] if (!layerDuplicate() || !layerSetOpacity(50) ||
        load32(layerPointer(1),0)!=4294901760) { [] return 41; }
    [layerMergeDown,layerCount,layerAdd,load32,layerPointer] if (!layerMergeDown() || layerCount()!=1 ||
        !layerAdd() || load32(layerPointer(1),0)) { [] return 42; }
    [paintUndo,layerCount,layerOpacity,load32,layerPointer] if (!paintUndo() || !paintUndo() || layerCount()!=2 ||
        layerOpacity(1)!=50 || load32(layerPointer(1),0)!=4294901760) { [] return 43; }
    [layerCount] while (layerCount()<12) {
        [layerDuplicate] if (!layerDuplicate()) { [] return 44; }
    }
    [layerAdd,layerDuplicate,layerSetMode,layerToggle,paintUndo] if (!layerAdd() || !paintUndo() || !layerDuplicate() || !paintUndo() || !layerSetMode(4) || !layerToggle(9)) { [] return 45; }
    [layerSelect,layerFlatten,layerCount,paintUndo,layerActive,layerVisible] if (!layerSelect(8) || !layerFlatten() ||
        layerCount()!=1 || !paintUndo() || layerActive()!=8 || layerCount()!=12 || layerVisible(9)) { [] return 46; }
    [saveORA,url,fileOperation,loadORA] if (!saveORA(url) || !fileOperation(9) || !loadORA(url)) { [] return 47; }
    [layerCount,layerVisible,layerMode,layerActive,layerOpacity] if (layerCount()!=12 || layerVisible(9) ||
        layerActive()!=8 || layerMode(11)!=4 || layerOpacity(10)!=50) { [] return 48; }
    [saveKRA,url,fileOperation,loadKRA] if (!saveKRA(url) || !fileOperation(9) || !loadKRA(url)) { [] return 49; }
    [layerCount,load32,layerPointer,layerActive,layerMode,layerVisible] if (layerCount()!=12 || layerActive()!=8 ||
        layerMode(11)!=4 || layerVisible(9) || load32(layerPointer(10),0)!=4294901760) { [] return 50; }
    [] return 0;
}

// Exercise timing with synthetic deadlines, including a missed deadline.
// Pause and preview cannot create an edit or replace the saved composite.
unverified proc testTimeline() uses [timelineCommand,timeline,frameRate,framePixels,state,advanceFrame,displayedFrame,paintDirty,stripClick,stripX,stripY,layerActive,nextWake] {
    [timelineCommand,frameRate,timeline] if (!timelineCommand(6) || !timeline[0] || frameRate()!=12 || !timelineCommand(1)) { [] return 51; }
    [framePixels,state,displayedFrame] if (!framePixels() || framePixels()==state[9] || displayedFrame()!=8) { [] return 52; }
    [timeline] var deadline = timeline[4];
    [advanceFrame,deadline,displayedFrame] if (advanceFrame(deadline-1) || !advanceFrame(deadline+250000000) || displayedFrame()!=0) { [] return 53; }
    [nextWake] if (!nextWake(0)) { [] return 54; }
    [stripClick,stripX,stripY,layerActive,timeline] if (!stripClick(stripX(900)+160,stripY(580)+10,900,580) || layerActive() || timeline[1]) { [] return 55; }
    [timelineCommand,displayedFrame,paintDirty] if (!timelineCommand(2) || displayedFrame()!=11 || !timelineCommand(0) || paintDirty()) { [] return 56; }
    [framePixels,state] return framePixels()==state[9] ? 0 : 57;
}

// The mask uses another physical plane's raw alpha even while hidden.
// Moving a source in the logical stack and round-tripping a document
// must maintain that link. Deleting it releases the target in one edit.
unverified proc testMaskGroup(url) uses [fileOperation,shapeDraw,layerAdd,bindMask,layerToggle,load32,state,assignGroup,toggleGroup,layerShift,layerMask,layerGroup,layerVisible,layerSelect,saveORA,loadORA,layerDelete,paintUndo,layerPointer] {
    [fileOperation,shapeDraw,assignGroup] if (fileOperation(9)!=1 || !shapeDraw(8,0,0,4,4,0,0,50) || !assignGroup(2)) { [] return 61; }
    [layerAdd,shapeDraw,bindMask,assignGroup] if (!layerAdd() || !shapeDraw(8,0,0,10,10,0,16711680,100) ||
        !bindMask(0) || !assignGroup(2)) { [] return 62; }
    [toggleGroup,layerVisible,load32,state] if (!toggleGroup() || layerVisible(0) || layerVisible(1) ||
        load32(state[9],0)!=4294967295 || !toggleGroup()) { [] return 63; }
    [layerToggle,load32,state] if (!layerToggle(0) || load32(state[9],0)!=4294934399 ||
        load32(state[9],28)!=4294967295) { [] return 64; }
    [layerShift,layerMask,saveORA,url,fileOperation,loadORA] if (!layerShift(-1) || layerMask(0)!=2 ||
        !saveORA(url) || fileOperation(9)!=1 || !loadORA(url)) { [] return 65; }
    [layerGroup,layerMask,layerVisible,load32,state] if (layerGroup(0)!=2 || layerGroup(1)!=2 || layerMask(0)!=2 ||
        layerVisible(1) || load32(state[9],0)!=4294934399) { [] return 66; }
    [layerSelect,layerDelete,load32,state,layerMask] if (!layerSelect(1) || !layerDelete() ||
        load32(state[9],28)!=4294901760 || layerMask(0)) { [] return 67; }
    [paintUndo,layerMask,load32,state,layerPointer] if (!paintUndo() || layerMask(0)!=2 || load32(state[9],28)!=4294967295 ||
        load32(layerPointer(0),28)!=4294901760) { [] return 68; }
    [] return 0;
}

// Validate the complete project as a single transaction. A malformed
// vector member must never install the otherwise valid raster layers.
unverified proc testProjectIO(url) uses [fileOperation,vectorReset,enterVectorEdit,shapeDraw,vectorAdd,vectorCount,vectorGet,vectorDirty,vectorMode,vectorMove,frameRate,timelineCommand,saveORA,loadORA,load32,state,paintDirty,msg1,msg2,ns,classOf,readLocalFile,oraUnpack,zipEntry,zipFinish,msg,layerPointer] {
    [vectorReset] vectorReset();
    [fileOperation,shapeDraw,enterVectorEdit] if (!fileOperation(9) || !shapeDraw(8,0,0,50,49,0,65280,100) || !enterVectorEdit()) { [] return 71; }
    [timelineCommand] timelineCommand(7);
    [vectorAdd,saveORA,url] if (!vectorAdd(9,203,211,348,357,0,255,65) || !saveORA(url)) { [] return 72; }
    [paintDirty,vectorDirty] if (!paintDirty() || !vectorDirty()) { [] return 73; }
    [fileOperation,vectorReset,loadORA,url,vectorCount,vectorMode,frameRate] if (fileOperation(9)!=1 || !vectorReset() ||
        !loadORA(url) || vectorCount()!=1 || !vectorMode() || frameRate()!=24) { [] return 74; }
    [vectorGet,vectorDirty,paintDirty,load32,state] if (vectorGet(0,6)!=255 || vectorGet(0,7)!=65 ||
        vectorDirty() || paintDirty() || load32(state[9],0)!=4278255360) { [] return 75; }
    [oraUnpack,readLocalFile,url] var parts = oraUnpack(readLocalFile(url));
    [msg1,parts,ns] var mime = msg1(parts,"objectForKey:",ns("mimetype"));
    [msg1,parts,ns] var xml = msg1(parts,"objectForKey:",ns("stack.xml"));
    [msg1,parts,ns] var paperData = msg1(parts,"objectForKey:",ns("data/paper.png"));
    [msg1,parts,ns] var layer = msg1(parts,"objectForKey:",ns("data/layer0.png"));
    [msg1,ns] var bad = msg1(ns("<svg/>"),"dataUsingEncoding:",4);
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var directory = msg(classOf("NSMutableData"),"data");
    [zipEntry,data,directory,mime,xml,paperData,layer,bad,zipFinish,msg2,url] if (!zipEntry(data,directory,"mimetype",mime) ||
        !zipEntry(data,directory,"stack.xml",xml) || !zipEntry(data,directory,"data/layer0.png",layer) ||
        !zipEntry(data,directory,"data/paper.png",paperData) || !zipEntry(data,directory,"KritaCL/vectors.svg",bad) ||
        !zipFinish(data,directory,5) || !msg2(data,"writeToURL:atomically:",url,1)) { [] return 76; }
    [vectorMove,shapeDraw,loadORA,url] if (!vectorMove(9,0) || !shapeDraw(8,0,0,50,49,0,255,100) || loadORA(url)) { [] return 77; }
    [vectorDirty,paintDirty,vectorGet,load32,layerPointer] return vectorDirty() && paintDirty() &&
        vectorGet(0,1)==212 && load32(layerPointer(0),0)==4278190335 ? 0 : 78;
}

// Simulate an interrupted process by dropping our URL reference but
// leaving the draft on disk. Use only a per-test temporary directory.
unverified proc testRecovery(dir) uses [draftWrite,recovery,validDraft,msg,firstDraft,fileOperation,restoreDraft,paintDirty,vectorGet,draftEnd,load32,state,acceptFile,checkRecoveryPaths] {
    [draftWrite,dir,recovery,validDraft] if (!draftWrite(dir) || !validDraft(recovery[0])) { [] return 81; }
    [msg,recovery] msg(recovery[0],"release");
    [recovery] recovery[0] = 0;
    [firstDraft,dir] var url = firstDraft(dir);
    [url,fileOperation,restoreDraft,paintDirty,vectorGet,load32,state] if (!url || fileOperation(9)!=1 ||
        !restoreDraft(url) || !paintDirty() || vectorGet(0,1)!=212 || load32(state[9],0)!=4278190335) { [] return 82; }
    [draftEnd] draftEnd();
    [firstDraft,dir,acceptFile] if (firstDraft(dir) || acceptFile(-1,1180,730)!= -1) { [] return 83; }
    [checkRecoveryPaths,dir] return checkRecoveryPaths(dir);
}

// Sweep both ends of the allocation envelope. Crossing document sizes
// must not carry pixels from a discarded layer or a stale undo slot.
unverified proc checkSize(url,w,h) uses [projectPixels,layerCount,newCanvas,afterOpen,layerAdd,layerPointer,docWidth,docHeight,docBytes,docTiles,load32,state,paintUndo,paintRedo,paintDown,paintUp,saveORA,loadORA,saveKRA,loadKRA,vectorAdd,vectorGet,vectorCount,animationFrame,exportSize,paintDirty,enterVectorEdit] {
    [newCanvas,w,h] if (newCanvas(w,h)!=1) { [] return 91; }
    [afterOpen] afterOpen(9,900,580);
    [docWidth,docHeight,w,h,docBytes,docTiles,state] if (docWidth()!=w || docHeight()!=h || docBytes()!=4*w*h ||
        docTiles()!=(w+63)/64*((h+63)/64) || state[7]<1 || state[8]<1) { [] return 92; }
    [docBytes] var last = docBytes()-4;
    [load32,state,last,paintDirty,paintUndo,layerAdd,layerPointer] if (load32(state[9],last)!=4294967295 || paintDirty() ||
        paintUndo() || !layerAdd() || load32(layerPointer(1),last)) { [] return 93; }
    [paintDown,w,h,paintUp,load32,state,last] if (!paintDown(w-1,h-1,4,16711680,100,0) || !paintUp() ||
        load32(state[9],last)!=4294901760) { [] return 94; }
    [paintUndo,paintRedo,load32,state,last] if (!paintUndo() || load32(state[9],last)!=4294967295 ||
        !paintRedo() || load32(state[9],last)!=4294901760) { [] return 95; }
    [animationFrame,load32,last,exportSize,w,h] if (!animationFrame(1) ||
        load32(animationFrame(1),last)!=4294901760 || exportSize(0,100,0)!=w || exportSize(0,100,1)!=h) { [] return 96; }
    [vectorAdd,w,h,enterVectorEdit] if (!vectorAdd(8,0,0,w-1,h-1,0,255,20) || !enterVectorEdit()) { [] return 97; }
    [saveORA,url,newCanvas] if (!saveORA(url) || newCanvas(59,31)!=1) { [] return 98; }
    [afterOpen] afterOpen(9,900,580);
    [vectorCount,loadORA,url,docWidth,w,docHeight,h,vectorGet] if (vectorCount() || !loadORA(url) || docWidth()!=w ||
        docHeight()!=h || vectorGet(0,3)!=w-1 || vectorGet(0,4)!=h-1) { [] return 99; }
    [load32,state,last,paintDirty] if (load32(state[9],last)!=4294901760 || paintDirty()) { [] return 100; }
    [load32,projectPixels,state,last] var flat = load32(projectPixels(state[9]),last);
    [saveKRA,url,newCanvas] if (!saveKRA(url) || newCanvas(100,97)!=1) { [] return 101; }
    [afterOpen] afterOpen(9,900,580);
    [loadKRA,url,docWidth,w,docHeight,h,load32,state,last,layerCount,layerPointer,flat] if (!loadKRA(url) || docWidth()!=w ||
        docHeight()!=h || layerCount()!=3 || load32(layerPointer(1),last)!=4294901760 ||
        flat==4294901760 || load32(state[9],last)!=flat) { [] return 102; }
    [] return 0;
}
unverified proc checkExtents(url) uses [newCanvas,docWidth,docHeight,checkSize,put,num] {
    [docWidth] var oldWidth = docWidth();
    [docHeight] var oldHeight = docHeight();
    [newCanvas,docWidth,docHeight,oldWidth,oldHeight] if (newCanvas(0,10)!= -1 || newCanvas(7681,1)!= -1 ||
        newCanvas(7680,4321)!= -1 || docWidth()!=oldWidth || docHeight()!=oldHeight) { [] return 90; }
    [] var i = 0;
    [i] while (i<4) {
        [i] var w = i==0 ? 1 : i==1 ? 257 : i==2 ? 1920 : 4096;
        [i] var h = i==0 ? 1 : i==1 ? 513 : i==2 ? 1080 : 1024;
        [checkSize,url,w,h] var result = checkSize(url,w,h);
        [result] if (result) {
            [num,w] num(w);
            [put] put(" x ");
            [num,h] num(h);
            [put] put("\n");
            [result] return result;
        }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc checkRasterFiles(url) uses [newCanvas,shapeDraw,selectEllipse,exportImage,loadImageDocument,layerPointer,layerCount,paintUndo,paintRedo,docWidth,docHeight,load32,paintDirty,rasterOffset,saveORA] {
    [newCanvas,shapeDraw,selectEllipse,exportImage,url] if (newCanvas(34,21)!=1 ||
        !shapeDraw(8,0,0,33,20,0,16711680,50) || !selectEllipse(3,4,23,18) || !exportImage(url,4,100)) { [] return 111; }
    [loadImageDocument,url,docWidth,docHeight,layerCount,paintDirty] if (!loadImageDocument(url,0) ||
        docWidth()!=21 || docHeight()!=15 || layerCount()!=1 || paintDirty()) { [] return 112; }
    [layerPointer] var bottom = layerPointer(0);
    [load32,bottom,rasterOffset] var center = load32(bottom,rasterOffset(10,7));
    [load32,bottom,center] if (load32(bottom,0) || center/16777216<127 || center/16777216>128 ||
        center/65536%256!=center/16777216 || center%65536) { [] return 113; }
    [loadImageDocument,url,layerCount,layerPointer,load32,center,rasterOffset] if (!loadImageDocument(url,1) ||
        layerCount()!=2 || load32(layerPointer(1),0) || load32(layerPointer(1),rasterOffset(10,7))!=center) { [] return 114; }
    [paintUndo,layerCount,paintRedo,paintDirty] if (!paintUndo() || layerCount()!=1 || paintDirty() ||
        !paintRedo() || layerCount()!=2 || !paintDirty()) { [] return 115; }
    [exportImage,url,newCanvas,loadImageDocument,docWidth,docHeight] if (!exportImage(url,1,100) || newCanvas(2,5)!=1 ||
        !loadImageDocument(url,0) || docWidth()!=21 || docHeight()!=15) { [] return 116; }
    [saveORA,loadImageDocument,url,docWidth,docHeight] if (!saveORA(url) || loadImageDocument(url,0) ||
        docWidth()!=21 || docHeight()!=15) { [] return 117; }
    [] return 0;
}

unverified proc checkLayerNames(url) uses [newCanvas,ns,msg1,renameLayer,layerName,paintUndo,paintRedo,layerAdd,layerShift,saveORA,loadORA,saveKRA,loadKRA,paintDirty] {
    [ns] var title = ns("山與海 & <星空> '☾' 🎨");
    [newCanvas,renameLayer,title,paintDirty] if (newCanvas(48,32)!=1 || !renameLayer(title) ||
        !paintDirty()) { [] return 120; }
    [msg1,layerName,title,paintUndo,paintRedo,paintDirty] if (!msg1(layerName(0),"isEqualToString:",title) ||
        !paintUndo() || paintDirty() || msg1(layerName(0),"isEqualToString:",title) || !paintRedo()) { [] return 121; }
    [layerAdd,layerShift,msg1,layerName,title] if (!layerAdd() || !layerShift(-1) ||
        !msg1(layerName(1),"isEqualToString:",title)) { [] return 122; }
    [saveORA,url,newCanvas,loadORA,msg1,layerName,title] if (!saveORA(url) || newCanvas(2,2)!=1 ||
        !loadORA(url) || !msg1(layerName(1),"isEqualToString:",title)) { [] return 123; }
    [saveKRA,url,newCanvas,loadKRA,msg1,layerName,title] if (!saveKRA(url) || newCanvas(1,3)!=1 ||
        !loadKRA(url) || !msg1(layerName(1),"isEqualToString:",title)) { [] return 124; }
    [newCanvas,msg1,layerName,title,layerAdd] if (newCanvas(3,3)!=1 || !layerAdd() ||
        msg1(layerName(1),"isEqualToString:",title)) { [] return 125; }
    [] return 0;
}

unverified proc checkStandaloneSVG(url) uses [newCanvas,vectorReset,vectorAdd,saveSVG,openVectorDocument,docWidth,docHeight,vectorCount,saveORA] {
    [vectorReset] vectorReset();
    [newCanvas,vectorAdd,saveSVG,url] if (newCanvas(55,88)!=1 || !vectorAdd(8,0,0,54,87,0,255,100) ||
        !saveSVG(url) || newCanvas(3,4)!=1) { [] return 126; }
    [vectorReset] vectorReset();
    [openVectorDocument,url,docWidth,docHeight,vectorCount] if (!openVectorDocument(url) ||
        docWidth()!=55 || docHeight()!=88 || vectorCount()!=1) { [] return 127; }
    [saveORA,url,openVectorDocument,docWidth,docHeight,vectorCount] if (!saveORA(url) ||
        openVectorDocument(url) || docWidth()!=55 || docHeight()!=88 || vectorCount()!=1) { [] return 128; }
    [] return 0;
}

// A one-unit ramp at 16 bits has only a single color in the BGRA8
// preview. Its original samples must remain distinct across each codec.
unverified proc checkDeepIO(url) uses [newCanvas,layerAdd,deepBind,msg,msg1,classOf,store32,load32,deepSource,deepComposite,docBytes,exportImage,openImageFile,stackInfo,layerPointer,gradeSource,paintUndo,paintRedo,saveORA,loadORA,layerShift,layerSelect,paintDown,paintClear,editablePlane,layerDelete,deepCheck,layerCount,docWidth,docHeight,layerSetOpacity,layerToggle,over16,paintDirty,vectorReset] {
    [vectorReset] vectorReset();
    [newCanvas,layerAdd] if (newCanvas(8,3)!=1 || !layerAdd()) { [] return 131; }
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg1,classOf,docBytes] var test = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg,data] var p = msg(data,"mutableBytes");
    [msg,test] var tmp = msg(test,"mutableBytes");
    [] var i = 0;
    [i] while (i<24) {
        [store32,p,i] store32(p,i*8,4660+i+7777*65536);
        [store32,p,i] store32(p,i*8+4,12000+65535*65536);
        [i] i = i+1;
    }
    [deepBind,data] deepBind(data,0,100,100,100);
    [layerPointer,load32] if (load32(layerPointer(0),0)!=load32(layerPointer(0),4)) { [] return 132; }
    [] i = 0;
    [i] while (i<2) {
        [exportImage,url,i,newCanvas,openImageFile] if (!exportImage(url,i ? 5 : 2,100) ||
            newCanvas(2,2)!=1 || !openImageFile(url,!i)) { [i] return 133+i; }
        [msg1,deepSource,data,stackInfo,docWidth,docHeight,layerCount] if (docWidth()!=8 || docHeight()!=3 ||
            layerCount()!=2 || stackInfo[2]!=1 || !msg1(deepSource[0],"isEqualToData:",data)) { [i] return 135+i; }
        [i] i = i+1;
    }
    [layerSelect,paintDown,paintClear,editablePlane] if (!layerSelect(0) || paintDown(1,1,1,0,100,0) ||
        paintClear() || editablePlane()>=0) { [] return 137; }
    [gradeSource,deepComposite,tmp,load32] if (gradeSource(-1,0,0) || !gradeSource(200,100,100) ||
        !deepComposite(tmp,0) || load32(tmp,0)%65536!=9320 || load32(tmp,8)%65536!=9322) { [] return 138; }
    [paintUndo,paintRedo,paintDirty,stackInfo] if (!paintUndo() || paintDirty() || stackInfo[3]!=100 ||
        !paintRedo() || stackInfo[3]!=200) { [] return 139; }
    [layerShift,saveORA,url,newCanvas,loadORA,stackInfo] if (!layerShift(1) || !saveORA(url) ||
        newCanvas(2,2)!=1 || !loadORA(url) || stackInfo[2]!=2 || stackInfo[3]!=200) { [] return 140; }
    [deepComposite,tmp,load32,gradeSource,layerPointer] if (!deepComposite(tmp,0) || load32(tmp,8)%65536!=9322 ||
        !gradeSource(100,100,100) || !deepComposite(tmp,0) || load32(tmp,8)%65536!=4661 ||
        load32(layerPointer(1),0)%256!=47) { [] return 141; }
    [layerSetOpacity,deepComposite,tmp,load32] if (!layerSetOpacity(50) || !deepComposite(tmp,0) ||
        load32(tmp,4)/65536!=32768 || load32(tmp,0)%65536!=2330) { [] return 142; }
    [layerToggle,tmp,deepComposite,load32] if (!layerToggle(1) || !deepComposite(tmp,0) ||
        load32(tmp,0) || load32(tmp,4)) { [] return 143; }
    [layerDelete,stackInfo,paintUndo] if (!layerDelete() || stackInfo[2] || !paintUndo() ||
        stackInfo[2]!=2) { [] return 144; }
    [store32,tmp] store32(tmp,0,42);
    [deepCheck,test] if (deepCheck(test)) { [] return 145; }
    [over16] if (over16(0,4123,0,5000,2,5000)!=4123 ||
        over16(32768,32768,65535,65535,1,65535)!=16384 ||
        over16(32768,32768,65535,65535,2,65535)!=49152) { [] return 146; }
    [] return 0;
}

// Drafts share the ordinary ORA format. Only delete a file we still
// own and only if its last modification was our own automatic write.
unverified proc checkRecoveryPaths(dir) uses [newCanvas,afterOpen,projectDirty,timelineCommand,frameRate,vectorAdd,enterVectorEdit,leaveVectorMode,vectorSaved,markProjectSaved,paintSaved,draftWrite,firstDraft,loadORA,recovery,draftEnd,msg,msg1,msg2,classOf,ns,readLocalFile] {
    [newCanvas] if (newCanvas(32,20)!=1) { [] return 151; }
    [afterOpen] afterOpen(9,1180,730);
    [projectDirty,frameRate] if (projectDirty() || frameRate()!=12) { [] return 152; }
    [timelineCommand] timelineCommand(7);
    [projectDirty] if (!projectDirty()) { [] return 153; }
    [timelineCommand] timelineCommand(6);
    [projectDirty] if (projectDirty()) { [] return 154; }
    [enterVectorEdit] enterVectorEdit();
    [vectorAdd] vectorAdd(8,0,0,9,11,0,255,100);
    [vectorSaved] vectorSaved();
    [paintSaved] paintSaved();
    [projectDirty] if (!projectDirty()) { [] return 155; }
    [markProjectSaved] markProjectSaved();
    [projectDirty] if (projectDirty()) { [] return 156; }
    [leaveVectorMode] leaveVectorMode();
    [projectDirty,draftWrite,dir] if (!projectDirty() || !draftWrite(dir)) { [] return 157; }
    [firstDraft,dir] var url = firstDraft(dir);
    [url,loadORA,recovery,projectDirty] if (!url || !loadORA(url) || recovery[0] || projectDirty()) { [] return 158; }
    [draftEnd] draftEnd();
    [readLocalFile,url] if (!readLocalFile(url)) { [] return 159; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [draftWrite,dir] if (!draftWrite(dir)) { [] return 160; }
    [firstDraft,dir] url = firstDraft(dir);
    [msg1,ns] var userFile = msg1(ns("explicit replacement"),"dataUsingEncoding:",4);
    [msg2,userFile,url] if (!msg2(userFile,"writeToURL:atomically:",url,1)) { [] return 161; }
    [draftEnd] draftEnd();
    [readLocalFile,url,msg1,userFile] if (!msg1(userFile,"isEqualToData:",readLocalFile(url))) { [] return 162; }
    [] return 0;
}
