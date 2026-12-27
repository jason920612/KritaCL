// The bound includes both control points. Two asymmetric cubics exercise
// all six Q8 argument lanes, including a negative fractional coordinate.
unverified proc pathCurveABI() uses [newBitmap,symbol,abiVec,gfx,qvec,abiCurve,abiD0,abiD1,abiD2,abiD3,abiCall] {
    [newBitmap] var ctx = newBitmap(0,128,128);
    [ctx] if (!ctx) { [] return 0; }
    [symbol] var curve = symbol("CGContextAddCurveToPoint");
    [symbol] var box = symbol("CGContextGetPathBoundingBox");
    [abiVec,gfx,ctx,qvec] abiVec(gfx[10],ctx,0,0,0,0,0,qvec(0,0,0,0));
    [abiCurve,curve,ctx] abiCurve(curve,ctx,-21*256-128,17*256,53*256+128,-9*256,44*256,35*256);
    [abiD0,box,ctx,abiD1,abiD2,abiD3] var ok = abiD0(box,ctx,0)== -21 && abiD1(box,ctx,0)== -9 &&
        abiD2(box,ctx,0)==75 && abiD3(box,ctx,0)==44;
    [abiCurve,curve,ctx] abiCurve(curve,ctx,41*256,-28*256,22*256,14*256,70*256,24*256);
    [ok,abiD0,box,ctx,abiD1,abiD2,abiD3] ok = ok && abiD0(box,ctx,0)== -21 && abiD1(box,ctx,0)== -28 &&
        abiD2(box,ctx,0)==91 && abiD3(box,ctx,0)==63;
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [ok] return ok;
}

unverified proc pathTestNode(j,x,y) uses [pathWork,pathPoint] {
    [pathPoint,x,y] var pt = pathPoint(x,y);
    [pathWork,j,pt] pathWork[1+3*j] = pt;
    [pathWork,j,pt] pathWork[2+3*j] = pt;
    [pathWork,j,pt] pathWork[3+3*j] = pt;
    [] return 1;
}

// Check all opaque and fully transparent samples of an actual Quartz
// contour against the independent integer hit test, ignoring the fringe.
unverified proc pathHitPixels(p) uses [pathContains,load32] {
    [] var k = 0;
    [k] while (k<16384) {
        [load32,p,k] var coverage = load32(p,k*4)/16777216;
        [coverage,k,pathContains] if ((coverage==255 || !coverage) &&
            pathContains(0,k%128,k/128,0)!=(coverage==255)) { [] return 0; }
        [k] k = k+1;
    }
    [] return 1;
}

