unverified proc washAt(x,y) uses [layerPointer,load32,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y));
}

// Fixtures are single-layer, transparent sheets. Any stale tile or
// channel brighter than alpha also fails the composite check.
unverified proc washValid() uses [layerPointer,docBytes,paper,load32] {
    [layerPointer] var pixels = layerPointer(0);
    [docBytes] var bytes = docBytes();
    [] var pos = 0;
    [pos,bytes] while (pos<bytes) {
        [load32,pixels,pos] var c = load32(pixels,pos);
        [c] var a = c/16777216;
        [c,a,paper,load32,pos] if (c%256>a || c/256%256>a || c/65536%256>a ||
            c!=load32(paper[0],pos)) { [] return 0; }
        [pos] pos = pos+4;
    }
    [] return 1;
}

unverified proc washStampChecks() uses [createCanvas,paintDown,paintMove,paintUp,paintDirty,paintUndo,paintRedo,setPenPressure,setWaterWetness,watercolorDab,washAt,washValid,historyCursor] {
    [createCanvas,setPenPressure,paintDown,paintMove,paintUp,paintDirty] if (createCanvas(129,97,1)!=1 ||
        !setPenPressure(0) || paintDown(64,48,32,255,100,0) || paintMove(81,48) || paintUp() || paintDirty()) { [] return 651; }
    [setPenPressure,paintDown,paintUp,historyCursor] if (!setPenPressure(256) ||
        paintDown(-150,-150,100,255,100,0) || paintUp() || historyCursor[1]) { [] return 652; }
    [setWaterWetness,paintDown,paintUp] if (!setWaterWetness(0) ||
        !paintDown(64,48,32,255,100,0) || !paintUp()) { [] return 653; }
    [washAt] var dry = washAt(64,48)/16777216;
    [paintUndo,setWaterWetness,paintDown,paintUp,dry] if (dry<200 || !paintUndo() ||
        !setWaterWetness(65) || !paintDown(64,48,32,255,100,0) || !paintUp()) { [] return 654; }
    [washAt] var normal = washAt(64,48)/16777216;
    [paintUndo,setWaterWetness,paintDown,watercolorDab,paintUp] if (!paintUndo() || !setWaterWetness(100) ||
        !paintDown(64,48,32,255,100,0) || watercolorDab(64,48,32,256) ||
        watercolorDab(65,48,32,0) || !paintUp()) { [] return 655; }
    [washAt] var wet = washAt(64,48)/16777216;
    [dry,normal,wet,washAt,washValid] if (dry<=normal || normal<=wet || wet<=0 ||
        washAt(64,48)!=wet*16777217 || !washValid()) { [] return 656; }
    // Average over a row to separate paper grain from the wet edge.
    [] var center = 0;
    [] var rim = 0;
    [] var different = 0;
    [] var x = 58;
    [x] while (x<=70) {
        [center,washAt,x] center = center+washAt(x,48)/16777216;
        [rim,washAt,x] rim = rim+washAt(x,18)/16777216;
        [washAt,x,wet] if (washAt(x,48)/16777216!=wet) { [] different = 1; }
        [x] x = x+1;
    }
    [different,center,rim] if (!different || rim<=center) { [] return 657; }
    [historyCursor,paintUndo,paintDirty,paintRedo,washAt,wet] if (historyCursor[1]!=1 ||
        !paintUndo() || paintDirty() || !paintRedo() || washAt(64,48)!=wet*16777217) { [] return 658; }
    [paintUndo,setPenPressure,paintDown,paintUp,washAt,wet] if (!paintUndo() || !setPenPressure(128) ||
        !paintDown(64,48,32,255,100,0) || !paintUp() || !washAt(64,48) ||
        washAt(64,48)/16777216>=wet || washAt(86,48)) { [] return 659; }
    [paintUndo,setPenPressure,paintDown,paintUp,washAt,wet] if (!paintUndo() || !setPenPressure(256) ||
        !paintDown(64,48,32,255,50,0) || !paintUp() || washAt(64,48)/16777216!=(wet+1)/2) { [] return 660; }
    [] return 0;
}

