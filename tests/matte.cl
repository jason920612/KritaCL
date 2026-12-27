// Compare the rendered paper against the order measured on the native
// Krita RGBA8 layer. Both the live and packed tile paths are exercised.
unverified proc matteSample(x,mode) uses [] {
    [x] var alpha = (203*x+127)/255;
    [mode] if (mode==1 || mode==3) { [x] alpha = (101*x+127)/255; }
    [mode] if (mode==2) { [alpha] alpha = (alpha*127+127)/255; }
    [mode] if (mode>=3) { [alpha] alpha = (alpha*190+127)/255; [alpha] alpha = (alpha*181+127)/255; }
    [alpha] return alpha;
}
unverified proc matteScan(mode) uses [matteSample,load32,paper,put,num] {
    [] var x = 0;
    [x] while (x<256) {
        [matteSample,x,mode] var expected = matteSample(x,mode);
        [load32,paper,x] var actual = load32(paper[0],4*x);
        [actual,expected] if (actual!=expected*16842752) {
            [put] put("Scanline ");
            [num,mode] num(mode);
            [num,x] num(x);
            [num,expected] num(expected);
            [num,actual] num(actual/16777216);
            [put] put("\n");
            [] return 0;
        }
        [x] x = x+1;
    }
    [] return 1;
}
unverified proc matteFixture(owner,v,title) uses [docBytes,memAlloc,maskByte,applyMask,matteAction,resetSelection,docWidth] {
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var ptr = memAlloc(n+4);
    [ptr] if (!ptr) { [] return 0; }
    [] var j = 0;
    [docWidth] var width = docWidth();
    [j,n] while (j<n) {
        [maskByte,ptr,j,v,width] maskByte(ptr,j,v>=0 ? v : j%width%256);
        [j] j = j+1;
    }
    [applyMask,ptr] if (!applyMask(ptr,0)) { [] return 0; }
    [matteAction,owner,title] var ok = matteAction(owner,-1,2,title);
    [resetSelection] resetSelection();
    [ok] return ok;
}
unverified proc checkMatteStack() uses [createCanvas,setBrushStyle,layerSlot,editBegin,store32,planeAt,docTiles,putSlotTag,markStack,editCommit,matteFixture,ns,matteScan,matteAction,matteActive,msg1,matteTitle,paintUndo,paintRedo,folderCreate,matteCount,mattePixels,matteEditOwner,paintDown,load32,paper,paintUp,layerPointer,opacityCommand,opacityEditing,layerDuplicate,matteList,layerFlatten,matteAdvanced] {
    [createCanvas,setBrushStyle] if (createCanvas(256,64,1)!=1 || !setBrushStyle(0)) { [] return 1; }
    [layerSlot] var p = layerSlot(0);
    [editBegin,p] editBegin(p);
    [] var i = 0;
    [i] while (i<16384) {
        [store32,planeAt,p,i] store32(planeAt(p),4*i,203*16842752);
        [i] i = i+1;
    }
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [putSlotTag,p,i] putSlotTag(p,i,1);
        [i] i = i+1;
    }
    [markStack] markStack();
    [editCommit,matteFixture,p,ns,matteScan] if (!editCommit(1) || !matteFixture(p,-1,ns("Ramp")) || !matteScan(0)) { [] return 2; }
    [matteFixture,p,ns,matteScan,matteAction] if (!matteFixture(p,127,ns("灰")) || !matteScan(2) || !matteAction(p,1,7,0) || !matteScan(1)) { [] return 3; }
    [matteActive,p,msg1,matteTitle,ns,paintUndo,matteScan,paintRedo] if (matteActive(p) || !msg1(matteTitle(p,0),"isEqualToString:",ns("灰")) ||
        !paintUndo() || !matteScan(2) || !paintRedo() || !matteScan(1)) { [] return 4; }
    [folderCreate,matteFixture,ns,matteScan] if (folderCreate()!=1 || folderCreate()!=2 || !matteFixture(-2,190,ns("Inner")) ||
        !matteFixture(-1,181,ns("Outer")) || !matteScan(3)) { [] return 5; }
    [matteAction,p,matteScan,paintUndo,paintRedo] if (!matteAction(p,0,4,0) || !matteScan(4) || !paintUndo() || !matteScan(3) ||
        !paintRedo() || !matteScan(4) || !paintUndo() || !matteScan(3)) { [] return 6; }
    [matteAction,ns,matteCount,mattePixels,matteEditOwner] if (!matteAction(-2,0,5,ns("Duplicate")) || matteCount(-2)!=2 ||
        mattePixels(-2,0)!=mattePixels(-2,1) || !matteAction(-2,1,10,0) || matteEditOwner()!= -2) { [] return 7; }
    [paintDown,load32,paper,paintUp,mattePixels,layerPointer] if (!paintDown(125,0,3,0,100,0) || load32(paper[0],500) || !paintUp() ||
        load32(mattePixels(-2,0),125)%256!=190 || load32(mattePixels(-2,1),125)%256 ||
        load32(layerPointer(0),500)!=203*16842752) { [] return 8; }
    [paintUndo,mattePixels,paintRedo,opacityCommand,opacityEditing,matteAction,matteScan] if (!paintUndo() || mattePixels(-2,0)!=mattePixels(-2,1) || !paintRedo() ||
        !opacityCommand(3) || opacityEditing() || !matteAction(-2,1,8,0) || !matteScan(3)) { [] return 9; }
    [matteAction,p,paintDown,paintUp,load32,paper,paintUndo,matteScan,opacityCommand] if (!matteAction(p,1,10,0) || !paintDown(125,0,3,0,100,0) || !paintUp() || load32(paper[0],500) ||
        !paintUndo() || !matteScan(3) || !opacityCommand(3)) { [] return 10; }
    [matteAction,p,ns,paintUndo,msg1,matteTitle,paintRedo] if (!matteAction(p,1,3,ns("選區 & 遮罩")) || matteAction(p,1,3,ns("")) ||
        !paintUndo() || !msg1(matteTitle(p,1),"isEqualToString:",ns("Ramp")) || !paintRedo()) { [] return 11; }
    [layerDuplicate,matteList,p,layerSlot,opacityCommand,paintUndo,matteScan] if (!layerDuplicate() || matteList(p)!=matteList(layerSlot(1)) || !opacityCommand(5) ||
        matteList(p)==matteList(layerSlot(1)) || !paintUndo() || !paintUndo() || !matteScan(3)) { [] return 12; }
    [layerFlatten,matteAdvanced,paintUndo,matteScan] if (!layerFlatten() || matteAdvanced() || !paintUndo() || !matteScan(3) || !matteAdvanced()) { [] return 13; }
    [] return 0;
}
unverified proc testMatte() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,checkMatteStack,put,num,checkMattePanel,checkMatteGeometry,checkMatteLifetime,checkMatteProjection,checkMatteBounds,checkMatteFilterMask,checkMatteTransformMask,checkMatteOutput,checkMatteLive,checkMatteCanvasGuard,checkMatteClipboard,testMatteGeometry,checkTintMask,checkTintOutput,checkTintPanel] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkMatteStack] var status = checkMatteStack();
    [status] if (!status) { [checkMatteBounds] status = checkMatteBounds(); }
    [status] if (!status) { [checkMatteProjection] status = checkMatteProjection(); }
    [status] if (!status) { [checkMatteGeometry] status = checkMatteGeometry(); }
    [status] if (!status) { [checkMatteLifetime] status = checkMatteLifetime(); }
    [status] if (!status) { [checkMatteFilterMask] status = checkMatteFilterMask(); }
    [status] if (!status) { [checkMatteTransformMask] status = checkMatteTransformMask(); }
    [status] if (!status) { [testMatteGeometry] status = testMatteGeometry(); }
    [status] if (!status) { [checkMatteCanvasGuard] status = checkMatteCanvasGuard(); }
    [status] if (!status) { [checkMatteClipboard] status = checkMatteClipboard(); }
    [status] if (!status) { [checkMatteLive] status = checkMatteLive(); }
    [status] if (!status) { [checkMatteOutput] status = checkMatteOutput(); }
    [status] if (!status) { [checkTintMask] status = checkTintMask(); }
    [status] if (!status) { [checkTintOutput] status = checkTintOutput(); }
    [status] if (!status) { [checkTintPanel] status = checkTintPanel(); }
    [status] if (!status) { [checkMattePanel] status = checkMattePanel(); }
    [status] if (!status) { [put] put("Ordered RGBA8, nested masks, painting, duplication and history OK\n"); }
    else { [put] put("Mask stack failure "); [num,status] num(status); [put] put("\n"); }
    [msg,pool] msg(pool,"drain");
    [status] return status;
}

