// Read the private coverage bytes independently of the rendering path.
unverified proc atMask(i,x,y) uses [layerSlot,docWidth,load32,slotMap] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotMap] if (p<0 || !slotMap(p)) { [] return -1; }
    [load32,p,x,y,docWidth,slotMap] return load32(slotMap(p),x+y*docWidth())%256;
}

unverified proc checkOpacityBrush() uses [createCanvas,bucket,layerPointer,opacityCommand,opacityEditing,paintUp,paintDown,paintMove,paintSaved,paintDirty,setBrushStyle,atMask,load32,paper,paintUndo,paintRedo,historyCursor,layerToggleLock,selectBox,selectFeather,selectionWeight,deselect,brushMix,opacityExit,layerMergeDown] {
    [createCanvas,bucket,setBrushStyle] if (createCanvas(101,39,1)!=1 || !bucket(0,0,16711680,100) || !setBrushStyle(0)) { [] return 1600; }
    [layerPointer] var raw = layerPointer(0);
    [opacityCommand,opacityEditing,atMask] if (opacityCommand(2) || opacityCommand(6) || !opacityCommand(0) ||
        !opacityEditing() || atMask(0,100,38)!=255 || opacityCommand(1)) { [] return 1601; }
    [paintSaved] paintSaved();
    [historyCursor] var before = historyCursor[1];
    [paintDown,paintUp,paintDirty,historyCursor,before,bucket] if (paintDown(20,10,4,16777215,100,0) ||
        paintUp() || paintDirty() || historyCursor[1]!=before || bucket(0,0,0,100)) { [] return 1602; }
    [paintDown,paintMove,atMask,load32,paper,raw] if (!paintDown(10,10,4,0,100,0) || !paintMove(40,10) ||
        atMask(0,25,10) || load32(paper[0],4140) || load32(raw,4140)!=4294901760) { [] return 1603; }
    [paintUp,paintDirty,paintUndo,paintRedo,atMask,load32,paper,raw] if (!paintUp() || !paintDirty() || !paintUndo() ||
        paintDirty() || atMask(0,25,10)!=255 || load32(paper[0],4140)!=4294901760 || !paintRedo() ||
        atMask(0,25,10)!=0 || load32(raw,4140)!=4294901760) { [] return 1604; }
    [paintDown,paintUp,atMask] if (!paintDown(25,10,4,16711680,100,0) || !paintUp() || atMask(0,25,10)!=54) { [] return 1605; }
    [opacityCommand,opacityEditing,load32,paper] if (!opacityCommand(4) || opacityEditing() || opacityCommand(3) ||
        opacityCommand(7) || load32(paper[0],4140)!=4294901760 || !opacityCommand(4) || !opacityCommand(3)) { [] return 1606; }
    [layerToggleLock,paintDown,paintUp,atMask,opacityCommand] if (!layerToggleLock(0) || !paintDown(25,10,4,0,100,1) ||
        !paintUp() || atMask(0,25,10)!=0 || opacityCommand(7) || !layerToggleLock(0)) { [] return 1607; }
    [selectBox,selectFeather] if (!selectBox(0,0,25,38) || !selectFeather(2)) { [] return 1608; }
    [selectionWeight] var v = selectionWeight(25,10);
    [v,paintDown,paintUp,atMask] if (v<1 || v>254 || !paintDown(25,10,5,16777215,100,0) ||
        !paintUp() || atMask(0,25,10)!=v || atMask(0,28,10)) { [] return 1609; }
    [opacityCommand,atMask,v,selectionWeight] if (!opacityCommand(9) || atMask(0,25,38)!=v ||
        opacityCommand(9) || !opacityCommand(5) || atMask(0,25,38)!=255-v ||
        !opacityCommand(6) || selectionWeight(25,38)!=255-v) { [] return 1610; }
    [deselect] deselect();
    [opacityCommand,atMask,opacityEditing,brushMix,load32,raw,v] if (!opacityCommand(7) || opacityEditing() ||
        atMask(0,1,1)!= -1 || load32(raw,4140)!=brushMix(0,4294901760,255-v)) { [] return 1611; }
    [paintUndo,atMask,v,load32,raw,opacityCommand] if (!paintUndo() || atMask(0,25,10)!=255-v ||
        load32(raw,4140)!=4294901760 || !opacityCommand(8) || atMask(0,0,0)!= -1) { [] return 1612; }
    [opacityCommand,opacityExit,layerMergeDown] if (!opacityCommand(0) || !opacityExit() || layerMergeDown()) { [] return 1613; }
    [] return 0;
}

