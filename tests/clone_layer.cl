unverified proc cloneAt(x,y) uses [load32,paper,docWidth] {
    [load32,paper,y,docWidth,x] return load32(paper[0],4*(y*docWidth()+x));
}
unverified proc testCloneUpdates() uses [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,cloneLayerCount,tileCount,cloneLayerSource,cloneAt,editablePlane,layerPointer,layerSelect,paintUndo,paintRedo] {
    [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd] if (!createCanvas(197,97,1) || !setBrushStyle(0) || !paintDown(5,5,1,16711680,100,0) ||
        !paintUp() || !cloneLayerAdd(0,80,60,0)) { [] return 11; }
    [cloneLayerCount,tileCount,cloneLayerSource,cloneAt] if (cloneLayerCount()!=1 || tileCount()!=1 || cloneLayerSource(1)!=0 || cloneAt(85,65)!=4294901760) { [] return 12; }
    [paintDown,editablePlane,layerPointer] if (paintDown(1,1,2,0,100,0) || editablePlane()>=0 || layerPointer(1)) { [] return 13; }
    [layerSelect,paintDown,cloneAt,paintUp,paintUndo,paintRedo,tileCount] if (!layerSelect(0) || !paintDown(30,10,1,255,100,0) || cloneAt(110,70)!=4278190335 ||
        !paintUp() || cloneAt(110,70)!=4278190335 || !paintUndo() || cloneAt(110,70) ||
        !paintRedo() || cloneAt(110,70)!=4278190335 || tileCount()!=1) { [] return 14; }
    [] return 0;
}

unverified proc testCloneLinks() uses [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,layerSlot,cloneLayerUID,revision,cloneLayerSource,cloneAt,cloneLayerSet,cloneLayerCount,putRecordWord,cloneLayerPack,cloneLayerPixel,cloneLayerAssign,layerSelect,layerShift,layerReserve,layerDelete,layerAdd,paintUndo,paintRedo,layerDuplicate,layerFlatten] {
    [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd] if (!createCanvas(197,97,1) || !setBrushStyle(0) || !paintDown(4,7,1,16711680,100,0) ||
        !paintUp() || !cloneLayerAdd(0,80,0,0) || !cloneLayerAdd(1,50,0,0)) { [] return 21; }
    [layerSlot] var base = layerSlot(0);
    [layerSlot] var a = layerSlot(1);
    [layerSlot] var b = layerSlot(2);
    [cloneLayerUID,base] var id = cloneLayerUID(base);
    [revision] var ver = revision[0];
    [id,cloneLayerSource,cloneAt,cloneLayerSet,cloneLayerAdd,revision,ver,cloneLayerCount] if (!id || cloneLayerSource(2)!=1 || cloneAt(134,7)!=4294901760 ||
        cloneLayerSet(1,1,80,0,0) || cloneLayerSet(1,2,80,0,0) || cloneLayerSet(2,1,3,5,1) ||
        cloneLayerSet(1,0,15361,0,0) || cloneLayerSet(2,3,20,0,0) || cloneLayerSet(1,0,80,0,0) ||
        cloneLayerAdd(7,0,0,0) || revision[0]!=ver || cloneLayerCount()!=2) { [] return 22; }
    // Deliberately stage a cycle behind the validation API. Reads must
    // terminate, even when both keys and their expected IDs match.
    [putRecordWord,a,b] putRecordWord(224*a+221,b+1);
    [putRecordWord,a,cloneLayerUID,b] putRecordWord(224*a+222,cloneLayerUID(b));
    [putRecordWord,a,cloneLayerPack] putRecordWord(224*a+223,cloneLayerPack(-50,0,0));
    [cloneLayerPixel,b] if (cloneLayerPixel(b,4*(197*7+134))) { [] return 23; }
    [cloneLayerAssign,a,base,cloneLayerPack] cloneLayerAssign(a,base,cloneLayerPack(80,0,0));
    [layerSelect,layerShift,layerSlot,base,cloneLayerSource,layerReserve,cloneLayerUID,id,cloneAt] if (!layerSelect(0) || !layerShift(1) || layerSlot(1)!=base || cloneLayerSource(0)!=1 ||
        cloneLayerSource(2)!=0 || !layerReserve(37) || cloneLayerUID(base)!=id || cloneAt(134,7)!=4294901760) { [] return 24; }
    [layerDelete,cloneLayerSource,cloneAt,layerAdd,layerSlot,base,cloneLayerUID,paintDown,paintUp] if (!layerDelete() || cloneLayerSource(0)!= -1 || cloneLayerSource(1)!=0 ||
        cloneAt(84,7) || cloneAt(134,7) || !layerAdd() || layerSlot(2)!=base || cloneLayerUID(base) ||
        !paintDown(4,7,1,255,100,0) || !paintUp() || cloneAt(84,7) || cloneAt(134,7)) { [] return 25; }
    [paintUndo,cloneLayerSource,cloneLayerUID,base,id,cloneAt,paintRedo] if (!paintUndo() || !paintUndo() || !paintUndo() || cloneLayerSource(0)!=1 ||
        cloneLayerSource(2)!=0 || cloneLayerUID(base)!=id || cloneAt(134,7)!=4294901760 ||
        !paintRedo() || cloneAt(134,7) || !paintUndo() || cloneAt(134,7)!=4294901760) { [] return 26; }
    [layerSelect,layerDuplicate,cloneLayerCount,cloneLayerSource,cloneLayerUID,layerSlot,a,cloneLayerSet,cloneAt,layerDelete,paintUndo,paintRedo] if (!layerSelect(0) || !layerDuplicate() || cloneLayerCount()!=3 || cloneLayerSource(1)!=2 ||
        cloneLayerUID(layerSlot(1))==cloneLayerUID(a) || !cloneLayerSet(1,2,42,18,0) ||
        cloneAt(46,25)!=4294901760 || !layerDelete() || cloneLayerCount()!=2 || cloneAt(46,25) ||
        !paintUndo() || cloneAt(46,25)!=4294901760 || !paintRedo()) { [] return 27; }
    [layerFlatten,cloneLayerCount,cloneAt,paintUndo] if (!layerFlatten() || cloneLayerCount() || cloneAt(134,7)!=4294901760 ||
        !paintUndo() || cloneLayerCount()!=2 || cloneAt(134,7)!=4294901760) { [] return 28; }
    [] return 0;
}