unverified proc matteValue(owner,i,x,y) uses [mattePixels,load32,docWidth] {
    [mattePixels,owner,i] var ptr = mattePixels(owner,i);
    [ptr,load32,x,y,docWidth] return ptr ? load32(ptr,x+y*docWidth())%256 : -1;
}
unverified proc checkMatteGeometry() uses [createCanvas,bucket,folderCreate,matteFixture,ns,matteAction,layerSlot,slotMap,warpBegin,warpJob,warp,warpPreview,load32,matteValue,warpApply,paintUndo,paintRedo,opacityExit,warpCancel,matteEnabled,canvasChange,canvasTransform,docWidth,selectionWeight,deselect,selectBox,selectFeather,matteCount,num] {
    [createCanvas,bucket,folderCreate,matteFixture,ns,matteAction] if (!createCanvas(97,39,1) || !bucket(0,0,16711680,100) || folderCreate()!=1 ||
        !matteFixture(-1,-1,ns("Nested")) || !matteAction(-1,0,10,0)) { [] return 30; }
    [layerSlot] var p = layerSlot(0);
    // The current layer has no attached map. A mask-only warp must
    // use the group as its owner and never adopt into this layer.
    [slotMap,p,warpBegin,warpJob] if (slotMap(p) || !warpBegin() || warpJob[4]!=2) { [] return 31; }
    [warp] warp[5] = warp[5]+14;
    [warpPreview] var preview = warpPreview();
    [preview,load32,matteValue,warpApply,slotMap,p] if (!preview || load32(preview,4*50)/16777216!=43 || matteValue(-1,0,50,0)!=50 ||
        !warpApply() || matteValue(-1,0,50,0)!=43 || slotMap(p)) { [] return 32; }
    [paintUndo,matteValue,paintRedo,opacityExit] if (!paintUndo() || matteValue(-1,0,50,0)!=50 || !paintRedo() || !opacityExit()) { [] return 33; }
    [matteFixture,p,ns,matteAction,warpBegin,warpJob] if (!matteFixture(p,-1,ns("Bottom")) || !matteAction(p,0,4,0) ||
        !matteFixture(p,203,ns("Top")) || !warpBegin() || warpJob[4]!=1) { [] return 34; }
    [warp] warp[5] = warp[5]+8;
    [warpPreview,warpCancel,matteValue,p,warpBegin] if (!warpPreview() || !warpCancel() || matteValue(p,0,20,0)!=20 || !warpBegin()) { [] return 35; }
    [warp] warp[5] = warp[5]+8;
    [warpApply,matteValue,p,matteEnabled,paintUndo] if (!warpApply() || matteValue(p,0,20,0)!=16 || matteValue(p,0,0,0)!=255 ||
        matteEnabled(p,0) || matteValue(p,1,1,0)!=255 || matteValue(p,1,20,0)!=203 ||
        !paintUndo() || matteValue(p,0,20,0)!=20) { [] return 36; }
    [matteFixture,ns,canvasChange] if (!matteFixture(-1000000,-1,ns("Alpha")) || !canvasChange(99,41,0,8193*16384+8193)) { [] return 37; }
    [matteValue,p,paintUndo,paintRedo] if (matteValue(p,0,0,0)!=255 || matteValue(-1,0,0,0)!=255 || matteValue(-1000000,0,0,0)!=0 ||
        matteValue(p,0,51,1)!=50 || matteValue(-1,0,51,1)!=43 || matteValue(-1000000,0,51,1)!=50 ||
        !paintUndo() || matteValue(-1,0,50,0)!=43 || !paintRedo()) { [] return 38; }
    [canvasTransform,docWidth,paintUndo,canvasChange,matteValue,p] if (!canvasTransform(3) || docWidth()!=41 || !paintUndo() || !paintUndo() ||
        !canvasChange(194,78,1,0) || matteValue(p,0,100,1)!=50 || !paintUndo()) { [] return 39; }
    [matteAction] if (!matteAction(-1000000,0,9,0)) { [] return 401; }
    [selectionWeight] if (selectionWeight(50,2)!=50) { [num,selectionWeight] num(selectionWeight(50,2)); [] return 402; }
    [deselect,selectBox] if (!deselect() || !selectBox(10,10,58,30)) { [] return 403; }
    [selectFeather] if (!selectFeather(4)) { [] return 404; }
    [matteAction,ns] if (!matteAction(-1000000,0,2,ns("Feather"))) { [] return 405; }
    [selectionWeight] var old = selectionWeight(10,10);
    [old,deselect,matteAction,selectionWeight,matteCount,paintUndo] if (!old || old==255 || !deselect() || !matteAction(-1000000,1,9,0) ||
        selectionWeight(10,10)!=old || !deselect() || !matteAction(-1000000,1,8,0) ||
        matteCount(-1000000)!=1 || !paintUndo() || matteCount(-1000000)!=2) { [] return 41; }
    [] return 0;
}
unverified proc checkMatteLifetime() uses [createCanvas,matteState,opacityCommand,opacityExit,matteAction,ns,paintUndo,matteList,slotMap,paintRedo,historyConfigure,matteValue,opacityState,historyCursor,matteAdvanced] {
    [createCanvas,matteState,opacityCommand,opacityExit,matteAction,ns,paintUndo,matteList,slotMap,paintRedo] if (!createCanvas(48,48,1) || matteState[4] || matteState[0] || !opacityCommand(0) ||
        !opacityExit() || !matteAction(0,0,3,ns("Legacy")) || !paintUndo() ||
        matteList(0) || !slotMap(0) || !paintRedo() || !matteList(0)) { [] return 50; }
    [opacityCommand,matteList,slotMap,paintUndo] if (!opacityCommand(7) || matteList(0) || slotMap(0) || !paintUndo() || !slotMap(0)) { [] return 51; }
    [historyConfigure] if (!historyConfigure(100,128)) { [] return 52; }
    [] var i = 0;
    [i] while (i<124) {
        [opacityCommand,matteValue,i] if (!opacityCommand(5) || matteValue(0,0,0,0)!=255*(i%2)) { [] return 53; }
        [i] i = i+1;
    }
    [matteState,opacityState,historyCursor] if (matteState[4]!=101 || opacityState[4] || historyCursor[1]!=100) { [] return 54; }
    [] i = 0;
    [i] while (i<100) {
        [paintUndo,matteValue,i] if (!paintUndo() || matteValue(0,0,0,0)!=255*(i%2)) { [] return 55; }
        [i] i = i+1;
    }
    [matteAction,ns,matteState,paintRedo,historyConfigure,matteAdvanced,createCanvas] if (!matteAction(0,0,5,ns("Branch")) || matteState[4]!=2 || paintRedo() ||
        !historyConfigure(12,480) || !matteAction(0,1,8,0) || !matteAction(0,0,8,0) ||
        matteAdvanced() || !createCanvas(3,3,1) || matteState[4]) { [] return 56; }
    [] return 0;
}

