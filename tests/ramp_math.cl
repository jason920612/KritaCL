// Every prepared table must reproduce the editor colors at all 1001
// stop positions. Changing the axis direction must not mutate the stops.
unverified proc rampTestPresets() uses [ramp,rampPreset,rampValid,rampAt,rampRGB,rampAlpha,rampPrepare,rampPixel,rampSample] {
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [] var id = 0;
    [id] while (id<8) {
        [ramp] ramp[4] = 1;
        [id,rampPreset,rampValid,ramp] if (!rampPreset(id,1193046,11259375) ||
            !rampValid() || ramp[5]!=id || ramp[1] || !ramp[4]) { [] return 2601; }
        [] var i = 0;
        [i,ramp] while (i<ramp[0]) {
            [rampSample,rampAt,rampRGB,i,rampAlpha] if (rampSample(rampAt[i])!=
                rampRGB[i]+((rampAlpha[i]*255+50)/100)*16777216) { [] return 2602; }
            [i] i = i+1;
        }
        [rampPrepare] if (!rampPrepare(300,0,300,1000)) { [] return 2603; }
        [] i = 0;
        [i] while (i<=1000) {
            [rampPixel,rampSample,i] if (rampPixel(149,i)!=rampSample(1000-i)) { [] return 2604; }
            [i] i = i+1;
        }
        [id,rampRGB,rampAlpha] if (id<2 && (rampRGB[0]!=1193046 || rampRGB[1]!=(id ? 1193046 : 11259375) ||
            rampAlpha[1]!=(id ? 0 : 100))) { [] return 2605; }
        [id] id = id+1;
    }
    [ramp] ramp[4] = 0;
    [] return 0;
}

unverified proc rampTestStops() uses [ramp,rampPreset,rampAt,rampRGB,rampAlpha,rampValid,rampInsert,rampMove,rampRemove,rampSet,rampSample,rampPrepare,rampPixel] {
    [rampPreset,ramp] if (!rampPreset(0,16711680,255) || rampPreset(-1,0,0) || rampPreset(8,0,0) ||
        rampPreset(2,-1,0) || rampPreset(0,0,16777216) || ramp[5]) { [] return 2606; }
    [rampInsert,rampMove,rampRemove,rampSet,rampSample,ramp] if (rampInsert(-1) || rampInsert(1001) ||
        rampInsert(0) || rampInsert(1000) || rampMove(1) || rampRemove() || rampSet(-1,100) ||
        rampSet(16777216,100) || rampSet(10,-1) || rampSet(0,101) || rampSet(16711680,100) ||
        rampSample(-1) || rampSample(1001) || ramp[5] || ramp[0]!=2) { [] return 2607; }
    [rampSet,ramp,rampInsert,rampAlpha,rampRGB,rampMove] if (!rampSet(16711680,0) ||
        ramp[5]!=8 || !rampInsert(250) || ramp[1]!=1 || rampAlpha[1]!=25 ||
        rampRGB[1]!=191*65536+64 || rampInsert(250) || rampMove(250) ||
        !rampMove(400) || !rampInsert(300)) { [] return 2608; }
    [rampAt,ramp,rampMove,rampRemove,rampAlpha,rampRGB] if (ramp[0]!=4 || ramp[1]!=1 ||
        rampAt[2]!=400 || rampAlpha[2]!=25 || rampRGB[3]!=255 || rampMove(0) || rampMove(400) ||
        !rampMove(399) || !rampRemove() || rampAt[1]!=400 || ramp[1]!=1 || !rampRemove() ||
        ramp[0]!=2 || ramp[1] || rampAlpha[0] || rampRGB[0]!=16711680) { [] return 2609; }

    // Ten adjacent stops at minimum spacing. Sub-pixel samples between
    // neighboring stops must not collapse to an integer editor position.
    [rampPreset] rampPreset(0,0,0);
    [rampSet] rampSet(0,0);
    [] var i = 10;
    [i] while (i) {
        [i,rampInsert,rampSet,rampValid] if (!rampInsert(i) ||
            (i==10 && !rampSet(240,100)) || !rampValid()) { [] return 2610; }
        [i] i = i-1;
    }
    [rampInsert,ramp,rampPrepare,rampPixel] if (rampInsert(500) || ramp[0]!=12 || !rampPrepare(0,0,4000,0) ||
        rampPixel(2,0)!=13*16777216+12 || rampPixel(38,0)!=242*16777216+228) { [] return 2611; }
    // The prepared lookup is a snapshot. A change to the data must
    // invalidate the cache on the next prepare, even on the same axis.
    [rampPixel,rampSet,rampPrepare] if (!rampSet(0,0) || rampPixel(2,0)!=13*16777216+12 ||
        !rampPrepare(0,0,4000,0) || rampPixel(2,0)) { [] return 2612; }
    [ramp] ramp[1] = 11;
    [rampMove,rampRemove,rampSet,rampSample] if (rampMove(999) || rampRemove() ||
        !rampSet(1,0) || rampSample(1000)!=1) { [] return 2613; }
    [] return 0;
}

