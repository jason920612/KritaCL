// A metadata row is 64 KiB. Shrinking around a partially undone branch
// must keep a contiguous window and leave the current pixels and ID alone.
unverified proc budgetWindow() uses [createCanvas,historyConfigure,historyPreview,historyBytes,historySteps,historyMiB,historyCursor,layerSetOpacity,layerOpacity,paintSaved,paintUndo,paintRedo,paintDirty,revision,paintLineDown,paintMove,paintUp,tileFailAfter,tileCount] {
    [createCanvas,historyConfigure] if (createCanvas(131,73,1)!=1 || !historyConfigure(100,100)) { [] return 4201; }
    [] var i = 1;
    [i] while (i<=25) {
        [layerSetOpacity,i] if (!layerSetOpacity(100-i)) { [] return 4202; }
        [i] i = i+1;
    }
    [historyBytes] if (historyBytes()!=25*65536) { [] return 4203; }
    [] i = 0;
    [i] while (i<4) {
        [paintUndo] if (!paintUndo()) { [] return 4204; }
        [i] i = i+1;
    }
    [paintSaved] paintSaved();
    [revision] var id = revision[0];
    [historyConfigure,historyPreview,historySteps,historyMiB] if (historyConfigure(0,1) || historyConfigure(101,1) ||
        historyConfigure(2,4097) || historyConfigure(1,0) || historyPreview(-1,2)!= -1 ||
        historySteps()!=100 || historyMiB()!=100) { [] return 4205; }
    [historyPreview,historyCursor,historyBytes,paintDirty] if (historyPreview(100,1)!=12004 ||
        historyPreview(3,4096)!=3 || historyCursor[1]!=21 || historyCursor[2]!=4 ||
        historyBytes()!=25*65536 || paintDirty()) { [] return 4206; }
    [historyConfigure,historyCursor,historyBytes,layerOpacity,revision,id,paintDirty] if (!historyConfigure(100,1) ||
        historyCursor[1]!=12 || historyCursor[2]!=4 || historyBytes()!=1048576 ||
        revision[0]!=id || layerOpacity(0)!=79 || paintDirty()) { [] return 4207; }
    // No policy change mid-stroke. A rejected tile must not cut the
    // pending redo branch even with the history exactly at capacity.
    [tileFailAfter] tileFailAfter(0);
    [paintLineDown,historyConfigure,paintMove,paintUp] if (!paintLineDown(2,2,4,255,100) ||
        historyConfigure(2,2) || !paintMove(130,72) || paintUp()) { [] return 4208; }
    [historyCursor,historyBytes,tileCount,revision,id,paintDirty] if (historyCursor[1]!=12 || historyCursor[2]!=4 ||
        historyBytes()!=1048576 || tileCount() || revision[0]!=id || paintDirty()) { [] return 4209; }
    [] i = 0;
    [i] while (i<12) {
        [paintUndo,layerOpacity,i] if (!paintUndo() || layerOpacity(0)!=80+i) { [] return 4210; }
        [i] i = i+1;
    }
    [paintUndo,historyPreview,historyConfigure,historyCursor,historyBytes] if (paintUndo() ||
        historyPreview(13,1)!=13 || !historyConfigure(13,1) || historyCursor[1] ||
        historyCursor[2]!=13 || historyBytes()!=13*65536) { [] return 4211; }
    [] i = 1;
    [i] while (i<=13) {
        [paintRedo,paintDirty,layerOpacity,i] if (!paintRedo() || layerOpacity(0)!=91-i || paintDirty()!=(i!=12)) { [] return 4212; }
        [i] i = i+1;
    }
    [paintRedo,paintUndo,paintDirty,layerSetOpacity,historyCursor] if (paintRedo() || !paintUndo() || paintDirty() ||
        !layerSetOpacity(73) || paintRedo() || !paintDirty() || historyCursor[1]!=13 || !paintUndo() || paintDirty()) { [] return 4213; }
    [] return 0;
}

