// Route the same native menu command, pointer capture and toolbar buttons
// as the live window. Read back the raster before and after every phase.
unverified proc warpTestMenu() uses [msg,msg1,host,ns,eventAction,warp] {
    [msg,msg1,host] var menu = msg(msg1(msg(host[0],"mainMenu"),"itemAtIndex:",2),"submenu");
    [menu,msg1] var i = msg1(menu,"indexOfItemWithTag:",420);
    [menu,i] if (!menu || i<0) { [] return 0; }
    [msg1,menu,i] var item = msg1(menu,"itemAtIndex:",i);
    [msg,msg1,item,ns] if (msg(item,"keyEquivalentModifierMask")!=1048576 ||
        !msg1(msg(item,"keyEquivalent"),"isEqualToString:",ns("t"))) { [] return 0; }
    [msg1,menu,i] msg1(menu,"performActionForItemAtIndex:",i);
    [eventAction,warp] if (eventAction(900,580)!=1 || !warp[0]) { [] return 0; }
    // Redo with no redo branch still has to dismiss the handles.
    [msg1,menu] var redoIndex = msg1(menu,"indexOfItemWithTag:",13);
    [msg1,menu,redoIndex] msg1(menu,"performActionForItemAtIndex:",redoIndex);
    [eventAction,warp] if (eventAction(900,580)!=1 || warp[0]) { [] return 0; }
    [msg1,menu,i] msg1(menu,"performActionForItemAtIndex:",i);
    [eventAction,warp] return eventAction(900,580)==1 && warp[0];
}

unverified proc warpClickButton(id) uses [workspacePointer,warpControlX] {
    [workspacePointer,warpControlX,id] return workspacePointer(1,0,warpControlX(900,id)+7,26,900,580,256);
}
unverified proc warpAt(ptr,x,y) uses [load32,rasterOffset] {
    [ptr,load32,x,y,rasterOffset] return ptr ? load32(ptr,rasterOffset(x,y)) : 0;
}

unverified proc warpPlaneTest(visible) uses [createCanvas,controlResize,warpBegin,shapeDraw,paintSaved,paintDirty,warpTestMenu,warp,warpPoint,workspacePointer,state,warpAt,warpPreview,historyCursor,layerPointer,warpClickButton,warpKey,warpIsIdentity,paintUndo,paintRedo,menuCommand,warpApply,warpParameters,warpJob,layerToggleLock,layerToggle,stackInfo,warpRelease,dimension,host,present,abiCall,symbol,docBytes,memAlloc,memFree,copyMem] {
    [createCanvas,controlResize,warpBegin,shapeDraw,paintSaved] if (createCanvas(192,128,1)!=1 ||
        !controlResize(900,580) || warpBegin() || !shapeDraw(8,14,11,63,40,0,16711680,100) || !paintSaved()) { [] return 2150; }
    [layerToggleLock,warpBegin,layerToggle] if (!layerToggleLock(0) || warpBegin() || !layerToggleLock(0) ||
        !layerToggle(0) || warpBegin() || !layerToggle(0)) { [] return 2151; }
    [state] state[19] = 1;
    [warpBegin] if (warpBegin()) { [] return 2152; }
    [state] state[19] = 0;
    [stackInfo] stackInfo[1202] = 1;
    [warpBegin] if (warpBegin()) { [] return 2153; }
    [stackInfo] stackInfo[1202] = 0;
    [paintSaved,warpTestMenu,warp] if (!paintSaved() || !warpTestMenu() || warp[1]!=14 || warp[2]!=11 ||
        warp[3]!=50 || warp[4]!=30) { [] return 2154; }
    [historyCursor] var next = historyCursor[0];
    [warpPoint] var x = warpPoint(1,0);
    [warpPoint] var y = warpPoint(1,1);
    [state] var z = state[4];
    [workspacePointer,x,y,warp,z] if (!workspacePointer(1,0,x,y,900,580,127) || warp[13]!=1 ||
        !workspacePointer(6,0,x+z,y,900,580,180) || warp[5]!=278) { [] return 2155; }
    [warpPreview] var image = warpPreview();
    [image,warpAt,state,layerPointer,paintDirty,next,historyCursor] if (!image || warpAt(image,24,18) ||
        warpAt(image,124,18)!=4294901760 || warpAt(state[9],124,18) ||
        warpAt(layerPointer(0),24,18)!=4294901760 || paintDirty() || historyCursor[0]!=next) { [] return 2156; }
    [visible] if (visible) {
        [dimension,host] var scale = dimension(host[1],"backingScaleFactor",0);
        [present,scale] if (!present(900,580,scale,1)) { [] return 2157; }
    }
    [workspacePointer,x,y,z,warp,warpClickButton,warpIsIdentity] if (!workspacePointer(2,0,x+z,y,900,580,256) ||
        warp[13] || !warpClickButton(6) || !warp[11] || !warpClickButton(7) || !warp[12] ||
        !warpClickButton(5) || warp[10] || !warpClickButton(4) || !warpIsIdentity()) { [] return 2158; }
    [warpKey,warp,warpJob,paintDirty,next,historyCursor] if (!warpKey(124,131072,0,900,580) ||
        warp[5]!=98 || !warpKey(53,0,0,900,580) || warp[0] || warpJob[5] || paintDirty() ||
        historyCursor[0]!=next) { [] return 2159; }
    [warpBegin,warpApply,paintDirty,historyCursor,next] if (!warpBegin() || !warpApply() ||
        paintDirty() || historyCursor[0]!=next) { [] return 2160; }
    [warpBegin,warpParameters,warpIsIdentity] if (!warpBegin() || warpParameters(501,10,0,90,70) ||
        warpParameters(30,10,361,90,70) || warpParameters(30,10,0,32769,70) || !warpIsIdentity() ||
        !warpParameters(47,33,329,190,111)) { [] return 2161; }
    [warpKey] warpKey(49,0,0,900,580);
    [workspacePointer,x,y] workspacePointer(1,0,x,y,900,580,256);
    [warpJob,warp,warpRelease] if (!warpJob[25] || warp[13] || !warpRelease()) { [] return 2162; }
    [warpPreview] image = warpPreview();
    [memAlloc,docBytes] var check = memAlloc(docBytes());
    [check,image] if (!check || !image) { [] return 2163; }
    [copyMem,check,image,docBytes] copyMem(check,image,docBytes());
    [warpClickButton,warp,paintDirty,historyCursor,next,abiCall,symbol,check,state,docBytes] if (!warpClickButton(2) ||
        warp[0] || !paintDirty() || historyCursor[0]!=(next+1)%100 ||
        abiCall(symbol("memcmp"),check,state[9],docBytes(),0,0,0,0)) { [] return 2164; }
    [paintUndo,paintDirty,warpAt,state,paintRedo,check,docBytes,symbol,abiCall] if (!paintUndo() || paintDirty() ||
        warpAt(state[9],24,18)!=4294901760 || !paintRedo() ||
        abiCall(symbol("memcmp"),check,state[9],docBytes(),0,0,0,0)) { [] return 2165; }
    [memFree,check] memFree(check);
    [menuCommand,warp] if (menuCommand(420,900,580)!=1 || !warp[0] || !menuCommand(83,900,580) ||
        !warp[11] || !menuCommand(12,900,580) || warp[0]) { [] return 2166; }
    [] return 0;
}

