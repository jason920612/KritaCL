unverified proc checkBrushGesture() uses [createCanvas,controlInit,paintInit,timeline,state,setCanvasZoom,positionCanvas,sizeGesture,cancelSizeGesture,quickPalette,blendPopup,toggleMirrorView,paintDirty,pen,historyCursor,layerPointer,docBytes,load32] {
    [createCanvas] if (createCanvas(256,192,1)!=1) { [] return 440; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [timeline] timeline[0] = 0;
    [timeline] timeline[1] = 0;
    [setCanvasZoom] setCanvasZoom(200);
    [positionCanvas] positionCanvas(900,580,96,140);
    [state] state[0] = 20;
    [] var shift = 131072;
    [sizeGesture,shift] if (sizeGesture(1,0,300,250,900,580) || sizeGesture(3,shift,300,250,900,580) ||
        sizeGesture(6,shift,300,250,900,580) || sizeGesture(2,shift,300,250,900,580) ||
        sizeGesture(1,shift+262144,300,250,900,580) || sizeGesture(1,shift+524288,300,250,900,580) ||
        sizeGesture(1,shift+1048576,300,250,900,580)) { [] return 441; }
    [sizeGesture,shift] if (sizeGesture(1,shift,95,250,900,580) || sizeGesture(1,shift,608,250,900,580) ||
        sizeGesture(1,shift,300,139,900,580) || sizeGesture(1,shift,300,524,900,580)) { [] return 442; }
    [quickPalette] quickPalette[0] = 1;
    [sizeGesture,shift] if (sizeGesture(1,shift,300,250,900,580)) { [] return 443; }
    [quickPalette] quickPalette[0] = 0;
    [blendPopup] blendPopup[0] = 1;
    [sizeGesture,shift] if (sizeGesture(1,shift,300,250,900,580)) { [] return 444; }
    [blendPopup] blendPopup[0] = 0;
    [timeline] timeline[0] = 1;
    [sizeGesture,shift] if (sizeGesture(1,shift,300,510,900,580)) { [] return 445; }
    [timeline] timeline[0] = 0;
    [] var tool = 2;
    [tool] while (tool<=12) {
        [state,tool] state[3] = tool;
        [sizeGesture,shift] if (sizeGesture(1,shift,300,250,900,580)) { [] return 446; }
        [tool] tool = tool+1;
    }
    [state] state[3] = 0;
    [state] state[10] = 1;
    [sizeGesture,shift,cancelSizeGesture,state] if (sizeGesture(1,shift,300,250,900,580) ||
        sizeGesture(6,shift,320,250,900,580) || cancelSizeGesture() || state[10]!=1) { [] return 447; }
    [state] state[10] = 0;
    // Device flags and Caps Lock do not interfere with Shift. Subsequent
    // events stay captured outside the window even after Shift is released.
    [sizeGesture,shift,state] if (!sizeGesture(1,shift+65536+2,300,250,900,580) || state[10]!=7 ||
        state[22]!=300 || state[23]!=250 || state[24]!=20) { [] return 448; }
    [sizeGesture,state] if (!sizeGesture(6,0,300,-50,900,580) || state[0]!=20 ||
        !sizeGesture(6,0,322,500,900,580) || state[0]!=31 || state[10]!=7) { [] return 449; }
    [sizeGesture,state] if (!sizeGesture(6,0,1100,600,900,580) || state[0]!=100 ||
        !sizeGesture(6,0,-22,610,900,580) || state[0]!=1 ||
        !sizeGesture(6,0,300,250,900,580) || state[0]!=20) { [] return 450; }
    [sizeGesture,state,cancelSizeGesture] if (!sizeGesture(2,0,288,200,900,580) ||
        state[0]!=14 || state[10] || cancelSizeGesture()) { [] return 451; }
    // Eraser in mirrored canvas-only mode. The same horizontal motion
    // still increases the radius at a different zoom. Escape restores 14.
    [toggleMirrorView] if (!toggleMirrorView()) { [] return 452; }
    [state] state[3] = 1;
    [setCanvasZoom] setCanvasZoom(400);
    [positionCanvas] positionCanvas(900,580,0,0);
    [sizeGesture,shift] if (sizeGesture(1,shift,20,90,900,580) ||
        sizeGesture(1,shift,800,250,900,580)) { [] return 453; }
    [state] state[14] = 1;
    [sizeGesture,shift,state] if (!sizeGesture(1,shift,20,90,900,580) ||
        !sizeGesture(6,shift,42,90,900,580) || state[0]!=25 || state[3]!=1) { [] return 454; }
    [cancelSizeGesture,state,sizeGesture] if (!cancelSizeGesture() || state[10] || state[0]!=14 ||
        sizeGesture(2,0,42,90,900,580) || state[0]!=14) { [] return 455; }
    [pen,paintDirty,historyCursor] if (pen[0] || paintDirty() || historyCursor[1] || historyCursor[2]) { [] return 456; }
    [layerPointer] var pixels = layerPointer(0);
    [] var i = 0;
    [i,docBytes] while (i<docBytes()) {
        [load32,pixels,i] if (load32(pixels,i)) { [] return 457; }
        [i] i = i+4;
    }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [] return 0;
}
