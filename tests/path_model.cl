// Keep every point distinct, including unused handles on open endpoints.
unverified proc pathModelSeed() uses [pathWork,pathPoint] {
    [pathWork] pathWork[0] = 2;
    [pathWork,pathPoint] pathWork[1] = pathPoint(2,3);
    [pathWork,pathPoint] pathWork[2] = pathPoint(-3,-4);
    [pathWork,pathPoint] pathWork[3] = pathPoint(9,4);
    [pathWork,pathPoint] pathWork[4] = pathPoint(16,8);
    [pathWork,pathPoint] pathWork[5] = pathPoint(1,1);
    [pathWork,pathPoint] pathWork[6] = pathPoint(10,9);
    [] return 1;
}

unverified proc pathModelEdit() uses [createCanvas,vectorReset,pathPoint,pathX,pathY,pathWork,pathModelSeed,pathCommit,vectorState,vectorGet,pathCount,pathGet,pathRead,vectorAdd,vectorSet,vectorUndo,vectorRedo,vectorSelect,vectorSelected,vectorDelete,vectorCount,vectorSaved,vectorDirty,vectorMove,vectorStyle] {
    [vectorReset] vectorReset();
    [createCanvas,pathPoint,pathX,pathY] if (createCanvas(17,9,1)!=1 ||
        pathPoint(-16384,-16384)!=0 || pathPoint(16383,16383)!=1073741823 ||
        pathX(1073741823)!=16383 || pathY(0)!= -16384 ||
        pathPoint(-16385,0)!= -1 || pathPoint(0,16384)!= -1) { [] return 2401; }
    [pathModelSeed] pathModelSeed();
    [pathCommit,vectorAdd] if (vectorAdd(20,0,0,2,2,2,255,100) || pathCommit(0,20,2,255,100) ||
        pathCommit(-1,20,0,255,100) || pathCommit(-1,21,4097,255,100) ||
        pathCommit(-1,21,0,255,0) || pathCommit(-1,21,1,16777216,99)) { [] return 2402; }
    [pathWork] pathWork[0] = 1;
    [pathCommit] if (pathCommit(-1,21,0,1,1)) { [] return 2403; }
    [pathWork] pathWork[0] = 65;
    [pathCommit] if (pathCommit(-1,20,2,1,1)) { [] return 2404; }
    [pathWork] pathWork[0] = 2;
    [pathWork] pathWork[6] = 1073741824;
    [pathCommit,vectorState,vectorDirty] if (pathCommit(-1,20,2,1,1) || vectorState[6] || vectorDirty()) { [] return 2405; }
    [pathModelSeed] pathModelSeed();
    [pathCommit,pathCount,pathGet,vectorGet,vectorState,vectorSet] if (!pathCommit(-1,20,2,255,100) ||
        pathCount(0)!=2 || pathGet(0,2,0)!= -1 || pathGet(0,0,3)!= -1 || pathGet(1,0,0)!= -1 ||
        vectorGet(0,1)!= -3 || vectorGet(0,2)!= -4 || vectorGet(0,3)!=16 || vectorGet(0,4)!=9 ||
        pathCommit(0,20,2,255,100) || vectorSet(7,0,0,1,1,1,255,100) || vectorState[6]!=1) { [] return 2406; }
    [vectorSaved] vectorSaved();
    [pathWork] pathWork[0] = 3;
    [pathWork,pathPoint] pathWork[7] = pathPoint(16,0);
    [pathWork,pathPoint] pathWork[8] = pathPoint(13,0);
    [pathWork,pathPoint] pathWork[9] = pathPoint(23,0);
    [pathCommit,vectorStyle,vectorGet,vectorMove,pathGet,pathPoint] if (!pathCommit(0,21,0,1,99) ||
        !vectorStyle(4,255,75) || vectorGet(0,5)!=4 || vectorGet(0,7)!=75 ||
        !vectorMove(3,-2) || pathGet(0,2,2)!=pathPoint(26,-2) || vectorGet(0,1) || vectorGet(0,2)!= -6) { [] return 2407; }
    [vectorUndo,vectorDirty,pathGet,pathPoint,vectorGet,pathCount,vectorRedo] if (!vectorUndo() ||
        pathGet(0,2,2)!=pathPoint(23,0) || !vectorUndo() || vectorGet(0,5) ||
        !vectorUndo() || vectorDirty() || pathCount(0)!=2 || !vectorRedo() ||
        pathCount(0)!=3 || vectorGet(0,0)!=21 || pathGet(0,2,0)!=pathPoint(16,0)) { [] return 2408; }
    [vectorAdd,vectorRedo,pathRead,pathCommit,vectorSelect] if (!vectorAdd(7,2,0,3,1,1,0,100) ||
        vectorRedo() || pathRead(1) || pathCommit(1,21,0,1,100) || pathCommit(0,21,0,1,100) ||
        !pathRead(0) || !vectorSelect(0)) { [] return 2409; }
    [pathModelSeed] pathModelSeed();
    [pathCommit,vectorDelete,vectorSelect,pathCount,pathPoint,pathGet,vectorGet,vectorUndo,vectorSelected,vectorCount] if (
        !pathCommit(-1,20,1,30,80) || !vectorSelect(0) || !vectorDelete() ||
        vectorGet(0,0)!=7 || pathCount(0) || pathCount(1)!=2 || pathGet(1,0,1)!=pathPoint(-3,-4) ||
        !vectorUndo() || vectorSelected()!=0 || vectorCount()!=3 || pathCount(0)!=3 ||
        pathCount(1) || pathCount(2)!=2 || pathGet(0,2,2)!=pathPoint(23,0)) { [] return 2410; }
    [] return 0;
}

