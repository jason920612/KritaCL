// Exercise the same ownership transitions with a one-layer RAM budget.
// No saved copy or checkpoint is allowed to conceal a partial commit.
unverified proc swapSolid(pixel) uses [layerBlend,layerOpacity,docBytes,load32,layerRead,paper,tileReleaseViews] {
    [tileReleaseViews] tileReleaseViews(-1);
    [layerRead] var p = layerRead(0);
    [docBytes] var size = docBytes();
    [layerBlend,pixel,layerOpacity] var shown = layerBlend(0,pixel,layerOpacity(0),0,255);
    [] var at = 0;
    [at,size] while (at<size) {
        [load32,p,at,pixel,paper,shown] if (load32(p,at)!=pixel || load32(paper[0],at)!=shown) { [] return 0; }
        [at] at = at+4;
    }
    [] return 1;
}

unverified proc swapTwoFills() uses [createCanvas,historyConfigure,swapConfigure,layerImport,blankPlanes,bucket,swapRamTiles,swapDiskTiles,paintSaved] {
    [createCanvas,historyConfigure,swapConfigure,layerImport,blankPlanes,bucket] if (createCanvas(512,512,1)!=1 ||
        !historyConfigure(100,480) || !swapConfigure(1,1,0) || !layerImport(blankPlanes[1]) ||
        !bucket(0,0,0,100)) { [] return 0; }
    [swapRamTiles,swapDiskTiles,paintSaved] return swapRamTiles()==64 && swapDiskTiles()==64 && paintSaved();
}

unverified proc swapRejectEdits() uses [swapTwoFills,revision,swapError,swapDiskTiles,swapRamTiles,paintDirty,swapSolid,layerImport,blankPlanes,layerSetOpacity,paintUndo,paintRedo,swapFileFail,historyCursor,historyBytes,swapConfigure,swapWritten,paintLineDown,paintMove,paintUp,tileState,layerOpacity,swapTakeError] {
    [swapTwoFills,swapSolid] if (!swapTwoFills() || !swapSolid(4278190080)) { [] return 101; }
    [revision] var id = revision[0];
    [historyBytes] var cost = historyBytes();
    // RAM and file are exactly full. The third fill cannot displace
    // either old version, including when the current one is unsaved.
    [layerImport,blankPlanes,swapError,revision,id,paintDirty,swapSolid,historyBytes,cost] if (
        layerImport(blankPlanes[1]) || swapError()!=3 || revision[0]!=id ||
        paintDirty() || !swapSolid(4278190080) || historyBytes()!=cost) { [] return 102; }
    [swapFileFail] swapFileFail(0,17);
    [paintUndo,swapTakeError,historyCursor,paintDirty,swapSolid] if (paintUndo() || swapTakeError()!=4 ||
        historyCursor[1]!=2 || historyCursor[2] || paintDirty() || !swapSolid(4278190080)) { [] return 103; }
    [paintUndo,paintRedo,swapSolid,paintDirty] if (!paintUndo() || !swapSolid(4294967295) ||
        !paintDirty() || !paintRedo() || paintDirty() || !swapSolid(4278190080)) { [] return 104; }
    [swapConfigure,layerSetOpacity,paintUndo] if (!swapConfigure(1,16,0) || !layerSetOpacity(81) ||
        !layerSetOpacity(36) || !paintUndo()) { [] return 105; }
    [revision] id = revision[0];
    [historyBytes] cost = historyBytes();
    [swapWritten] var written = swapWritten();
    [swapFileFail] swapFileFail(5,0);
    [paintLineDown,paintMove,paintUp,swapError,swapWritten,written] if (!paintLineDown(2,3,8,16777215,100) ||
        !paintMove(511,503) || paintUp() || swapError()!=3 || swapWritten()!=written+4) { [] return 106; }
    [revision,id,historyCursor,paintDirty,swapSolid,historyBytes,cost,swapDiskTiles,swapRamTiles,tileState] if (
        revision[0]!=id || historyCursor[1]!=3 || historyCursor[2]!=1 || !paintDirty() ||
        !swapSolid(4278190080) || historyBytes()!=cost || swapDiskTiles()!=64 ||
        swapRamTiles()!=64 || !tileState[9]) { [] return 107; }
    [paintRedo,layerOpacity,paintUndo] if (!paintRedo() || layerOpacity(0)!=36 ||
        !paintUndo() || layerOpacity(0)!=81) { [] return 108; }
    [layerImport,blankPlanes,paintRedo,paintUndo,swapSolid,swapDiskTiles] if (!layerImport(blankPlanes[1]) ||
        paintRedo() || !swapSolid(4294967295) || !paintUndo() || !swapSolid(4278190080) ||
        swapDiskTiles()!=128) { [] return 109; }
    [] return 0;
}

