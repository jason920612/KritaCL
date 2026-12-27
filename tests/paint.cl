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

unverified proc main() uses [nativeInit,paintInit,paintSaved,checkRevision,checkStroke,checkCoverage,checkHistory,num,put] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [paintInit] var img = paintInit();
    [img] if (!img) { [] return 2; }
    [checkStroke,img] var failed = checkStroke(img);
    [failed] if (!failed) { [checkCoverage,img] failed = checkCoverage(img); }
    [failed] if (!failed) { [checkHistory,img] failed = checkHistory(img); }
    [paintSaved] paintSaved();
    [failed] if (!failed) { [checkRevision] failed = checkRevision(); }
    [failed] if (failed) {
        [put] put("paint test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("paint tests passed\n");
    [] return 0;
}