// Exercise signed coordinates through every image operation and swap
// full history rings across changes of coordinate space.
unverified proc pathModelCanvas() uses [vectorReset,createCanvas,pathModelSeed,pathCommit,canvasTransform,canvasChange,vectorGet,pathGet,pathPoint,vectorUndo,vectorRedo,paintUndo,paintRedo,vectorCount,vectorMove,vectorStyle,pathWork,canvasBook,vectorState,docWidth,docHeight,canvasVectors,historyBytes] {
    [vectorReset] vectorReset();
    [createCanvas,pathModelSeed,pathCommit,vectorStyle] if (createCanvas(17,9,1)!=1 ||
        !pathModelSeed() || !pathCommit(-1,20,1,255,100) || !vectorStyle(2,0,80)) { [] return 2411; }
    [pathWork] pathWork[3] = 42;
    [canvasTransform,vectorGet,pathGet,pathPoint,vectorUndo,pathWork] if (!canvasTransform(3) ||
        vectorGet(0,1)!= -1 || vectorGet(0,2)!= -3 || vectorGet(0,3)!=12 || vectorGet(0,4)!=16 ||
        pathGet(0,1,2)!=pathPoint(-1,10) || pathGet(0,0,1)!=pathPoint(12,-3) ||
        vectorUndo() || pathWork[3]!=42) { [] return 2412; }
    [vectorMove,vectorUndo,paintUndo,pathGet,pathPoint,vectorGet,vectorRedo,paintRedo] if (!vectorMove(1,1) ||
        !vectorUndo() || !paintUndo() || pathGet(0,0,1)!=pathPoint(-3,-4) || !vectorUndo() ||
        vectorGet(0,5)!=1 || !vectorRedo() || !paintRedo() || !vectorRedo() ||
        pathGet(0,1,2)!=pathPoint(0,11) || !vectorUndo()) { [] return 2413; }
    [canvasTransform,pathGet,pathPoint] if (!canvasTransform(4) || pathGet(0,0,1)!=pathPoint(-3,-4) ||
        !canvasTransform(5) || pathGet(0,0,1)!=pathPoint(19,12) ||
        !canvasTransform(6) || pathGet(0,0,1)!=pathPoint(-3,12) ||
        !canvasTransform(7) || pathGet(0,0,1)!=pathPoint(-3,-4)) { [] return 2414; }
    [canvasChange,pathGet,pathPoint,vectorGet] if (!canvasChange(34,27,1,0) ||
        pathGet(0,0,1)!=pathPoint(-5,-11) || pathGet(0,1,2)!=pathPoint(21,28) || vectorGet(0,5)!=5 ||
        !canvasChange(17,9,2,0) || pathGet(0,0,1)!=pathPoint(-3,-4) || vectorGet(0,5)!=2 ||
        !canvasChange(8,6,0,(8192-3)*16384+8192-2) || pathGet(0,0,1)!=pathPoint(-6,-6) ||
        vectorGet(0,3)!=13 || vectorGet(0,4)!=7) { [] return 2415; }
    [pathModelSeed] pathModelSeed();
    [pathWork,pathPoint] pathWork[6] = pathPoint(16383,16383);
    [pathCommit] if (!pathCommit(-1,21,0,255,100)) { [] return 2416; }
    [vectorState] var version = vectorState[2];
    [canvasVectors,pathGet,pathPoint,vectorState,version] if (canvasVectors(16,12,1,0,1) ||
        pathGet(0,1,2)!=pathPoint(7,7) || pathGet(1,1,2)!=1073741823 || vectorState[2]!=version) { [] return 2417; }

    // A branch created after an initially pathless canvas change still
    // has editable redo geometry, even when there are no live paths.
    [vectorReset] vectorReset();
    [createCanvas,canvasBook,canvasTransform] if (createCanvas(31,19,1)!=1 ||
        canvasBook[101] || !canvasTransform(3)) { [] return 2418; }
    [canvasBook] var bytes = canvasBook[101];
    [historyBytes] var before = historyBytes();
    [pathModelSeed,pathCommit,vectorUndo,vectorCount,paintUndo,canvasBook,bytes,docWidth,docHeight,historyBytes,before] if (
        !pathModelSeed() || !pathCommit(-1,20,1,1,85) || !vectorUndo() || vectorCount() ||
        !paintUndo() || canvasBook[101]!=bytes+2470400 || historyBytes()!=before+2470400 ||
        docWidth()!=31 || docHeight()!=19) { [] return 2419; }
    [paintRedo,vectorRedo,pathGet,pathPoint,vectorUndo,paintUndo,pathCommit] if (!paintRedo() ||
        !vectorRedo() || pathGet(0,0,2)!=pathPoint(9,4) || !vectorUndo() || !paintUndo() ||
        !pathCommit(-1,20,1,255,100) || paintRedo()) { [] return 2420; }
    [] return 0;
}