// A settings change may need to copy both sides of the cursor. On
// failure the old handle, limits and every directory must still work.
unverified proc swapMigration() uses [swapState,swapDiskTiles,swapRamTiles,historyBytes,revision,historyCursor,swapConfigure,swapError,swapFileFail,swapDiskMiB,swapRamMiB,swapFolder,utf,swapSolid,paintUndo,paintRedo,layerOpacity,paintDirty] {
    [swapState] var oldStore = swapState[0];
    [revision] var id = revision[0];
    [historyBytes] var cost = historyBytes();
    [swapConfigure,swapError,utf] if (swapConfigure(1,16,utf("/dev/null")) || swapError()!=2 ||
        swapConfigure(1,1,0) || swapError()!=3 || swapConfigure(0,300,0) || swapError()!=5) { [] return 111; }
    [swapFileFail] swapFileFail(15,0);
    [swapConfigure,swapError,utf] if (swapConfigure(1,4,utf("/tmp")) || swapError()!=3) { [] return 112; }
    [swapFileFail] swapFileFail(0,15);
    [swapConfigure,swapError] if (swapConfigure(2,0,0) || swapError()!=4) { [] return 113; }
    [swapState,oldStore,swapDiskMiB,swapRamMiB,swapFolder,swapDiskTiles,swapRamTiles,revision,id,historyCursor,historyBytes,cost,swapSolid] if (
        swapState[0]!=oldStore || swapDiskMiB()!=16 || swapRamMiB()!=1 || swapFolder() ||
        swapDiskTiles()!=128 || swapRamTiles()!=64 || revision[0]!=id ||
        historyCursor[1]!=3 || historyCursor[2]!=1 || historyBytes()!=cost ||
        !swapSolid(4278190080)) { [] return 114; }
    [swapConfigure,utf,swapState,oldStore,swapDiskTiles,swapRamTiles,swapFolder,historyBytes,cost] if (
        !swapConfigure(2,6,utf("/tmp")) || swapState[0]==oldStore || swapDiskTiles()!=64 ||
        swapRamTiles()!=128 || !swapFolder() || historyBytes()!=cost) { [] return 115; }
    [paintRedo,swapSolid,paintUndo,layerOpacity,paintDirty] if (!paintRedo() || !swapSolid(4294967295) ||
        !paintUndo() || !paintUndo() || layerOpacity(0)!=100 || paintDirty() ||
        !paintUndo() || !swapSolid(4294967295)) { [] return 116; }
    [swapConfigure,swapState,swapDiskTiles,swapRamTiles,historyCursor,paintRedo,paintDirty,swapSolid] if (
        !swapConfigure(1,0,0) || swapState[0] || swapDiskTiles() || swapRamTiles()!=192 ||
        historyCursor[2]!=3 || !paintRedo() || paintDirty() || !swapSolid(4278190080)) { [] return 117; }
    [] return 0;
}

