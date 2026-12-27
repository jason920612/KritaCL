unverified proc affineAt(ptr,x,y) uses [load32,rasterOffset] {
    [load32,ptr,rasterOffset,x,y] return load32(ptr,rasterOffset(x,y));
}
unverified proc affinePoint(x,y,color,pct) uses [selectBox,bucket] {
    [selectBox,x,y] selectBox(x,y,x,y);
    [bucket,x,y,color,pct] return bucket(x,y,color,pct);
}

unverified proc checkTrig() uses [affineSin,affineBlend] {
    [affineSin] if (affineSin(0) || affineSin(180) || affineSin(360) ||
        affineSin(90)!=16777216 || affineSin(-90)!= -16777216 ||
        affineSin(15)!=4342263 || affineSin(-45)!= -11863283 ||
        affineSin(120)!=14529495 || affineSin(390)!=8388608) { [] return 11; }
    [] var i = 0;
    [i] while (i<=360) {
        [affineSin,i] var sine = affineSin(i);
        [affineSin,i] var cosine = affineSin(i+90);
        [sine,cosine] var length = sine*sine+cosine*cosine;
        [length,affineSin,sine,i] if (length<281474951710656 || length>281475001710656 ||
            affineSin(-i)!= -sine) { [] return 12; }
        [i] i = i+1;
    }
    // A single non-transparent tap with quarter weight should remain
    // saturated red when viewed in straight-alpha color.
    [affineBlend] if (affineBlend(0,0,0,4294901760,32768,32768)!=1077936128 ||
        affineBlend(2155872256,4278190335,0,0,32768,0)!=3225419904) { [] return 13; }
    [] return 0;
}

unverified proc checkScale(ptr) uses [affinePoint,selectBox,selection,paintSaved,paintDirty,affineLayer,affineAt,paintUndo,paintRedo] {
    [affinePoint] if (!affinePoint(99,100,65280,100) || !affinePoint(100,100,16777215,100) ||
        !affinePoint(101,100,16711680,50) || !affinePoint(102,100,255,100)) { [] return 21; }
    [selectBox] selectBox(100,100,104,100);
    [paintSaved] paintSaved();
    [affineLayer,paintDirty] if (affineLayer(100,100,0,0) || affineLayer(100,100,-360,1) ||
        affineLayer(0,100,90,1) || affineLayer(100,1001,90,0) || affineLayer(100,100,361,1) ||
        affineLayer(50,50,0,2) || paintDirty()) { [] return 22; }
    // Nearest picks the higher-index sample at exactly half a pixel.
    [affineLayer,affineAt,ptr,paintDirty,selection] if (!affineLayer(200,100,0,0) || !paintDirty() ||
        affineAt(ptr,99,100)!=4278255360 || affineAt(ptr,100,100)!=2155872256 ||
        affineAt(ptr,101,100)!=4278190335 || affineAt(ptr,103,100) ||
        !selection[0] || selection[1]!=100 || selection[3]!=104) { [] return 23; }
    [paintUndo,paintDirty,affineAt,ptr,paintRedo] if (!paintUndo() || paintDirty() ||
        affineAt(ptr,100,100)!=4294967295 || !paintRedo() || !paintUndo()) { [] return 24; }
    // Bilinear mixes the original premultiplied red and blue. Its right
    // edge interpolates with the transparent pixel at x=103.
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(200,100,0,1) ||
        affineAt(ptr,101,100)!=3225419904 || affineAt(ptr,103,100)!=2147483776 ||
        !paintUndo()) { [] return 25; }
    // Half a pixel beyond the selection is transparent. The green neighbor
    // immediately outside it must neither contaminate the ink nor change.
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(80,100,0,1) ||
        affineAt(ptr,100,100)!=2155905152 || affineAt(ptr,99,100)!=4278255360 ||
        !paintUndo()) { [] return 26; }
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(50,100,0,0) ||
        affineAt(ptr,100,100) || affineAt(ptr,101,100)!=4294967295 ||
        affineAt(ptr,102,100)!=4278190335 || !paintUndo()) { [] return 27; }
    [] return 0;
}