unverified proc testCloneBaking() uses [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,layerSelect,revision,tileFailAfter,cloneAt,cloneLayerBake,cloneLayerCount,cloneLayerSource,cloneLayerKind,layerSlot,tileCount,paintClear,paintUndo,paintRedo] {
    [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,layerSelect] if (!createCanvas(197,97,1) || !setBrushStyle(0) || !paintDown(4,7,1,16711680,100,0) ||
        !paintUp() || !cloneLayerAdd(0,80,0,0) || !cloneLayerAdd(1,50,0,0) || !layerSelect(0)) { [] return 31; }
    [revision] var ver = revision[0];
    [tileFailAfter] tileFailAfter(0);
    [paintDown,cloneAt,paintUp,revision,ver] if (!paintDown(20,19,1,255,100,0) || cloneAt(150,19)!=4278190335 || paintUp() ||
        cloneAt(150,19) || cloneAt(100,19) || cloneAt(20,19) || revision[0]!=ver) { [] return 32; }
    [tileFailAfter] tileFailAfter(0);
    [cloneLayerBake,cloneLayerCount,cloneLayerSource,cloneAt,revision,ver] if (cloneLayerBake(1) || cloneLayerCount()!=2 || cloneLayerSource(2)!=1 ||
        cloneAt(134,7)!=4294901760 || revision[0]!=ver) { [] return 33; }
    [cloneLayerBake,cloneLayerCount,cloneLayerKind,layerSlot,cloneLayerSource,tileCount,paintClear,cloneAt] if (!cloneLayerBake(1) || cloneLayerCount()!=1 || cloneLayerKind(layerSlot(1)) ||
        cloneLayerSource(2)!=1 || tileCount()!=2 || !paintClear() || cloneAt(4,7) ||
        cloneAt(84,7)!=4294901760 || cloneAt(134,7)!=4294901760) { [] return 34; }
    [paintUndo,cloneLayerSource,cloneLayerCount,tileCount,paintRedo] if (!paintUndo() || !paintUndo() || cloneLayerSource(1)!=0 || cloneLayerSource(2)!=1 ||
        cloneLayerCount()!=2 || tileCount()!=1 || !paintRedo() || cloneLayerCount()!=1) { [] return 35; }
    [layerSelect,paintDown,paintUp,cloneAt] if (!layerSelect(1) || !paintDown(92,20,1,255,100,0) || !paintUp() ||
        cloneAt(142,20)!=4278190335 || cloneAt(12,20)) { [] return 36; }
    [] return 0;
}

unverified proc testCloneMasks() uses [createCanvas,outputTintSeed,outputTintTransform,layerSlot,layerToggle,cloneLayerAdd,cloneAt,tileCount,cloneLayerSet,paintUndo,matteFixture,ns,folderCreate,outputTintSample,animationFrame,msg,msg1,classOf,docBytes,deepComposite,load32,layerRead,matteAction] {
    [createCanvas,outputTintSeed,outputTintTransform,layerSlot,layerToggle,cloneLayerAdd] if (!createCanvas(160,64,1) || !outputTintSeed(4294901760,1) ||
        !outputTintTransform(layerSlot(0),0) || !layerToggle(0) || !cloneLayerAdd(0,-60,-30,1)) { [] return 41; }
    [layerSlot] var p = layerSlot(1);
    [] var pos = 4*(160*20+44);
    [cloneAt,tileCount,cloneLayerSet,paintUndo] if (cloneAt(44,20)!=4294901760 || cloneAt(5,5) || tileCount() ||
        !cloneLayerSet(1,0,-60,-30,0) || cloneAt(44,20) || !paintUndo()) { [] return 42; }
    [cloneAt,matteFixture,p,ns,folderCreate,outputTintSample,animationFrame,pos] if (cloneAt(44,20)!=4294901760 || !matteFixture(p,128,ns("Own coverage")) ||
        cloneAt(44,20)!=128*16842752 || !folderCreate() || !matteFixture(-1,128,ns("Group coverage")) ||
        cloneAt(44,20)!=64*16842752 || outputTintSample(animationFrame(1),pos)!=64*16842752) { [] return 43; }
    [outputTintTransform,p,cloneAt,outputTintSample,animationFrame] if (!outputTintTransform(p,0) || cloneAt(44,20) || cloneAt(124,60)!=64*16842752 ||
        outputTintSample(animationFrame(1),4*(160*60+124))!=64*16842752) { [] return 44; }
    [msg,msg1,classOf,docBytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes()),"mutableBytes");
    [] var pos16 = 8*(160*60+124);
    [out,deepComposite,load32,pos16,outputTintSample,layerRead,pos] if (!out || !deepComposite(out,0) || load32(out,pos16)!=16513 ||
        load32(out,pos16+4)!=16513*65536 || outputTintSample(layerRead(1),pos)!=4294901760) { [] return 46; }
    [matteAction,layerSlot,cloneAt,paintUndo,tileCount] if (!matteAction(layerSlot(0),0,4,0) || cloneAt(124,60) || !paintUndo() ||
        cloneAt(124,60)!=64*16842752 || tileCount()) { [] return 45; }
    [] return 0;
}