unverified proc rampTestBounds() uses [ramp,rampPreset,rampValid,rampAt,rampRGB,rampAlpha,rampPrepare,rampPixel,rampInsert,rampSet,rampRemove,rampMove] {
    [rampPreset] rampPreset(2,0,0);
    [rampPrepare,rampPixel] if (rampPrepare(0,0,0,0) || rampPrepare(-16385,0,0,0) ||
        rampPrepare(0,16384,0,0) || rampPrepare(0,0,16384,0) || rampPrepare(0,0,0,-16385) ||
        rampPixel(0,0)) { [] return 2614; }
    [] var i = 0;
    [i] while (i<6) {
        [ramp,i] var value = ramp[i];
        [ramp,i] ramp[i] = -1;
        [rampPrepare,rampInsert,rampSet,rampRemove,rampMove] if (rampPrepare(0,0,2,2) ||
            rampInsert(30) || rampSet(10,10) || rampRemove() || rampMove(20)) { [] return 2615; }
        [ramp,i] ramp[i] = i==0 ? 13 : i<3 ? 6 : i==3 ? 3 : i==4 ? 2 : 9;
        [rampValid] if (rampValid()) { [] return 2616; }
        [ramp,i,value] ramp[i] = value;
        [i] i = i+1;
    }
    [rampAt] rampAt[1] = rampAt[2];
    [rampValid] if (rampValid()) { [] return 2617; }
    [rampAt] rampAt[1] = 300;
    [rampAt] rampAt[5] = 999;
    [rampValid] if (rampValid()) { [] return 2618; }
    [rampAt] rampAt[5] = 1000;
    [rampRGB] rampRGB[4] = 16777216;
    [rampValid] if (rampValid()) { [] return 2619; }
    [rampRGB] rampRGB[4] = 0;
    [rampAlpha] rampAlpha[0] = 101;
    [rampValid] if (rampValid()) { [] return 2620; }
    [] return 0;
}

unverified proc rampGrayAt(x,y,v) uses [rampPixel] {
    [rampPixel,x,y,v] return rampPixel(x,y)==4278190080+v*65793;
}

unverified proc rampTestShapes() uses [ramp,rampPreset,rampPrepare,rampGrayAt] {
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [rampPreset] rampPreset(0,0,16777215);
    [rampPrepare,rampGrayAt] if (!rampPrepare(2,3,6,3) || !rampGrayAt(-3,-3,0) ||
        !rampGrayAt(3,10,64) || !rampGrayAt(8,0,255)) { [] return 2621; }
    [ramp] ramp[3] = 1;
    [rampPrepare,rampGrayAt] if (!rampPrepare(2,3,6,3) || !rampGrayAt(1,3,191) ||
        !rampGrayAt(-6,2,0) || !rampGrayAt(6,2,0) || !rampGrayAt(7,2,64)) { [] return 2622; }
    [ramp] ramp[3] = 2;
    [rampPrepare,rampGrayAt] if (!rampPrepare(2,3,6,3) || !rampGrayAt(1,3,64) ||
        !rampGrayAt(-6,2,0) || !rampGrayAt(6,2,255) || !rampGrayAt(7,2,191)) { [] return 2623; }

    [ramp] ramp[2] = 1;
    [ramp] ramp[3] = 0;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) || !rampGrayAt(0,0,0) || !rampGrayAt(3,4,255) ||
        !rampGrayAt(-3,-2,184) || !rampGrayAt(3,3,216) || !rampGrayAt(0,3,153) ||
        !rampGrayAt(4,0,204) || !rampGrayAt(-6,2,255)) { [] return 2624; }
    [ramp] ramp[3] = 1;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) ||
        !rampGrayAt(-4,3,0) || !rampGrayAt(-11,0,51)) { [] return 2625; }
    [ramp] ramp[3] = 2;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) ||
        !rampGrayAt(-4,3,255) || !rampGrayAt(6,-8,0) || !rampGrayAt(0,6,204)) { [] return 2626; }

    [ramp] ramp[2] = 2;
    [ramp] ramp[3] = 0;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) || !rampGrayAt(-3,-4,255) ||
        !rampGrayAt(-4,3,0) || !rampGrayAt(-1,0,31) || !rampGrayAt(1,0,31)) { [] return 2627; }
    [ramp] ramp[2] = 3;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) || !rampGrayAt(-4,3,255) ||
        !rampGrayAt(1,0,71) || !rampGrayAt(1,1,82) || !rampGrayAt(0,-1,71)) { [] return 2628; }
    [ramp] ramp[2] = 4;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,3,4) || !rampGrayAt(0,0,0) ||
        !rampGrayAt(3,4,0) || !rampGrayAt(-4,3,64) || !rampGrayAt(-3,-4,128) ||
        !rampGrayAt(4,-3,191) || !rampGrayAt(1,0,217) || !rampGrayAt(0,1,26)) { [] return 2629; }
    [ramp] ramp[3] = 2;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,8,0) || !rampGrayAt(-8,0,255) ||
        !rampGrayAt(3,3,64) || !rampGrayAt(3,-3,64)) { [] return 2630; }

    [ramp] ramp[2] = 5;
    [ramp] ramp[3] = 0;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,8,0) || !rampGrayAt(0,0,0) ||
        !rampGrayAt(4,0,128) || !rampGrayAt(8,0,0) || !rampGrayAt(0,2,0) ||
        !rampGrayAt(0,1,223) || !rampGrayAt(-2,0,191) || !rampGrayAt(0,-2,128)) { [] return 2631; }
    [ramp] ramp[3] = 2;
    [rampPrepare,rampGrayAt] if (!rampPrepare(0,0,8,0) ||
        !rampGrayAt(4,0,255) || !rampGrayAt(-2,0,128)) { [] return 2632; }
    [] return 0;
}

