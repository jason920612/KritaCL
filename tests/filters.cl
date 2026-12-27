// All fixtures go through the same selection, fill, composite, and history
// APIs as interactive edits. Assertions read premultiplied layer storage.
unverified proc readSample(ptr,x,y) uses [load32,rasterOffset] {
    [load32,ptr,rasterOffset,x,y] return load32(ptr,rasterOffset(x,y));
}
unverified proc colorCases(ptr) uses [selectBox,bucket,layerToggleLock,filterLayer,readSample,paintUndo,paintRedo] {
    [selectBox] selectBox(10,10,11,10);
    [bucket] bucket(10,10,16711680,50);
    [selectBox] selectBox(10,10,10,10);
    [layerToggleLock] layerToggleLock(0);
    [] var id = 0;
    [id] while (id<5) {
        // A half-transparent red pixel, transformed without changing alpha.
        [id] var expected = id==0 ? 2147516544 : id==1 ? 2150049575 :
            id==2 ? 2150772003 : id==3 ? 2155876368 : 2154823680;
        [filterLayer,id,readSample,ptr,expected] if (!filterLayer(id) ||
            readSample(ptr,10,10)!=expected || readSample(ptr,11,10)!=2155872256) { [id] return 10+id; }
        [paintUndo,paintRedo,readSample,ptr,expected] if (!paintUndo() || readSample(ptr,10,10)!=2155872256 ||
            !paintRedo() || readSample(ptr,10,10)!=expected || !paintUndo()) { [id] return 15+id; }
        [id] id = id+1;
    }
    [layerToggleLock] layerToggleLock(0);
    [] return 0;
}

unverified proc convolutionCases(ptr) uses [selectBox,bucket,filterLayer,readSample,paintUndo,layerToggleLock,layerToggle,docWidth,docHeight] {
    [selectBox] selectBox(30,30,30,30);
    [bucket] bucket(30,30,16711680,100);
    [selectBox] selectBox(29,29,31,31);
    // One red impulse on transparent black: expected 4/16, 2/16, 1/16
    // coverage at the center, cardinal neighbors, and diagonal neighbors.
    [filterLayer,readSample,ptr] if (!filterLayer(5) || readSample(ptr,30,30)!=1077936128 ||
        readSample(ptr,30,29)!=538968064 || readSample(ptr,31,31)!=269484032 ||
        readSample(ptr,32,30)!=0) { [] return 21; }
    [paintUndo] paintUndo();
    [layerToggleLock] layerToggleLock(0);
    [filterLayer,readSample,ptr] if (filterLayer(5) || readSample(ptr,30,30)!=4294901760 ||
        readSample(ptr,31,31)) { [] return 22; }
    [layerToggleLock] layerToggleLock(0);

    // Sharpen a gray center on opaque black, then undo the whole operation.
    [selectBox] selectBox(40,40,42,42);
    [bucket] bucket(40,40,0,100);
    [selectBox] selectBox(41,41,41,41);
    [bucket] bucket(41,41,6579300,100);
    [selectBox] selectBox(40,40,42,42);
    [filterLayer,readSample,ptr,paintUndo] if (!filterLayer(6) || readSample(ptr,41,41)!=4289703855 ||
        readSample(ptr,40,40)!=4278190080 || !paintUndo() || readSample(ptr,41,41)!=4284769380) {
        [] return 23;
    }
    [layerToggle] layerToggle(0);
    [filterLayer] if (filterLayer(0) || filterLayer(5)) { [] return 24; }
    [layerToggle] layerToggle(0);

    // A corner samples the final row and column twice, including on a
    // one-pixel selection. Nothing may read beyond the memory buffer.
    [docWidth] var x = docWidth()-1;
    [docHeight] var y = docHeight()-1;
    [selectBox,x,y] selectBox(x,y,x,y);
    [bucket,x,y] bucket(x,y,16711680,100);
    [filterLayer] if (filterLayer(5) || filterLayer(6)) { [] return 25; }
    [selectBox,x,y] selectBox(x-2,y-2,x,y);
    [filterLayer,readSample,ptr,x,y] if (!filterLayer(5) || readSample(ptr,x,y)!=2408513536) {
        [] return 26;
    }
    [] return 0;
}

unverified proc geometricCases(ptr) uses [selectBox,bucket,rotateLayer,moveLayer,readSample,paintUndo,paintRedo,layerToggleLock,deselect] {
    [selectBox] selectBox(100,100,100,100);
    [bucket] bucket(100,100,16711680,100);
    [selectBox] selectBox(100,102,100,102);
    [bucket] bucket(100,102,255,100);
    [selectBox] selectBox(103,100,103,100);
    [bucket] bucket(103,100,65280,100);
    [selectBox] selectBox(100,100,102,102);
    [rotateLayer,readSample,ptr] if (!rotateLayer(1) || readSample(ptr,102,100)!=4294901760 ||
        readSample(ptr,100,100)!=4278190335 || readSample(ptr,103,100)!=4278255360) { [] return 31; }
    [rotateLayer,readSample,ptr] if (!rotateLayer(0) || readSample(ptr,100,100)!=4294901760 ||
        readSample(ptr,100,102)!=4278190335 || readSample(ptr,102,100)) { [] return 32; }

    // Translation copies from the pre-edit snapshot. Clipped pixels vanish,
    // vacated pixels become transparent, and external pixels stay untouched.
    [moveLayer,readSample,ptr] if (!moveLayer(1,-1) || readSample(ptr,100,100) ||
        readSample(ptr,100,102) || readSample(ptr,101,101)!=4278190335 ||
        readSample(ptr,103,100)!=4278255360) { [] return 33; }
    [paintUndo,paintRedo,readSample,ptr] if (!paintUndo() || readSample(ptr,100,100)!=4294901760 ||
        !paintRedo() || readSample(ptr,101,101)!=4278190335) { [] return 34; }
    [layerToggleLock] layerToggleLock(0);
    [moveLayer,rotateLayer] if (moveLayer(1,0) || rotateLayer(0)) { [] return 35; }
    [layerToggleLock] layerToggleLock(0);
    [moveLayer,readSample,ptr,paintUndo] if (!moveLayer(2147483647,-2147483648) ||
        readSample(ptr,101,101) || !paintUndo()) { [] return 36; }

    [deselect] deselect();
    [rotateLayer,readSample,ptr,paintUndo] if (!rotateLayer(1) || readSample(ptr,101,101) ||
        !paintUndo() || readSample(ptr,101,101)!=4278190335) { [] return 37; }
    [] return 0;
}

unverified proc main() uses [nativeInit,setExtent,paintInit,layerPointer,filterLayer,moveLayer,colorCases,convolutionCases,geometricCases,put,num] {
    // Maximum row length exercises every slot in the Gaussian line buffer.
    [nativeInit,setExtent,paintInit] if (!nativeInit() || !setExtent(4096,1024) || !paintInit()) { [] return 1; }
    [layerPointer] var ptr = layerPointer(0);
    [filterLayer,moveLayer] if (filterLayer(-1) || filterLayer(7) || moveLayer(0,0)) { [] return 2; }
    [colorCases,ptr] var failed = colorCases(ptr);
    [failed] if (!failed) { [convolutionCases,ptr] failed = convolutionCases(ptr); }
    [failed] if (!failed) { [geometricCases,ptr] failed = geometricCases(ptr); }
    [failed] if (failed) {
        [put] put("filter test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("filter and transform tests passed\n");
    [] return 0;
}