unverified proc testCloneNative() uses [createCanvas,msg1,classOf,docBytes,msg,store32,deepBind,layerSlot,layerToggle,cloneLayerAdd,deepComposite,load32,abiCall,symbol,folderCreate,cloneLayerSet,matteFixture,ns,outputTintTransform] {
    [createCanvas] if (!createCanvas(160,64,1)) { [] return 51; }
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes());
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf,docBytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes()),"mutableBytes");
    [raw,out] if (!raw || !out) { [] return 52; }
    [] var src = 8*(160*5+5);
    [] var pos = 8*(160*45+85);
    [store32,raw,src] store32(raw,src,1+5*65536);
    [store32,raw,src] store32(raw,src+4,9+17*65536);
    [store32,raw,src] store32(raw,src+8,12345+23456*65536);
    [store32,raw,src] store32(raw,src+12,34567+45678*65536);
    [deepBind,data,layerSlot,layerToggle,cloneLayerAdd,deepComposite,out,load32,src,abiCall,symbol,raw,pos] if (!deepBind(data,layerSlot(0),100,100,100) || !layerToggle(0) || !cloneLayerAdd(0,80,40,0) ||
        !deepComposite(out,0) || load32(out,src+4) || abiCall(symbol("memcmp"),raw+src,out+pos,16,0,0,0,0)) { [] return 53; }
    [folderCreate,cloneLayerSet,matteFixture,layerSlot,ns,outputTintTransform,deepComposite,out,load32,src,abiCall,symbol,raw,pos] if (!folderCreate() || !cloneLayerSet(1,0,0,0,1) ||
        !matteFixture(layerSlot(1),255,ns("Local coverage")) || !outputTintTransform(layerSlot(1),0) ||
        !deepComposite(out,0) || load32(out,src+4) || abiCall(symbol("memcmp"),raw+src,out+pos,16,0,0,0,0)) { [] return 54; }
    [matteFixture,layerSlot,ns,deepComposite,out,load32,pos] if (!matteFixture(layerSlot(0),128,ns("Inherited coverage")) || !deepComposite(out,0) ||
        load32(out,pos)!=1+3*65536 || load32(out,pos+4)!=5+9*65536) { [] return 55; }
    [] return 0;
}

unverified proc testCloneHistory() uses [createCanvas,setBrushStyle,historyConfigure,paintDown,paintUp,historyBytes,symbol,abiCall,cloneLayerAdd,tileCount,tileHistoryCount,cloneLayerCount,cloneAt,layerSelect,put,num,paintUndo,paintRedo] {
    [createCanvas,setBrushStyle,historyConfigure,paintDown,paintUp] if (!createCanvas(800,600,1) || !setBrushStyle(0) || !historyConfigure(100,480) ||
        !paintDown(30,30,2,16711680,100,0) || !paintUp()) { [] return 61; }
    [historyBytes] var bytes = historyBytes();
    [symbol] var now = symbol("clock_gettime_nsec_np");
    [abiCall,now] var start = abiCall(now,6,0,0,0,0,0,0);
    [] var i = 0;
    [i] while (i<8) {
        [cloneLayerAdd,i] if (!cloneLayerAdd(0,77+i*80,33+i*70,0)) { [] return 62; }
        [i] i = i+1;
    }
    [abiCall,now] var built = abiCall(now,6,0,0,0,0,0,0);
    [tileCount,tileHistoryCount,cloneLayerCount,cloneAt,layerSelect] if (tileCount()!=1 || tileHistoryCount()!=0 || cloneLayerCount()!=8 ||
        cloneAt(667,553)!=4294901760 || !layerSelect(0)) { [] return 63; }
    [put] put("800x600, 8 shifted clones, initial tiles and history growth ");
    [num,tileCount] num(tileCount()); [put] put(" / "); [num,historyBytes,bytes] num(historyBytes()-bytes); [put] put(" B, build ");
    [num,built,start] num((built-start)/1000); [put] put(" us\n");
    [historyBytes] var records = historyBytes();
    [] i = 0;
    [i] while (i<20) {
        [paintDown,i,paintUp] if (!paintDown(30,30,2,i%2 ? 16711680 : 255,100,0) || !paintUp()) { [] return 64; }
        [i] i = i+1;
    }
    [abiCall,now] var end = abiCall(now,6,0,0,0,0,0,0);
    [tileHistoryCount,tileCount,cloneAt] if (tileHistoryCount()!=20 || tileCount()!=1 || cloneAt(667,553)!=4294901760) { [] return 65; }
    [put] put("20 strokes, additional history bytes "); [num,historyBytes,records] num(historyBytes()-records);
    [put] put(", mean "); [num,end,built] num((end-built)/20000); [put] put(" us\n");
    [i] while (i) {
        [paintUndo,cloneAt,i] if (!paintUndo() || cloneAt(667,553)!=(i%2 ? 4294901760 : 4278190335)) { [] return 66; }
        [i] i = i-1;
    }
    [paintRedo,paintDown,paintUp,cloneAt] if (!paintRedo() || !paintDown(26,31,1,65280,100,0) || !paintUp() || paintRedo() ||
        cloneAt(663,554)!=4278255360) { [] return 67; }
    [] return 0;
}

