// Tests use the same memory boundary and brush path as the window.
unverified proc pixelAt(img,x,y) uses [load32,rasterOffset] {
    [load32,img,rasterOffset,x,y] return load32(img,rasterOffset(x,y));
}

// Exercise the final byte at maximum capacity, then switch between empty
// canvases without clearing the pen epoch or reallocating the planes.
unverified proc checkExtents(img) uses [docBytes,docColumns,docTiles,rasterOffset,brushTile,pixelAt,paintDown,paintUp,paintUndo,paintRedo,bucket,setExtent,selectBox,selection,deselect,setBrushSymmetry,historyCursor] {
    [docBytes,docColumns,docTiles,rasterOffset,brushTile,pixelAt,img] if (docBytes()!=37748736 ||
        docColumns()!=64 || docTiles()!=2304 || rasterOffset(4095,2303)!=37748732 ||
        brushTile(4095,2303)!=2303 || pixelAt(img,4095,2303)!=4294967295) { [] return 181; }
    [paintDown,paintUp,pixelAt,img,paintUndo] if (!paintDown(4095,2303,1,0,100,0) || !paintUp() ||
        pixelAt(img,4095,2303)!=4278190080 || !paintUndo()) { [] return 182; }
    [bucket,pixelAt,img,paintUndo] if (!bucket(4095,2303,255,100) || pixelAt(img,0,0)!=4278190335 ||
        !paintUndo() || pixelAt(img,4095,2303)!=4294967295) { [] return 183; }
    [setExtent,docTiles,brushTile] if (setExtent(4096,2305) || !setExtent(4033,1039) ||
        docTiles()!=1088 || brushTile(4032,1038)!=1087) { [] return 184; }
    [selectBox,selection] if (!selectBox(4032,1038,9000,9000) ||
        selection[3]!=4032 || selection[4]!=1038) { [] return 185; }
    [bucket,pixelAt,img,paintUndo,paintRedo] if (!bucket(4032,1038,16711680,100) ||
        pixelAt(img,4032,1038)!=4294901760 || !paintUndo() || !paintRedo() ||
        pixelAt(img,4032,1038)!=4294901760 || !paintUndo()) { [] return 186; }
    [deselect] deselect();
    [setBrushSymmetry] setBrushSymmetry(3);
    [setExtent,paintDown,paintUp,pixelAt,img,paintUndo] if (!setExtent(1,4096) ||
        !paintDown(0,0,2,0,50,0) || !paintUp() || pixelAt(img,0,4095)!=4286545791 ||
        !paintUndo()) { [] return 187; }
    [setExtent,paintDown,paintUp,pixelAt,img,paintUndo] if (!setExtent(1,1) ||
        !paintDown(0,0,2,0,50,0) || !paintUp() || pixelAt(img,0,0)!=4286545791 ||
        !paintUndo()) { [] return 188; }
    [setBrushSymmetry] setBrushSymmetry(0);
    // All size-specific changes are undone. Drop their redo records before
    // the standard-size fixtures take over the same empty paint engine.
    [historyCursor] historyCursor[2] = 0;
    [] return 0;
}

unverified proc checkLayerNames() uses [memAlloc,memFree,copyMem,utf,setLayerNameBytes,layerNameLength,readLayerNameBytes,layerNameClear,layerDuplicate,layerShift,layerSlot,layerDelete,layerAdd,layerCount,paintDirty,paintUndo,paintRedo,historyCursor,load32,store32] {
    [memAlloc] var raw = memAlloc(100);
    [raw] if (!raw) { [] return 190; }
    [copyMem,utf,raw] copyMem(raw,utf("天空"),6);
    [setLayerNameBytes,raw,layerNameClear,paintDirty] if (setLayerNameBytes(12,raw,6,1) ||
        setLayerNameBytes(0,raw,97,1) || setLayerNameBytes(0,0,1,1) || layerNameClear(-1) ||
        paintDirty()) { [] return 191; }
    [setLayerNameBytes,raw,layerNameLength,paintDirty,paintUndo,paintRedo] if (!setLayerNameBytes(0,raw,6,1) ||
        setLayerNameBytes(0,raw,6,1) || layerNameLength(0)!=6 || !paintDirty() ||
        !paintUndo() || layerNameLength(0) || paintDirty() || !paintRedo()) { [] return 192; }
    // A named duplicate keeps the source's six UTF-8 bytes and a complete
    // seven-byte suffix. Reordering moves the name with its physical slot.
    [layerDuplicate,readLayerNameBytes,raw,load32,layerShift,layerSlot,layerNameLength] if (!layerDuplicate() ||
        readLayerNameBytes(1,raw)!=13 || load32(raw,6)!=32+229*256+137*65536+175*16777216 ||
        load32(raw,10)!=230+156*256+172*65536 || !layerShift(-1) || layerSlot(0)!=1 ||
        layerNameLength(layerSlot(0))!=13 || layerNameLength(layerSlot(1))!=6) { [] return 193; }
    [layerDelete,layerAdd,layerNameLength,paintUndo] if (!layerDelete() || !layerAdd() ||
        layerNameLength(1) || !paintUndo() || !paintUndo() || layerNameLength(1)!=13) { [] return 194; }
    [paintUndo,paintDirty,layerCount,layerNameLength] if (!paintUndo() || !paintUndo() || !paintUndo() ||
        paintDirty() || layerCount()!=1 || layerNameLength(0)) { [] return 195; }
    // Direct installation belongs to document loading and never pushes
    // an edit. Verify the maximum length and a shorter replacement.
    [] var i = 0;
    [i] while (i<96) {
        [store32,raw,i] store32(raw,i,1094795585);
        [i] i = i+4;
    }
    [setLayerNameBytes,raw,readLayerNameBytes,load32,layerNameClear,paintDirty,paintUndo] if (
        !setLayerNameBytes(11,raw,96,0) || readLayerNameBytes(11,raw)!=96 || load32(raw,92)!=1094795585 ||
        !setLayerNameBytes(11,raw,1,0) || readLayerNameBytes(11,raw)!=1 || load32(raw,0)!=65 ||
        !layerNameClear(11) || paintDirty() || paintUndo()) { [] return 196; }
    [historyCursor] historyCursor[2] = 0;
    [memFree,raw] memFree(raw);
    [] return 0;
}