unverified proc checkAngles(ptr) uses [affinePoint,selectBox,affineLayer,affineAt,paintUndo,paintRedo,layerToggle,layerSetOpacity,layerToggleLock] {
    [affinePoint] if (!affinePoint(232,220,16711680,100) || !affinePoint(220,206,255,100)) { [] return 31; }
    [selectBox] selectBox(181,181,259,259);
    [layerToggleLock] layerToggleLock(0);
    [affineLayer] if (affineLayer(100,100,15,1)) { [] return 32; }
    [layerToggleLock] layerToggleLock(0);
    [layerToggle] layerToggle(0);
    [affineLayer] if (affineLayer(125,125,0,0)) { [] return 33; }
    [layerToggle] layerToggle(0);
    [layerSetOpacity] layerSetOpacity(0);
    [affineLayer] if (affineLayer(125,100,-45,1)) { [] return 34; }
    [layerSetOpacity] layerSetOpacity(100);
    // Clockwise-positive in top-left coordinates.
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(100,100,15,0) ||
        affineAt(ptr,232,223)!=4294901760 || affineAt(ptr,232,220) || !paintUndo() ||
        !affineLayer(100,100,-15,0) || affineAt(ptr,232,217)!=4294901760 || !paintUndo()) { [] return 35; }
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(100,100,45,0) ||
        affineAt(ptr,230,210)!=4278190335 || !paintUndo() || !affineLayer(100,100,-45,0) ||
        affineAt(ptr,210,210)!=4278190335 || !paintUndo()) { [] return 36; }
    // Scale X first, then rotate. Undo must revert both operations at once.
    [affineLayer,affineAt,ptr,paintUndo,paintRedo] if (!affineLayer(200,100,90,1) ||
        affineAt(ptr,220,244)!=4294901760 || affineAt(ptr,234,220)!=4278190335 ||
        !paintUndo() || affineAt(ptr,232,220)!=4294901760 || !paintRedo() || !paintUndo()) { [] return 37; }
    // Non-preset angle and unequal scales still preserve premultiplied color.
    [affineLayer] if (!affineLayer(131,73,37,1)) { [] return 38; }
    [] var y = 181;
    [] var count = 0;
    [y] while (y<=259) {
        [] var x = 181;
        [x] while (x<=259) {
            [affineAt,ptr,x,y] var pixel = affineAt(ptr,x,y);
            [pixel] if (pixel) {
                [pixel] if (pixel/16777216!=pixel/65536%256+pixel%256 || pixel/256%256) { [] return 39; }
                [count] count = count+1;
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [count,paintUndo] return count>2 && paintUndo() ? 0 : 40;
}

unverified proc checkBorders(ptr) uses [affinePoint,selectBox,deselect,affineLayer,affineAt,paintUndo,paintDirty,paintSaved,docWidth,docHeight] {
    [docWidth] var x = docWidth()-1;
    [docHeight] var y = docHeight()-1;
    [affinePoint,x,y] if (!affinePoint(0,0,16711680,100) || !affinePoint(x,y,16711680,100)) { [] return 41; }
    [affineLayer] if (affineLayer(1,1,45,1)) { [] return 42; }
    [selectBox,x,y] selectBox(x-4,y-4,x,y);
    [affineLayer,affineAt,ptr,paintUndo,x,y] if (!affineLayer(80,80,0,1) ||
        affineAt(ptr,x,y)!=1077936128 || !paintUndo()) { [] return 43; }
    [selectBox] selectBox(0,0,4,4);
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(80,80,0,1) ||
        affineAt(ptr,0,0)!=1077936128 || !paintUndo()) { [] return 44; }
    // Even-width, even-height selection: the center is between pixels.
    [selectBox] selectBox(0,0,3,3);
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(100,100,90,1) ||
        affineAt(ptr,3,0)!=4294901760 || affineAt(ptr,0,0) || !paintUndo()) { [] return 45; }
    [deselect] deselect();
    [paintSaved] paintSaved();
    [affineLayer,affineAt,ptr,paintUndo,paintDirty,x,y] if (!affineLayer(100,100,180,1) ||
        affineAt(ptr,x-101,y-100)!=2155872256 || !paintUndo() || paintDirty()) { [] return 46; }
    // Exercise worst-case source distances at the smallest accepted scale.
    [affineLayer,affineAt,ptr,paintUndo,x,y] if (!affineLayer(1,1,37,1) ||
        affineAt(ptr,x,y) || !paintUndo() || affineAt(ptr,x,y)!=4294901760) { [] return 47; }
    [] return 0;
}

unverified proc checkAffineEllipse(ptr) uses [selectBox,selectEllipse,affinePoint,bucket,affineLayer,affineAt,paintUndo] {
    [selectBox] selectBox(410,310,418,318);
    [bucket] bucket(410,310,65280,100);
    [affinePoint] affinePoint(410,310,255,100);
    [selectEllipse] selectEllipse(410,310,418,318);
    [bucket] bucket(414,314,16711680,100);
    // A flat red circle has quarter-turn symmetry, even when the bounding
    // box contains an asymmetric blue corner outside it.
    [affineLayer] if (affineLayer(100,100,90,0)) { [] return 51; }
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(66,100,0,0) ||
        affineAt(ptr,412,310) || affineAt(ptr,413,310)!=4294901760 ||
        affineAt(ptr,410,310)!=4278190335 || !paintUndo()) { [] return 52; }
    // At 80% the source lies halfway between x=411 (excluded) and
    // x=412 (red). Excluded green must become transparency in this tap.
    [affineLayer,affineAt,ptr,paintUndo] if (!affineLayer(80,100,0,1) ||
        affineAt(ptr,412,310)!=2155872256 || affineAt(ptr,411,310)!=4278255360 ||
        affineAt(ptr,410,310)!=4278190335 || !paintUndo()) { [] return 53; }
    [] return 0;
}

unverified proc main() uses [nativeInit,setExtent,paintInit,layerPointer,checkTrig,checkScale,checkAngles,checkBorders,checkAffineEllipse,num,put] {
    [nativeInit,setExtent,paintInit] if (!nativeInit() || !setExtent(1024,4096) || !paintInit()) { [] return 1; }
    [layerPointer] var ptr = layerPointer(0);
    [checkTrig] var failed = checkTrig();
    [failed] if (!failed) { [checkScale,ptr] failed = checkScale(ptr); }
    [failed] if (!failed) { [checkAngles,ptr] failed = checkAngles(ptr); }
    [failed] if (!failed) { [checkBorders,ptr] failed = checkBorders(ptr); }
    [failed] if (!failed) { [checkAffineEllipse,ptr] failed = checkAffineEllipse(ptr); }
    [failed] if (failed) {
        [put] put("affine test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("affine scale, rotation and resampling tests passed\n");
    [] return 0;
}
