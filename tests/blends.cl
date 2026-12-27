// These samples cannot be represented as 8-bit channels. They exercise
// each 16-bit blend directly, including both branches of SVG soft light.
unverified proc checkBlend16() uses [over16] {
    [over16] if (over16(12345,54321,65535,65535,6,65535)!=41976 ||
        over16(12345,54321,65535,65535,7,65535)!=46201 ||
        over16(12345,54321,65535,65535,8,65535)!=47332 ||
        over16(11333,20081,65535,65535,9,65535)!=16340 ||
        over16(12345,54321,65535,65535,10,65535)!=1364 ||
        over16(12345,54321,65535,65535,11,65535)!=22960 ||
        over16(38272,40103,65535,65535,11,65535)!=40916 ||
        over16(11333,20081,65535,65535,11,65535)!=7704) { [] return 0; }
    [over16] return !over16(0,65535,65535,65535,9,65535) &&
        over16(65535,0,65535,65535,10,65535)==65535 &&
        over16(0,4231,0,5432,11,5432)==4231;
}

// Exhaust the 256 × 256 straight-channel pairs for each new mode.
// Promoting input channels by 257 must preserve the rounded preview.
unverified proc checkBlendRange(mode) uses [blendOverlap,over16] {
    [] var pair = 0;
    [pair] while (pair<65536) {
        [pair] var b = pair/256;
        [pair] var f = pair%256;
        [blendOverlap,b,f,mode] var small = blendOverlap(b,f,255,255,mode,25500);
        [over16,b,f,mode] var full = over16(b*257,f*257,65535,65535,mode,65535);
        [small,full] if (full<0 || full>65535 || small!=(full+128)/257) { [] return 0; }
        [pair] pair = pair+1;
    }
    [] return 1;
}

// Compare the native 16-bit composite with the 8-bit working preview.
// The mask covers part of the canvas and has its own half-alpha edge.
unverified proc checkBlendPreview(raw) uses [deepComposite,load32,state,docBytes] {
    [deepComposite,raw] if (!deepComposite(raw,0)) { [] return 0; }
    [docBytes] var bytes = docBytes();
    [] var i = 0;
    [i,bytes] while (i<bytes) {
        [load32,state,i] var pixel = load32(state[9],i);
        [load32,raw,i] var rg = load32(raw,2*i);
        [load32,raw,i] var ba = load32(raw,2*i+4);
        [ba] var alpha = ba/65536;
        [rg,ba,alpha] if (rg%65536>alpha || rg/65536>alpha || ba%65536>alpha) { [] return 0; }
        [rg,ba,alpha,pixel] if ((rg%65536+128)/257!=pixel/65536%256 ||
            (rg/65536+128)/257!=pixel/256%256 || (ba%65536+128)/257!=pixel%256 ||
            (alpha+128)/257!=pixel/16777216) { [] return 0; }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc checkBlends(url) uses [checkBlend16,checkBlendRange,createCanvas,vectorReset,leaveVectorMode,bucket,selectBox,layerAdd,layerSetOpacity,layerToggle,layerSelect,bindMask,classOf,msg,msg1,docBytes,layerSetMode,checkBlendPreview,saveORA,loadORA,saveKRA,loadKRA,layerMode,layerMask] {
    [checkBlend16] if (!checkBlend16()) { [] return 171; }
    [vectorReset] vectorReset();
    [leaveVectorMode] leaveVectorMode();
    [createCanvas,bucket,layerAdd,layerSetOpacity,selectBox,layerToggle,layerSelect,bindMask] if (
        createCanvas(11,7,1)!=1 || !bucket(0,0,4227264,50) || !layerAdd() ||
        !bucket(0,0,12615744,50) || !layerSetOpacity(75) || !layerAdd() ||
        !selectBox(0,0,4,6) || !bucket(0,0,0,100) || !selectBox(5,0,8,6) ||
        !bucket(5,0,0,50) || !layerToggle(2) || !layerSelect(1) || !bindMask(2)) { [] return 172; }
    [msg,msg1,classOf,docBytes] var raw = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),"mutableBytes");
    [raw] if (!raw) { [] return 173; }
    [] var mode = 6;
    [mode] while (mode<=11) {
        [checkBlendRange,mode] if (!checkBlendRange(mode)) { [] return 177; }
        [layerSetMode,mode,checkBlendPreview,raw] if (!layerSetMode(mode) || !checkBlendPreview(raw)) { [] return 174; }
        [saveORA,loadORA,url,layerMode,mode,layerMask,checkBlendPreview,raw] if (!saveORA(url) || !loadORA(url) ||
            layerMode(1)!=mode || layerMask(1)!=3 || !checkBlendPreview(raw)) { [] return 175; }
        [saveKRA,loadKRA,url,layerMode,mode,layerMask,checkBlendPreview,raw] if (!saveKRA(url) || !loadKRA(url) ||
            layerMode(1)!=mode || layerMask(1)!=3 || !checkBlendPreview(raw)) { [] return 176; }
        [mode] mode = mode+1;
    }
    [] return 0;
}