unverified proc checkMatteProjection() uses [createCanvas,bucket,folderCreate,matteFixture,ns,memAlloc,docBytes,composeCel,blankPlanes,load32,deepComposite,memFree,layerAdd,layerToggle,matteAction,paintDown,paintUp,matteValue,paintUndo,opacityExit,canvasTransform,mattePixels,matteEnabled,msg1,matteTitle] {
    [createCanvas,bucket,folderCreate,matteFixture,ns] if (!createCanvas(129,77,1) || !bucket(0,0,16711680,100) || !folderCreate() ||
        !matteFixture(-1,127,ns("Light")) || !matteFixture(0,-1,ns("Gradient"))) { [] return 60; }
    [memAlloc,docBytes] var dst = memAlloc(docBytes()*2);
    [dst,composeCel,blankPlanes,load32] if (!dst || !composeCel(0,dst,blankPlanes[0]) || load32(dst,4*128)/16777216!=64) { [] return 61; }
    [deepComposite,dst] if (!deepComposite(dst,0)) { [] return 62; }
    [] var i = 0;
    [i] while (i<129*77) {
        [i] var expected = (257*(i%129)*127+127)/255;
        [load32,dst,i,expected] if (load32(dst,i*8+4)/65536!=expected) { [] return 63; }
        [i] i = i+1;
    }
    [memFree,dst] memFree(dst);
    [layerAdd,layerToggle,matteAction,paintDown,paintUp,matteValue,paintUndo,opacityExit] if (!layerAdd() || !layerToggle(1) || !matteAction(-1,0,10,0) ||
        !paintDown(128,0,4,0,100,0) || !paintUp() || matteValue(-1,0,128,0) ||
        !paintUndo() || matteValue(-1,0,128,0)!=127 || !opacityExit()) { [] return 64; }
    [matteAction,ns,canvasTransform,mattePixels,matteEnabled,msg1,matteTitle] if (!matteAction(-1,0,5,ns("Linked copy")) || !matteAction(-1,1,4,0) ||
        !canvasTransform(3) || mattePixels(-1,0)!=mattePixels(-1,1) ||
        !matteEnabled(-1,0) || matteEnabled(-1,1) ||
        !msg1(matteTitle(-1,1),"isEqualToString:",ns("Linked copy"))) { [] return 65; }
    [] return 0;
}