unverified proc rampTestRange() uses [ramp,rampPrepare,rampGrayAt,rampPixel] {
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 1;
    // The last pixel before a repeat boundary differs from the boundary
    // by just one part in a billion. Rounding first would make it black.
    [] var mode = 0;
    [mode] while (mode<2) {
        [ramp,mode] ramp[2] = mode;
        [rampPrepare,rampGrayAt] if (!rampPrepare(-16384,0,16383,1) ||
            !rampGrayAt(16383,0,255) || !rampGrayAt(16383,1,0)) { [] return 2633; }
        [mode] mode = mode+1;
    }
    [] mode = 0;
    [mode] while (mode<6) {
        [ramp,mode] ramp[2] = mode;
        [rampPrepare,rampGrayAt,rampPixel] if (!rampPrepare(-16384,-16384,16383,16383) ||
            !rampGrayAt(16383,16383,0) || !rampGrayAt(-16384,-16384,0) ||
            rampPixel(-16385,10) || rampPixel(0,16384)) { [] return 2634; }
        [rampPrepare,rampGrayAt,rampPixel] if (!rampPrepare(-16384,-16384,-16383,-16384) ||
            !rampGrayAt(16383,-16384,0) || !rampPixel(16383,16383)) { [] return 2635; }
        [mode] mode = mode+1;
    }
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [] return 0;
}

// Check the integer-radius invariant independently by squaring the
// result and its successor. Subtract the squared whole part first so
// the remaining products fit even for a one-pixel drag. Include short
// axes and thousands of repetitions as well as almost-zero distances.
unverified proc rampTestDistance() uses [rampRadius,rampRoot] {
    [] var seed = 13;
    [] var i = 0;
    [i] while (i<32768) {
        [seed] seed = seed*48271%2147483647;
        [seed] var x = seed%32768;
        [seed] var y = seed/32768%32768;
        [seed] seed = seed*48271%2147483647;
        [seed,i] var dx = seed%(i%3 ? 32768 : 256);
        [seed,i] var dy = seed/32768%(i%3 ? 32768 : 256);
        [dx,dy] if (!dx && !dy) { [] dx = 1; }
        [dx,dy] var norm = dx*dx+dy*dy;
        [rampRoot,norm,dx,dy] var lengthQ = rampRoot(norm*268435456,(dx+dy)*16384);
        [rampRadius,x,y,norm,lengthQ] var radius = rampRadius(x,y,norm,lengthQ);
        [radius] var hi = radius/2048;
        [radius] var lo = radius%2048;
        [x,y] var total = (x*x+y*y)*4096000000;
        [total,norm,hi] var rem = (total/norm-hi*hi)*4194304+total%norm*4194304/norm;
        [hi,lo,rem] if ((hi*4096+lo)*lo>rem || (hi*4096+lo+1)*(lo+1)<=rem) { [] return 2636; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc testRampMath() uses [rampTestPresets,rampTestStops,rampTestBounds,rampTestShapes,rampTestRange,rampTestDistance] {
    [rampTestPresets] var error = rampTestPresets();
    [error] if (!error) { [rampTestStops] error = rampTestStops(); }
    [error] if (!error) { [rampTestBounds] error = rampTestBounds(); }
    [error] if (!error) { [rampTestShapes] error = rampTestShapes(); }
    [error] if (!error) { [rampTestRange] error = rampTestRange(); }
    [error] if (!error) { [rampTestDistance] error = rampTestDistance(); }
    [error] return error;
}
