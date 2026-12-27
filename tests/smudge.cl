// Single-layer fixtures on transparent paper, seeded without a brush
// footprint so individual strands and one-pixel motion are measurable.
unverified proc smudgeSeed(x,y,pixel) uses [wetWrite,layerSlot,layerPointer] {
    [wetWrite,layerSlot,layerPointer,x,y,pixel] return wetWrite(layerSlot(0),layerPointer(0),x,y,pixel);
}
unverified proc smudgeAt(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y));
}
unverified proc smudgeValid() uses [layerPointer,docBytes,load32,paper] {
    [layerPointer] var pixels = layerPointer(0);
    [docBytes] var bytes = docBytes();
    [] var i = 0;
    [i,bytes] while (i<bytes) {
        [load32,pixels,i] var c = load32(pixels,i);
        [c] var alpha = c/16777216;
        [c,alpha,load32,paper,i] if (c%256>alpha || c/256%256>alpha ||
            c/65536%256>alpha || load32(paper[0],i)!=c) { [] return 0; }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc smudgeMotionChecks() uses [createCanvas,paintDown,paintMove,paintUp,paintUndo,paintRedo,paintDirty,smudgeSeed,smudgeAt,smudgeValid] {
    [] var red = 4294901760;
    [] var blue = 4278190335;
    [createCanvas,paintDown,paintMove,paintUp,paintDirty] if (createCanvas(133,65,1)!=1 ||
        paintDown(10,10,5,16777215,100,0) || paintMove(20,10) || paintUp() || paintDirty()) { [] return 511; }
    [smudgeSeed,red,blue] if (!smudgeSeed(63,32,red) || !smudgeSeed(63,31,blue) ||
        !smudgeSeed(63,33,128*16777472) || !smudgeSeed(64,32,blue)) { [] return 512; }
    // Red crosses a tile boundary and picks up blue. Its two neighbours
    // independently carry blue and translucent green, without white edges.
    [paintDown,paintMove,smudgeAt,red] if (paintDown(63,32,4,16777215,100,0) ||
        !paintMove(64,32) || smudgeAt(64,32)!=red) { [] return 513; }
    [smudgeAt] var upper = smudgeAt(64,31);
    [smudgeAt] var lower = smudgeAt(64,33);
    [upper,lower] if (!upper || upper!=(upper/16777216)*16777217 || !lower ||
        lower!=(lower/16777216)*16777472 || lower/16777216>128) { [] return 514; }
    [paintMove,paintUp,smudgeValid] if (!paintMove(65,32) || !paintUp() || !smudgeValid()) { [] return 515; }
    [smudgeAt] var trail = smudgeAt(65,32);
    [trail] if (!((trail/65536)%256) || !(trail%256) || trail/256%256) { [] return 516; }
    [paintUndo,paintDirty,smudgeAt,blue,smudgeValid] if (!paintUndo() || paintDirty() ||
        smudgeAt(64,32)!=blue || smudgeAt(65,32) || !smudgeValid()) { [] return 517; }
    [paintRedo,smudgeAt,trail,smudgeValid] if (!paintRedo() || smudgeAt(65,32)!=trail || !smudgeValid()) { [] return 518; }
    [paintDown,paintMove,paintUp,smudgeAt] if (paintDown(16,48,4,0,100,0) ||
        paintMove(24,48) || paintUp() || smudgeAt(17,48)) { [] return 519; }
    // Crossing column 4096 used to wrap onto the following scanline.
    [createCanvas,smudgeSeed,red,blue] if (createCanvas(7680,9,1)!=1 ||
        !smudgeSeed(4095,4,red) || !smudgeSeed(7678,4,blue)) { [] return 541; }
    [paintDown,paintMove,paintUp,smudgeAt,red,blue] if (paintDown(4095,4,2,0,100,0) ||
        !paintMove(4096,4) || !paintUp() || smudgeAt(4096,4)!=red || smudgeAt(0,5) ||
        paintDown(7678,4,2,0,100,0) || !paintMove(7679,4) || !paintUp() ||
        smudgeAt(7679,4)!=blue || smudgeAt(3583,5)) { [] return 542; }
    [paintUndo,paintRedo,smudgeAt,blue] if (!paintUndo() || smudgeAt(7679,4) ||
        !paintRedo() || smudgeAt(7679,4)!=blue) { [] return 543; }
    [] return 0;
}

unverified proc smudgeAlphaChecks() uses [createCanvas,smudgeSeed,smudgeAt,smudgeValid,paintDown,paintMove,paintUp,layerToggleLock,setSmudgeLoad] {
    [createCanvas,smudgeSeed] if (createCanvas(48,32,1)!=1 || !smudgeSeed(9,8,80*16777217) ||
        !smudgeSeed(8,16,4294901760) || !smudgeSeed(9,16,80*16777217)) { [] return 520; }
    // Starting on empty pixels and crossing a translucent mark must not
    // erase or darken it. A wet brush must respect the locked alpha too.
    [paintDown,paintMove,paintUp,smudgeAt] if (paintDown(8,8,3,0,100,0) || !paintMove(9,8) ||
        !paintUp() || smudgeAt(9,8)!=80*16777217) { [] return 521; }
    [layerToggleLock,paintDown,paintMove,paintUp,smudgeAt,smudgeValid] if (!layerToggleLock(0) ||
        paintDown(8,16,3,0,100,0) || !paintMove(9,16) || !paintUp() ||
        smudgeAt(9,16)!=80*16842752 || smudgeAt(10,16) || !smudgeValid()) { [] return 522; }
    [layerToggleLock,smudgeSeed,paintDown,paintMove,paintUp,smudgeAt] if (!layerToggleLock(0) ||
        !smudgeSeed(8,24,4294901760) || paintDown(8,24,3,0,25,0) ||
        !paintMove(9,24) || !paintUp() || smudgeAt(9,24)!=64*16842752) { [] return 523; }
    [setSmudgeLoad,paintDown,paintUp,smudgeAt] if (!setSmudgeLoad(50) ||
        !paintDown(26,8,3,16711680,50,0) || !paintUp() || smudgeAt(26,8)!=64*16842752) { [] return 524; }
    [setSmudgeLoad,paintDown,paintMove,paintUp,smudgeAt,smudgeValid] if (!setSmudgeLoad(100) ||
        !paintDown(26,16,3,255,100,0) || !setSmudgeLoad(0) || !paintMove(36,16) ||
        !paintUp() || smudgeAt(36,16)!=4278190335 || !smudgeValid()) { [] return 525; }
    [] return 0;
}

unverified proc smudgeClipChecks() uses [createCanvas,smudgeSeed,selectBox,selectEllipse,paintDown,paintMove,paintUp,smudgeAt,setSmudgeLoad,deselect,smudgeDab,smudgeValid] {
    [createCanvas,smudgeSeed,selectBox] if (createCanvas(48,48,1)!=1 ||
        !smudgeSeed(7,16,4294901760) || !selectBox(8,8,24,24)) { [] return 526; }
    [paintDown,paintMove,paintUp,smudgeAt] if (paintDown(7,16,3,0,100,0) || paintMove(16,16) ||
        paintUp() || smudgeAt(8,16)) { [] return 527; }
    [smudgeSeed,selectEllipse,paintDown,paintMove,paintUp] if (!smudgeSeed(8,8,4278190335) ||
        !selectEllipse(8,8,24,24) || paintDown(8,8,4,0,100,0) || paintMove(16,16) || paintUp()) { [] return 528; }
    [setSmudgeLoad,paintDown,paintUp,smudgeAt] if (!setSmudgeLoad(100) || !paintDown(16,16,16,0,100,0) ||
        !paintUp() || smudgeAt(8,8)!=4278190335 || smudgeAt(7,16)!=4294901760 ||
        smudgeAt(16,16)!=4278190080 || smudgeAt(24,24) || !smudgeAt(8,16)) { [] return 529; }
    // Retracting the nib or leaving the layer detaches the corresponding
    // bristles. Re-expansion and reentry must never revive stale pigment.
    [deselect,setSmudgeLoad,smudgeSeed,paintDown,smudgeDab,paintUp] if (!deselect() ||
        !setSmudgeLoad(0) || !smudgeSeed(7,36,4294901760) || paintDown(4,36,5,0,100,0) ||
        smudgeDab(15,36,1) || smudgeDab(25,36,5) || paintUp()) { [] return 530; }
    [paintDown,smudgeDab,paintUp,smudgeValid] if (paintDown(7,36,4,0,100,0) ||
        smudgeDab(-8,36,4) || smudgeDab(25,36,4) || paintUp() || !smudgeValid()) { [] return 531; }
    [] return 0;
}

unverified proc smudgeMirrorChecks() uses [createCanvas,setBrushSymmetry,smudgeSeed,paintDown,paintMove,paintUp,smudgeAt,setSmudgeLoad,smudgeValid,paintUndo,paintRedo] {
    [createCanvas,setBrushSymmetry,smudgeSeed] if (createCanvas(65,65,1)!=1 || !setBrushSymmetry(3) ||
        !smudgeSeed(10,10,4294901760) || !smudgeSeed(54,10,4278190335) ||
        !smudgeSeed(10,54,4278255360) || !smudgeSeed(54,54,4294967295)) { [] return 532; }
    [paintDown,paintMove,paintUp,smudgeAt] if (paintDown(10,10,4,0,100,0) || !paintMove(11,10) ||
        !paintUp() || smudgeAt(11,10)!=4294901760 || smudgeAt(53,10)!=4278190335 ||
        smudgeAt(11,54)!=4278255360 || smudgeAt(53,54)!=4294967295) { [] return 533; }
    // Four identical overlapping footprints have the opacity of one.
    [setSmudgeLoad,paintDown,paintUp,smudgeAt,smudgeValid] if (!setSmudgeLoad(100) ||
        !paintDown(32,32,5,255,50,0) || !paintUp() || smudgeAt(32,32)!=128*16777217 ||
        !smudgeAt(31,31) || smudgeAt(31,31)!=smudgeAt(33,33) || !smudgeValid()) { [] return 534; }
    [createCanvas,paintDown,paintUp,smudgeValid] if (createCanvas(202,202,1)!=1 ||
        !paintDown(100,100,100,16711680,50,0) || !paintUp() || !smudgeValid()) { [] return 535; }
    [smudgeAt,paintUndo,paintRedo] if (smudgeAt(100,100)!=128*16842752 ||
        smudgeAt(101,101)!=smudgeAt(100,100) || !paintUndo() || smudgeAt(101,101) ||
        !paintRedo() || smudgeAt(101,101)!=128*16842752) { [] return 536; }
    [] return 0;
}

// Exercise all transfer strengths and all source alpha levels against
// the ordinary brush interpolation, including asymmetrical channels.
unverified proc smudgeMixChecks() uses [smudgeMix,brushMix] {
    [] var a = 0;
    [a] while (a<256) {
        [a] var red = a*16842752+a/2;
        [a] var cyan = (255-a)*16777473;
        [] var t = 0;
        [t] while (t<256) {
            [smudgeMix,red,cyan,t,brushMix] if (smudgeMix(red,cyan,t)!=brushMix(red,cyan,t)) { [] return 537; }
            [smudgeMix,a,t,brushMix] if (smudgeMix(4278190080+a*65537,4278255360,t)!=
                brushMix(4278190080+a*65537,4278255360,t)) { [] return 538; }
            [t] t = t+1;
        }
        [a] a = a+1;
    }
    [] return 0;
}

unverified proc checkSmudge() uses [setBrushStyle,setBrushSymmetry,setBrushSpacing,setPenPressure,setSmoothLevel,setSmudgeLoad,smudgeMotionChecks,smudgeAlphaChecks,smudgeClipChecks,smudgeMirrorChecks,smudgeMixChecks] {
    [setBrushStyle,setBrushSymmetry,setBrushSpacing,setPenPressure,setSmoothLevel,setSmudgeLoad] if (
        !setBrushStyle(6) || !setBrushSymmetry(0) || !setBrushSpacing(0) || !setPenPressure(256) ||
        !setSmoothLevel(0) || setSmudgeLoad(-1) || setSmudgeLoad(101) || !setSmudgeLoad(0)) { [] return 510; }
    [smudgeMotionChecks] var status = smudgeMotionChecks();
    [status] if (!status) { [smudgeAlphaChecks] status = smudgeAlphaChecks(); }
    [status] if (!status) { [smudgeClipChecks] status = smudgeClipChecks(); }
    [status] if (!status) { [smudgeMirrorChecks] status = smudgeMirrorChecks(); }
    [status] if (!status) { [smudgeMixChecks] status = smudgeMixChecks(); }
    [setBrushStyle] setBrushStyle(0);
    [setSmudgeLoad] setSmudgeLoad(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [status] return status;
}