unverified proc budgetPixels() uses [createCanvas,historyConfigure,layerImport,blankPlanes,paintClear,tileCount,tileHistoryCount,historyBytes,historyPreview,historyCursor,paintUndo,paintRedo,historyWarning,layerSetOpacity,layerOpacity,paintSaved,paintDirty,layerAdd,layerMergeDown] {
    // Two 25-tile erasures plus the three most recent rows just fit.
    [createCanvas,historyConfigure,layerImport,blankPlanes,paintClear] if (createCanvas(257,257,1)!=1 ||
        !historyConfigure(50,2) || !layerImport(blankPlanes[1]) || !paintClear() ||
        !layerImport(blankPlanes[1]) || !paintClear()) { [] return 4220; }
    [historyBytes,historyPreview,historyConfigure,tileHistoryCount,historyCursor] if (
        historyBytes()!=4*65536+50*16384 || historyPreview(50,1)!=3000 || !historyConfigure(50,1) ||
        historyCursor[1]!=3 || tileHistoryCount()!=50 || historyBytes()!=3*65536+50*16384) { [] return 4221; }
    [paintUndo,paintRedo,tileHistoryCount,tileCount,historyBytes] if (!paintUndo() || tileHistoryCount()!=25 || tileCount()!=25 ||
        historyBytes()!=3*65536+25*16384 || !paintUndo() || tileHistoryCount()!=50 ||
        !paintUndo() || paintUndo() || !paintRedo() || !paintRedo() || !paintRedo() || paintRedo()) { [] return 4222; }
    // The upper plane lives only to undo a merge. Its payload must be
    // charged exactly once and disappear with the last referring record.
    [createCanvas,layerAdd,layerImport,blankPlanes,layerMergeDown,historyBytes,tileCount] if (
        createCanvas(257,257,1)!=1 || !layerAdd() || !layerImport(blankPlanes[1]) || !layerMergeDown() ||
        tileCount()!=50 || historyBytes()!=3*65536+25*16384) { [] return 4223; }
    [historyConfigure,layerSetOpacity,tileCount,historyBytes,paintUndo,paintRedo] if (!historyConfigure(1,1) ||
        !layerSetOpacity(80) || tileCount()!=25 || historyBytes()!=65536 ||
        !paintUndo() || paintUndo() || !paintRedo()) { [] return 4224; }
    // The first fill needs no old payload. Its inverse cannot fit, but
    // the preceding small opacity command is still a usable Undo.
    [createCanvas,historyConfigure,layerSetOpacity,layerImport,blankPlanes,paintUndo,historyWarning,historyCursor,tileCount,paintRedo,layerOpacity] if (
        createCanvas(513,513,1)!=1 || !historyConfigure(50,1) || !layerSetOpacity(91) ||
        !layerImport(blankPlanes[1]) || !paintUndo() || historyWarning[0]!=2 || historyCursor[1]!=1 ||
        tileCount() || paintRedo() || !paintUndo() || layerOpacity(0)!=100) { [] return 4225; }
    // The same outcome is available in the settings preview, even if
    // the large redo was affordable when Undo was issued.
    [historyConfigure,layerSetOpacity,layerImport,blankPlanes,paintUndo,historyPreview,historyCursor,paintRedo] if (
        !historyConfigure(50,8) || !layerSetOpacity(82) || !layerImport(blankPlanes[1]) ||
        !paintUndo() || historyPreview(50,1)!=1000 || historyCursor[2]!=1 ||
        !historyConfigure(50,1) || paintRedo() || !paintUndo()) { [] return 4228; }
    [layerImport,blankPlanes,paintSaved,paintClear,paintDirty,historyBytes,tileHistoryCount,tileCount,historyWarning,paintUndo,paintRedo] if (
        !layerImport(blankPlanes[1]) || !paintSaved() || !paintClear() || !paintDirty() ||
        historyBytes() || tileHistoryCount() || tileCount() || historyWarning[0]!=1 || paintUndo() || paintRedo()) { [] return 4226; }
    [layerSetOpacity,paintUndo,layerOpacity,paintDirty] if (!layerSetOpacity(20) || !paintUndo() ||
        layerOpacity(0)!=100 || !paintDirty()) { [] return 4227; }
    [] return 0;
}