unverified proc pathModelCapacity() uses [createCanvas,vectorReset,pathPoint,pathCommit,pathWork,vectorGet,vectorUndo,vectorRedo,vectorCount,vectorClear,pathGet,pathCount,canvasTransform,paintUndo,paintRedo,canvasBook] {
    [vectorReset] vectorReset();
    [createCanvas] if (createCanvas(512,512,1)!=1) { [] return 2421; }
    [] var i = 0;
    [pathWork] pathWork[0] = 64;
    [i] while (i<128) {
        [] var j = 1;
        [j] while (j<=192) {
            [pathWork,j,pathPoint,i] pathWork[j] = pathPoint(i+j,i*2+193-j);
            [j] j = j+1;
        }
        [pathCommit,i] if (!pathCommit(-1,20,2,i,100)) { [] return 2422; }
        [i] i = i+1;
    }
    [pathCommit,vectorCount,pathGet,pathPoint] if (pathCommit(-1,20,1,1,1) || vectorCount()!=128 ||
        pathGet(127,63,2)!=pathPoint(319,255)) { [] return 2423; }
    [canvasTransform,vectorGet,pathGet,pathPoint,paintUndo] if (!canvasTransform(3) ||
        vectorGet(127,1)!=65 || pathGet(127,63,2)!=pathPoint(256,319) || !paintUndo()) { [] return 2424; }
    [] i = 128;
    [i] while (i>104) {
        [i] i = i-1;
        [vectorUndo,pathGet,pathPoint,i,vectorCount] if (!vectorUndo() || vectorCount()!=i ||
            pathGet(i-1,63,2)!=pathPoint(i+191,i*2-1)) { [] return 2425; }
    }
    [vectorUndo] if (vectorUndo()) { [] return 2426; }
    [i] while (i<128) {
        [vectorRedo,pathGet,pathPoint,i] if (!vectorRedo() || pathGet(i,63,2)!=pathPoint(i+192,i*2+1)) { [] return 2427; }
        [i] i = i+1;
    }
    [paintRedo,vectorClear,vectorUndo,pathCount,pathGet,pathPoint] if (!paintRedo() || !vectorClear() ||
        pathCount(127) || !vectorUndo() || pathGet(127,63,2)!=pathPoint(256,319)) { [] return 2428; }
    [vectorReset] vectorReset();
    [createCanvas,canvasBook] return createCanvas(1,1,1)==1 && !canvasBook[101] ? 0 : 2429;
}

unverified proc pathModelTest() uses [pathModelEdit,pathModelCanvas,pathModelCapacity] {
    [pathModelEdit] var error = pathModelEdit();
    [error] if (!error) { [pathModelCanvas] error = pathModelCanvas(); }
    [error] if (!error) { [pathModelCapacity] error = pathModelCapacity(); }
    [error] return error;
}