unverified proc checkMatteBounds() uses [createCanvas,editBegin,store32,planeAt,putSlotTag,markStack,editCommit,layerSetOpacity,matteFixture,ns,load32,paper,matteAction,renderMaskMap,paintUndo,matteFits,canvasValid,docWidth] {
    [createCanvas] if (!createCanvas(32,32,1)) { [] return 71; }
    [editBegin] editBegin(0);
    [store32,planeAt] store32(planeAt(0),0,204*16842752);
    [putSlotTag] putSlotTag(0,0,1);
    [markStack] markStack();
    [editCommit,layerSetOpacity,matteFixture,ns] if (!editCommit(1) || !layerSetOpacity(80) || !matteFixture(0,127,ns("Legacy"))) { [] return 72; }
    [load32,paper] var priorPixel = load32(paper[0],0);
    [priorPixel,matteAction,ns,load32,paper,renderMaskMap,paintUndo] if (priorPixel/16777216!=81 || !matteAction(0,0,5,ns("Off")) ||
        !matteAction(0,1,4,0) || load32(paper[0],0)!=priorPixel ||
        !matteAction(0,1,7,0) || load32(paper[0],0)!=priorPixel ||
        !matteAction(0,1,4,0) || renderMaskMap(0) || !paintUndo() ||
        load32(paper[0],0)!=priorPixel) { [] return 73; }
    [matteFixture,ns] if (!matteFixture(-1000000,64,ns("Soft"))) { [] return 74; }
    [] var i = 3;
    [i] while (i<20) {
        [matteAction,ns] if (!matteAction(-1000000,0,5,ns("Shared"))) { [] return 75; }
        [i] i = i+1;
    }
    [matteFits,matteAction,ns,canvasValid,docWidth,paintUndo] if (!matteFits(7680,4320,0) || matteFits(7680,4320,1) ||
        !matteAction(-1000000,0,5,ns("Too many at 8K")) || canvasValid(7680,4320,1,0) ||
        docWidth()!=32 || !paintUndo() || !matteFits(7680,4320,0)) { [] return 76; }
    [] return 0;
}