unverified proc washPickupChecks() uses [createCanvas,setWaterWetness,paintDown,paintMove,paintUp,washAt,washValid,selectBox,bucket,deselect,paintUndo,paintRedo] {
    // Changing wetness during a stroke affects only the next brush load.
    [createCanvas,setWaterWetness,paintDown,paintMove,paintUp] if (createCanvas(200,72,1)!=1 ||
        !setWaterWetness(100) || !paintDown(16,18,12,255,100,0) ||
        !setWaterWetness(0) || !paintMove(184,18) || !paintUp()) { [] return 661; }
    [] var head = 0;
    [] var tail = 0;
    [] var x = 0;
    [x] while (x<12) {
        [head,washAt,x] head = head+washAt(16+x,18)/16777216;
        [tail,washAt,x] tail = tail+washAt(172+x,18)/16777216;
        [x] x = x+1;
    }
    [head,tail,washValid] if (!tail || head<tail*3/2 || !washValid()) { [] return 662; }
    [selectBox,bucket,deselect] if (!selectBox(8,34,46,71) || !bucket(16,50,16711680,100) || !deselect()) { [] return 663; }
    [paintDown,paintMove,paintUp,washAt] if (!paintDown(30,52,9,255,100,0) ||
        !paintMove(100,52) || !paintUp() || washAt(52,52)/65536%256) { [] return 664; }
    // Repeating the same path with water drags real red pigment into
    // the empty region beyond the boundary. No green should appear.
    [paintUndo,setWaterWetness,paintDown,paintMove,paintUp] if (!paintUndo() || !setWaterWetness(90) ||
        !paintDown(30,52,9,255,100,0) || !paintMove(100,52) || !paintUp()) { [] return 665; }
    [washAt] var mixed = washAt(52,52);
    [mixed,washValid] if (!(mixed/65536%256) || !(mixed%256) || mixed/256%256 || !washValid()) { [] return 666; }
    [paintUndo,paintRedo,washAt,mixed] if (!paintUndo() || washAt(52,52) ||
        !paintRedo() || washAt(52,52)!=mixed) { [] return 667; }
    [paintDown,paintUp,washAt] if (!paintDown(166,52,8,255,100,0) || !paintUp() ||
        washAt(166,52)/65536%256) { [] return 668; }
    [] return 0;
}

unverified proc washMaskChecks() uses [createCanvas,selectBox,selectEllipse,selectionContains,bucket,clearSelected,paintDown,paintMove,paintUp,washAt,washValid,layerToggleLock,historyCursor,paintUndo] {
    [] var ellipse = 0;
    [ellipse] while (ellipse<=1) {
        [createCanvas,bucket] if (createCanvas(35,35,1)!=1 || !bucket(0,0,16711680,100)) { [] return 669; }
        [ellipse,selectBox,selectEllipse,clearSelected] if (!(ellipse ? selectEllipse(8,8,24,24) :
            selectBox(8,8,24,24)) || !clearSelected()) { [] return 670; }
        [paintDown,paintMove,paintUp,washValid] if (!paintDown(16,16,15,255,100,0) ||
            !paintMove(20,16) || !paintUp() || !washValid()) { [] return 671; }
        [] var i = 0;
        [i] while (i<1225) {
            [washAt,i] var pixel = washAt(i%35,i/35);
            [selectionContains,i] if (selectionContains(i%35,i/35)) {
                [pixel] if (!pixel || pixel!=pixel/16777216*16777217) { [] return 672; }
            } else {
                [pixel] if (pixel!=4294901760) { [] return 673; }
            }
            [i] i = i+1;
        }
        [ellipse] ellipse = ellipse+1;
    }
    [createCanvas,layerToggleLock,paintDown,paintMove,paintUp,historyCursor] if (createCanvas(32,32,1)!=1 ||
        !layerToggleLock(0) || paintDown(8,8,8,255,100,0) || paintMove(16,8) || paintUp() ||
        historyCursor[1]!=1) { [] return 674; }
    [paintUndo,paintDown,paintUp,layerToggleLock] if (!paintUndo() || !paintDown(8,8,5,255,100,0) ||
        !paintUp() || !layerToggleLock(0)) { [] return 675; }
    [washAt] var before = washAt(8,8);
    [paintDown,paintUp,washAt,before,washValid] if (!paintDown(8,8,16,16711680,100,0) ||
        !paintUp() || washAt(8,8)==before || washAt(8,8)/16777216!=before/16777216 ||
        washAt(16,8) || !washValid()) { [] return 676; }
    [] return 0;
}

unverified proc washMirrorChecks() uses [createCanvas,setBrushSymmetry,paintDown,paintMove,paintUp,paintUndo,paintRedo,washAt,washValid,setWaterWetness] {
    [createCanvas,setBrushSymmetry,setWaterWetness,paintDown,paintMove,paintUp] if (createCanvas(65,63,1)!=1 ||
        !setBrushSymmetry(3) || !setWaterWetness(65) || !paintDown(-2,10,11,23871,93,0) ||
        !paintMove(32,31) || !paintUp()) { [] return 677; }
    [] var i = 0;
    [i] while (i<65*63) {
        [i] var x = i%65;
        [i] var y = i/65;
        [washAt,x,y] var pixel = washAt(x,y);
        [washAt,x,y,pixel] if (washAt(64-x,y)!=pixel || washAt(x,62-y)!=pixel) { [] return 678; }
        [i] i = i+1;
    }
    [paintUndo,paintRedo,washAt,washValid] if (!washAt(0,10) || !washAt(32,31) ||
        !paintUndo() || washAt(0,10) || !paintRedo() || !washValid()) { [] return 679; }
    [createCanvas,paintDown,paintUp,washValid] if (createCanvas(201,201,1)!=1 ||
        !paintDown(100,100,100,16711935,100,0) || !paintUp() || !washValid()) { [] return 680; }
    [washAt] var middle = washAt(100,100);
    [paintUndo,setBrushSymmetry,paintDown,paintUp,washAt,middle] if (!paintUndo() || !setBrushSymmetry(0) ||
        !paintDown(100,100,100,16711935,100,0) || !paintUp() || !middle || washAt(100,100)!=middle) { [] return 681; }
    [] return 0;
}