unverified proc warpSelectionTest() uses [createCanvas,selectEllipse,shapeDraw,selectFeather,selectionWeight,selectMap,paintSaved,historyCursor,warpBegin,warpNudge,warpPreview,warpKey,warp,paintUndo,paintRedo,paintDirty,canvasTransform,docWidth,docHeight,layerAdd,movedSelection,selectBox,warpApply,selectUndo,selection,warpCancel,warpCurrent,warpJob,layerSelect] {
    [createCanvas,shapeDraw,selectEllipse,selectFeather,paintSaved] if (createCanvas(94,77,1)!=1 ||
        !shapeDraw(8,0,0,93,76,0,3368601,91) || !selectEllipse(20,17,48,51) || !selectFeather(4) ||
        !paintSaved()) { [] return 2170; }
    [selectMap] var old = selectMap[0];
    [selectionWeight] var a = selectionWeight(20,34);
    [historyCursor] var slot = historyCursor[0];
    [old,a,warpBegin,warpNudge,warpPreview,selectMap,paintDirty] if (!old || !a || a>=255 ||
        !warpBegin() || !warpNudge(1,17) || !warpPreview() || selectMap[0]!=old || paintDirty()) { [] return 2171; }
    [warpKey,warp,movedSelection,slot,old,selectionWeight,a,paintDirty] if (!warpKey(36,0,0,900,580) ||
        warp[0] || movedSelection[slot*8+7]!=old || selectionWeight(37,34)!=a ||
        selectionWeight(20,34) || !paintDirty()) { [] return 2172; }
    [selectMap] var moved = selectMap[0];
    [moved,old,paintUndo,paintDirty,selectMap,selectionWeight,a,paintRedo] if (!moved || moved==old || !paintUndo() ||
        paintDirty() || selectMap[0]!=old || selectionWeight(20,34)!=a || !paintRedo() ||
        selectMap[0]!=moved || selectionWeight(37,34)!=a) { [] return 2173; }
    [canvasTransform,docWidth,paintUndo,docHeight,selectMap,moved,old,paintRedo] if (!canvasTransform(3) ||
        docWidth()!=77 || !paintUndo() || docHeight()!=77 || selectMap[0]!=moved ||
        !paintUndo() || selectMap[0]!=old || !paintRedo() || selectMap[0]!=moved || !paintRedo() ||
        docHeight()!=94 || !paintUndo() || !paintUndo() || selectMap[0]!=old) { [] return 2174; }
    [layerAdd,movedSelection,slot,paintRedo] if (!layerAdd() || movedSelection[8*slot] || movedSelection[8*slot+7] ||
        paintRedo()) { [] return 2175; }
    // Empty paint can still have a selection. Only move the marquee.
    [paintSaved,selectBox,warpBegin,warpNudge,warpApply,selection,paintDirty,selectUndo] if (!paintSaved() ||
        !selectBox(4,6,11,13) || !warpBegin() || !warpNudge(1,11) || !warpApply() || selection[1]!=15 ||
        paintDirty() || !selectUndo() || selection[1]!=4) { [] return 2176; }
    // A stale staging buffer must never be committed to a different plane.
    [warpBegin,warpNudge,warpPreview,layerSelect,warpCurrent,warpApply,warpCancel,warpJob] if (!warpBegin() ||
        !warpNudge(1,7) || !warpPreview() || !layerSelect(0) || warpCurrent() ||
        warpApply() || !warpCancel() || warpJob[7]) { [] return 2177; }
    [warpBegin,warpNudge,warpApply,selection,paintUndo] if (!warpBegin() || !warpNudge(1,300) ||
        !warpApply() || selection[0] || !paintUndo() || !selection[0] || selection[1]!=4) { [] return 2178; }
    [] return 0;
}