unverified proc checkStroke(img) uses [paintDown,paintMove,paintUp,paintUndo,paintRedo,paintClear,pixelAt] {
    [pixelAt,img,paintUndo,paintRedo] if (pixelAt(img,0,0)!=4294967295 ||
        pixelAt(img,1199,799)!=4294967295 || paintUndo() || paintRedo()) { [] return 11; }

    // A single long move covers every pixel, including both clipped ends.
    [paintDown] paintDown(-32,40,5,16711680,100,0);
    [paintMove] paintMove(1300,40);
    [paintUp] if (!paintUp()) { [] return 12; }
    [] var x = 0;
    [x] while (x<1200) {
        [pixelAt,img,x] if (pixelAt(img,x,40)!=4294901760) { [] return 13; }
        [x] x = x+1;
    }
    [pixelAt,img] var edge = pixelAt(img,500,45);
    [edge,pixelAt,img] if (edge<=4294901760 || edge>=4294967295 ||
        pixelAt(img,500,46)!=4294967295) { [] return 14; }
    [paintUndo,pixelAt,img] if (!paintUndo() || pixelAt(img,500,40)!=4294967295) { [] return 15; }

    // A missed stroke must not invalidate redo.
    [paintDown] paintDown(-100,-100,5,0,100,0);
    [paintUp,paintRedo,pixelAt,img] if (paintUp() || !paintRedo() || pixelAt(img,500,40)!=4294901760) {
        [] return 16;
    }

    // Erasing is painting with white and must itself be undoable.
    [paintDown] paintDown(500,40,8,0,100,1);
    [paintUp,pixelAt,img,paintUndo] if (!paintUp() || pixelAt(img,500,40)!=4294967295 ||
        !paintUndo() || pixelAt(img,500,40)!=4294901760) { [] return 17; }
    [paintClear,paintRedo,paintUndo,pixelAt,img] if (!paintClear() || paintRedo() || !paintUndo() ||
        pixelAt(img,500,40)!=4294901760 || !paintRedo() || pixelAt(img,500,40)!=4294967295) { [] return 18; }
    [] return 0;
}

unverified proc checkCoverage(img) uses [paintDown,paintMove,paintUp,pixelAt,paintUndo,paintRedo] {
    // 50% opacity gives channel 127 on white even through many overlaps.
    [paintDown] paintDown(120,75,8,0,50,0);
    [paintMove] paintMove(700,655);
    [paintMove] paintMove(120,75);
    [paintUp] if (!paintUp()) { [] return 21; }
    [] var x = 120;
    [x] while (x<=700) {
        [pixelAt,img,x] if (pixelAt(img,x,x-45)!=4286545791) { [] return 22; }
        [x] x = x+1;
    }
    [paintDown] paintDown(250,205,8,0,50,0);
    [paintUp,pixelAt,img] if (!paintUp() || pixelAt(img,250,205)!=4282335039) { [] return 23; }
    [paintUndo,paintRedo,pixelAt,img] if (!paintUndo() || pixelAt(img,250,205)!=4286545791 ||
        !paintRedo() || pixelAt(img,250,205)!=4282335039) { [] return 24; }
    [] return 0;
}

unverified proc checkHistory(img) uses [paintDown,paintUp,paintUndo,paintRedo,pixelAt] {
    [] var i = 1;
    [i] while (i<=15) {
        [paintDown,i] paintDown(1199,799,1,i,100,0);
        [paintUp] paintUp();
        [i] i = i+1;
    }
    [] i = 15;
    [i] while (i>3) {
        [i] i = i-1;
        [paintUndo,pixelAt,img,i] if (!paintUndo() || pixelAt(img,1199,799)!=4278190080+i) { [] return 31; }
    }
    [paintUndo] if (paintUndo()) { [] return 32; }
    [i] while (i<15) {
        [i] i = i+1;
        [paintRedo,pixelAt,img,i] if (!paintRedo() || pixelAt(img,1199,799)!=4278190080+i) { [] return 33; }
    }
    [paintRedo] if (paintRedo()) { [] return 34; }
    [] return 0;
}

unverified proc checkRevision() uses [paintDirty,paintDown,paintUp,paintSaved,paintUndo,paintRedo] {
    [paintDirty] if (paintDirty()) { [] return 41; }
    [paintDown] paintDown(20,20,3,0,100,0);
    [paintDirty] if (!paintDirty()) { [] return 42; }
    [paintSaved] paintSaved();
    [paintDirty,paintUndo,paintRedo] if (paintDirty() || !paintUndo() || !paintDirty() ||
        !paintRedo() || paintDirty() || !paintUndo()) { [] return 43; }
    [paintDown] paintDown(30,30,3,0,100,0);
    [paintUp] paintUp();
    [paintDirty,paintRedo] if (!paintDirty() || paintRedo()) { [] return 44; }
    [] return 0;
}

unverified proc checkLayers(img) uses [layerCount,layerActive,layerId,layerVisible,layerOpacity,layerPointer,layerAdd,layerShift,layerDelete,layerSelect,layerToggle,layerSetOpacity,paintDown,paintUp,paintUndo,paintRedo,pixelAt,paintClear,stackBank,layerCapacity] {
    [layerCount,layerActive,layerId,layerVisible,layerOpacity,layerPointer,layerDelete] if (layerCount()!=1 ||
        layerActive()!=0 || layerId(0)!=1 || !layerVisible(0) || layerOpacity(0)!=100 ||
        layerPointer(1) || layerDelete()) { [] return 51; }
    [paintDown] paintDown(63,63,8,16711680,100,0);
    [paintUp] paintUp();
    [layerAdd,layerCount,layerActive] if (!layerAdd() || layerCount()!=2 || layerActive()!=1) { [] return 52; }
    [paintDown] paintDown(63,63,8,255,100,0);
    [paintUp] paintUp();
    [pixelAt,img] if (pixelAt(img,64,64)!=4278190335) { [] return 53; }
    [layerSetOpacity,pixelAt,img] if (!layerSetOpacity(50) || pixelAt(img,64,64)!=4286578816) { [] return 54; }
    [layerToggle,pixelAt,img,paintDown] if (!layerToggle(1) || pixelAt(img,64,64)!=4294901760 ||
        paintDown(63,63,8,0,100,0)) { [] return 55; }
    [paintUndo,pixelAt,img,layerVisible] if (!paintUndo() || !layerVisible(1) || pixelAt(img,64,64)!=4286578816) { [] return 56; }
    [layerShift,layerId,layerActive,pixelAt,img] if (!layerShift(-1) || layerId(0)!=2 ||
        layerActive()!=0 || pixelAt(img,64,64)!=4294901760 || layerShift(-1)) { [] return 57; }
    [layerSelect,paintClear,pixelAt,img] if (!layerSelect(1) || !paintClear() || pixelAt(img,64,64)!=4286611711) { [] return 58; }
    [paintUndo,layerDelete,layerCount,pixelAt,img] if (!paintUndo() || !layerDelete() ||
        layerCount()!=1 || pixelAt(img,64,64)!=4286611711) { [] return 59; }
    // Recycle a physical slot, then recover the deleted pixels and metadata.
    [layerAdd,layerPointer,pixelAt] if (!layerAdd() || pixelAt(layerPointer(1),64,64)) { [] return 60; }
    [paintUndo,paintRedo,pixelAt,img] if (!paintUndo() || !paintUndo() ||
        pixelAt(img,64,64)!=4294901760 || !paintRedo() || pixelAt(img,64,64)!=4286611711) { [] return 61; }
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 62; }
    }
    // Even a failed growth must leave the twelve live slots intact.
    [stackBank] stackBank[8] = 1;
    [layerCount,layerAdd,layerCapacity,paintUndo,paintRedo] if (layerCount()!=12 || layerAdd() || layerCount()!=12 || layerCapacity()!=12 ||
        !layerAdd() || layerCount()!=13 || !paintUndo() || layerCount()!=12 || !paintRedo()) { [] return 62; }
    [] return 0;
}

