// A merge only changes the lower plane. The upper plane is hidden, but
// undo still owns every one of its bytes. Recycle that slot after changing
// dimensions, including a shorter extent that leaves most of it offscreen.
unverified proc reuseEqual(a,b) uses [abiCall,symbol,docBytes] {
    [a,b,abiCall,symbol,docBytes] return a && b && !abiCall(symbol("memcmp"),a,b,docBytes(),0,0,0,0);
}

unverified proc reuseSaved(lo,hi,expected) uses [docWidth,docHeight,docBytes,layerPointer,layerCount,layerActive,paintDirty,reuseEqual,paper] {
    [docWidth,docHeight,layerCount,layerActive,paintDirty] if (docWidth()!=131 || docHeight()!=73 ||
        layerCount()!=2 || layerActive()!=1 || paintDirty()) { [] return 0; }
    [docBytes] var size = docBytes();
    [layerPointer,lo,hi,expected,size,reuseEqual,paper] return layerPointer(0)==lo && layerPointer(1)==hi &&
        reuseEqual(lo,expected) && reuseEqual(hi,expected+size) && reuseEqual(paper[0],expected+2*size);
}

unverified proc reuseVariants(flatten,resize,expected) uses [createCanvas,paintLineDown,paintMove,paintUp,layerAdd,layerPointer,copyMem,docBytes,paper,paintSaved,layerMergeDown,layerFlatten,canvasChange,blankPlanes,reuseEqual,paintUndo,paintRedo,docWidth,docHeight,layerCount,layerActive,load32,reuseSaved,layerDuplicate,paintClear] {
    [createCanvas,paintLineDown,paintUp,layerAdd,paintMove] if (createCanvas(131,73,1)!=1 ||
        !paintLineDown(14,24,6,2161591,100) || !paintUp() || !layerAdd() ||
        !paintLineDown(0,0,4,3348704,100) || !paintMove(67,68) || !paintUp() ||
        !paintLineDown(130,72,7,15793742,80) || !paintUp()) { [] return 3701; }
    [layerPointer] var lo = layerPointer(0);
    [layerPointer] var hi = layerPointer(1);
    [docBytes] var size = docBytes();
    [copyMem,expected,lo,size] copyMem(expected,lo,size);
    [copyMem,expected,hi,size] copyMem(expected+size,hi,size);
    [copyMem,expected,paper,size] copyMem(expected+2*size,paper[0],size);
    [paintSaved] paintSaved();
    [flatten,layerMergeDown,layerFlatten] if (!(flatten ? layerFlatten() : layerMergeDown())) { [] return 3702; }
    [resize] var w = !resize ? 131 : resize==1 ? 19 : resize==2 ? 73 : 259;
    [resize] var h = !resize ? 73 : resize==1 ? 5 : resize==2 ? 131 : 177;
    [resize,canvasChange,w,h] if (resize && !canvasChange(w,h,1,0)) { [] return 3703; }
    [layerAdd,reuseEqual,layerPointer,blankPlanes] if (!layerAdd() ||
        !reuseEqual(layerPointer(1),blankPlanes[0])) { [] return 3704; }
    [paintLineDown,w,h,paintUp] if (!paintLineDown(w-1,h-1,3,255,100) || !paintUp()) { [] return 3705; }
    [] var turn = 0;
    [turn] while (turn<2) {
        [layerCount,layerActive,docWidth,docHeight,w,h,load32,layerPointer,docBytes] if (
            layerCount()!=2 || layerActive()!=1 || docWidth()!=w || docHeight()!=h ||
            load32(layerPointer(1),docBytes()-4)!=4278190335) { [] return 3706; }
        [paintUndo,reuseEqual,layerPointer,blankPlanes,resize,layerCount] if (!paintUndo() ||
            !reuseEqual(layerPointer(1),blankPlanes[0]) || !paintUndo() ||
            layerCount()!=1 || (resize && !paintUndo())) { [] return 3707; }
        [paintUndo,reuseSaved,lo,hi,expected] if (!paintUndo() ||
            !reuseSaved(lo,hi,expected)) { [] return 3708; }
        [turn,resize,paintRedo] if (!turn && (!paintRedo() || (resize && !paintRedo()) ||
            !paintRedo() || !paintRedo())) { [] return 3709; }
        [turn] turn = turn+1;
    }
    // Discard the entire redo chain, including the size change. Editing
    // the copy must leave the original layer untouched. Undo returns to the saved revision.
    [layerDuplicate,paintRedo,reuseEqual,layerPointer,hi,paintClear,expected,size] if (!layerDuplicate() ||
        paintRedo() || !reuseEqual(layerPointer(2),hi) || !paintClear() || !reuseEqual(hi,expected+size)) { [] return 3710; }
    [paintUndo,paintRedo,reuseSaved,lo,hi,expected] if (!paintUndo() || !paintUndo() ||
        !reuseSaved(lo,hi,expected) || !paintRedo() || !paintRedo() || paintRedo() ||
        !paintUndo() || !paintUndo() || !reuseSaved(lo,hi,expected)) { [] return 3711; }
    [] return 0;
}