unverified proc testCloneDirty() uses [createCanvas,setBrushStyle,cloneLayerAdd,layerSelect,paintDown,paintMove,paintUp,matteLiveParity,paintUndo,paintRedo,matteFixture,layerSlot,ns,matteAction] {
    [createCanvas,setBrushStyle,cloneLayerAdd,layerSelect] if (!createCanvas(197,97,1) || !setBrushStyle(0) ||
        !cloneLayerAdd(0,63,-7,0) || !cloneLayerAdd(1,-80,44,0) ||
        !cloneLayerAdd(0,-45,-8,1) || !layerSelect(0)) { [] return 71; }
    [] var i = 0;
    [i] while (i<7) {
        [paintDown,i,paintMove,paintUp,matteLiveParity,paintUndo,paintRedo] if (!paintDown(5+i*22,17+i*6,4,1234567*(i+1),81,0) ||
            !paintMove(69+i*20,39+i*7) || !paintUp() || !matteLiveParity() ||
            !paintUndo() || !matteLiveParity() || !paintRedo() || !matteLiveParity()) { [i] return 72+i; }
        [i] i = i+1;
    }
    [layerSelect,matteFixture,layerSlot,ns,matteAction,paintDown,paintUp,matteLiveParity,paintUndo] if (!layerSelect(1) || !matteFixture(layerSlot(1),255,ns("Local")) ||
        !matteAction(layerSlot(1),0,10,0) || !paintDown(68,10,3,0,100,0) ||
        !paintUp() || !matteLiveParity() || !paintUndo() || !matteLiveParity()) { [] return 79; }
    [] return 0;
}

// Mirror a file refresh or fill edit with a real immutable pool node.
// The file is never opened. The two numeric payload fields deliberately
// look like offsets so clone accessors must validate the kind first.
unverified proc cloneTestSource(p,kind,color) uses [msg,msg1,classOf,docBytes,store32,docWidth,memAlloc,store64,ns,sourceNew,load64,memFree,editBegin,sourceRegister,putRecordWord,cloneLayerPack,generatedCommitPixels] {
    [msg,msg1,classOf,docBytes] var pixels = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()),"mutableBytes");
    [pixels] if (!pixels) { [] return 0; }
    [store32,pixels,docWidth,color] store32(pixels,4*(docWidth()*7+5),color);
    [memAlloc] var spec = memAlloc(208);
    [spec] if (!spec) { [] return 0; }
    [kind] if (kind==2) { [store64,spec,msg,ns] store64(spec,msg(ns("Local test image"),"retain")); }
    [sourceNew,kind,spec] var node = sourceNew(kind,spec);
    [node] if (!node) {
        [kind] if (kind==2) { [msg,load64,spec] msg(load64(spec),"release"); }
        [memFree,spec] memFree(spec);
        [] return 0;
    }
    [editBegin,p] editBegin(p);
    [sourceRegister,node] sourceRegister(node);
    [putRecordWord,p,kind] putRecordWord(224*p+220,kind);
    [putRecordWord,p,node] putRecordWord(224*p+221,node);
    [putRecordWord,p,color] putRecordWord(224*p+222,color);
    [putRecordWord,p,cloneLayerPack] putRecordWord(224*p+223,cloneLayerPack(39,30,0));
    [generatedCommitPixels,p,pixels] return generatedCommitPixels(p,pixels);
}
unverified proc cloneTestReadOnly(index) uses [layerSlot,revision,layerActive,generatedKind,layerRead,paintDown,editablePlane,layerPointer,clipSource,bucket,paintClear,layerImport,blankPlanes,tintEditable,layerToggleLock,warpBegin,shapeDraw,filterLayer,affineLayer,gradient,moveLayer,flipLayer,rotateLayer,opacityBake,adjustUpdate] {
    [layerSlot,index] var p = layerSlot(index);
    [revision] var version = revision[0];
    [p,layerActive,index,generatedKind,layerRead] if (p<0 || layerActive()!=index || !generatedKind(p) || !layerRead(index)) { [] return 0; }
    [paintDown,editablePlane,layerPointer,index,clipSource,p,bucket,paintClear,layerImport,blankPlanes,tintEditable,layerToggleLock,warpBegin,revision,version,shapeDraw,filterLayer,affineLayer,gradient,moveLayer,flipLayer,rotateLayer,opacityBake,adjustUpdate] return !paintDown(5,7,2,255,100,0) && editablePlane()<0 && !layerPointer(index) &&
        clipSource(1)<0 && clipSource(0)==p && !bucket(5,7,255,100) && !paintClear() &&
        !layerImport(blankPlanes[0]) && !tintEditable(p) && !layerToggleLock(index) &&
        !warpBegin() && !shapeDraw(8,1,1,14,14,2,0,100) && !filterLayer(2) &&
        !affineLayer(80,80,30,1) && !gradient(2,3,12,14,255,0,100) &&
        !moveLayer(1,2) && !flipLayer(1) && !rotateLayer(1) && !opacityBake(p) &&
        !adjustUpdate(2,0,0,0) && revision[0]==version;
}
unverified proc testCloneGenerated(kind) uses [createCanvas,sourcePool,layerSlot,cloneTestSource,cloneTestReadOnly,cloneAt,cloneLayerCount,cloneLayerTarget,cloneLayerOffset,cloneLayerUID,sourceSpec,layerDuplicate,layerCount,generatedKind,recordWord,cloneLayerPack,layerMergeDown,cloneLayerAdd,cloneLayerSource,layerSelect,paintUndo,paintRedo,tileFailAfter,layerDelete,historyConfigure,layerAdd,paintDown,paintUp] {
    [createCanvas,sourcePool] if (!createCanvas(197,97,1) || sourcePool[1]) { [] return 81; }
    [layerSlot] var p = layerSlot(0);
    [] var red = 4294901760;
    [] var blue = 4278190335;
    [cloneTestSource,p,kind,red,cloneTestReadOnly,cloneAt,cloneLayerCount,cloneLayerTarget,cloneLayerOffset] if (!cloneTestSource(p,kind,red) || !cloneTestReadOnly(0) || cloneAt(5,7)!=red ||
        cloneLayerCount() || cloneLayerTarget(p)!= -1 || cloneLayerOffset(p)) { [] return 82; }
    [cloneLayerUID,p] var originalId = cloneLayerUID(p);
    [sourceSpec,p,kind] var desc = sourceSpec(p,kind);
    [desc,originalId,layerDuplicate,layerCount] if (!desc || !originalId || !layerDuplicate() || layerCount()!=2) { [] return 83; }
    [layerSlot] var q = layerSlot(1);
    [generatedKind,q,kind,cloneLayerUID,originalId,sourceSpec,desc,sourcePool,recordWord,red,cloneLayerPack,layerMergeDown] if (generatedKind(q)!=kind || cloneLayerUID(q)==originalId || !cloneLayerUID(q) ||
        sourceSpec(q,kind)!=desc || sourcePool[1]!=1 || recordWord(224*q+222)!=red ||
        recordWord(224*q+223)!=cloneLayerPack(39,30,0) || layerMergeDown()) { [] return 84; }
    [cloneLayerAdd,cloneTestReadOnly,cloneLayerCount,cloneLayerSource,cloneAt,red,layerSelect,cloneTestSource,p,kind,blue,cloneLayerUID,originalId,sourceSpec,q,desc,sourcePool] if (!cloneLayerAdd(0,79,43,1) || !cloneTestReadOnly(2) || cloneLayerCount()!=1 ||
        cloneLayerSource(2)!=0 || cloneAt(84,50)!=red || !layerSelect(0) ||
        !cloneTestSource(p,kind,blue) || cloneLayerUID(p)!=originalId || cloneAt(84,50)!=blue ||
        cloneAt(5,7)!=red || sourceSpec(q,kind)!=desc || sourcePool[1]!=2) { [] return 85; }
    [paintUndo,cloneAt,red,sourceSpec,p,kind,desc,paintRedo,blue,q] if (!paintUndo() || cloneAt(84,50)!=red || sourceSpec(p,kind)!=desc ||
        !paintRedo() || cloneAt(84,50)!=blue || sourceSpec(q,kind)!=desc) { [] return 86; }
    [sourceSpec,p,kind] var current = sourceSpec(p,kind);
    [tileFailAfter] tileFailAfter(0);
    [cloneTestSource,p,kind,red,sourceSpec,current,cloneAt,blue,cloneLayerUID,originalId,sourcePool] if (cloneTestSource(p,kind,red) || sourceSpec(p,kind)!=current || cloneAt(84,50)!=blue ||
        cloneLayerUID(p)!=originalId || sourcePool[1]!=2) { [] return 87; }
    [layerDelete,generatedKind,p,cloneLayerUID,cloneLayerSource,cloneAt,cloneLayerCount,sourceSpec,q,kind,desc,paintUndo,blue,paintRedo] if (!layerDelete() || generatedKind(p) || cloneLayerUID(p) || cloneLayerSource(1)!= -1 ||
        cloneAt(84,50) || cloneLayerCount()!=1 || sourceSpec(q,kind)!=desc ||
        !paintUndo() || cloneAt(84,50)!=blue || !paintRedo() || cloneAt(84,50)) { [] return 88; }
    [historyConfigure,layerAdd,sourcePool,layerSlot,p,generatedKind,cloneLayerUID,paintDown,paintUp,cloneAt] if (!historyConfigure(1,480) || !layerAdd() || sourcePool[1]!=1 || layerSlot(1)!=p ||
        generatedKind(p) || cloneLayerUID(p) || !paintDown(5,7,1,255,100,0) || !paintUp() ||
        cloneAt(84,50) || !historyConfigure(100,480)) { [] return 89; }
    [] return 0;
}