unverified proc checkImport(img) uses [memAlloc,memFree,store32,copyMem,layerImport,paintUndo,paintRedo,pixelAt,paintDown,paintUp,paintClear,docBytes] {
    [docBytes] var bytes = docBytes();
    [memAlloc,bytes] var src = memAlloc(bytes);
    [src] if (!src) { [] return 71; }
    [store32,src] store32(src,0,4278255360);
    [] var filled = 4;
    [filled,bytes] while (filled<bytes) {
        [filled,bytes] var step = filled>bytes-filled ? bytes-filled : filled;
        [copyMem,src,filled,step] copyMem(src+filled,src,step);
        [filled,step] filled = filled+step;
    }
    [layerImport,src] if (!layerImport(src)) { [] return 72; }
    [memFree,src] memFree(src);
    [pixelAt,img] if (pixelAt(img,0,0)!=4278255360 || pixelAt(img,1199,799)!=4278255360) { [] return 73; }
    [paintUndo,pixelAt,img,paintRedo] if (!paintUndo() || pixelAt(img,64,64)!=4286611711 ||
        !paintRedo() || pixelAt(img,64,64)!=4278255360) { [] return 74; }
    // Erasing into an opaque import exposes the layer below. The tile must
    // switch from its initial opaque fast path to normal compositing.
    [paintDown] paintDown(64,64,6,0,100,1);
    [paintUp] paintUp();
    [pixelAt,img,paintUndo,paintRedo] if (pixelAt(img,64,64)!=4286611711 ||
        !paintUndo() || pixelAt(img,64,64)!=4278255360 ||
        !paintRedo() || pixelAt(img,64,64)!=4286611711) { [] return 75; }
    [paintClear] if (!paintClear()) { [] return 76; }
    [] return 0;
}

unverified proc checkTablet(img) uses [paintDown,paintMove,paintUp,pixelAt,setPenPressure,paintUndo,toggleSmooth,smoothing] {
    // One sparse pressure ramp. Its midpoint must have an intermediate
    // radius and reversing the ramp must narrow the stroke again.
    [setPenPressure] setPenPressure(0);
    [paintDown] paintDown(100,520,21,0,100,0);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(300,520);
    [setPenPressure] setPenPressure(0);
    [paintMove] paintMove(500,520);
    [paintUp] paintUp();
    [pixelAt,img] if (pixelAt(img,100,524)!=4294967295 || pixelAt(img,200,529)!=4278190080 ||
        pixelAt(img,200,534)!=4294967295 || pixelAt(img,300,539)!=4278190080 ||
        pixelAt(img,400,529)!=4278190080 || pixelAt(img,500,524)!=4294967295) { [] return 81; }
    [setPenPressure] setPenPressure(256);
    [paintUndo,smoothing,toggleSmooth] if (!paintUndo() || smoothing() || !toggleSmooth()) { [] return 82; }
    [paintDown] paintDown(100,520,2,0,100,0);
    [paintMove] paintMove(200,520);
    [pixelAt,img] if (pixelAt(img,200,520)!=4294967295) { [] return 83; }
    [paintUp,pixelAt,img] if (!paintUp() || pixelAt(img,200,520)!=4278190080) { [] return 84; }
    [paintUndo,toggleSmooth,pixelAt,img] if (!paintUndo() || toggleSmooth() ||
        pixelAt(img,200,520)!=4294967295 || pixelAt(img,100,520)!=4294967295) { [] return 85; }
    [] return 0;
}

// Stack two different mid-tones. Test both overlay branches in one pixel
// and verify blend-mode history updates the rendered composite.
unverified proc checkBlend(img) uses [layerSelect,paintDown,paintUp,pixelAt,layerSetMode,layerMode,paintUndo,paintRedo] {
    [layerSelect] layerSelect(2);
    [paintDown] paintDown(500,500,6,4227264,100,0);
    [paintUp] paintUp();
    [layerSelect] layerSelect(3);
    [paintDown] paintDown(500,500,6,12615744,100,0);
    [paintUp] paintUp();
    [pixelAt,img,layerSetMode] if (pixelAt(img,500,500)!=4290805824 || layerSetMode(12) ||
        layerSetMode(-1)) { [] return 91; }
    [pixelAt,img,layerSetMode] if (!layerSetMode(1) || pixelAt(img,500,500)!=4281352240) { [] return 92; }
    [pixelAt,img,layerSetMode] if (!layerSetMode(2) || pixelAt(img,500,500)!=4291870928) { [] return 93; }
    [pixelAt,img,layerSetMode] if (!layerSetMode(3) || pixelAt(img,500,500)!=4284514465) { [] return 94; }
    [pixelAt,img,layerSetMode] if (!layerSetMode(4) || pixelAt(img,500,500)!=4282417216) { [] return 95; }
    [pixelAt,img,layerSetMode] if (!layerSetMode(5) || pixelAt(img,500,500)!=4290805952) { [] return 96; }
    [paintUndo,layerMode,pixelAt,img,paintRedo] if (!paintUndo() || layerMode(3)!=4 ||
        pixelAt(img,500,500)!=4282417216 || !paintRedo() || layerMode(3)!=5) { [] return 97; }
    [layerSetMode,pixelAt,img] if (!layerSetMode(6) || pixelAt(img,500,500)!=4286578816 ||
        !layerSetMode(7) || pixelAt(img,500,500)!=4288708512 ||
        !layerSetMode(8) || pixelAt(img,500,500)!=4288774240 ||
        !layerSetMode(9) || pixelAt(img,500,500)!=4294967295 ||
        !layerSetMode(10) || pixelAt(img,500,500)!=4278256132 ||
        !layerSetMode(11) || pixelAt(img,500,500)!=4284514472) { [] return 225; }
    [paintUndo,paintRedo,layerMode,pixelAt,img] if (!paintUndo() || layerMode(3)!=10 ||
        pixelAt(img,500,500)!=4278256132 || !paintRedo() || layerMode(3)!=11 ||
        pixelAt(img,500,500)!=4284514472) { [] return 226; }
    [layerSetMode] layerSetMode(0);
    [] return 0;
}