unverified proc swapCanvasTest() uses [swapTwoFills,swapConfigure,selectBox,selectFeather,selection,selectMap,revision,historyCursor,swapFileFail,canvasBook,canvasChange,swapError,docWidth,docHeight,paintDirty,paintUndo,paintRedo,swapSolid,swapRamTiles,swapDiskTiles,historyBytes] {
    [swapTwoFills,swapConfigure,selectBox,selectFeather] if (!swapTwoFills() || !swapConfigure(1,32,0) ||
        !selectBox(60,90,480,490) || !selectFeather(6)) { [] return 121; }
    [selectMap] var mask = selectMap[0];
    [revision] var id = revision[0];
    [historyBytes] var cost = historyBytes();
    [swapFileFail] swapFileFail(17,0);
    [canvasChange,swapError,selectMap,mask,revision,id,historyCursor,historyBytes,cost,docWidth,canvasBook,swapDiskTiles,swapSolid] if (
        canvasChange(384,512,2,0) || swapError()!=3 || !mask || selectMap[0]!=mask ||
        revision[0]!=id || historyCursor[1]!=2 || historyBytes()!=cost || docWidth()!=512 ||
        canvasBook[100] || swapDiskTiles()!=64 || !swapSolid(4278190080)) { [] return 122; }
    [canvasChange,selection,swapDiskTiles,swapRamTiles,docWidth,swapSolid] if (!canvasChange(384,512,2,0) ||
        selection[0] || swapDiskTiles()!=112 || swapRamTiles()!=64 || docWidth()!=384 || !swapSolid(4278190080)) { [] return 123; }
    [swapFileFail] swapFileFail(0,23);
    [paintUndo,swapError,historyCursor,docWidth,docHeight,selection,paintDirty,swapSolid] if (paintUndo() || swapError()!=4 ||
        historyCursor[1]!=3 || docWidth()!=384 || docHeight()!=512 || selection[0] ||
        !paintDirty() || !swapSolid(4278190080)) { [] return 124; }
    [paintUndo,paintRedo,docWidth,selection,selectMap,mask,historyBytes,cost,paintDirty,swapSolid] if (
        !paintUndo() || docWidth()!=512 || !selection[0] || selectMap[0]!=mask ||
        paintDirty() || !swapSolid(4278190080) || !paintRedo() || docWidth()!=384 ||
        selection[0] || historyBytes()<=cost || !swapSolid(4278190080)) { [] return 125; }
    [] return 0;
}

// Corrupt exactly one byte of our private test store. A damaged history
// entry blocks its own Undo. When the same tile belongs to the document,
// it must also block export, automatic recovery and settings migration.
unverified proc swapDamage() uses [tileReleaseViews,paintDown,paintUp,layerDuplicate,layerMergeDown,swapError,layerCount,swapConfigure,swapTwoFills,swapState,load64,tileState,swapMapped,abiCall,symbol,blankPlanes,paintUndo,swapTakeError,swapVerifyLayers,swapSolid,oraArchive,kraArchivePass,psdEncode,historyCursor,paintDirty,tileDirBytes,undoRowBytes] {
    [swapTwoFills] if (!swapTwoFills()) { [] return 130; }
    [swapState] var s = swapState[0];
    [load64,tileState,undoRowBytes] var ptr = load64(tileState[1]+undoRowBytes());
    [swapMapped,s,ptr] if (!swapMapped(s,ptr)) { [] return 131; }
    [ptr,load64,s] var offset = ptr-load64(s+8)+555;
    [load64,s] var fd = load64(s)-1;
    [symbol] var writeAt = symbol("pwrite");
    [abiCall,writeAt,fd,blankPlanes,offset] if (abiCall(writeAt,fd,blankPlanes[0],1,offset,0,0,0)!=1) { [] return 132; }
    [paintUndo,swapTakeError,swapVerifyLayers,swapSolid,paintDirty] if (paintUndo() || swapTakeError()!=4 ||
        !swapVerifyLayers() || !swapSolid(4278190080) || paintDirty()) { [] return 133; }
    [abiCall,writeAt,fd,blankPlanes,offset,paintUndo,swapSolid] if (abiCall(writeAt,fd,blankPlanes[1],1,offset,0,0,0)!=1 ||
        !paintUndo() || !swapSolid(4294967295)) { [] return 134; }
    [abiCall,writeAt,fd,blankPlanes,offset] if (abiCall(writeAt,fd,blankPlanes[0],1,offset,0,0,0)!=1) { [] return 135; }
    [oraArchive,kraArchivePass,psdEncode,swapTakeError,swapConfigure,swapState,s,historyCursor] if (
        oraArchive() || swapTakeError()!=4 || kraArchivePass(2) || swapTakeError()!=4 ||
        psdEncode() || swapTakeError()!=4 || swapConfigure(1,0,0) || swapTakeError()!=4 ||
        swapState[0]!=s || historyCursor[1]!=1 || historyCursor[2]!=1) { [] return 136; }
    [tileReleaseViews] tileReleaseViews(-1);
    [paintDown,paintUp,swapTakeError,swapVerifyLayers,historyCursor,layerDuplicate] if (
        (paintDown(25,25,2,333,100,0) && paintUp()) || swapTakeError()!=4 ||
        historyCursor[1]!=1 || swapVerifyLayers() || layerDuplicate()) { [] return 138; }
    [tileReleaseViews] tileReleaseViews(-1);
    [abiCall,writeAt,fd,blankPlanes,offset,swapVerifyLayers,swapSolid,oraArchive] if (
        abiCall(writeAt,fd,blankPlanes[1],1,offset,0,0,0)!=1 || !swapVerifyLayers() ||
        !swapSolid(4294967295) || !oraArchive()) { [] return 137; }
    [swapTwoFills,swapConfigure,layerDuplicate,layerMergeDown] if (!swapTwoFills() || !swapConfigure(1,10,0) ||
        !layerDuplicate() || !layerMergeDown()) { [] return 161; }
    [swapState] s = swapState[0];
    [load64,tileState,tileDirBytes] ptr = load64(tileState[0]+tileDirBytes());
    [swapMapped,s,ptr] if (!swapMapped(s,ptr)) { [] return 162; }
    [ptr,load64,s] offset = ptr-load64(s+8)+555;
    [load64,s] fd = load64(s)-1;
    [abiCall,writeAt,fd,blankPlanes,offset,swapVerifyLayers,paintUndo,swapError,layerCount] if (
        abiCall(writeAt,fd,blankPlanes[0],1,offset,0,0,0)!=1 || !swapVerifyLayers() ||
        paintUndo() || swapError()!=4 || layerCount()!=1 ||
        abiCall(writeAt,fd,blankPlanes[1],1,offset,0,0,0)!=1 ||
        !paintUndo() || layerCount()!=2 || !swapVerifyLayers()) { [] return 163; }
    [] return 0;
}