// Use a private board. A cut or paste onto the linked source must fail
// without changing the clipboard or painting into its empty directory.
unverified proc testCloneClipboard() uses [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,selectBox,msg,classOf,clipCopy,revision,clipLocal,load32,clearSelected,clipPaste,tileCount,cloneAt] {
    [createCanvas,setBrushStyle,paintDown,paintUp,cloneLayerAdd,selectBox] if (!createCanvas(197,97,1) || !setBrushStyle(0) ||
        !paintDown(4,7,2,16711680,100,0) || !paintUp() ||
        !cloneLayerAdd(0,91,36,0) || !selectBox(93,41,97,45)) { [] return 91; }
    [msg,classOf] var board = msg(classOf("NSPasteboard"),"pasteboardWithUniqueName");
    [board] if (!board) { [] return 92; }
    [clipCopy,board] var ok = clipCopy(board,0);
    [msg,board] var serial = msg(board,"changeCount");
    [revision] var stamp = revision[0];
    [ok,clipLocal,load32,clipCopy,board,clearSelected,clipPaste,msg,serial,revision,stamp,tileCount,cloneAt] ok = ok && clipLocal[0] && clipLocal[3]==5 && clipLocal[4]==5 &&
        load32(clipLocal[0],4*(5*2+2))==4294901760 && !clipCopy(board,1) &&
        !clearSelected() && !clipPaste(board,0) && msg(board,"changeCount")==serial &&
        revision[0]==stamp && tileCount()==1 && cloneAt(95,43)==4294901760;
    [msg,board] msg(board,"releaseGlobally");
    [ok] if (!ok) { [] return 93; }
    [] return 0;
}