unverified proc checkMatteFilterMask() uses [createCanvas,bucket,memAlloc,store64,matteEffectCommit,ns,load32,paper,layerRead,paintUndo,paintRedo,matteAction,paintDown,paintUp,opacityExit,memFree,put,docBytes,deepComposite] {
    [createCanvas,bucket] if (!createCanvas(80,32,1) || !bucket(0,0,16711680,100)) { [] return 81; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 82; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,2);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,spec,ns,load32,paper,layerRead,paintUndo,paintRedo] if (!matteEffectCommit(0,-1,spec,ns("Invert"),1) ||
        load32(paper[0],0)!=4278255615 || load32(layerRead(0),0)!=4294901760 ||
        !paintUndo() || load32(paper[0],0)!=4294901760 || !paintRedo() ||
        load32(paper[0],0)!=4278255615) { [] return 83; }
    [store64,spec] store64(spec+80,50);
    [matteEffectCommit,spec,load32,paper,paintUndo] if (!matteEffectCommit(0,0,spec,0,0) || load32(paper[0],0)!=4286611584 ||
        !paintUndo() || load32(paper[0],0)!=4278255615) { [] return 84; }
    [matteAction,paintDown,paintUp,opacityExit,load32,paper] if (!matteAction(0,0,10,0) || !paintDown(5,6,3,0,100,0) || !paintUp() ||
        !opacityExit() || load32(paper[0],(6*80+5)*4)!=4294901760 ||
        load32(paper[0],(6*80+55)*4)!=4278255615) { [] return 85; }
    [matteAction,load32,paper,bucket,layerRead] if (!matteAction(0,0,4,0) || load32(paper[0],0)!=4294901760 ||
        !bucket(0,0,65280,100) || !matteAction(0,0,4,0) ||
        load32(paper[0],0)!=4294902015 || load32(layerRead(0),0)!=4278255360) { [] return 86; }
    [memAlloc,docBytes] var dst = memAlloc(docBytes()*2);
    [dst,deepComposite,load32] if (!dst || !deepComposite(dst,0) || load32(dst,0)!=65535 || load32(dst,4)!=4294967295 ||
        load32(dst,(6*80+5)*8)!=4294901760 || load32(dst,(6*80+5)*8+4)!=4294901760) { [] return 88; }
    [memFree,dst] memFree(dst);
    [store64,spec] store64(spec+80,101);
    [matteEffectCommit,spec,load32,paper] if (matteEffectCommit(0,0,spec,0,0) || load32(paper[0],0)!=4294902015) { [] return 87; }
    [memFree,spec] memFree(spec);
    [put] put("Live filter mask, grayscale edits, source repaint and undo OK\n");
    [] return 0;
}