// Force a fresh composition, deliberately bypassing the visibility cache.
// Compare every byte, including the edge tiles of an odd-sized canvas.
unverified proc verifyRepaint(data) uses [copyMem,paper,docBytes,docTiles,layerTile,abiCall,symbol] {
    [copyMem,data,paper,docBytes] copyMem(data,paper[0],docBytes());
    [] var tile = 0;
    [tile,docTiles] while (tile<docTiles()) {
        [layerTile,tile] layerTile(tile);
        [tile] tile = tile+1;
    }
    [abiCall,symbol,data,paper,docBytes] return !abiCall(symbol("memcmp"),data,paper[0],docBytes(),0,0,0,0);
}

unverified proc checkVisibilityCache() uses [createCanvas,afterOpen,bucket,layerAdd,layerSetMode,layerToggle,bindMask,layerSelect,paintUndo,paintRedo,paintSaved,paintDirty,verifyRepaint,msg,msg1,classOf,docBytes,alternate,revision,shapeDraw,layerSetOpacity,togglePaper,layerShift] {
    [createCanvas] if (createCanvas(257,129,1)!=1) { [] return 181; }
    [afterOpen] afterOpen(9,900,580);
    [msg,msg1,classOf,docBytes] var scratch = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()),"mutableBytes");
    [scratch,bucket,layerAdd,layerSetMode,layerToggle,layerSelect,bindMask,paintSaved] if (!scratch ||
        !bucket(0,0,16560220,65) || !layerAdd() || !bucket(0,0,4423368,80) || !layerSetMode(11) ||
        !layerAdd() || !bucket(0,0,0,80) || !layerToggle(2) || !layerSelect(1) || !bindMask(2) ||
        !paintSaved()) { [] return 182; }
    [layerToggle,verifyRepaint,scratch,alternate,revision] if (!layerToggle(1) || !verifyRepaint(scratch) ||
        !alternate[3] || alternate[1]!=revision[0] || !layerToggle(1) || !verifyRepaint(scratch)) { [] return 183; }
    [paintUndo,paintRedo,verifyRepaint,scratch,paintDirty] if (!paintUndo() || !verifyRepaint(scratch) ||
        !paintUndo() || paintDirty() || !verifyRepaint(scratch) || !paintRedo() || !verifyRepaint(scratch) ||
        !paintRedo() || !verifyRepaint(scratch)) { [] return 184; }
    [layerSelect,shapeDraw,layerToggle,verifyRepaint,scratch] if (!layerSelect(2) || !layerToggle(2) ||
        !shapeDraw(8,24,10,199,106,0,255,100) || !layerToggle(2) || !verifyRepaint(scratch)) { [] return 185; }
    [layerSelect,layerToggle,verifyRepaint,scratch,layerSetOpacity,togglePaper,layerShift] if (!layerSelect(1) ||
        !layerToggle(1) || !layerSetOpacity(33) || !layerToggle(1) || !verifyRepaint(scratch) ||
        !togglePaper() || !layerToggle(1) || !verifyRepaint(scratch) || !layerShift(-1) ||
        !layerToggle(0) || !verifyRepaint(scratch)) { [] return 186; }
    [] var i = 0;
    [i] while (i<12) {
        [paintUndo,verifyRepaint,scratch] if (!paintUndo() || !verifyRepaint(scratch)) { [] return 187; }
        [i] i = i+1;
    }
    [i] while (i>0) {
        [paintRedo,verifyRepaint,scratch] if (!paintRedo() || !verifyRepaint(scratch)) { [] return 188; }
        [i] i = i-1;
    }
    [] return 0;
}