// Keep reusing a single slot beyond the length of the history ring.
// At most one tile of paint can belong to each reachable record.
unverified proc reusePressure() uses [createCanvas,tileCount,tileHistoryCount,historyCursor,layerAdd,paintLineDown,paintUp,paintUndo,paintRedo,paintClear,layerDelete,layerPointer,blankPlanes,reuseEqual,load32] {
    [createCanvas,tileCount,tileHistoryCount] if (createCanvas(257,257,1)!=1 ||
        tileCount() || tileHistoryCount()) { [] return 3713; }
    [] var i = 0;
    [i] while (i<24) {
        [layerAdd,tileCount,reuseEqual,layerPointer,blankPlanes] if (!layerAdd() ||
            tileCount() || !reuseEqual(layerPointer(1),blankPlanes[0])) { [] return 3714; }
        [i] var x = 8+64*(i%4);
        [i] var y = 8+64*(i/4%4);
        [paintLineDown,x,y,i,paintUp,tileCount] if (!paintLineDown(x,y,3,255+i,100) ||
            !paintUp() || tileCount()!=1) { [] return 3715; }
        [layerPointer] var plane = layerPointer(1);
        [i] if (i%2) {
            [paintClear,tileCount,paintUndo] if (!paintClear() || tileCount() || !paintUndo()) { [] return 3716; }
        }
        [layerPointer,plane,load32,x,y,i,tileCount] if (tileCount()!=1 || layerPointer(1)!=plane ||
            load32(plane,4*(x+257*y))!=4278190335+i) { [] return 3717; }
        [layerDelete,tileCount,paintUndo,paintRedo,load32,layerPointer,x,y,i] if (!layerDelete() ||
            tileCount() || paintRedo() || !paintUndo() || tileCount()!=1 ||
            load32(layerPointer(1),4*(x+257*y))!=4278190335+i ||
            !paintRedo() || tileCount()) { [] return 3718; }
        [tileHistoryCount,historyCursor] if (!tileHistoryCount() ||
            tileHistoryCount()>historyCursor[1]+historyCursor[2]) { [] return 3719; }
        [i] i = i+1;
    }
    [] return 0;
}