unverified proc warpFieldTest() uses [warpNumber,ns,warpDistance] {
    [warpNumber,ns] if (warpNumber(ns(""),0)!=100000 || warpNumber(ns("-"),1)!=100000 ||
        warpNumber(ns("40960"),0)!=40960 || warpNumber(ns("12.5"),0)!=100000 ||
        warpNumber(ns("2.8"),1)!=100000 || warpNumber(ns("-1.5"),1)!= -3 ||
        warpNumber(ns("4e2"),0)!=100000 || warpNumber(ns("16384.0"),1)!=32768) { [] return 2190; }
    [] var i = -32768;
    [i] while (i<=32768) {
        [warpNumber,ns,warpDistance,i] if (warpNumber(ns(warpDistance(i)),1)!=i) { [] return 2191; }
        [i] i = i+191;
    }
    [] return 0;
}

unverified proc warpRun(visible) uses [cocoaInit,msg,classOf,host,createWindow,installMenu,graphicsInit,paintInit,controlInit,testWarpGeometry,testWarpOverlay,testWarpPixels,warpPlaneTest,warpSelectionTest,warpFieldTest,warpBlackEdge,testWarpMasks,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [visible] if (visible) {
        [createWindow] if (!createWindow(900,580)) { [] return 2; }
    } else {
        [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
        [installMenu] if (!installMenu()) { [] return 3; }
    }
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 4; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [testWarpGeometry] var result = testWarpGeometry();
    [result] if (!result) { [testWarpOverlay] result = testWarpOverlay(); }
    [result] if (!result) { [testWarpPixels] result = testWarpPixels(); }
    [result] if (!result) { [warpFieldTest] result = warpFieldTest(); }
    [result] if (!result) { [warpPlaneTest,visible] result = warpPlaneTest(visible); }
    [result] if (!result) { [warpSelectionTest] result = warpSelectionTest(); }
    [result] if (!result) { [warpBlackEdge] result = warpBlackEdge(); }
    [result] if (!result) { [testWarpMasks] result = testWarpMasks(); }
    [visible] if (visible) { [msg,host] msg(host[1],"close"); }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("Free Transform failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("Free Transform handles, sampling, preview, history, selection, masks and onion skin OK\n"); }
    [result] return result;
}
unverified proc testWarp() uses [warpRun] { [warpRun] return warpRun(0); }
unverified proc smokeWarp() uses [warpRun] { [warpRun] return warpRun(1); }

// Transformed mask edges share the raster's fractional sampling support.
// Fully hidden pixels must never bleed through when the box straddles
// the canvas boundary, even for a partly covered destination pixel.
unverified proc warpBlackEdge() uses [createCanvas,bucket,opacityCommand,opacityExit,warpBegin,warpParameters,warpPreview,warpApply,paintUndo,paintRedo,load32,layerPointer,paper,stackInfo] {
    [createCanvas,bucket,opacityCommand,opacityExit,warpBegin,warpParameters] if (createCanvas(21,13,1)!=1 ||
        !bucket(0,0,16711680,100) || !opacityCommand(1) || !opacityExit() || !warpBegin() ||
        !warpParameters(21,13,0,22,13)) { [] return 2192; }
    [warpPreview] var image = warpPreview();
    [image,load32,warpApply,layerPointer,stackInfo,paintUndo,paintRedo,paper] if (!image || load32(image,0) ||
        !warpApply() || load32(layerPointer(0),0)/16777216!=128 || load32(stackInfo[2468],0)%256 ||
        !paintUndo() || !paintRedo() || load32(paper[0],0)) { [] return 2193; }
    [warpBegin,warpParameters] if (!warpBegin() || !warpParameters(13,13,31,21,13)) { [] return 2194; }
    [warpPreview] image = warpPreview();
    [] var i = 0;
    [i] while (i<273) {
        [image,load32,i] if (!image || load32(image,4*i)) { [] return 2195; }
        [i] i = i+1;
    }
    [warpApply] return warpApply() ? 0 : 2196;
}