// Both the fill seed and a decoded file are anchored on the original
// 96 by 72 grid. Feed them exactly the same sequence of canvas edits.
unverified proc cloneCanvasPath(link) uses [canvasTransform,cloneLayerOffset,cloneLayerPack,canvasChange,selectBox,cropCanvas,docWidth,docHeight] {
    [canvasTransform,cloneLayerOffset,link,cloneLayerPack] if (!canvasTransform(3) || cloneLayerOffset(link)!=cloneLayerPack(-2,6,1) ||
        !canvasTransform(4) || cloneLayerOffset(link)!=cloneLayerPack(6,2,1) ||
        !canvasTransform(5) || cloneLayerOffset(link)!=cloneLayerPack(-6,-2,1) ||
        !canvasTransform(6) || cloneLayerOffset(link)!=cloneLayerPack(6,-2,1) ||
        !canvasTransform(7) || cloneLayerOffset(link)!=cloneLayerPack(6,2,1)) { [] return 101; }
    [canvasChange,selectBox,cropCanvas,docWidth,docHeight,cloneLayerOffset,link,cloneLayerPack] if (!canvasChange(100,80,0,8194*16384+8196) || !canvasChange(100,80,0,8194*16384+8191) ||
        !selectBox(3,5,88,73) || !cropCanvas() || docWidth()!=86 || docHeight()!=69 ||
        cloneLayerOffset(link)!=cloneLayerPack(6,2,1)) { [] return 102; }
    [canvasChange,cloneLayerOffset,link,cloneLayerPack] if (!canvasChange(129,138,1,0) || cloneLayerOffset(link)!=cloneLayerPack(9,4,1) ||
        !canvasChange(113,94,2,0) || cloneLayerOffset(link)!=cloneLayerPack(8,3,1)) { [] return 103; }
    [] return 0;
}
unverified proc cloneCanvasCheck(kind,url,spec) uses [createCanvas,sourceFill,sourceReplace,layerSlot,layerDuplicate,cloneLayerAdd,layerSelect,matteFixture,ns,folderCreate,cloneLayerUID,revision,sourceNodeAt,tileFailAfter,canvasTransform,canvasBook,docWidth,cloneLayerOffset,cloneLayerPack,cloneCanvasPath,sourceGeoBytes,sourceOriginalWidth,sourceOriginalHeight,sourceGeoValid,sourceGeoData,matteLiveParity,msg2,classOf,layerRead,docBytes,paper,sourceReload,abiCall,symbol,msg,paintUndo,paintRedo,fillColor,docHeight] {
    [createCanvas] if (!createCanvas(96,72,1)) { [] return 104; }
    [kind,sourceFill,spec,sourceReplace,url] var initStatus = kind==3 ? sourceFill(-1,spec) : sourceReplace(-1,url);
    [initStatus] if (initStatus!=1) { [] return 105; }
    [layerSlot] var p = layerSlot(1);
    [layerDuplicate,cloneLayerAdd,layerSelect,matteFixture,p,ns,folderCreate] if (!layerDuplicate() || !cloneLayerAdd(1,6,2,1) || !layerSelect(1) ||
        !matteFixture(p,128,ns("Source mask")) || !folderCreate() ||
        !matteFixture(-1,128,ns("Group mask"))) { [] return 106; }
    [layerSlot] var other = layerSlot(2);
    [layerSlot] var link = layerSlot(3);
    [cloneLayerUID,p] var uid = cloneLayerUID(p);
    [revision] var stamp = revision[0];
    [sourceNodeAt,p] var initial = sourceNodeAt(p);
    [tileFailAfter] tileFailAfter(0);
    [canvasTransform,canvasBook,sourceNodeAt,p,initial,revision,stamp,docWidth,cloneLayerOffset,link,cloneLayerPack] if (canvasTransform(3) || canvasBook[100] || sourceNodeAt(p)!=initial || revision[0]!=stamp ||
        docWidth()!=96 || cloneLayerOffset(link)!=cloneLayerPack(6,2,1)) { [] return 107; }
    [cloneCanvasPath,link] var result = cloneCanvasPath(link);
    [result] if (result) { [result] return result; }
    [sourceNodeAt,p] var old = sourceNodeAt(p);
    [old,sourceNodeAt,other,sourceGeoBytes,sourceOriginalWidth,p,sourceOriginalHeight,sourceGeoValid,sourceGeoData,matteLiveParity] if (!old || old!=sourceNodeAt(other) || sourceGeoBytes(old)!=168 ||
        sourceOriginalWidth(p)!=96 || sourceOriginalHeight(p)!=72 ||
        !sourceGeoValid(sourceGeoData(old),sourceGeoBytes(old),113,94) ||
        sourceGeoValid(sourceGeoData(old),sourceGeoBytes(old),114,94) ||
        !matteLiveParity()) { [] return 108; }
    [msg2,classOf,layerRead,docBytes] var image = msg2(classOf("NSData"),"dataWithBytes:length:",layerRead(1),docBytes());
    [msg2,classOf,paper,docBytes] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [image,merged,kind,sourceFill,spec,sourceReload] if (!image || !merged || (kind==3 ? !sourceFill(1,spec) : sourceReload(1)!=1)) { [] return 109; }
    [cloneLayerUID,p,uid,sourceNodeAt,old,other,abiCall,symbol,msg,image,layerRead,docBytes,merged,paper,paintUndo,paintRedo] if (cloneLayerUID(p)!=uid || sourceNodeAt(p)==old || sourceNodeAt(other)!=old ||
        abiCall(symbol("memcmp"),msg(image,"bytes"),layerRead(1),docBytes(),0,0,0,0) ||
        abiCall(symbol("memcmp"),msg(merged,"bytes"),paper[0],docBytes(),0,0,0,0) ||
        !paintUndo() || sourceNodeAt(p)!=old || !paintRedo()) { [] return 110; }
    [kind] if (kind==3) {
        [fillColor,spec,sourceFill,abiCall,symbol,msg,image,layerRead,docBytes,paintUndo] if (!fillColor(spec,0,255,100) || !sourceFill(1,spec) ||
            !abiCall(symbol("memcmp"),msg(image,"bytes"),layerRead(1),docBytes(),0,0,0,0) ||
            abiCall(symbol("memcmp"),msg(image,"bytes"),layerRead(2),docBytes(),0,0,0,0) ||
            !paintUndo()) { [] return 111; }
    } else {
        [sourceReplace,url,abiCall,symbol,msg,image,layerRead,docBytes,paintUndo] if (sourceReplace(1,url)!=1 ||
            abiCall(symbol("memcmp"),msg(image,"bytes"),layerRead(1),docBytes(),0,0,0,0) ||
            !paintUndo()) { [] return 112; }
    }
    [] var n = 11;
    [n] while (n) {
        [paintUndo,matteLiveParity] if (!paintUndo() || !matteLiveParity()) { [] return 113; }
        [n] n = n-1;
    }
    [docWidth,docHeight,sourceNodeAt,p,initial,sourceGeoBytes,cloneLayerOffset,link,cloneLayerPack] if (docWidth()!=96 || docHeight()!=72 || sourceNodeAt(p)!=initial ||
        sourceGeoBytes(initial) || cloneLayerOffset(link)!=cloneLayerPack(6,2,1)) { [] return 114; }
    [n] while (n<11) {
        [paintRedo,matteLiveParity] if (!paintRedo() || !matteLiveParity()) { [] return 115; }
        [n] n = n+1;
    }
    [docWidth,docHeight,cloneLayerOffset,link,cloneLayerPack,abiCall,symbol,msg,merged,paper,docBytes] if (docWidth()!=113 || docHeight()!=94 || cloneLayerOffset(link)!=cloneLayerPack(8,3,1) ||
        abiCall(symbol("memcmp"),msg(merged,"bytes"),paper[0],docBytes(),0,0,0,0)) { [] return 116; }
    [] return 0;
}
unverified proc testCloneCanvas() uses [fillNew,fillPattern,fillBox,cloneCanvasCheck,memFree,msg,classOf,msg1,ns,snapshot,paper,docWidth,docHeight,savePNG,releaseImage,msg2] {
    [fillNew] var spec = fillNew(3,16711680,65280);
    [spec,fillPattern,fillBox] if (!spec || !fillPattern(spec,4,-12,-3,14,8,37,58) ||
        !fillBox(spec,5,4,70,55)) { [] return 117; }
    [cloneCanvasCheck,spec] var result = cloneCanvasCheck(3,0,spec);
    [memFree,spec] memFree(spec);
    [result] if (result) { [result] return result; }
    // Use a unique local PNG, remove it even on a failed reload check.
    [msg,classOf] var name = msg(msg(classOf("NSProcessInfo"),"processInfo"),"globallyUniqueString");
    [msg1,ns,name] var path = msg1(ns("build"),"stringByAppendingPathComponent:",msg1(name,"stringByAppendingPathExtension:",ns("png")));
    [msg,msg1,classOf,path] var file = msg(msg1(classOf("NSURL"),"fileURLWithPath:",path),"absoluteURL");
    [snapshot,paper,docWidth,docHeight] var image = snapshot(paper[0],docWidth(),docHeight());
    [image] if (!image) { [] return 118; }
    [savePNG,image,file] var ok = savePNG(image,file);
    [releaseImage,image] releaseImage(image);
    [ok,cloneCanvasCheck,file] result = ok ? cloneCanvasCheck(2,file,0) : 119;
    [msg2,msg,classOf,file] msg2(msg(classOf("NSFileManager"),"defaultManager"),"removeItemAtURL:error:",file,0);
    [result] return result;
}