// Every partial alpha, legal premultiplied red channel and nonzero layer
// opacity. Vary green, blue and the backdrop independently so swapped
// channels and weighting errors cannot hide behind grayscale samples.
unverified proc checkNormalFastPath() uses [layerOver,compositeChannel] {
    [] var a = 1;
    [a] while (a<255) {
        [] var pct = 1;
        [pct] while (pct<=100) {
            [] var red = 0;
            [red,a] while (red<=a) {
                [a,red] var green = a-red;
                [a,red] var blue = red*73%(a+1);
                [a,pct,red] var r = (a*1009+pct*127+red*97)%256;
                [a,pct,red] var g = (a*71+pct*59+red*83)%256;
                [a,pct,red] var b = (a*23+pct*97+red*13)%256;
                [r,g,b] var bg = 4278190080+r*65536+g*256+b;
                [a,red,green,blue] var fg = a*16777216+red*65536+green*256+blue;
                [compositeChannel,r,g,b,red,green,blue,a,pct] var expected = 4278190080+
                    compositeChannel(r,red,a,pct)*65536+compositeChannel(g,green,a,pct)*256+
                    compositeChannel(b,blue,a,pct);
                [layerOver,bg,fg,pct,expected] if (layerOver(bg,fg,pct,0,0,0)!=expected) { [] return 230; }
                [red] red = red+1;
            }
            [pct] pct = pct+1;
        }
        [a] a = a+1;
    }
    [] return 0;
}

unverified proc checkBlendProducts() uses [transparentOver,blendOverlap] {
    // Premultiplied 50% source over 50% backdrop, with the upper layer at
    // 75% opacity. Only overlapping alpha contributes to a blend function.
    [] var base = 2149597280;
    [] var top = 2153791520;
    [transparentOver,base,top] if (transparentOver(base,top,19125,6)!=2958049376 ||
        transparentOver(base,top,19125,7)!=2958448742 ||
        transparentOver(base,top,19125,8)!=2958448730 ||
        transparentOver(base,top,19125,9)!=2959634552 ||
        transparentOver(base,top,19125,10)!=2956476488 ||
        transparentOver(base,top,19125,11)!=2957662311) { [] return 227; }
    // Singular dodge and burn endpoints, partial highlights and the
    // cubic branch of soft light at a dark backdrop.
    [blendOverlap] if (blendOverlap(0,255,255,255,9,25500) ||
        blendOverlap(1,255,255,255,9,25500)!=255 ||
        blendOverlap(255,0,255,255,10,25500)!=255 ||
        blendOverlap(254,0,255,255,10,25500) ||
        blendOverlap(32,196,255,255,9,25500)!=138 ||
        blendOverlap(32,196,255,255,11,25500)!=62) { [] return 228; }
    [] var mode = 6;
    [mode] while (mode<=11) {
        [transparentOver,base,top,mode] if (transparentOver(0,top,25500,mode)!=top ||
            transparentOver(base,0,25500,mode)!=base || transparentOver(base,top,0,mode)!=base) { [] return 229; }
        [mode] mode = mode+1;
    }
    [] return 0;
}

unverified proc checkLock(img) uses [paintDown,paintUp,layerToggleLock,layerLock,layerPointer,pixelAt,paintClear,paintUndo,paintRedo] {
    [paintDown] paintDown(800,500,5,16711680,50,0);
    [paintUp] paintUp();
    [layerToggleLock,layerLock] if (!layerToggleLock(3) || !layerLock(3)) { [] return 101; }
    [paintDown] paintDown(800,500,20,255,100,0);
    [paintUp] paintUp();
    [layerPointer] var ptr = layerPointer(3);
    [pixelAt,img,ptr] if (pixelAt(ptr,800,500)!=2147483776 || pixelAt(ptr,815,500)!=0 ||
        pixelAt(img,800,500)!=4286545919) { [] return 102; }
    [paintClear,paintDown] if (paintClear() || paintDown(800,500,5,0,100,1)) { [] return 103; }
    [paintUndo,layerLock,paintRedo,pixelAt,ptr] if (!paintUndo() || pixelAt(ptr,800,500)!=2155872256 ||
        !paintUndo() || layerLock(3) || !paintRedo() || !layerLock(3)) { [] return 104; }
    [] return 0;
}

unverified proc checkSelection(img) uses [layerToggleLock,layerPointer,pixelAt,selectBox,selection,paintDown,paintMove,paintUp,bucket,flipLayer,paintUndo,paintRedo,clearSelected,deselect] {
    [layerToggleLock] layerToggleLock(3);
    [layerPointer] var ptr = layerPointer(3);
    // Drag backward across the bottom edge; bounds are inclusive and
    // the brush touches the last partial tile without crossing the mask.
    [selectBox,selection] if (!selectBox(1240,820,1170,780) || selection[3]!=1199 || selection[4]!=799) { [] return 111; }
    [paintDown] paintDown(1185,700,2,0,100,0);
    [paintMove] paintMove(1185,820);
    [paintUp,pixelAt,ptr] if (!paintUp() || pixelAt(ptr,1185,779) || pixelAt(ptr,1185,799)!=4278190080) { [] return 112; }
    // A vertical stroke separates two four-connected transparent regions.
    [bucket] if (bucket(1169,782,255,100) || !bucket(1170,780,16711680,100) ||
        bucket(1170,780,16711680,100)) { [] return 113; }
    [pixelAt,ptr,img] if (pixelAt(ptr,1199,799) || pixelAt(ptr,1169,780) ||
        pixelAt(img,1170,799)!=4294901760) { [] return 114; }
    [flipLayer,pixelAt,ptr] if (!flipLayer(0) || pixelAt(ptr,1170,780) || pixelAt(ptr,1199,780)!=4294901760) {
        [] return 115;
    }
    [clearSelected,paintUndo,paintRedo,pixelAt,ptr] if (!clearSelected() || clearSelected() || !paintUndo() ||
        pixelAt(ptr,1199,780)!=4294901760 || !paintRedo() || pixelAt(ptr,1199,780)) { [] return 116; }
    [deselect,selection] if (!deselect() || selection[0]) { [] return 117; }
    [] return 0;
}

