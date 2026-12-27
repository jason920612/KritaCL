// Exercise the pencil independently of the gesture sampler and history.
unverified proc checkPencilMath() uses [pencilAlpha] {
    [pencilAlpha] if (pencilAlpha(1,9,0,0,1,255,256,65) || pencilAlpha(100,40401,4095,4095,1,255,256,100) ||
        pencilAlpha(4,0,1,2,3,0,256,100) || pencilAlpha(9,0,1,2,3,255,0,100)) { [] return 570; }
    [] var i = 0;
    [i] while (i<1024) {
        [i] var size = 1+i%100;
        [size] var limit = (2*size+1)*(2*size+1);
        [i,limit] var dist = i*313%limit;
        [i] var x = i*193%4096;
        [i] var y = i*727%4096;
        [i] var alpha = i%256;
        [i] var grain = i%101;
        [] var p = 0;
        [] var previous = 0;
        [p] while (p<=256) {
            [pencilAlpha,size,dist,x,y,i,alpha,p,grain] var value = pencilAlpha(size,dist,x,y,i,alpha,p,grain);
            [value,previous,alpha] if (value<previous || value>alpha) { [] return 571; }
            [value] previous = value;
            [p] p = p+8;
        }
        [pencilAlpha,size,dist,x,y,i,alpha,grain,previous] if (pencilAlpha(size,dist,x,y,i,alpha,256,grain)!=previous ||
            pencilAlpha(size,0,x,y,i,alpha,256,grain)<previous || pencilAlpha(size,dist+1,x,y,i,alpha,256,grain)>previous) { [] return 572; }
        [pencilAlpha,x,y,i] var lead = pencilAlpha(1,0,x,y,i,255,256,100);
        [lead,pencilAlpha,size,dist,x,y,i,alpha] if (lead<160 || lead>=255 ||
            pencilAlpha(size,dist,x,y,i,alpha,256,0)!=pencilAlpha(size,dist,4095,4095,9000000000000,alpha,256,0)) { [] return 573; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc checkPencilPaper() uses [pencilAlpha] {
    [] var i = 0;
    [] var relief = 0;
    [] var rough = 0;
    [] var variation = 0;
    [] var bare = 0;
    [pencilAlpha] var smooth = pencilAlpha(8,0,0,0,3,255,256,0);
    [i] while (i<4096) {
        [i] var x = i%64;
        [i] var y = i/64;
        [pencilAlpha,x,y] var value = pencilAlpha(8,0,x,y,3,255,256,65);
        [pencilAlpha,x,y] var next = pencilAlpha(8,0,x,y,4,255,256,65);
        [pencilAlpha,x,y] var full = pencilAlpha(8,0,x,y,3,255,256,100);
        [pencilAlpha,x,y] if (!pencilAlpha(8,0,x,y,3,255,64,65)) { [bare] bare = bare+1; }
        [variation,value,next] variation = variation+(value-next)*(value-next);
        [relief,value,smooth] relief = relief+(value-smooth)*(value-smooth);
        [rough,full,smooth] rough = rough+(full-smooth)*(full-smooth);
        [i] i = i+1;
    }
    // Local contrast is mostly paper-fixed. A second stroke should
    // vary the transfer slightly, preserving the same underlying fibers.
    [relief,rough,variation] if (relief<4096*300 || rough<2*relief || !variation || variation*8>=relief) { [] return 574; }
    [bare] if (bare<100 || bare>1300) { [] return 575; }
    [] return 0;
}

unverified proc pencilSample(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y))/16777216;
}

unverified proc checkPencilRamp() uses [setPencilGrain,setPenPressure,paintDown,paintMove,paintUp,pencilSample,pencilAlpha] {
    [setPencilGrain] setPencilGrain(0);
    // A single-pixel radius never changes. Pressure still changes value.
    [setPenPressure] setPenPressure(0);
    [paintDown] paintDown(16,16,1,0,100,0);
    [setPenPressure] setPenPressure(64);
    [paintMove] paintMove(48,16);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(112,16);
    [paintUp,pencilSample,pencilAlpha] if (!paintUp() || pencilSample(16,16) ||
        pencilSample(32,16)!=pencilAlpha(1,0,32,16,0,255,32,0) ||
        pencilSample(48,16)!=pencilAlpha(1,0,48,16,0,255,64,0) ||
        pencilSample(80,16)!=pencilAlpha(1,0,80,16,0,255,160,0) ||
        pencilSample(112,16)!=pencilAlpha(1,0,112,16,0,255,256,0)) { [] return 578; }
    [setPenPressure] setPenPressure(24);
    [paintDown] paintDown(32,24,1,0,100,0);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(32,24);
    [paintUp,pencilSample] if (!paintUp() || pencilSample(32,24)!=pencilSample(112,16)) { [] return 579; }
    [] return 0;
}

unverified proc checkPencilPath() uses [setPencilGrain,setBrushSymmetry,paintDown,paintMove,paintUp,pen,pencilAlpha,pencilSample,paintUndo,paintRedo,brushChannel] {
    [setPencilGrain] setPencilGrain(65);
    [setBrushSymmetry] setBrushSymmetry(2);
    [paintDown] paintDown(16,40,5,0,70,0);
    [pen] var epoch = pen[7]/256;
    [paintMove] paintMove(112,40);
    // Retrace the sweep and then deliver a stream of single-pixel moves.
    // Identical coverage, including the reflected texture, is required.
    [paintMove] paintMove(16,40);
    [] var x = 17;
    [x] while (x<=112) {
        [paintMove,x] paintMove(x,40);
        [x] x = x+1;
    }
    [paintUp] if (!paintUp()) { [] return 580; }
    [] x = 16;
    [x] while (x<=112) {
        [pencilAlpha,x,epoch] var expected = pencilAlpha(5,0,x,40,epoch,179,256,65);
        [pencilSample,x,expected] if (pencilSample(x,40)!=expected || pencilSample(x,55)!=expected) { [] return 581; }
        [pencilAlpha,x,epoch] expected = pencilAlpha(5,64,x,44,epoch,179,256,65);
        [pencilSample,x,expected] if (pencilSample(x,44)!=expected || pencilSample(x,51)!=expected) { [] return 582; }
        [x] x = x+1;
    }
    [pencilSample] var before = pencilSample(60,40);
    [paintDown] paintDown(16,40,5,0,70,0);
    [paintMove] paintMove(112,40);
    [paintUp] if (!paintUp()) { [] return 583; }
    [pencilSample] var after = pencilSample(60,40);
    [pencilAlpha,pen] var deposit = pencilAlpha(5,0,60,40,pen[7]/256,179,256,65);
    [before,after,brushChannel,deposit,paintUndo,pencilSample,paintRedo] if (after<=before ||
        after!=brushChannel(before,255,deposit) || !paintUndo() || pencilSample(60,40)!=before ||
        !paintRedo() || pencilSample(60,40)!=after) { [] return 584; }
    [] return 0;
}

unverified proc checkPencilSpacing() uses [setBrushSymmetry,setBrushSpacing,setPencilGrain,setPressureCurve,setPenPressure,selectBox,deselect,paintDown,paintMove,paintUp,pencilSample,pencilAlpha] {
    [setBrushSymmetry] setBrushSymmetry(0);
    [setBrushSpacing] setBrushSpacing(200);
    [setPencilGrain] setPencilGrain(0);
    [setPressureCurve] setPressureCurve(2);
    [selectBox] selectBox(20,78,72,82);
    // Pressure response maps 128 to 64. The swept path is divided into
    // sixteen four-pixel steps. Grain is captured at pen-down.
    [setPenPressure] setPenPressure(128);
    [paintDown] paintDown(16,80,1,0,100,0);
    [setPencilGrain] setPencilGrain(100);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(80,80);
    [paintUp,pencilSample] if (!paintUp() || pencilSample(19,80) || pencilSample(26,80) ||
        pencilSample(73,80) || pencilSample(80,80)) { [] return 585; }
    [] var x = 20;
    [x] while (x<=72) {
        [pencilSample,x,pencilAlpha] if (pencilSample(x,80)!=pencilAlpha(1,0,x,80,0,255,64+3*(x-16),0)) { [] return 586; }
        [x] x = x+4;
    }
    [deselect] deselect();
    [] return 0;
}

unverified proc checkPencil() uses [checkPencilMath,checkPencilPaper,newCanvas,setBrushStyle,setSmoothLevel,setBrushSymmetry,setBrushSpacing,setPressureCurve,setPenPressure,setPencilGrain,pencilGrain,checkPencilRamp,checkPencilPath,checkPencilSpacing] {
    [checkPencilMath] var result = checkPencilMath();
    [result] if (result) { [result] return result; }
    [checkPencilPaper] result = checkPencilPaper();
    [result] if (result) { [result] return result; }
    [newCanvas,setBrushStyle] if (newCanvas(128,96)!=1 || !setBrushStyle(7)) { [] return 576; }
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setPressureCurve] setPressureCurve(0);
    [setPencilGrain,pencilGrain] if (!setPencilGrain(65) || pencilGrain()!=65) { [] return 577; }
    [checkPencilRamp] result = checkPencilRamp();
    [result] if (!result) { [checkPencilPath] result = checkPencilPath(); }
    [result] if (!result) { [checkPencilSpacing] result = checkPencilSpacing(); }
    [setPenPressure] setPenPressure(256);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setPressureCurve] setPressureCurve(0);
    [setBrushStyle] setBrushStyle(0);
    [setPencilGrain] setPencilGrain(65);
    [newCanvas] newCanvas(1200,800);
    [result] return result;
}