// Reuse the same scratch slots over many more edits than fit. A pinned
// native alias owns its actual current bytes independently of the file.
unverified proc swapPinned() uses [createCanvas,swapConfigure,layerImport,layerPointer,blankPlanes,bucket,historyConfigure,swapRamTiles,swapDiskTiles,swapFileFail,swapTakeError,historyCursor,load32,store32,paintUndo,paintRedo,layerDuplicate,layerSelect,layerActive,layerRead,paintDirty] {
    [createCanvas,swapConfigure,historyConfigure,layerImport,blankPlanes] if (createCanvas(512,512,1)!=1 ||
        !swapConfigure(1,5,0) || !historyConfigure(2,480) || !layerImport(blankPlanes[1])) { [] return 141; }
    [layerPointer] var alias = layerPointer(0);
    [alias] if (!alias) { [] return 142; }
    [] var i = 0;
    [i] while (i<12) {
        [bucket,i] if (!bucket(0,0,500+i,100)) { [] return 143; }
        [i,historyCursor,swapDiskTiles,swapRamTiles,layerRead,alias] if (historyCursor[1]!=2 || swapRamTiles()!=64 ||
            swapDiskTiles()!=(i ? 128 : 64) || layerRead(0)!=alias) { [] return 144; }
        [i] i = i+1;
    }
    [store32,alias] store32(alias,0,4278190099);
    [swapFileFail] swapFileFail(12,0);
    [layerImport,blankPlanes,swapTakeError,alias,load32,paintDirty] if (layerImport(blankPlanes[1]) ||
        swapTakeError()!=3 || !paintDirty() || load32(alias,0)!=4278190099) { [] return 145; }
    [layerImport,blankPlanes,load32,alias,paintUndo,paintRedo,swapRamTiles] if (!layerImport(blankPlanes[1]) ||
        load32(alias,0)!=4294967295 || !paintUndo() || load32(alias,0)!=4278190099 || !paintRedo() ||
        load32(alias,0)!=4294967295 || swapRamTiles()!=64) { [] return 146; }
    [layerDuplicate,layerActive] if (!layerDuplicate() || layerActive()!=1) { [] return 147; }
    [swapFileFail] swapFileFail(0,2);
    [layerSelect,swapTakeError,layerActive,layerRead,alias] if (layerSelect(0) || swapTakeError()!=4 ||
        layerActive()!=1 || !layerSelect(0) || layerRead(0)!=alias) { [] return 148; }
    [] return 0;
}