unverified proc budgetMasks() uses [createCanvas,historyConfigure,opacityCommand,layerDuplicate,historyBytes,layerSelect,opacityState,paintUndo,paintRedo,layerSetOpacity,selectEllipse,selectFeather,selectMap,warpBegin,warpNudge,warpApply,shapeDraw,tileHistoryCount,historyCursor,historyPreview,stackInfo] {
    // An unchanged mask can be shared by a duplicate and many snapshots.
    [createCanvas,historyConfigure,opacityCommand,layerDuplicate,historyBytes] if (createCanvas(131,73,1)!=1 ||
        !historyConfigure(50,480) || !opacityCommand(1) || !layerDuplicate() || !opacityCommand(5) ||
        historyBytes()!=3*65536) { [] return 4230; }
    [layerSelect] layerSelect(0);
    [opacityCommand,historyBytes,paintUndo,paintRedo,opacityState] if (!opacityCommand(8) ||
        historyBytes()!=4*65536+131*73+4 || opacityState[4]!=2 || !paintUndo() ||
        historyBytes()!=4*65536 || !paintRedo() || historyBytes()!=4*65536+131*73+4) { [] return 4231; }
    [historyConfigure,opacityState,layerSetOpacity,historyBytes] if (!historyConfigure(1,480) ||
        opacityState[4]!=2 || !layerSetOpacity(78) || opacityState[4]!=1 || historyBytes()!=65536) { [] return 4232; }
    // A selected move retains its previous coverage map with the paint,
    // independently from selection-only history.
    [createCanvas,shapeDraw,selectEllipse,selectFeather,historyBytes] if (createCanvas(94,77,1)!=1 ||
        !shapeDraw(8,0,0,93,76,0,3368601,91) || !selectEllipse(20,17,48,51) ||
        !selectFeather(4) || historyBytes()!=65536) { [] return 4233; }
    [selectMap] var originalMap = selectMap[0];
    [originalMap,warpBegin,warpNudge,warpApply,selectMap,tileHistoryCount,historyBytes] if (!originalMap ||
        !warpBegin() || !warpNudge(1,17) || !warpApply() || selectMap[0]==originalMap ||
        historyBytes()!=65536+tileHistoryCount()*16384+94*77+4) { [] return 4234; }
    [paintUndo,paintRedo,originalMap,selectMap,historyCursor] if (!paintUndo() || selectMap[0]!=originalMap ||
        historyCursor[2]!=1 || !paintRedo() || selectMap[0]==originalMap) { [] return 4235; }
    // A failed preview must never clear marks used by a later collection.
    [createCanvas,historyConfigure,opacityCommand,historyPreview,historyBytes,opacityState,stackInfo] if (
        createCanvas(1024,1024,1)!=1 || !historyConfigure(50,8) || !opacityCommand(1) ||
        !opacityCommand(5) || historyPreview(50,1)!=0 || !historyConfigure(50,1) ||
        historyBytes() || opacityState[4]!=1 || !stackInfo[2468]) { [] return 4236; }
    [] return 0;
}

unverified proc budgetDeep() uses [createCanvas,historyConfigure,msg1,classOf,deepBind,layerAdd,layerSelect,layerDelete,historyBytes,deepSource,paintUndo,paintRedo,layerSetOpacity,stackInfo] {
    [createCanvas,historyConfigure,layerAdd] if (createCanvas(131,73,1)!=1 || !historyConfigure(1,1) ||
        !layerAdd()) { [] return 4240; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",131*73*8);
    [deepBind,data] if (!deepBind(data,0,100,100,100)) { [] return 4241; }
    [layerSelect] layerSelect(0);
    [layerDelete,historyBytes,paintUndo,deepSource,stackInfo,paintRedo] if (!layerDelete() ||
        historyBytes()!=65536+131*73*8 || !paintUndo() || !deepSource[0] ||
        stackInfo[1202]!=1 || historyBytes()!=65536 || !paintRedo() || !deepSource[0]) { [] return 4242; }
    [layerSetOpacity,historyBytes,deepSource] if (!layerSetOpacity(97) || historyBytes()!=65536 || deepSource[0]) { [] return 4243; }
    [] return 0;
}

unverified proc testHistoryBudget() uses [historySteps,historyMiB,budgetWindow,budgetPixels,budgetMasks,budgetDeep,historyConfigure,createCanvas] {
    [historySteps] var steps = historySteps();
    [historyMiB] var mib = historyMiB();
    [budgetWindow] var code = budgetWindow();
    [code] if (!code) { [budgetPixels] code = budgetPixels(); }
    [code] if (!code) { [budgetMasks] code = budgetMasks(); }
    [code] if (!code) { [budgetDeep] code = budgetDeep(); }
    [code] if (code) { [code] return code; }
    [createCanvas,historyConfigure,steps,mib] return createCanvas(1,1,1)==1 && historyConfigure(steps,mib) ? 0 : 4244;
}