unverified proc checkMatteTransformMask() uses [createCanvas,paintDown,paintUp,memAlloc,store64,matteEffectCommit,ns,load32,paper,layerRead,paintUndo,folderCreate,matteAction,memFree,put,msg1,classOf,saveORA,loadORA,matteCount,layerSlot,kraMaskDevices,matteRepaint,msg,msg2] {
    [createCanvas,paintDown,paintUp] if (!createCanvas(160,64,1) || !paintDown(8,20,3,16711680,100,0) || !paintUp()) { [] return 90; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 91; }
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,100);
    [store64,spec] store64(spec+24,100);
    [store64,spec] store64(spec+32,100);
    [] var pos = (20*160+8)*4;
    [matteEffectCommit,spec,ns,load32,paper,pos,layerRead] if (!matteEffectCommit(0,-1,spec,ns("Move"),1) || load32(paper[0],pos) ||
        load32(paper[0],pos+400)!=4294901760 || load32(layerRead(0),pos)!=4294901760) { [] return 92; }
    [store64,spec] store64(spec+8,75);
    [matteEffectCommit,spec,load32,paper,pos,paintUndo,folderCreate] if (!matteEffectCommit(0,0,spec,0,0) || load32(paper[0],pos+400) ||
        load32(paper[0],pos+300)!=4294901760 || !paintUndo() || !folderCreate()) { [] return 93; }
    [paintDown,paintUp,load32,paper,pos,layerRead,matteRepaint] if (!paintDown(8,20,3,65280,100,0) || !matteRepaint(0) || load32(paper[0],pos+400)!=4278255360 || !paintUp() ||
        load32(paper[0],pos+400)!=4278255360 || load32(layerRead(0),pos)!=4278255360) { [] return 94; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,2);
    [store64,spec] store64(spec+24,0);
    [store64,spec] store64(spec+32,0);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,spec,ns,load32,paper,pos,matteAction] if (!matteEffectCommit(0,0,spec,ns("Invert"),1) ||
        load32(paper[0],pos+400)!=4294902015 || !matteAction(0,1,7,0) ||
        load32(paper[0],pos+400)!=4294902015 || !matteAction(0,0,4,0) ||
        !matteAction(0,1,4,0) || load32(paper[0],pos+400) ||
        load32(paper[0],pos)!=4278255360) { [] return 95; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var url = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [matteAction,saveORA,url,createCanvas,loadORA,matteCount,layerSlot,load32,paper,pos,layerRead,kraMaskDevices,ns] if (!matteAction(0,0,4,0) || !matteAction(0,1,4,0) || kraMaskDevices(0,0)!= -2 ||
        matteAction(0,1,5,ns("Duplicate projection")) || !saveORA(url) ||
        !createCanvas(3,3,1) || !loadORA(url) || matteCount(layerSlot(0))!=2 ||
        load32(paper[0],pos+400)!=4294902015 || load32(layerRead(0),pos)!=4278255360 ||
        !matteAction(layerSlot(0),1,4,0) || !matteAction(layerSlot(0),0,4,0) ||
        load32(paper[0],pos+400) || load32(paper[0],pos)!=4278255360) { [] return 96; }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [put] put("Stacked effects reopened with editable original pixels and masks\n");
    [memFree,spec] memFree(spec);
    [put] put("Live transformed paint, cross-tile movement, re-edit, filter order, disable OK\n");
    [] return 0;
}