unverified proc swapFloatingPaste() uses [swapTwoFills,selectBox,selectFeather,selectionSwap,selectMap,selection,selectCursor,clipInstall,blankPlanes,swapTakeError,layerCount,paintDirty,swapSolid,swapConfigure,paintUndo] {
    [swapTwoFills,selectBox,selectFeather] if (!swapTwoFills() || !selectBox(3,3,150,150) ||
        !selectFeather(4)) { [] return 151; }
    [selectMap] var mask = selectMap[0];
    [mask,selectionSwap,selectCursor] if (!mask || !selectionSwap(1) || selectCursor[2]!=1) { [] return 152; }
    [clipInstall,blankPlanes,swapTakeError,selection,selectCursor,layerCount,paintDirty,swapSolid] if (
        clipInstall(blankPlanes[1],512,512,0,0,1) || swapTakeError()!=3 || !selection[0] ||
        selectCursor[2]!=1 || layerCount()!=1 || paintDirty() || !swapSolid(4278190080)) { [] return 153; }
    [selectionSwap,selectMap,mask,swapConfigure,clipInstall,blankPlanes,selection,layerCount,paintUndo] if (
        !selectionSwap(2) || selectMap[0]!=mask || !swapConfigure(1,6,0) ||
        !clipInstall(blankPlanes[1],512,512,0,0,1) || selection[0] || layerCount()!=2 ||
        !selectionSwap(1) || selectMap[0]!=mask || !paintUndo() || layerCount()!=1) { [] return 154; }
    [] return 0;
}

// Cmd-Z or a close request can arrive before mouseUp. If the stroke
// cannot commit, do not undo a different edit or close the document.
unverified proc swapCommands() uses [newCanvas,layerCommand,swapTwoFills,markProjectSaved,projectDirty,revision,paintDown,paintUndo,allowClose,swapTakeError,keyEvent,state,historyCursor,swapSolid,swapConfigure,opacityCommand,layerDuplicate,layerActive,uiLayerY,uiLayerHeight,swapFileFail,uiLayerHit,opacityBadge,layerPointer,canvasChange,swapRamTiles,swapDiskTiles] {
    [swapTwoFills,markProjectSaved,projectDirty] if (!swapTwoFills() || !markProjectSaved() || projectDirty()) { [] return 171; }
    [revision] var id = revision[0];
    [paintDown,allowClose,swapTakeError,projectDirty,paintUndo] if (!paintDown(25,25,2,333,100,0) ||
        allowClose() || swapTakeError()!=3 || projectDirty() || !paintDown(25,25,2,333,100,0) ||
        paintUndo() || swapTakeError()!=3 || projectDirty()) { [] return 172; }
    [paintDown] if (!paintDown(25,25,2,333,100,0)) { [] return 173; }
    [state] state[10] = 1;
    [keyEvent] keyEvent(6,1048576,900,580);
    [revision,id,swapTakeError,projectDirty,historyCursor,swapSolid] if (revision[0]!=id ||
        swapTakeError()!=3 || projectDirty() || historyCursor[1]!=2 || historyCursor[2] ||
        !swapSolid(4278190080)) { [] return 174; }
    [paintDown,newCanvas,swapTakeError,swapSolid] if (!paintDown(450,450,2,333,100,0) ||
        newCanvas(40,40)==1 || swapTakeError()!=3 || !swapSolid(4278190080)) { [] return 179; }
    [swapConfigure,paintDown] if (!swapConfigure(1,10,0) || !paintDown(25,25,2,333,100,0)) { [] return 180; }
    [swapFileFail] swapFileFail(1,0);
    [layerCommand] layerCommand(1);
    [swapTakeError,revision,id,layerActive] if (swapTakeError()!=3 || revision[0]!=id || layerActive()) { [] return 181; }
    [opacityCommand,layerDuplicate,layerActive] if (
        !opacityCommand(0) || !opacityCommand(4) || !layerDuplicate() || layerActive()!=1) { [] return 175; }
    [revision] id = revision[0];
    [uiLayerY,uiLayerHeight] var y = uiLayerY(580)+60+uiLayerHeight(580)*3/2;
    [swapFileFail] swapFileFail(0,2);
    [uiLayerHit,y] uiLayerHit(205,y,580);
    [swapTakeError,revision,id,layerActive,opacityBadge] if (swapTakeError()!=4 ||
        revision[0]!=id || layerActive()!=1 || opacityBadge(0)!=2 || opacityBadge(1)!=2) { [] return 176; }
    [layerPointer,swapRamTiles,swapDiskTiles] if (!layerPointer(0) || swapRamTiles()!=64 || swapDiskTiles()!=128) { [] return 177; }
    [swapFileFail] swapFileFail(1,0);
    [canvasChange,swapTakeError,revision,id,swapRamTiles,swapDiskTiles] if (canvasChange(384,512,2,0) ||
        swapTakeError()!=3 || revision[0]!=id || swapRamTiles()!=64 || swapDiskTiles()!=128) { [] return 178; }
    [] return 0;
}