// Exercise the same per-frame refresh as the viewport, before pen-up.
// First only the clone is projected, then both the master and clone.
// The raw sibling bypasses the source's transform and mask.
unverified proc testCloneLiveTransform() uses [createCanvas,setBrushStyle,cloneLayerAdd,layerSlot,matteFixture,ns,outputTintTransform,layerSelect,paintDown,matteRepaint,cloneAt,matteLiveParity,paintUp,matteAction,paintUndo,paintRedo] {
    [createCanvas,setBrushStyle,cloneLayerAdd] if (!createCanvas(259,139,1) || !setBrushStyle(0) || !cloneLayerAdd(0,13,6,1)) { [] return 121; }
    [layerSlot] var p = layerSlot(0);
    [layerSlot] var q = layerSlot(1);
    [matteFixture,q,ns,outputTintTransform,cloneLayerAdd,layerSelect,paintDown] if (!matteFixture(q,128,ns("Local mask")) || !outputTintTransform(q,0) ||
        !cloneLayerAdd(0,13,6,0) || !layerSelect(0) || !paintDown(5,5,2,16711680,100,0)) { [] return 122; }
    [matteRepaint] matteRepaint(0);
    [cloneAt,matteLiveParity,paintUp] if (cloneAt(98,51)!=128*16842752 || cloneAt(18,11)!=4294901760 ||
        !matteLiveParity() || !paintUp()) { [] return 123; }
    [matteFixture,p,ns,outputTintTransform,paintDown] if (!matteFixture(p,255,ns("Source mask")) || !outputTintTransform(p,0) ||
        !paintDown(23,20,2,65280,100,0)) { [] return 124; }
    [matteRepaint] matteRepaint(0);
    [cloneAt,matteLiveParity,paintUp] if (cloneAt(196,106)!=128*16777472 || cloneAt(103,60)!=4278255360 ||
        cloneAt(36,26)!=4278255360 || !matteLiveParity() || !paintUp()) { [] return 125; }
    [matteAction,p,paintDown] if (!matteAction(p,0,10,0) || !paintDown(23,20,2,0,100,0)) { [] return 126; }
    [matteRepaint] matteRepaint(0);
    [cloneAt,matteLiveParity,paintUp,paintUndo,paintRedo] if (cloneAt(196,106) || cloneAt(103,60) || cloneAt(36,26)!=4278255360 ||
        !matteLiveParity() || !paintUp() || !paintUndo() || cloneAt(196,106)!=128*16777472 ||
        !paintRedo() || cloneAt(196,106) || !matteLiveParity()) { [] return 127; }
    [] return 0;
}