unverified proc pathScaleTest(kind) uses [exportRender,newBitmap,abiVec,gfx,vec,abiCall,symbol,load32,releaseImage] {
    [exportRender,kind] var image = exportRender(kind,200);
    [image] if (!image) { [] return 0; }
    [newBitmap] var ctx = newBitmap(0,256,256);
    [ctx] if (!ctx) { [releaseImage,image] releaseImage(image); [] return 0; }
    [abiVec,gfx,ctx,image,vec] abiVec(gfx[13],ctx,image,0,0,0,0,vec(0,0,256,256));
    [abiCall,symbol,ctx] abiCall(symbol("CGContextFlush"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,ctx] var p = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [abiCall,symbol,image,kind,p,load32] var ok = p && abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==256 &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==256 &&
        abiCall(symbol("CGImageGetBitsPerComponent"),image,0,0,0,0,0,0)==(kind==2 ? 16 : 8) &&
        load32(p,4*(129+57*256))==4294901760 && load32(p,4*(63+87*256))==4294901760 &&
        !load32(p,4*(129+48*256)) && !load32(p,4*(129+88*256));
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc pathArchTest() uses [pathTestNode,pathWork,pathPoint,pathPreview,paper,load32,vectorCount,pathCommit,vectorHit,vectorPixels,pathContains,pathHitPixels,enterVectorEdit,pathScaleTest,vectorState,pathRead,vectorAdd] {
    [pathWork] pathWork[0] = 1;
    [pathTestNode] pathTestNode(0,16,88);
    [pathPreview,paper] var p = pathPreview(paper[0],-1,20,3,16711680,100);
    [p,load32,vectorCount] if (!p || load32(p,4*(16+88*128))!=4294901760 || vectorCount()) { [] return 2702; }
    [pathWork] pathWork[0] = 2;
    [pathTestNode] pathTestNode(1,112,88);
    [pathWork,pathPoint] pathWork[3] = pathPoint(16,8);
    [pathWork,pathPoint] pathWork[5] = pathPoint(112,8);
    [pathPreview,paper] p = pathPreview(paper[0],-1,20,3,16711680,100);
    [p,load32,paper,pathCommit] if (!p || load32(p,4*(64+28*128))!=4294901760 ||
        load32(paper[0],4*(64+28*128)) || !pathCommit(-1,20,3,16711680,100)) { [] return 2703; }
    // The cubic at t = 1/4, 1/2, 3/4 has exact pixel centers.
    [pathWork] pathWork[0] = 0;
    [vectorPixels,paper] p = vectorPixels(paper[0]);
    [p,load32,vectorHit,pathContains] if (!p || load32(p,4*(31+43*128))!=4294901760 ||
        load32(p,4*(97+43*128))!=4294901760 || load32(p,4*(16+90*128))!=4294901760 ||
        vectorHit(64,28)!=0 || vectorHit(64,88)!= -1 || pathContains(0,64,32,0) ||
        !pathContains(0,64,32,2) || vectorHit(64,34)!= -1) { [] return 2704; }
    [p,pathHitPixels] if (!pathHitPixels(p)) { [] return 2705; }
    [enterVectorEdit] enterVectorEdit();
    [pathScaleTest] if (!pathScaleTest(0) || !pathScaleTest(2)) { [] return 2706; }
    // Preview a moved path under a later rectangle. The original is
    // replaced once, without altering history, points or selection.
    [vectorAdd,pathRead] if (!vectorAdd(8,57,83,68,92,0,255,100) || !pathRead(0)) { [] return 2707; }
    [pathWork] pathWork[3] = pathWork[1];
    [pathWork] pathWork[5] = pathWork[4];
    [vectorState] var version = vectorState[2];
    [pathPreview,paper] p = pathPreview(paper[0],0,20,3,65280,100);
    [p,load32,vectorState,version,vectorHit] if (!p || load32(p,4*(64+28*128)) ||
        load32(p,4*(41+88*128))!=4278255360 || load32(p,4*(64+88*128))!=4278190335 ||
        vectorState[2]!=version || vectorHit(64,28)!=0 || vectorHit(41,88)!= -1) { [] return 2708; }
    [] return 0;
}

unverified proc pathLensTest() uses [vectorReset,pathTestNode,pathWork,pathPoint,pathCommit,vectorPixels,paper,pathHitPixels,vectorHit,vectorRasterize,paintUndo,paintRedo,abiCall,symbol,layerPointer,load32] {
    [vectorReset] vectorReset();
    [pathWork] pathWork[0] = 2;
    [pathTestNode] pathTestNode(0,16,88);
    [pathTestNode] pathTestNode(1,112,88);
    [pathWork,pathPoint] pathWork[2] = pathPoint(16,120);
    [pathWork,pathPoint] pathWork[3] = pathPoint(16,8);
    [pathWork,pathPoint] pathWork[5] = pathPoint(112,8);
    [pathWork,pathPoint] pathWork[6] = pathPoint(112,120);
    [pathCommit,vectorHit] if (!pathCommit(-1,21,0,255,100) || vectorHit(64,100)!=0 ||
        vectorHit(64,116)!= -1 || vectorHit(64,27)!=0 || vectorHit(15,10)!= -1) { [] return 2709; }
    [vectorPixels,paper] var p = vectorPixels(paper[0]);
    [p,pathHitPixels,load32] if (!p || !pathHitPixels(p) || load32(p,4*(64+110*128))!=4278190335) { [] return 2710; }
    [vectorRasterize,abiCall,symbol,layerPointer,p,paper,paintUndo,paintRedo,load32] if (!vectorRasterize() ||
        abiCall(symbol("memcmp"),layerPointer(1),p,65536,0,0,0,0) || abiCall(symbol("memcmp"),paper[0],p,65536,0,0,0,0) ||
        !paintUndo() || load32(paper[0],4*(64+110*128)) || !paintRedo() ||
        abiCall(symbol("memcmp"),paper[0],p,65536,0,0,0,0) || !paintUndo()) { [] return 2711; }
    [] return 0;
}

unverified proc pathWindingTest() uses [pathPoint,pathWork,pathTestNode,vectorReset,pathCommit,vectorHit,vectorPixels,paper,load32,pathContains] {
    // Twice around in the same direction is opaque under the nonzero
    // winding rule. Reversing the second lap cancels the entire interior.
    [vectorReset] vectorReset();
    [pathWork] pathWork[0] = 8;
    [] var j = 0;
    [j] while (j<8) {
        [j,pathTestNode] pathTestNode(j,j%4==1 || j%4==2 ? 100 : 20,j%4>1 ? 100 : 20);
        [j] j = j+1;
    }
    [pathCommit,vectorHit] if (!pathCommit(-1,21,0,255,100) || vectorHit(60,60)!=0) { [] return 2712; }
    [vectorPixels,paper] var p = vectorPixels(paper[0]);
    [p,load32] if (!p || load32(p,4*(60+60*128))!=4278190335) { [] return 2713; }
    [pathTestNode] pathTestNode(5,20,100);
    [pathTestNode] pathTestNode(7,100,20);
    [pathCommit,vectorHit,load32,vectorPixels,paper] if (!pathCommit(0,21,0,255,100) ||
        vectorHit(60,60)!= -1 || load32(vectorPixels(paper[0]),4*(60+60*128))) { [] return 2714; }
    // A round join must not create an acute spike. The two arms share a
    // single 50% opacity stroke even where they cross.
    [pathWork] pathWork[0] = 4;
    [pathTestNode] pathTestNode(0,16,16);
    [pathTestNode] pathTestNode(1,112,112);
    [pathTestNode] pathTestNode(2,16,112);
    [pathTestNode] pathTestNode(3,112,16);
    [pathCommit] if (!pathCommit(0,20,5,255,50)) { [] return 2715; }
    [vectorPixels,paper] p = vectorPixels(paper[0]);
    [p,load32,pathContains] if (!p || load32(p,4*(64+64*128))/16777216<127 ||
        load32(p,4*(64+64*128))/16777216>128 || load32(p,4*(120+115*128)) ||
        pathContains(0,120,115,0) || !pathContains(0,115,115,0)) { [] return 2716; }
    // A long diagonal crossing a tiny crop exercises the fixed-point
    // closest-point calculation beyond the range of squared determinants.
    [pathWork] pathWork[0] = 2;
    [pathTestNode] pathTestNode(0,-16384,-16384);
    [pathTestNode] pathTestNode(1,16383,16383);
    [pathCommit,pathContains] if (!pathCommit(0,20,4,255,100) || !pathContains(0,64,69,0) ||
        pathContains(0,64,70,0) || pathContains(0,0,127,2)) { [] return 2717; }
    // Collapsed handles in x alone do not make a straight line. Here
    // y is exactly linear while x follows a cubic ease-in and ease-out.
    [pathTestNode] pathTestNode(0,16,16);
    [pathTestNode] pathTestNode(1,112,112);
    [pathWork,pathPoint] pathWork[3] = pathPoint(16,48);
    [pathWork,pathPoint] pathWork[5] = pathPoint(112,80);
    [pathCommit,pathContains] return pathCommit(0,20,2,255,100) && pathContains(0,31,40,0) &&
        !pathContains(0,40,40,0) ? 0 : 2718;
}

unverified proc pathRenderTest() uses [pathCurveABI,createCanvas,vectorReset,leaveVectorMode,pathArchTest,pathLensTest,pathWindingTest] {
    [vectorReset] vectorReset();
    [leaveVectorMode] leaveVectorMode();
    [pathCurveABI,createCanvas] if (!pathCurveABI() || createCanvas(128,128,1)!=1) { [] return 2701; }
    [pathArchTest] var result = pathArchTest();
    [result] if (!result) { [pathLensTest] result = pathLensTest(); }
    [result] if (!result) { [pathWindingTest] result = pathWindingTest(); }
    [vectorReset] vectorReset();
    [leaveVectorMode] leaveVectorMode();
    [result] return result;
}