// Each 1024 x 512 layer fills 128 tiles. Only 64 new tiles can stay
// in memory. Fail after a whole staged layer already owns disk blocks.
unverified proc swapCanvasSpill() uses [createCanvas,swapConfigure,layerImport,blankPlanes,layerAdd,selectBox,paintSaved,swapDiskTiles,historyBytes,revision,swapFileFail,canvasTransform,swapTakeError,canvasBook,swapRamTiles,paintDirty,selectionContains,swapVerifyLayers,docWidth,load32,paper,docBytes,docHeight,paintUndo,paintRedo] {
    [createCanvas,swapConfigure,layerImport,blankPlanes,layerAdd,selectBox,paintSaved] if (createCanvas(1024,512,1)!=1 || !swapConfigure(1,32,0) ||
        !layerImport(blankPlanes[1]) || !layerAdd() || !layerImport(blankPlanes[1]) ||
        !selectBox(0,1,1023,507) || !paintSaved()) { [] return 181; }
    [swapDiskTiles] var diskUsed = swapDiskTiles();
    [historyBytes] var cost = historyBytes();
    [revision] var rev = revision[0];
    [swapFileFail] swapFileFail(70,0);
    [canvasTransform,swapTakeError,canvasBook,swapDiskTiles,diskUsed,swapRamTiles,historyBytes,cost,revision,rev,paintDirty,selectionContains,swapVerifyLayers,docWidth,load32,paper,docBytes] if (canvasTransform(3) || swapTakeError()!=3 || canvasBook[100] || swapDiskTiles()!=diskUsed ||
        swapRamTiles()!=64 || historyBytes()!=cost || revision[0]!=rev || paintDirty() ||
        !selectionContains(1023,507) || !swapVerifyLayers() || docWidth()!=1024 ||
        load32(paper[0],docBytes()-4)!=4294967295) { [] return 182; }
    [canvasTransform,docWidth,docHeight,swapRamTiles,swapDiskTiles,diskUsed,paintUndo,selectionContains,paintDirty,paintRedo,swapVerifyLayers,load32,paper,docBytes] if (!canvasTransform(3) || docWidth()!=512 || docHeight()!=1024 || swapRamTiles()!=64 ||
        swapDiskTiles()!=diskUsed+256 || !paintUndo() || !selectionContains(1023,507) || paintDirty() ||
        !paintRedo() || !swapVerifyLayers() || load32(paper[0],docBytes()-4)!=4294967295) { [] return 183; }
    [] return 0;
}

unverified proc testSwap() uses [swapCommands,swapFloatingPaste,swapPinned,swapDamage,cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,testSwapFile,testSwapPanel,testSwapRecovery,swapRejectEdits,swapMigration,swapCanvasTest,swapShutdown,num,put,swapCanvasSpill] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testSwapFile] var err = testSwapFile() ? 0 : 10;
    [err,testSwapPanel] if (!err && !testSwapPanel()) { [] err = 20; }
    [err] if (!err) { [swapRejectEdits] err = swapRejectEdits(); }
    [err] if (!err) { [swapMigration] err = swapMigration(); }
    [err] if (!err) { [swapCanvasTest] err = swapCanvasTest(); }
    [err] if (!err) { [swapCanvasSpill] err = swapCanvasSpill(); }
    [err] if (!err) { [swapDamage] err = swapDamage(); }
    [err] if (!err) { [swapPinned] err = swapPinned(); }
    [err] if (!err) { [swapFloatingPaste] err = swapFloatingPaste(); }
    [err] if (!err) { [swapCommands] err = swapCommands(); }
    [err,testSwapRecovery] if (!err && !testSwapRecovery()) { [] err = 30; }
    [swapShutdown] swapShutdown();
    [msg,pool] msg(pool,"drain");
    [err] if (err) {
        [put] put("Swap failure ");
        [num,err] num(err);
        [put] put("\n");
    } else {
        [put] put("Tile swap, memory limits, live migration, failed edits, canvas history and recovery OK\n");
    }
    [err] return err ? 1 : 0;
}
