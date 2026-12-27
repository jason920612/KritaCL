// Full brush dispatch on disposable transparent paint planes. Compare
// actual premultiplied pixels rather than the internal particle state.
unverified proc particlePixel(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y));
}

unverified proc checkParticleDots() uses [newCanvas,setParticleCount,setPenPressure,paintDown,paintMove,paintUp,paintUndo,paintRedo,particleDab,particlePixel] {
    [newCanvas,setParticleCount] if (newCanvas(257,211)!=1 || !setParticleCount(1)) { [] return 691; }
    [setPenPressure] setPenPressure(0);
    [paintDown,paintMove,paintUp,particlePixel] if (paintDown(22,23,12,255,100,0) ||
        paintMove(142,23) || paintUp() || particlePixel(22,23)) { [] return 692; }
    [setPenPressure] setPenPressure(256);
    [paintDown,paintUp,particlePixel,particleDab] if (!paintDown(0,0,1,255,100,0) ||
        !paintUp() || particlePixel(0,0)!=4278190335 || particlePixel(1,0) ||
        particleDab(118,0,1,256) || particlePixel(60,0)) { [] return 693; }
    [paintUndo,setParticleCount,paintDown,paintUp] if (!paintUndo() || !setParticleCount(64) ||
        !paintDown(128,105,100,16711680,37,0) || !paintUp()) { [] return 694; }
    [] var y = 0;
    [] var hits = 0;
    [y] while (y<211) {
        [] var x = 0;
        [x] while (x<257) {
            [particlePixel,x,y] var pixel = particlePixel(x,y);
            [pixel] if (pixel) {
                [pixel,x,y] if (pixel/16777216>94 || pixel/16777216!=pixel/65536%256 || pixel%65536 ||
                    (x-128)*(x-128)+(y-105)*(y-105)>10000) { [] return 695; }
                [hits] hits = hits+1;
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [hits,particlePixel,paintUndo,paintRedo] if (hits<64 || hits>2000 || particlePixel(128,105)/16777216!=94 ||
        !paintUndo() || particlePixel(128,105) || !paintRedo() || particlePixel(128,105)/16777216!=94) { [] return 696; }
    [] return 0;
}

unverified proc particlePath(dense) uses [setParticleCount,paintDown,paintMove,paintUp] {
    [setParticleCount] setParticleCount(18);
    [paintDown] paintDown(26,40,20,1718110,80,0);
    [dense] if (dense) {
        // The active particle count is frozen until the next stroke.
        [setParticleCount] setParticleCount(64);
        [] var x = 26;
        [x] while (x<226) {
            [x] x = x+1;
            [paintMove,x] paintMove(x,40);
        }
        [] var y = 40;
        [y] while (y<120) {
            [y] y = y+1;
            [paintMove,y] paintMove(226,y);
        }
        [x] while (x>130) {
            [x] x = x-1;
            [paintMove,x] paintMove(x,120);
        }
    } else {
        [paintMove] paintMove(226,40);
        [paintMove] paintMove(226,120);
        [paintMove] paintMove(130,120);
    }
    [paintMove] paintMove(130,90);
    [paintUp] return paintUp();
}

unverified proc checkParticleSampling(saved) uses [newCanvas,particlePath,copyMem,layerPointer,docBytes,paintUndo,paintRedo,abiCall,symbol,particlePixel] {
    [newCanvas,particlePath] if (newCanvas(272,160)!=1 || !particlePath(0)) { [] return 697; }
    [copyMem,saved,layerPointer,docBytes] copyMem(saved,layerPointer(0),docBytes());
    [paintUndo,particlePixel,paintRedo,abiCall,symbol,saved,layerPointer,docBytes] if (!paintUndo() ||
        particlePixel(26,40) || !paintRedo() || abiCall(symbol("memcmp"),saved,layerPointer(0),docBytes(),0,0,0,0)) { [] return 698; }
    [paintUndo,particlePath,abiCall,symbol,saved,layerPointer,docBytes] if (!paintUndo() || !particlePath(1) ||
        abiCall(symbol("memcmp"),saved,layerPointer(0),docBytes(),0,0,0,0)) { [] return 699; }
    // The unbroken guide reaches both ends. The surrounding strands move
    // relative to it on a straight sweep, rather than copying a fixed tip.
    [] var x = 26;
    [x] while (x<=226) {
        [particlePixel,x] if (particlePixel(x,40)/16777216!=204) { [] return 700; }
        [x] x = x+1;
    }
    [] var y = 15;
    [] var differences = 0;
    [y] while (y<=65) {
        [particlePixel,y] if (particlePixel(75,y)!=particlePixel(170,y)) { [differences] differences = differences+1; }
        [y] y = y+1;
    }
    [differences,particlePixel] if (differences<8 || !particlePixel(130,90)) { [] return 701; }
    [] return 0;
}

unverified proc checkParticleMasks() uses [newCanvas,setParticleCount,setBrushSymmetry,paintDown,paintMove,paintUp,paintUndo,particlePixel,selectEllipse,deselect,shapeDraw,layerToggleLock] {
    [newCanvas,setParticleCount,setBrushSymmetry] if (newCanvas(181,95)!=1 || !setParticleCount(18) ||
        !setBrushSymmetry(3)) { [] return 702; }
    [paintDown] paintDown(4,4,23,1484203,58,0);
    [paintMove] paintMove(110,53);
    [paintUp] if (!paintUp()) { [] return 703; }
    [] var y = 0;
    [y] while (y<95) {
        [] var x = 0;
        [x] while (x<181) {
            [particlePixel,x,y] var color = particlePixel(x,y);
            [color,particlePixel,x,y] if (color/16777216>148 || particlePixel(180-x,y)!=color ||
                particlePixel(x,94-y)!=color) { [] return 704; }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [paintUndo,selectEllipse] if (!paintUndo() || !selectEllipse(116,16,164,48)) { [] return 705; }
    [paintDown] paintDown(8,32,14,255,100,0);
    [paintMove] paintMove(67,32);
    [paintUp,particlePixel] if (!paintUp() || !particlePixel(140,32) || particlePixel(40,32) ||
        particlePixel(140,62) || particlePixel(115,32) || particlePixel(165,32)) { [] return 706; }
    [deselect] deselect();
    [setBrushSymmetry] setBrushSymmetry(0);
    [paintUndo,shapeDraw,layerToggleLock] if (!paintUndo() || !shapeDraw(8,20,20,100,60,0,255,50) ||
        !layerToggleLock(0)) { [] return 707; }
    [paintDown] paintDown(12,42,15,16711680,100,0);
    [paintMove] paintMove(132,42);
    [paintUp,particlePixel] if (!paintUp() || particlePixel(60,42)!=2155872256 ||
        particlePixel(12,42) || particlePixel(110,42)) { [] return 708; }
    [] return 0;
}

unverified proc checkParticlePressure() uses [newCanvas,setParticleCount,setPenPressure,paintDown,paintMove,paintUp,particlePixel,setBrushSpacing,setBrushSymmetry] {
    [newCanvas,setParticleCount] if (newCanvas(190,120)!=1 || !setParticleCount(1)) { [] return 709; }
    [setPenPressure] setPenPressure(0);
    [paintDown] paintDown(32,80,20,255,100,0);
    [setPenPressure] setPenPressure(128);
    [paintMove] paintMove(96,80);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(160,80);
    [paintMove] paintMove(163,80);
    [paintUp,particlePixel] if (!paintUp() || particlePixel(32,80) || particlePixel(64,80)/16777216!=64 ||
        particlePixel(96,80)/16777216!=128 || particlePixel(128,80)/16777216!=191 ||
        particlePixel(163,80)/16777216!=255) { [] return 710; }
    [setParticleCount] setParticleCount(64);
    [setBrushSpacing] setBrushSpacing(300);
    // Even far-apart samples produce connected strands clipped to the
    // document, without indexing the coverage buffer outside the bitmap.
    [paintDown] paintDown(-8192,40,100,0,100,0);
    [paintMove] paintMove(8192,40);
    [paintUp,particlePixel] if (!paintUp() || !particlePixel(0,40) || !particlePixel(189,40)) { [] return 711; }
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushSymmetry] setBrushSymmetry(3);
    [newCanvas,paintDown,paintUp,particlePixel] if (newCanvas(1,1)!=1 || !paintDown(0,0,100,255,100,0) ||
        !paintUp() || particlePixel(0,0)!=4278190335) { [] return 712; }
    [] return 0;
}

unverified proc checkParticle() uses [setBrushStyle,setParticleCount,setBrushSymmetry,setPenPressure,setPressureCurve,setSmoothLevel,setBrushSpacing,checkParticleDots,memAlloc,memFree,checkParticleSampling,checkParticleMasks,checkParticlePressure,newCanvas] {
    [setBrushStyle,setParticleCount] if (!setBrushStyle(9) || setParticleCount(0) || setParticleCount(65)) { [] return 690; }
    [setBrushSymmetry] setBrushSymmetry(0);
    [setSmoothLevel] setSmoothLevel(0);
    [setPressureCurve] setPressureCurve(0);
    [setBrushSpacing] setBrushSpacing(0);
    [checkParticleDots] var result = checkParticleDots();
    [result] if (!result) {
        [memAlloc] var saved = memAlloc(272*160*4);
        [saved,checkParticleSampling] result = saved ? checkParticleSampling(saved) : 713;
        [memFree,saved] memFree(saved);
    }
    [result] if (!result) { [checkParticleMasks] result = checkParticleMasks(); }
    [result] if (!result) { [checkParticlePressure] result = checkParticlePressure(); }
    [setBrushStyle] setBrushStyle(0);
    [setParticleCount] setParticleCount(18);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPenPressure] setPenPressure(256);
    [setBrushSpacing] setBrushSpacing(0);
    [newCanvas] newCanvas(1200,800);
    [result] return result;
}
