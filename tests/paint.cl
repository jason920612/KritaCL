// Tests use the same memory boundary and brush path as the window.
unverified proc pixelAt(img,x,y) uses [load32,rasterOffset] {
    [load32,img,rasterOffset,x,y] return load32(img,rasterOffset(x,y));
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

unverified proc checkLayers(img) uses [layerCount,layerActive,layerId,layerVisible,layerOpacity,layerPointer,layerAdd,layerShift,layerDelete,layerSelect,layerToggle,layerSetOpacity,paintDown,paintUp,paintUndo,paintRedo,pixelAt,paintClear] {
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
    [layerAdd,layerCount] if (!layerAdd() || !layerAdd() || !layerAdd() || layerCount()!=4 || layerAdd()) { [] return 62; }
    [] return 0;
}

unverified proc checkImport(img) uses [memAlloc,memFree,store32,copyMem,layerImport,paintUndo,paintRedo,pixelAt,paintDown,paintUp,paintClear] {
    [memAlloc] var src = memAlloc(3840000);
    [src] if (!src) { [] return 71; }
    [store32,src] store32(src,0,4278255360);
    [] var filled = 4;
    [filled] while (filled<3840000) {
        [filled] var step = filled>3840000-filled ? 3840000-filled : filled;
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

unverified proc main() uses [nativeInit,paintInit,paintSaved,checkTablet,checkLayers,checkImport,checkRevision,checkStroke,checkCoverage,checkHistory,num,put] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [paintInit] var img = paintInit();
    [img] if (!img) { [] return 2; }
    [checkStroke,img] var failed = checkStroke(img);
    [failed] if (!failed) { [checkCoverage,img] failed = checkCoverage(img); }
    [failed] if (!failed) { [checkHistory,img] failed = checkHistory(img); }
    [paintSaved] paintSaved();
    [failed] if (!failed) { [checkRevision] failed = checkRevision(); }
    [failed] if (!failed) { [checkLayers,img] failed = checkLayers(img); }
    [failed] if (!failed) { [checkImport,img] failed = checkImport(img); }
    [failed] if (!failed) { [checkTablet,img] failed = checkTablet(img); }
    [failed] if (failed) {
        [put] put("paint test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("paint tests passed\n");
    [] return 0;
}