unverified proc checkGradient(img) uses [layerToggleLock,layerToggle,layerPointer,selectBox,deselect,gradient,flipLayer,clearSelected,bucket,pixelAt,paintUndo] {
    [layerPointer] var ptr = layerPointer(3);
    [selectBox] selectBox(100,100,104,104);
    [gradient] if (gradient(100,100,100,100,0,255,100) || !gradient(100,100,100,104,0,16777215,100)) { [] return 121; }
    [pixelAt,img,ptr] if (pixelAt(img,102,100)!=4278190080 || pixelAt(img,102,102)!=4286611584 ||
        pixelAt(ptr,102,104)!=4294967295 || pixelAt(ptr,105,102)) { [] return 122; }
    [flipLayer,pixelAt,img] if (!flipLayer(1) || pixelAt(img,102,104)!=4278190080 ||
        pixelAt(img,102,100)!=4294967295) { [] return 123; }
    [paintUndo,clearSelected,bucket] if (!paintUndo() || !clearSelected() || !bucket(100,100,16711680,50)) { [] return 124; }
    [layerToggleLock] layerToggleLock(3);
    [gradient,flipLayer,clearSelected,pixelAt,ptr] if (flipLayer(1) || clearSelected() ||
        !gradient(100,100,100,104,255,0,100) || pixelAt(ptr,100,100)!=2147483776) { [] return 125; }
    [layerToggle] layerToggle(3);
    [gradient,bucket] if (gradient(100,100,104,104,0,255,100) || bucket(100,100,0,100)) { [] return 126; }
    [deselect] deselect();
    [] return 0;
}

// A full default raster includes partially populated tiles at the right
// and bottom and a ramp covering the entire diagonal.
unverified proc checkFullRaster(img) uses [bucket,pixelAt,gradient,paintUndo,paintRedo] {
    [bucket,pixelAt,img] if (!bucket(0,0,255,100) || pixelAt(img,1199,799)!=4278190335) { [] return 131; }
    [gradient,pixelAt,img] if (!gradient(0,0,1199,799,0,16777215,100) ||
        pixelAt(img,0,0)!=4278190080 || pixelAt(img,1199,799)!=4294967295) { [] return 132; }
    [paintUndo,paintRedo,pixelAt,img] if (!paintUndo() || pixelAt(img,1199,799)!=4278190335 ||
        !paintRedo() || pixelAt(img,1199,799)!=4294967295 || !paintUndo() || !paintUndo()) { [] return 133; }
    [] return 0;
}

unverified proc checkMirror(img) uses [brushSymmetry,setBrushSymmetry,paintDown,paintMove,paintUp,paintUndo,paintRedo,paintSaved,paintDirty,pixelAt,selectBox,deselect] {
    [brushSymmetry,setBrushSymmetry] if (brushSymmetry() || setBrushSymmetry(4) || !setBrushSymmetry(1)) { [] return 141; }
    [paintSaved] paintSaved();
    [paintDown] paintDown(61,91,4,0,100,0);
    [setBrushSymmetry] setBrushSymmetry(2);
    [paintMove] paintMove(121,91);
    [paintUp,pixelAt,img,paintUndo,paintDirty] if (!paintUp() || pixelAt(img,61,91)!=4278190080 ||
        pixelAt(img,1078,91)!=4278190080 || pixelAt(img,61,708)!=4294967295 ||
        !paintUndo() || paintDirty()) { [] return 142; }
    [paintDown] paintDown(0,0,4,0,100,0);
    [paintUp,pixelAt,img,paintUndo] if (!paintUp() || pixelAt(img,0,799)!=4278190080 ||
        pixelAt(img,1199,0)!=4294967295 || !paintUndo()) { [] return 143; }
    // A reflected pixel can be the only one inside the selection.
    [selectBox] selectBox(1199,799,1199,799);
    [setBrushSymmetry] setBrushSymmetry(3);
    [paintDown,paintUp,pixelAt,img,paintUndo] if (!paintDown(0,0,5,0,100,0) || !paintUp() ||
        pixelAt(img,0,0)!=4294967295 || pixelAt(img,1199,798)!=4294967295 ||
        pixelAt(img,1199,799)!=4278190080 || !paintUndo()) { [] return 144; }
    [deselect] deselect();
    // Crossing both axes repeatedly never piles up 50% pigment.
    [paintDown] paintDown(550,399,8,0,50,0);
    [paintMove] paintMove(650,399);
    [paintMove] paintMove(550,399);
    [paintUp,pixelAt,img,paintUndo,paintDirty,paintRedo] if (!paintUp() ||
        pixelAt(img,599,399)!=4286545791 || pixelAt(img,600,400)!=4286545791 ||
        !paintUndo() || paintDirty() || !paintRedo()) { [] return 145; }
    [paintDown] paintDown(550,399,4,0,100,1);
    [paintUp,pixelAt,img,paintUndo,paintDirty] if (!paintUp() || pixelAt(img,649,400)!=4294967295 ||
        !paintUndo() || pixelAt(img,650,400)!=4286545791 || !paintUndo() || paintDirty()) { [] return 146; }
    [] return 0;
}