// No layerPointer calls here. Both layers can be evicted between steps.
// Rotation, undo, and redo must render the two edge tiles from cold storage.
unverified proc reuseCold() uses [createCanvas,paintLineDown,paintUp,layerAdd,layerSlot,tilePark,tileResident,canvasTransform,paintUndo,paintRedo,docWidth,docHeight,tileCount,load32,paper] {
    [createCanvas,paintLineDown,paintUp,layerAdd] if (createCanvas(131,73,1)!=1 ||
        !paintLineDown(130,72,2,255,100) || !paintUp() || !layerAdd() ||
        !paintLineDown(0,0,2,65280,100) || !paintUp()) { [] return 3720; }
    [layerSlot] var lo = layerSlot(0);
    [layerSlot] var hi = layerSlot(1);
    [] var i = 0;
    [i] while (i<3) {
        [tilePark,lo] tilePark(lo);
        [tilePark,hi] tilePark(hi);
        [tileResident,lo,hi] if (tileResident[lo] || tileResident[hi]) { [] return 3721; }
        [i,canvasTransform,paintUndo,paintRedo] if (!(i==0 ? canvasTransform(3) : i==1 ? paintUndo() : paintRedo())) { [] return 3722; }
        [i] var w = i==1 ? 131 : 73;
        [i] var h = i==1 ? 73 : 131;
        [i,w] var x = i==1 ? 0 : w-1;
        [docWidth,docHeight,tileCount,w,h,load32,paper,x] if (docWidth()!=w || docHeight()!=h ||
            tileCount()!=2 || load32(paper[0],4*x)!=4278255360 ||
            load32(paper[0],4*(w*h-1-x))!=4278190335) { [] return 3723; }
        [i] i = i+1;
    }
    [] return 0;
}

// A merge or flatten is still reachable at the oldest edge of a full
// ring. Expiring it must retire the hidden paint, except for a live alias.
unverified proc reuseRetire(flatten,pin) uses [createCanvas,layerAdd,paintLineDown,paintUp,layerSlot,layerPointer,layerMergeDown,layerFlatten,canvasTransform,layerSetOpacity,tileCount,paintUndo,paintRedo,tileCollectOrphans,tilePixel,layerCount,load32] {
    [createCanvas,layerAdd,paintLineDown,paintUp] if (createCanvas(131,73,1)!=1 || !layerAdd() ||
        !paintLineDown(130,72,2,255,100) || !paintUp()) { [] return 3724; }
    [layerSlot] var p = layerSlot(1);
    [pin,layerPointer] var ptr = pin ? layerPointer(1) : 0;
    [flatten,layerFlatten,layerMergeDown,canvasTransform] if (!(flatten ? layerFlatten() : layerMergeDown()) ||
        !canvasTransform(3)) { [] return 3725; }
    [] var i = 0;
    [i] while (i<10) {
        [layerSetOpacity,i] if (!layerSetOpacity(i+1)) { [] return 3726; }
        [i] i = i+1;
    }
    [tileCount] if (tileCount()!=2) { [] return 3727; }
    [] i = 12;
    [i] while (i) {
        [paintUndo] if (!paintUndo()) { [] return 3728; }
        [tileCollectOrphans] tileCollectOrphans();
        [i] i = i-1;
    }
    [layerCount,layerSlot,p,tilePixel] if (layerCount()!=2 || layerSlot(1)!=p ||
        tilePixel(p,4*(131*73-1))!=4278190335) { [] return 3729; }
    [i] while (i<12) {
        [paintRedo] if (!paintRedo()) { [] return 3730; }
        [i] i = i+1;
    }
    [layerSetOpacity,ptr,load32,tileCount] if (!layerSetOpacity(11) ||
        (ptr ? load32(ptr,4*(131*73-1))!=4278190335 : tileCount()!=1)) { [] return 3731; }
    [layerAdd,layerSlot,p,tilePixel] if (!layerAdd() || layerSlot(1)!=p ||
        tilePixel(p,4*(131*73-1))) { [] return 3732; }
    [] return 0;
}

unverified proc testTileReuse() uses [memAlloc,memFree,reuseVariants,reusePressure,reuseCold,reuseRetire] {
    [memAlloc] var expected = memAlloc(3*131*73*4);
    [expected] if (!expected) { [] return 3712; }
    [] var error = 0;
    [] var i = 0;
    [i,error] while (i<8 && !error) {
        [reuseVariants,i,expected] error = reuseVariants(i%2,i/2,expected);
        [i] i = i+1;
    }
    [memFree,expected] memFree(expected);
    [error] if (!error) { [reusePressure] error = reusePressure(); }
    [error] if (!error) { [reuseCold] error = reuseCold(); }
    [] i = 0;
    [i,error] while (i<4 && !error) {
        [reuseRetire,i] error = reuseRetire(i%2,i/2);
        [i] i = i+1;
    }
    [error] return error;
}