// Compare in-flight and committed projections against an unconditional
// repaint. A projected brush must invalidate a different tile on undo too.
unverified proc matteLiveParity() uses [memAlloc,docBytes,copyMem,paper,docTiles,layerTile,abiCall,symbol,memFree] {
    [memAlloc,docBytes] var copy = memAlloc(docBytes());
    [copy] if (!copy) { [] return 0; }
    [copyMem,copy,paper,docBytes] copyMem(copy,paper[0],docBytes());
    [docTiles] var i = docTiles();
    [i] while (i) { [i] i = i-1; [layerTile,i] layerTile(i); }
    [abiCall,symbol,copy,paper,docBytes] var same = !abiCall(symbol("memcmp"),copy,paper[0],docBytes(),0,0,0,0);
    [memFree,copy] memFree(copy);
    [same] return same;
}
unverified proc checkMatteLive() uses [createCanvas,bucket,memAlloc,store64,matteEffectCommit,ns,selectEllipse,matteValue,deselect,opacityAvailable,opacityCommand,matteAction,paintDown,matteRepaint,matteLiveParity,paintMove,paintUp,paintUndo,paintRedo,opacityExit,memFree,put,warpBegin,warp,warpPreview,docBytes,copyMem,warpApply,abiCall,symbol,paper] {
    [createCanvas,bucket] if (!createCanvas(288,152,1) || !bucket(0,0,16711680,100)) { [] return 100; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 101; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,2);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,spec,ns,selectEllipse] if (!matteEffectCommit(0,-1,spec,ns("Negative"),1) || !selectEllipse(10,10,100,100)) { [] return 102; }
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,90);
    [store64,spec] store64(spec+16,4);
    [store64,spec] store64(spec+24,105);
    [store64,spec] store64(spec+32,98);
    [store64,spec] store64(spec+40,15);
    [store64,spec] store64(spec+48,8);
    [store64,spec] store64(spec+56,24);
    [store64,spec] store64(spec+64,-12);
    [store64,spec] store64(spec+72,1);
    [store64,spec] store64(spec+80,0);
    [matteEffectCommit,spec,ns,matteValue,deselect,opacityAvailable,opacityCommand,matteAction] if (!matteEffectCommit(0,0,spec,ns("Perspective"),1) || matteValue(0,1,0,0)!=255 ||
        !deselect() || opacityAvailable(3) || opacityCommand(5) || opacityCommand(6) ||
        matteAction(0,1,10,0) || !matteAction(0,0,10,0)) { [] return 103; }
    [paintDown,matteRepaint,matteLiveParity,paintMove,paintUp,paintUndo,paintRedo,opacityExit] if (!paintDown(91,74,7,0,100,0) || !matteRepaint(0) || !matteLiveParity() ||
        !paintMove(134,100) || !matteRepaint(0) || !matteLiveParity() ||
        !paintUp() || !matteLiveParity() || !paintUndo() || !matteLiveParity() ||
        !paintRedo() || !matteLiveParity() || !opacityExit()) { [] return 104; }
    [paintDown,matteRepaint,matteLiveParity,paintUp,paintUndo,paintRedo] if (!paintDown(39,68,8,65280,100,0) || !matteRepaint(0) || !matteLiveParity() ||
        !paintUp() || !matteLiveParity() || !paintUndo() || !matteLiveParity() ||
        !paintRedo() || !matteLiveParity()) { [] return 105; }
    [warpBegin] if (!warpBegin()) { [] return 106; }
    [warp] warp[5] = warp[5]+12;
    [warpPreview] var image = warpPreview();
    [memAlloc,docBytes] var preview = memAlloc(docBytes());
    [image,preview] if (!image || !preview) { [] return 107; }
    [copyMem,preview,image,docBytes] copyMem(preview,image,docBytes());
    [warpApply,abiCall,symbol,preview,paper,docBytes,matteLiveParity,paintUndo,paintRedo] if (!warpApply() || abiCall(symbol("memcmp"),preview,paper[0],docBytes(),0,0,0,0) ||
        !matteLiveParity() || !paintUndo() || !matteLiveParity() ||
        !paintRedo() || !matteLiveParity()) { [] return 108; }
    [memFree,preview] memFree(preview);
    [memFree,spec] memFree(spec);
    [put] put("Live perspective, mask strokes and projected undo match full redraw\n");
    [] return 0;
}