// At 1/16 pressure the radius is only seven pixels, smaller than half
// the full-size 20 px spacing. Check continuity with a long event, a
// pressure ramp, and a run of events shorter than the current step.
unverified proc washPressureChecks() uses [createCanvas,setPenPressure,paintDown,paintMove,paintUp,washAt,washValid] {
    [createCanvas,setPenPressure,paintDown,paintMove] if (createCanvas(360,128,1)!=1 ||
        !setPenPressure(16) || !paintDown(10,64,100,255,100,0) || !paintMove(100,64) ||
        !setPenPressure(128) || !paintMove(164,64) || !setPenPressure(16) ||
        !paintMove(247,64)) { [] return 682; }
    [] var x = 248;
    [x] while (x<=350) {
        [paintMove,x] paintMove(x,64);
        [x] x = x+1;
    }
    [paintUp,washValid,washAt] if (!paintUp() || !washValid() ||
        washAt(56,82) || !washAt(164,82) || washAt(300,82)) { [] return 683; }
    [] x = 10;
    [x] while (x<=350) {
        [washAt,x] if (!washAt(x,64)) { [] return 684; }
        [x] x = x+1;
    }
    [] return 0;
}

// The reflected tips carry different local pigments. Red and green
// should follow their own upper paths while the lower copies stay blue.
unverified proc washLocalChecks() uses [setPenPressure,createCanvas,selectBox,bucket,deselect,setBrushSymmetry,setWaterWetness,paintDown,paintMove,paintUp,washAt,washValid] {
    [setPenPressure,createCanvas,selectBox,bucket,deselect] if (!setPenPressure(256) ||
        createCanvas(128,64,1)!=1 || !selectBox(0,0,24,31) || !bucket(10,16,16711680,100) ||
        !selectBox(103,0,127,31) || !bucket(114,16,65280,100) || !deselect()) { [] return 685; }
    [setBrushSymmetry,setWaterWetness,paintDown,paintMove,paintUp] if (!setBrushSymmetry(3) ||
        !setWaterWetness(100) || !paintDown(15,16,8,255,100,0) || !paintMove(40,16) ||
        !paintUp()) { [] return 686; }
    [washAt] var red = washAt(29,16);
    [washAt] var green = washAt(98,16);
    [red,green] if (!(red/65536%256) || red/256%256 || !(red%256) ||
        !(green/256%256) || green/65536%256 || !(green%256)) { [] return 687; }
    [washAt] var blue = washAt(29,47);
    [blue,washAt,washValid] if (!blue || blue!=blue/16777216*16777217 ||
        blue!=washAt(98,47) || !washValid()) { [] return 688; }
    [] return 0;
}

unverified proc checkWatercolor() uses [setBrushStyle,setBrushSymmetry,setBrushSpacing,setSmoothLevel,setPenPressure,setPressureCurve,setWaterWetness,washStampChecks,washPickupChecks,washMaskChecks,washMirrorChecks,washPressureChecks,washLocalChecks] {
    [setBrushStyle,setBrushSymmetry,setBrushSpacing,setSmoothLevel,setPressureCurve,setWaterWetness] if (
        !setBrushStyle(8) || !setBrushSymmetry(0) || !setBrushSpacing(0) || !setSmoothLevel(0) ||
        !setPressureCurve(0) || setWaterWetness(-1) || setWaterWetness(101)) { [] return 650; }
    [washStampChecks] var status = washStampChecks();
    [status] if (!status) { [washPickupChecks] status = washPickupChecks(); }
    [status] if (!status) { [washMaskChecks] status = washMaskChecks(); }
    [status] if (!status) { [washMirrorChecks] status = washMirrorChecks(); }
    [status] if (!status) { [washPressureChecks] status = washPressureChecks(); }
    [status] if (!status) { [washLocalChecks] status = washLocalChecks(); }
    [setBrushStyle] setBrushStyle(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPenPressure] setPenPressure(256);
    [setWaterWetness] setWaterWetness(65);
    [status] return status;
}