unverified proc checkOpacityRing() uses [createCanvas,opacityCommand,layerDuplicate,atMask,layerSelect,layerShift,layerDelete,layerAdd,layerMergeDown,layerFlatten,layerCount,opacityState,paintUndo,paintRedo,historyCursor,layerSlot,slotMap] {
    [createCanvas,opacityCommand,layerDuplicate,opacityState] if (createCanvas(59,3,1)!=1 || !opacityCommand(1) ||
        !layerDuplicate() || opacityState[4]!=1) { [] return 1620; }
    [opacityCommand,atMask,layerMergeDown,layerShift] if (!opacityCommand(5) || atMask(0,0,0) || atMask(1,0,0)!=255 ||
        layerMergeDown() || !layerShift(-1) || atMask(0,0,0)!=255 || atMask(1,0,0)) { [] return 1621; }
    [layerDelete,layerAdd,atMask,paintUndo] if (!layerDelete() || !layerAdd() || atMask(1,1,2)!= -1 ||
        !paintUndo() || !paintUndo() || atMask(0,1,2)!=255 || atMask(1,1,2)) { [] return 1622; }
    [layerFlatten,atMask,paintUndo] if (!layerFlatten() || atMask(0,0,0)!= -1 || !paintUndo() || atMask(1,1,2)) { [] return 1623; }
    [layerSelect] layerSelect(1);
    [] var i = 0;
    [i] while (i<38) {
        [opacityCommand,atMask,i] if (!opacityCommand(5) || atMask(1,58,2)!=(1-i%2)*255) { [] return 1624; }
        [i] i = i+1;
    }
    [historyCursor,opacityState] if (historyCursor[1]!=12 || opacityState[4]!=14) { [] return 1625; }
    [] i = 0;
    [i] while (i<12) {
        [paintUndo,i,atMask] if (!paintUndo() || atMask(1,58,2)!=(1-i%2)*255) { [] return 1626; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo,opacityCommand,opacityState] if (paintUndo() || !paintRedo() || !opacityCommand(5) ||
        paintRedo() || opacityState[4]!=4) { [] return 1627; }
    [layerCount] while (layerCount()<12) {
        [layerDuplicate,opacityCommand] if (!layerDuplicate() || !opacityCommand(5)) { [] return 1628; }
    }
    [layerSlot,layerAdd,slotMap,paintUndo] if (!layerAdd() || !slotMap(layerSlot(11)) || !paintUndo() || !slotMap(layerSlot(11))) { [] return 1629; }
    [] return 0;
}

unverified proc checkOpacityCanvas() uses [opacityState,checkOpacityGeometry,createCanvas,opacityCommand,canvasTransform,atMask,paintUndo,paintRedo,layerCount,docWidth] {
    // Twelve masks x twelve independent canvas snapshots. Each transform
    // must allocate exactly one new byte map per layer and retire old maps.
    [] var i = 0;
    [i] while (i<19) {
        [canvasTransform,atMask] if (!canvasTransform(3) || atMask(0,0,0)!=255 || atMask(1,0,0)!=0) { [] return 1630; }
        [i] i = i+1;
    }
    [opacityState,docWidth,layerCount] if (opacityState[4]!=156 || docWidth()!=3 || layerCount()!=12) { [] return 1631; }
    [] i = 0;
    [i] while (i<12) {
        [paintUndo,docWidth,i] if (!paintUndo() || docWidth()!=(i%2 ? 3 : 59)) { [] return 1632; }
        [i] i = i+1;
    }
    [paintRedo,opacityCommand,opacityState] if (!paintRedo() || !opacityCommand(8) || paintRedo() || opacityState[4]!=24) { [] return 1633; }
    [createCanvas,opacityState] if (createCanvas(3,2,1)!=1 || opacityState[4] || opacityState[0]) { [] return 1634; }
    [checkOpacityGeometry] return checkOpacityGeometry();
}

unverified proc checkOpacityGeometry() uses [opacityCommand,selectBox,deselect,atMask,canvasTransform,canvasChange,paintUndo,paintRedo,cropCanvas,docWidth] {
    [selectBox,opacityCommand,deselect] if (!selectBox(1,0,2,0) || !opacityCommand(2) || !deselect()) { [] return 1640; }
    [canvasTransform,atMask,paintUndo,paintRedo] if (!canvasTransform(3) || atMask(0,1,1)!=255 || atMask(0,0,1) ||
        !paintUndo() || atMask(0,1,0)!=255 || !paintRedo() || !paintUndo()) { [] return 1641; }
    [canvasChange,atMask,paintUndo] if (!canvasChange(9,6,1,0) || atMask(0,2,0) || atMask(0,3,0)!=255 ||
        atMask(0,8,3) || !paintUndo()) { [] return 1642; }
    [canvasChange,atMask,paintUndo] if (!canvasChange(6,4,2,0) || atMask(0,1,0)!=64 ||
        atMask(0,2,1)!=143 || atMask(0,5,3) || !paintUndo()) { [] return 1643; }
    [opacityCommand,canvasChange,atMask] if (!opacityCommand(4) || !canvasChange(5,4,0,8193*16384+8193) ||
        atMask(0,0,0)!=255 || atMask(0,1,1)!=0 || atMask(0,2,1)!=255 || !opacityCommand(4)) { [] return 1644; }
    [selectBox,cropCanvas,atMask,docWidth,paintUndo] if (!selectBox(1,1,3,2) || !cropCanvas() ||
        docWidth()!=3 || atMask(0,1,0)!=255 || atMask(0,2,1)!=0 || !paintUndo() || docWidth()!=5) { [] return 1645; }
    [] return 0;
}

unverified proc checkOpacityEngines() uses [createCanvas,opacityCommand,bucket,layerPointer,setBrushStyle,paintDown,paintMove,paintUp,load32,historyCursor,paintUndo,atMask] {
    [] var style = 0;
    [style] while (style<=10) {
        [style] if (style!=4) {
            [createCanvas,bucket,opacityCommand,setBrushStyle,style] if (createCanvas(50,19,1)!=1 || !bucket(0,0,255,100) ||
                !opacityCommand(0) || !setBrushStyle(style)) { [] return 1650; }
            [layerPointer] var raw = layerPointer(0);
            [historyCursor] var steps = historyCursor[1];
            [paintDown] paintDown(5,9,4,0,100,0);
            [paintMove] paintMove(44,9);
            [paintUp] paintUp();
            [] var j = 0;
            [j] while (j<950) {
                [load32,raw,j] if (load32(raw,j*4)!=4278190335) { [] return 1651; }
                [j] j = j+1;
            }
            [historyCursor,steps,paintUndo,atMask,style] if (historyCursor[1]==steps ?
                style!=6 : !paintUndo() || atMask(0,24,9)!=255) { [style] return 1660+style; }
        }
        [style] style = style+1;
    }
    [setBrushStyle] setBrushStyle(0);
    [] return 0;
}

// The grayscale viewing surface is kept separate from both raw and
// composited pixels. Even a stroke in progress must update the display.
unverified proc checkMaskSolo() uses [createCanvas,bucket,opacityCommand,opacityPixels,opacitySolo,paintDown,paintUp,paintUndo,paintRedo,load32,paper,layerPointer,paintDirty,paintSaved,opacityExit] {
    [createCanvas,bucket,opacityCommand] if (createCanvas(11,13,1)!=1 || !bucket(0,0,255,100) || !opacityCommand(0)) { [] return 1680; }
    [paintSaved] paintSaved();
    [opacityPixels,opacityCommand,opacitySolo,load32,paintDirty] if (opacityPixels() || !opacityCommand(12) || !opacitySolo() ||
        load32(opacityPixels(),0)!=4294967295 || paintDirty()) { [] return 1681; }
    [paintDown,load32,opacityPixels,paper,layerPointer,paintUp] if (!paintDown(0,0,5,0,100,0) ||
        load32(opacityPixels(),0)!=4278190080 || load32(paper[0],0) || load32(layerPointer(0),0)!=4278190335 ||
        !paintUp()) { [] return 1682; }
    [paintUndo,paintRedo,load32,opacityPixels,paintDirty] if (!paintUndo() || paintDirty() ||
        load32(opacityPixels(),0)!=4294967295 || !paintRedo() || load32(opacityPixels(),0)!=4278190080) { [] return 1683; }
    [opacityExit,opacityPixels,opacitySolo,opacityCommand] if (!opacityExit() || opacitySolo() || opacityPixels() ||
        opacityCommand(12) || !opacityCommand(3) || opacitySolo()) { [] return 1684; }
    [] return 0;
}

unverified proc testMask() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,checkOpacityBrush,checkOpacityRing,checkOpacityCanvas,checkOpacityEngines,checkMaskSolo,testMaskRender,testOpacityUI,testOraOpacity,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkOpacityBrush] var status = checkOpacityBrush();
    [status] if (!status) { [checkOpacityRing] status = checkOpacityRing(); }
    [status] if (!status) { [checkOpacityCanvas] status = checkOpacityCanvas(); }
    [status] if (!status) { [checkOpacityEngines] status = checkOpacityEngines(); }
    [status] if (!status) { [checkMaskSolo] status = checkMaskSolo(); }
    [status] if (!status) { [testMaskRender] status = testMaskRender(); }
    [status] if (!status) { [testOpacityUI] status = testOpacityUI(); }
    [status] if (!status) { [testOraOpacity] status = testOraOpacity(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Transparency mask strokes, history, transforms, render, projects and controls OK\n"); }
    else { [put] put("Transparency mask failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