// A crop enclosing the projected red dot excludes its only source pixel.
// The guard applies to the entire document, including hidden layers.
unverified proc checkMatteCanvasGuard() uses [createCanvas,paintDown,paintUp,memAlloc,store64,layerSlot,matteEffectCommit,ns,memFree,layerAdd,selectBox,revision,selectMap,load32,paper,cropCanvas,canvasChange,canvasTransform,selectionWeight,docWidth,docHeight,layerRead,layerToggle,paintUndo,matteAction,paintRedo] {
    [createCanvas,paintDown,paintUp] if (!createCanvas(160,64,1) || !paintDown(8,20,3,16711680,100,0) || !paintUp()) { [] return 110; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 111; }
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,100);
    [store64,spec] store64(spec+24,100);
    [store64,spec] store64(spec+32,100);
    [layerSlot] var p = layerSlot(0);
    [matteEffectCommit,p,spec,ns] var ok = matteEffectCommit(p,-1,spec,ns("Offset"),1);
    [memFree,spec] memFree(spec);
    [ok,layerAdd,selectBox] if (!ok || !layerAdd() || !selectBox(102,15,114,25)) { [] return 112; }
    [revision] var stamp = revision[0];
    [selectMap] var serial = selectMap[1];
    [] var pos = (20*160+8)*4;
    [load32,paper,pos,cropCanvas,canvasChange] if (load32(paper[0],pos+400)!=4294901760 || cropCanvas() ||
        canvasChange(180,84,0,8202*16384+8202) || canvasChange(80,32,1,0) ||
        canvasChange(320,128,2,0)) { [] return 113; }
    [] var op = 3;
    [op] while (op<=7) {
        [canvasTransform,op] if (canvasTransform(op)) { [] return 114; }
        [op] op = op+1;
    }
    [revision,stamp,selectMap,serial,selectionWeight,docWidth,docHeight,load32,layerRead,pos,paper] if (revision[0]!=stamp || selectMap[1]!=serial || !selectionWeight(108,20) ||
        docWidth()!=160 || docHeight()!=64 || load32(layerRead(0),pos)!=4294901760 ||
        load32(paper[0],pos+400)!=4294901760) { [] return 115; }
    [layerToggle,canvasTransform,paintUndo,matteAction,p,load32,paper,pos,paintRedo,layerRead] if (!layerToggle(0) || canvasTransform(6) || !paintUndo() ||
        !matteAction(p,0,4,0) || !canvasTransform(6) || !paintUndo() || !paintUndo() ||
        load32(paper[0],pos+400)!=4294901760 || canvasTransform(6) ||
        !paintRedo() || !paintRedo() || load32(layerRead(0),pos+572)!=4294901760) { [] return 116; }
    [] return 0;
}

// Two different source colors occupy the selected and sampled coordinates.
unverified proc checkMatteClipboard() uses [createCanvas,paintDown,paintUp,memAlloc,store64,matteEffectCommit,layerSlot,ns,memFree,selectBox,msg,classOf,clipCopy,revision,load32,clipLocal,clearSelected,clipPaste,layerRead,paper,put] {
    [createCanvas,paintDown,paintUp] if (!createCanvas(160,64,1) || !paintDown(8,20,3,16711680,100,0) || !paintUp() ||
        !paintDown(108,20,3,65280,100,0) || !paintUp()) { [] return 117; }
    [memAlloc] var spec = memAlloc(96);
    [spec] if (!spec) { [] return 118; }
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,100);
    [store64,spec] store64(spec+24,100);
    [store64,spec] store64(spec+32,100);
    [matteEffectCommit,layerSlot,spec,ns] var ok = matteEffectCommit(layerSlot(0),-1,spec,ns("Offset"),1);
    [memFree,spec] memFree(spec);
    [ok,selectBox] if (!ok || !selectBox(102,15,114,25)) { [] return 119; }
    [msg,classOf] var board = msg(classOf("NSPasteboard"),"pasteboardWithUniqueName");
    [board,clipCopy] if (!board || !clipCopy(board,0)) { [] return 120; }
    [revision] var stamp = revision[0];
    [msg,board] var serial = msg(board,"changeCount");
    [load32,clipLocal,clipCopy,board,clearSelected,clipPaste,msg,serial,revision,stamp,layerRead,paper] ok = load32(clipLocal[0],4*(5*13+6))==4294901760 && !clipCopy(board,1) &&
        !clearSelected() && !clipPaste(board,0) && msg(board,"changeCount")==serial &&
        revision[0]==stamp && load32(layerRead(0),4*(20*160+108))==4278255360 &&
        load32(paper[0],4*(20*160+108))==4294901760;
    [msg,board] msg(board,"releaseGlobally");
    [ok] if (!ok) { [] return 121; }
    [put] put("Projected copy and source protection for clipboard and canvas OK\n");
    [] return 0;
}