unverified proc checkMirrorNibs(img) uses [setBrushStyle,setBrushSymmetry,paintDown,paintMove,paintUp,paintUndo,pixelAt] {
    // Reflection must include the slant of the ink nib and the exact
    // chalk texture, not just the coordinates of the stroke centerline.
    [setBrushSymmetry] setBrushSymmetry(3);
    [] var style = 0;
    [style] while (style<4) {
        [setBrushStyle,style] setBrushStyle(style);
        [paintDown] paintDown(100,80,12,16711680,65,0);
        [paintMove] paintMove(140,100);
        [paintUp] if (!paintUp()) { [] return 151; }
        [] var y = 67;
        [y] while (y<=113) {
            [] var x = 87;
            [x] while (x<=153) {
                [pixelAt,img,x,y] var color = pixelAt(img,x,y);
                [pixelAt,img,x,y,color] if (pixelAt(img,1199-x,y)!=color ||
                    pixelAt(img,x,799-y)!=color || pixelAt(img,1199-x,799-y)!=color) { [style] return 152+style; }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
        [paintUndo] if (!paintUndo()) { [] return 156; }
        [style] style = style+1;
    }
    [setBrushStyle] setBrushStyle(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [] return 0;
}

unverified proc checkResponses(img) uses [pressureCurve,setPressureCurve,brushResponse,setPenPressure,setSmoothLevel,smoothLevel,smoothing,paintDown,paintMove,paintUp,paintUndo,pixelAt] {
    [pressureCurve,setPressureCurve,smoothLevel,setSmoothLevel] if (pressureCurve() || setPressureCurve(3) ||
        smoothLevel() || setSmoothLevel(3)) { [] return 161; }
    [] var curve = 0;
    [curve] while (curve<3) {
        [brushResponse,curve] if (brushResponse(0,curve) || brushResponse(256,curve)!=256) { [] return 162; }
        [] var value = 1;
        [value] while (value<=256) {
            [brushResponse,curve,value] if (brushResponse(value,curve)<brushResponse(value-1,curve)) { [] return 163; }
            [value] value = value+1;
        }
        [setPressureCurve,curve] setPressureCurve(curve);
        [setPenPressure] setPenPressure(128);
        [paintDown] paintDown(100,300,21,0,100,0);
        [paintUp,pixelAt,img,curve,paintUndo] if (!paintUp() || (pixelAt(img,100,313)==4278190080)!=(curve==1) ||
            (pixelAt(img,100,308)==4278190080)!=(curve!=2) || !paintUndo()) { [] return 164; }
        [curve] curve = curve+1;
    }
    [setPenPressure] setPenPressure(256);
    [setPressureCurve] setPressureCurve(0);
    [setSmoothLevel,smoothing,smoothLevel] if (!setSmoothLevel(2) || !smoothing() || smoothLevel()!=2) { [] return 165; }
    [paintDown] paintDown(100,300,2,0,100,0);
    [paintMove] paintMove(200,300);
    [pixelAt,img,paintUp,paintUndo] if (pixelAt(img,190,300)!=4294967295 ||
        !paintUp() || pixelAt(img,200,300)!=4278190080 || !paintUndo()) { [] return 166; }
    [setSmoothLevel] setSmoothLevel(0);
    [] return 0;
}

unverified proc checkSpacing(img) uses [brushSpacing,setBrushSpacing,brushLength,paintDown,paintMove,paintUp,paintUndo,pixelAt,setBrushSymmetry,paintLineDown,paintSegment] {
    [brushSpacing,setBrushSpacing,brushLength] if (brushSpacing() || setBrushSpacing(-1) ||
        setBrushSpacing(301) || !setBrushSpacing(200) || brushLength(3,-4)!=1280) { [] return 171; }
    // Three-pixel radius at 200% diameter gives centers every 12 pixels.
    // Fractional travel carries between samples and around corners.
    [setBrushSymmetry] setBrushSymmetry(1);
    [paintDown] paintDown(100,300,3,0,100,0);
    [paintMove] paintMove(107,300);
    [paintMove] paintMove(135,300);
    [paintMove] paintMove(135,313);
    [paintUp,pixelAt,img,paintUndo] if (!paintUp() || pixelAt(img,106,300)!=4294967295 ||
        pixelAt(img,112,300)!=4278190080 || pixelAt(img,124,300)!=4278190080 ||
        pixelAt(img,135,301)!=4278190080 || pixelAt(img,135,307)!=4294967295 ||
        pixelAt(img,1064,313)!=4278190080 || !paintUndo()) { [] return 172; }
    // Geometric lines always stay solid and unmirrored.
    [paintLineDown] paintLineDown(100,300,3,0,100);
    [paintSegment] paintSegment(100,300,148,300,3,3);
    [paintUp,pixelAt,img,paintUndo] if (!paintUp() || pixelAt(img,106,300)!=4278190080 ||
        pixelAt(img,1099,300)!=4294967295 || !paintUndo()) { [] return 173; }
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [] return 0;
}

unverified proc checkImageTip(raw) uses [tipReady,useSavedTip,installTip,store32,setBrushSymmetry,setBrushSpacing,setPenPressure,paintDown,paintMove,paintUp,paintUndo,paintRedo,layerPointer,pixelAt,brushStyle,setBrushStyle,prepareTip,tipStamp,symbol,abiCall,stackInfo] {
    [tipReady,useSavedTip,installTip,raw] if (tipReady() || useSavedTip() ||
        installTip(raw,257,1) || installTip(raw,5,5)) { [] return 201; }
    // An asymmetric alpha mask with pigment in a corner outside the
    // circle of a round nib. Source RGB is ignored in favor of the ink.
    [store32,raw] store32(raw,0,4294967295);
    [store32,raw] store32(raw,48,2155905152);
    [installTip,raw,brushStyle] if (!installTip(raw,5,5) || brushStyle()!=4) { [] return 202; }
    [layerPointer] var ptr = layerPointer(0);
    [setBrushSymmetry] setBrushSymmetry(1);
    [setBrushSpacing] setBrushSpacing(200);
    [paintDown] paintDown(100,200,2,16711680,100,0);
    [paintMove] paintMove(124,200);
    [paintUp,pixelAt,ptr] if (!paintUp() || pixelAt(ptr,98,198)!=4294901760 ||
        pixelAt(ptr,100,200)!=2155872256 || pixelAt(ptr,102,198) ||
        pixelAt(ptr,106,198)!=4294901760 || pixelAt(ptr,1101,198)!=4294901760 ||
        pixelAt(ptr,1077,198)!=4294901760) { [] return 203; }
    [paintDown] paintDown(100,200,2,0,100,1);
    [paintUp,pixelAt,ptr,paintUndo,paintRedo] if (!paintUp() || pixelAt(ptr,98,198) ||
        pixelAt(ptr,1101,198) || pixelAt(ptr,100,200)!=1077936128 ||
        !paintUndo() || !paintRedo() || !paintUndo() || !paintUndo()) { [] return 204; }
    [setBrushSymmetry] setBrushSymmetry(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setPenPressure] setPenPressure(128);
    [paintDown] paintDown(100,240,7,0,100,0);
    [paintUp,pixelAt,ptr,paintUndo] if (!paintUp() || pixelAt(ptr,96,236)!=4278190080 ||
        pixelAt(ptr,93,233) || !paintUndo()) { [] return 205; }
    [setPenPressure] setPenPressure(256);
    // A fully opaque tip uses inverse brightness. Reject an empty white
    // replacement without damaging the last valid tip.
    [abiCall,symbol,raw] abiCall(symbol("memset"),raw,255,262144,0,0,0,0);
    [installTip,raw,prepareTip,tipStamp] if (installTip(raw,5,5) || !prepareTip(2) ||
        tipStamp[0]!=255 || tipStamp[12]!=128) { [] return 206; }
    [store32,raw] store32(raw,0,4286611584);
    [store32,raw] store32(raw,48,4278190080);
    [installTip,raw,setBrushStyle,useSavedTip] if (!installTip(raw,5,5) || !setBrushStyle(0) ||
        !useSavedTip()) { [] return 207; }
    [paintDown] paintDown(100,200,2,255,100,0);
    [paintMove] paintMove(110,200);
    [paintUp,pixelAt,ptr,paintUndo] if (!paintUp() || pixelAt(ptr,100,200)!=4278190335 ||
        pixelAt(ptr,105,200)!=4278190335 || pixelAt(ptr,98,198)!=2130706559 ||
        pixelAt(ptr,99,199) || !paintUndo()) { [] return 208; }
    // Maximal and non-square masks keep their proportions and safely
    // cover the extreme row and column of the scaled stamp.
    [store32,raw] store32(raw,262140,0);
    [installTip,raw,prepareTip,tipStamp] if (!installTip(raw,256,256) || !prepareTip(100) ||
        tipStamp[0]!=255 || tipStamp[40400]>=255 || !tipStamp[40400]) { [] return 209; }
    [store32,raw] store32(raw,0,4278190080);
    [store32,raw] store32(raw,4,4278190080);
    [store32,raw] store32(raw,8,4278190080);
    [installTip,raw,prepareTip,tipStamp] if (!installTip(raw,3,1) || !prepareTip(4) ||
        tipStamp[26] || tipStamp[27]!=255 || tipStamp[53]!=255 || tipStamp[54]) { [] return 210; }
    [stackInfo] stackInfo[2] = 1;
    [paintDown,paintUp] if (paintDown(100,200,5,0,100,0) || paintUp()) { [] return 211; }
    [stackInfo] stackInfo[2] = 0;
    [setBrushStyle] setBrushStyle(0);
    [] return 0;
}

// Each paper test starts with a single empty layer. Include a partial tile
// at the far edge to catch stale paper after a switch or history replay.
unverified proc rewindPaper() uses [historyCursor,paintUndo,paintDirty,layerCount] {
    [historyCursor] while (historyCursor[1]) {
        [paintUndo] if (!paintUndo()) { [] return 0; }
    }
    [historyCursor] historyCursor[2] = 0;
    [paintDirty,layerCount] return !paintDirty() && layerCount()==1;
}
unverified proc checkPaper(img) uses [transparentPaper,setPaperTransparent,togglePaper,pixelAt,paintDirty,paintDown,paintUp,paintClear,paintUndo,paintRedo,rewindPaper] {
    [transparentPaper,setPaperTransparent,pixelAt,img,paintDirty,paintUndo] if (transparentPaper() ||
        setPaperTransparent(-1) || setPaperTransparent(2) || !setPaperTransparent(1) ||
        pixelAt(img,128,64) || !setPaperTransparent(0) || pixelAt(img,0,0)!=4294967295 ||
        paintDirty() || paintUndo()) { [] return 212; }
    [togglePaper,transparentPaper,paintDirty,pixelAt,img,paintUndo,paintRedo] if (!togglePaper() ||
        !transparentPaper() || !paintDirty() || pixelAt(img,128,64) || !paintUndo() ||
        transparentPaper() || paintDirty() || pixelAt(img,128,64)!=4294967295 ||
        !paintRedo() || !transparentPaper() || pixelAt(img,0,0)) { [] return 213; }
    [paintDown,paintUp,pixelAt,img,paintUndo] if (!paintDown(64,21,4,16711680,50,0) ||
        pixelAt(img,63,21)!=2155872256 || !paintUp() || !paintDown(64,21,4,0,100,1) ||
        pixelAt(img,64,21) || !paintUp() || !paintUndo() || pixelAt(img,64,21)!=2155872256) { [] return 214; }
    [paintClear,pixelAt,img,paintUndo,paintRedo,rewindPaper,transparentPaper] if (!paintClear() ||
        pixelAt(img,63,21) || !paintUndo() || pixelAt(img,63,21)!=2155872256 || !paintRedo() ||
        pixelAt(img,64,21) || !rewindPaper() || transparentPaper() ||
        pixelAt(img,128,64)!=4294967295) { [] return 215; }
    [] return 0;
}

unverified proc checkPaperBlend(img) uses [setPaperTransparent,layerAdd,paintDown,paintUp,layerSetOpacity,layerSetMode,pixelAt,layerToggle,layerTile,paintUndo,paintRedo,rewindPaper] {
    // Against transparent paper, overlap alone receives the blend function.
    // The two half-alpha colors become (128,32,64,96) and (128,96,64,32).
    [setPaperTransparent,paintDown,paintUp,layerAdd,layerSetOpacity,pixelAt,img] if (!setPaperTransparent(1) ||
        !paintDown(21,21,4,4227264,50,0) || !paintUp() || pixelAt(img,21,21)!=2149597280 ||
        !layerAdd() || !layerSetOpacity(75) || !paintDown(21,21,4,12615744,50,0) ||
        pixelAt(img,21,21)!=2958841940 || !paintUp()) { [] return 216; }
    [layerTile] layerTile(0);
    [pixelAt,img,layerSetMode] if (pixelAt(img,21,21)!=2958841940 ||
        !layerSetMode(1) || pixelAt(img,21,21)!=2957069393 ||
        !layerSetMode(2) || pixelAt(img,21,21)!=2959041647 ||
        !layerSetMode(3) || pixelAt(img,21,21)!=2957662310 ||
        !layerSetMode(4) || pixelAt(img,21,21)!=2957269076 ||
        !layerSetMode(5) || pixelAt(img,21,21)!=2958841964) { [] return 217; }
    [layerToggle,paintUndo,paintRedo,pixelAt,img,rewindPaper] if (!layerToggle(0) ||
        pixelAt(img,21,21)!=1615343640 || !paintUndo() || pixelAt(img,21,21)!=2958841964 ||
        !paintRedo() || pixelAt(img,21,21)!=1615343640 || !rewindPaper()) { [] return 218; }
    [] return 0;
}

unverified proc checkPaperMask(img) uses [selectBox,bucket,deselect,paintDown,paintUp,layerAdd,layerSetOpacity,bindMask,layerToggle,pixelAt,layerTile,layerFlatten,layerCount,layerPointer,togglePaper,paintUndo,paintRedo,rewindPaper,setPaperTransparent,slotTag] {
    [selectBox,bucket,deselect,paintDown,paintUp,layerAdd,layerSetOpacity,bindMask,layerToggle] if (
        !selectBox(0,0,63,63) || !bucket(0,0,65280,100) || !deselect() ||
        !paintDown(92,20,5,16711680,50,0) || !paintUp() || !layerAdd() ||
        !layerSetOpacity(50) || !bindMask(0) || !layerToggle(0)) { [] return 219; }
    // The hidden source contributes only its alpha. Check the brush and
    // tile redraw against the same masked, half-opacity blue.
    [paintDown,pixelAt,img,paintUp] if (!paintDown(92,20,10,255,50,0) ||
        pixelAt(img,92,20)!=536870944 || pixelAt(img,99,20) || !paintUp()) { [] return 220; }
    [layerTile] layerTile(1);
    [pixelAt,img,layerToggle] if (pixelAt(img,92,20)!=536870944 ||
        !layerToggle(0) || pixelAt(img,0,0)!=4278255360) { [] return 221; }
    [pixelAt,img] var mixed = pixelAt(img,92,20);
    [mixed,layerFlatten,layerCount,layerPointer,pixelAt,slotTag] if (mixed/16777216!=144 ||
        !layerFlatten() || layerCount()!=1 || pixelAt(layerPointer(0),92,20)!=mixed ||
        slotTag(0,0)!=2 || slotTag(0,1)!=1 || slotTag(0,2) || slotTag(0,5)) { [] return 222; }
    [togglePaper,pixelAt,img,paintUndo,paintRedo,layerCount,mixed] if (!togglePaper() ||
        pixelAt(img,128,64)!=4294967295 || pixelAt(img,92,20)/16777216!=255 ||
        !paintUndo() || pixelAt(img,92,20)!=mixed || pixelAt(img,128,64) ||
        !paintUndo() || layerCount()!=2 || pixelAt(img,92,20)!=mixed || !paintRedo() ||
        pixelAt(img,92,20)!=mixed || pixelAt(img,128,64)) { [] return 223; }
    [rewindPaper,setPaperTransparent] if (!rewindPaper() || !setPaperTransparent(0)) { [] return 224; }
    [] return 0;
}

unverified proc main() uses [nativeInit,paintInit,setExtent,restoreExtent,checkExtents,paintSaved,checkFullRaster,checkGradient,checkSelection,checkBlend,checkLock,checkTablet,checkLayers,checkImport,checkRevision,checkStroke,checkMirror,checkMirrorNibs,checkResponses,checkSpacing,checkCoverage,checkHistory,num,put,checkLayerNames,memAlloc,checkImageTip,memFree,checkPaper,checkPaperBlend,checkPaperMask,checkBlendProducts,checkNormalFastPath] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [setExtent] var token = setExtent(4096,2304);
    [paintInit] var img = paintInit();
    [img,token] if (!img || !token) { [] return 2; }
    [checkExtents,img] var failed = checkExtents(img);
    [setExtent] setExtent(129,65);
    [failed] if (!failed) { [checkPaper,img] failed = checkPaper(img); }
    [failed] if (!failed) { [checkNormalFastPath] failed = checkNormalFastPath(); }
    [failed] if (!failed) { [checkPaperBlend,img] failed = checkPaperBlend(img); }
    [failed] if (!failed) { [checkBlendProducts] failed = checkBlendProducts(); }
    [failed] if (!failed) { [checkPaperMask,img] failed = checkPaperMask(img); }
    [restoreExtent,token] restoreExtent(token);
    [failed] if (!failed) { [checkLayerNames] failed = checkLayerNames(); }
    [failed] if (!failed) { [checkStroke,img] failed = checkStroke(img); }
    [failed] if (!failed) { [checkMirror,img] failed = checkMirror(img); }
    [failed] if (!failed) { [checkMirrorNibs,img] failed = checkMirrorNibs(img); }
    [failed] if (!failed) { [checkResponses,img] failed = checkResponses(img); }
    [failed] if (!failed) { [checkSpacing,img] failed = checkSpacing(img); }
    [failed] if (!failed) {
        [memAlloc] var raw = memAlloc(262144);
        [raw] if (!raw) { [] return 200; }
        [checkImageTip,raw] failed = checkImageTip(raw);
        [memFree,raw] memFree(raw);
    }
    [failed] if (!failed) { [checkFullRaster,img] failed = checkFullRaster(img); }
    [failed] if (!failed) { [checkCoverage,img] failed = checkCoverage(img); }
    [failed] if (!failed) { [checkHistory,img] failed = checkHistory(img); }
    [paintSaved] paintSaved();
    [failed] if (!failed) { [checkRevision] failed = checkRevision(); }
    [failed] if (!failed) { [checkLayers,img] failed = checkLayers(img); }
    [failed] if (!failed) { [checkImport,img] failed = checkImport(img); }
    [failed] if (!failed) { [checkTablet,img] failed = checkTablet(img); }
    [failed] if (!failed) { [checkBlend,img] failed = checkBlend(img); }
    [failed] if (!failed) { [checkLock,img] failed = checkLock(img); }
    [failed] if (!failed) { [checkSelection,img] failed = checkSelection(img); }
    [failed] if (!failed) { [checkGradient,img] failed = checkGradient(img); }
    [failed] if (failed) {
        [put] put("paint test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("paint tests passed\n");
    [] return 0;
}