// Text and adjustments insert ordinary or adjustment layers.
// Neither insertion may claim the UID or edit the cached source pixels.
unverified proc testCloneIndirect() uses [createCanvas,fillNew,sourceFill,memFree,cloneLayerAdd,layerSlot,cloneLayerUID,sourceNodeAt,selectBox,clearSelected,textLayer,ns,layerCount,generatedKind,cloneLayerSource,paintUndo,resetSelection,adjustAdd,slotFilter,cloneAt,matteFixture,matteAction,paintDown,paintUp,opacityExit,load32,layerRead,matteLiveParity] {
    [createCanvas] if (!createCanvas(177,69,1)) { [] return 130; }
    [fillNew] var spec = fillNew(1,16711680,0);
    [sourceFill,spec] var ok = sourceFill(-1,spec);
    [spec] if (spec) { [memFree,spec] memFree(spec); }
    [ok,cloneLayerAdd] if (!ok || !cloneLayerAdd(1,95,36,1)) { [] return 131; }
    [layerSlot] var p = layerSlot(1);
    [layerSlot] var q = layerSlot(2);
    [cloneLayerUID,q] var uid = cloneLayerUID(q);
    [sourceNodeAt,p] var old = sourceNodeAt(p);
    [selectBox,clearSelected,textLayer,ns,layerCount,generatedKind,layerSlot,cloneLayerUID,cloneLayerSource,sourceNodeAt,p,old,paintUndo] if (!selectBox(1,1,125,62) || clearSelected() || !textLayer(ns("Ink"),4,4,13,0,100) ||
        layerCount()!=4 || generatedKind(layerSlot(3)) || cloneLayerUID(layerSlot(3)) ||
        cloneLayerSource(2)!=1 || sourceNodeAt(p)!=old || !paintUndo()) { [] return 132; }
    [resetSelection] resetSelection();
    [adjustAdd,slotFilter,layerSlot,generatedKind,cloneAt,paintUndo,sourceNodeAt,p,old,cloneLayerUID,q,uid,cloneLayerSource] if (!adjustAdd(2,0,0,0) || !slotFilter(layerSlot(3)) || generatedKind(layerSlot(3)) ||
        cloneAt(125,51)!=4278255615 || !paintUndo() || cloneAt(125,51)!=4294901760 ||
        sourceNodeAt(p)!=old || cloneLayerUID(q)!=uid || cloneLayerSource(2)!=1) { [] return 133; }
    [matteFixture,q,ns,matteAction,paintDown,paintUp,opacityExit,sourceNodeAt,p,old,load32,layerRead,paintUndo,matteLiveParity] if (!matteFixture(q,128,ns("Editable mask")) || !matteAction(q,0,10,0) ||
        !paintDown(125,51,3,0,100,0) || !paintUp() || !opacityExit() ||
        sourceNodeAt(p)!=old || load32(layerRead(1),4*(15*177+30))!=4294901760 ||
        !paintUndo() || !matteLiveParity()) { [] return 134; }
    [] return 0;
}

unverified proc testCloneLayer() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,testCloneUpdates,testCloneLinks,testCloneBaking,testCloneMasks,testCloneNative,testCloneHistory,testCloneDirty,testCloneGenerated,testCloneClipboard,put,num,testCloneCanvas,testCloneLiveTransform,testCloneIndirect] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [testCloneUpdates] var result = testCloneUpdates();
    [result] if (!result) { [testCloneLinks] result = testCloneLinks(); }
    [result] if (!result) { [testCloneBaking] result = testCloneBaking(); }
    [result] if (!result) { [testCloneMasks] result = testCloneMasks(); }
    [result] if (!result) { [testCloneNative] result = testCloneNative(); }
    [result] if (!result) { [testCloneHistory] result = testCloneHistory(); }
    [result] if (!result) { [testCloneDirty] result = testCloneDirty(); }
    [result] if (!result) { [testCloneGenerated] result = testCloneGenerated(2); }
    [result] if (!result) { [testCloneGenerated] result = testCloneGenerated(3); }
    [result] if (!result) { [testCloneClipboard] result = testCloneClipboard(); }
    [result] if (!result) { [testCloneCanvas] result = testCloneCanvas(); }
    [result] if (!result) { [testCloneLiveTransform] result = testCloneLiveTransform(); }
    [result] if (!result) { [testCloneIndirect] result = testCloneIndirect(); }
    [result] if (result) { [put] put("Clone test failed "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("Linked copies, masks, RGBA16, source replay, live projection and write protection OK\n"); }
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
