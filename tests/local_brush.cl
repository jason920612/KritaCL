// A private, initially transparent 9x9 image. Four differently covered
// pixels give exact quarter weights at the centre of the first pull.
unverified proc localBrushCases(src) uses [store32,load32,localBrushMotion,localBrushPixel,setExtent] {
    [store32,src] store32(src,120,2155872256); // 128 red
    [store32,src] store32(src,124,1073741888); // 64 blue
    [store32,src] store32(src,156,3221274624); // 192 green
    [localBrushMotion] localBrushMotion(1,1);
    [localBrushPixel,src] if (localBrushPixel(2,src,4,4,0,0,1,100)!=2155872256 ||
        localBrushPixel(2,src,4,4,0,0,4,50)!=1612722192) { [] return 4011; }
    [localBrushMotion] localBrushMotion(-1,-1);
    [localBrushPixel,src,load32] if (localBrushPixel(2,src,3,3,0,0,100,100) ||
        localBrushPixel(2,src,3,3,0,0,4,50)!=1612722192 ||
        load32(src,120)!=2155872256 || load32(src,160)) { [] return 4012; }

    // Linear blue ramp. At half radius the inverse magnification shifts
    // 9/16 of a pixel at full strength, equivalent to 18 blue levels.
    [] var i = 0;
    [i] while (i<8) {
        [store32,src,i] store32(src,216+4*i,4278190080+i*32);
        [i] i = i+1;
    }
    [localBrushPixel,src] if (localBrushPixel(3,src,4,6,2,0,4,100)!=4278190080+110 ||
        localBrushPixel(3,src,4,6,-2,0,4,100)!=4278190080+146 ||
        localBrushPixel(3,src,4,6,2,0,4,50)!=4278190080+119 ||
        localBrushPixel(3,src,4,6,0,0,4,100)!=4278190080+128) { [] return 4013; }
    [localBrushMotion] localBrushMotion(1,0);
    [localBrushPixel,src] if (localBrushPixel(2,src,4,6,0,0,4,100)!=4278190080+96 ||
        localBrushPixel(2,src,4,6,2,0,4,100)!=4278190080+110 ||
        localBrushPixel(2,src,4,6,4,0,4,100)!=4278190080+128) { [] return 4014; }
    [store32,src] store32(src,0,4294901760);
    [store32,src] store32(src,320,4294967295);
    [localBrushMotion] localBrushMotion(16384,16384);
    [localBrushPixel,src] if (localBrushPixel(2,src,4,4,0,0,8,100)!=4294901760) { [] return 4015; }
    [localBrushMotion] localBrushMotion(-16384,-16384);
    [localBrushPixel,src] if (localBrushPixel(2,src,4,4,0,0,8,100)!=4294967295) { [] return 4016; }

    // A point of opaque red tests premultiplied blur and transparent
    // neighbours. Walk the rows in both directions to force slot reuse.
    [] i = 0;
    [i] while (i<324) { [store32,src,i] store32(src,i,0); [i] i = i+4; }
    [store32,src] store32(src,160,4294901760);
    [localBrushMotion] localBrushMotion(0,0);
    [localBrushPixel,src] if (localBrushPixel(4,src,4,4,0,0,4,1)!=64*16842752 ||
        localBrushPixel(4,src,5,4,1,0,4,33)!=32*16842752 ||
        localBrushPixel(4,src,5,5,1,1,4,33)!=16*16842752 ||
        localBrushPixel(4,src,6,4,2,0,4,33)) { [] return 4017; }
    [localBrushPixel,src] if (localBrushPixel(4,src,4,4,0,0,4,50)!=28*16842752 ||
        localBrushPixel(4,src,4,4,0,0,4,100)!=19*16842752 ||
        localBrushPixel(4,src,4,1,0,-3,4,100)!=6*16842752 ||
        localBrushPixel(4,src,4,8,0,4,4,100) ||
        localBrushPixel(4,src,4,1,0,-3,4,100)!=6*16842752 ||
        localBrushPixel(4,src,4,4,0,0,1,100)!=64*16842752) { [] return 4018; }
    [store32,src] store32(src,0,4294967295);
    [localBrushMotion] localBrushMotion(0,0);
    [localBrushPixel,src] if (localBrushPixel(4,src,0,0,0,0,4,1)!=2408550287) { [] return 4019; }
    // Identical bounds and source address with new pixels between dabs.
    [store32,src] store32(src,0,0);
    [localBrushMotion] localBrushMotion(0,0);
    [localBrushPixel,src] if (localBrushPixel(4,src,0,0,0,0,4,1)) { [] return 4020; }

    // Both canvas extremes, all seven rows and the last scratch slot.
    [setExtent] setExtent(201,7);
    [] i = 0;
    [i] while (i<201*7) { [store32,src,i] store32(src,4*i,4294967295); [i] i = i+1; }
    [localBrushMotion] localBrushMotion(0,0);
    [localBrushPixel,src] if (localBrushPixel(4,src,200,3,100,0,100,100)!=4294967295 ||
        localBrushPixel(4,src,0,3,-100,0,100,100)!=4294967295) { [] return 4021; }
    [setExtent] setExtent(1,7680);
    [store32,src] store32(src,4*7679,4294967295);
    [localBrushPixel,src] if (localBrushPixel(4,src,0,7679,0,0,100,33)!=191*16843009 ||
        localBrushPixel(3,src,0,7679,0,-1,100,100)!=4294967295) { [] return 4022; }
    [setExtent] setExtent(1,1);
    [store32,src] store32(src,0,2151686160);
    [localBrushMotion] localBrushMotion(0,0);
    [localBrushPixel,src] if (localBrushPixel(4,src,0,0,0,0,100,100)!=2151686160 ||
        localBrushPixel(2,src,0,0,0,0,1,100)!=2151686160) { [] return 4023; }
    [] return 0;
}
unverified proc checkLocalBrush() uses [memAlloc,memFree,setExtent,restoreExtent,localBrushCases,localBrushMotion] {
    [memAlloc] var src = memAlloc(4*7680);
    [src] if (!src) { [] return 4010; }
    [setExtent] var token = setExtent(9,9);
    [localBrushCases,src] var status = localBrushCases(src);
    [localBrushMotion] localBrushMotion(0,0);
    [restoreExtent,token] restoreExtent(token);
    [memFree,src] memFree(src);
    [status] return status;
}
