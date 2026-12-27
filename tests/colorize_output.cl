// Exercise the real draft, commit and history paths. The optional second
// seed at the other end of a row divides an empty canvas down the middle.
unverified proc outputTintSeed(first,last) uses [layerSlot,layerActive,tintBeginEdit,tintHints,store32,docWidth,tintUpdate,revision,tintCommit,tintDrop] {
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [tintBeginEdit,p] var draft = tintBeginEdit(p);
    [draft] if (!draft) { [] return 0; }
    [tintHints,draft] var hints = tintHints(draft);
    [store32,hints,first] store32(hints,0,first);
    [last] if (last) { [store32,hints,docWidth,last] store32(hints,(docWidth()-1)*4,last); }
    [tintUpdate,draft,revision,tintCommit,p] if (tintUpdate(draft,revision[0],0) && tintCommit(p,draft)) { [] return 1; }
    [tintDrop,draft] tintDrop(draft);
    [] return 0;
}
unverified proc outputTintSample(ptr,pos) uses [load32] {
    [ptr,load32,pos] return ptr ? load32(ptr,pos) : -1;
}
unverified proc outputTintTransform(p,scale) uses [msg,msg1,classOf,store64,matteEffectCommit,ns] {
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",96),"mutableBytes");
    [spec] if (!spec) { [] return 0; }
    [store64,spec] store64(spec,2);
    [store64,spec,scale] store64(spec+8,scale ? 0 : 80);
    [store64,spec,scale] store64(spec+16,scale ? 0 : 40);
    [store64,spec,scale] store64(spec+24,scale ? 200 : 100);
    [store64,spec] store64(spec+32,100);
    [store64,spec,scale] store64(spec+72,scale);
    [matteEffectCommit,p,spec,ns] return matteEffectCommit(p,0,spec,ns("Move color with ink"),1);
}
unverified proc outputTintSparse() uses [createCanvas,outputTintSeed,layerSlot,docBytes,tilePark,setPaperTransparent,tileCount,slotTag,load32,paper,layerToggle,layerSetOpacity,layerDuplicate,paintUndo,paintRedo,matteAction,layerAdd,setBrushStyle,paintDown,paintUp,bucket,bindMask,outputTintSample,animationFrame,layerRead] {
    [] var red = 4294901760;
    [createCanvas,outputTintSeed,red] if (createCanvas(193,71,1)!=1 || !outputTintSeed(red,0)) { [] return 4510; }
    [layerSlot] var p = layerSlot(0);
    [docBytes] var last = docBytes()-4;
    // The final tile has only one valid column. No empty directory entry
    // may be materialized as a paint tile just to render its underpaint.
    [tilePark,p] tilePark(p);
    [setPaperTransparent,tileCount,slotTag,p] if (!setPaperTransparent(1) || tileCount() || slotTag(p,7)) { [] return 4511; }
    [] var i = 0;
    [i,last] while (i<=last) {
        [load32,paper,i,red] if (load32(paper[0],i)!=red) { [] return 4512; }
        [i] i = i+4;
    }
    [layerToggle,load32,paper,last,red,layerSetOpacity] if (!layerToggle(0) || load32(paper[0],last) || !layerToggle(0) ||
        load32(paper[0],last)!=red || !layerSetOpacity(50) ||
        load32(paper[0],last)!=128*16842752) { [] return 4513; }
    [layerDuplicate,tileCount,load32,paper,last,paintUndo,paintRedo] if (!layerDuplicate() || tileCount() || load32(paper[0],last)!=192*16842752 ||
        !paintUndo() || load32(paper[0],last)!=128*16842752 || !paintRedo() ||
        load32(paper[0],last)!=192*16842752 || !paintUndo() || !paintUndo()) { [] return 4514; }
    [matteAction,p,load32,paper,last,paintUndo,red,layerAdd,setBrushStyle] if (!matteAction(p,0,4,0) || load32(paper[0],last) || !paintUndo() ||
        load32(paper[0],last)!=red || !layerAdd() || !setBrushStyle(0)) { [] return 4515; }
    // Live pixel recomposition while a brush touches the layer above.
    [paintDown,load32,paper,last,red,paintUp,paintUndo] if (!paintDown(192,70,2,255,50,0) || load32(paper[0],last)/16777216!=255 ||
        load32(paper[0],last)==red || !paintUp() || !paintUndo() || load32(paper[0],last)!=red) { [] return 4516; }
    // A linked mask uses untouched paint alpha, even if the hidden owner
    // appears fully opaque with colorization enabled.
    [bucket,layerToggle,bindMask,load32,paper,last,outputTintSample,animationFrame,layerRead] if (!bucket(0,0,16777215,100) || !layerToggle(0) || !bindMask(0) ||
        load32(paper[0],last) || outputTintSample(animationFrame(1),last) || outputTintSample(layerRead(0),last)) { [] return 4517; }
    [] return 0;
}

unverified proc outputTintPaper() uses [createCanvas,bucket,outputTintSeed,layerSlot,docBytes,msg,msg1,classOf,matteTintOn,matteList,load64,load32,paper,outputTintSample,layerRead,animationFrame,deepComposite,folderCreate,adjustAdd,setPaperTransparent] {
    [createCanvas,bucket,outputTintSeed] if (createCanvas(160,64,1)!=1 || !bucket(0,0,16777215,100) ||
        !outputTintSeed(4294901760,1)) { [] return 4520; }
    [layerSlot] var p = layerSlot(0);
    [docBytes] var pos = docBytes()-4;
    [msg,msg1,classOf,docBytes] var dst = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),"mutableBytes");
    [matteTintOn,matteList,p] var row = matteTintOn(matteList(p));
    [row,load64,load32,paper,pos,outputTintSample,layerRead,animationFrame] if (!row || !load64(row+152) || load32(paper[0],0)!=4294901760 ||
        load32(paper[0],pos) || outputTintSample(layerRead(0),0)!=4294967295 ||
        outputTintSample(animationFrame(0),pos)) { [] return 4521; }
    [dst,deepComposite,load32,pos] if (!dst || !deepComposite(dst,0) || load32(dst,0)!=65535 || load32(dst,2*pos+4) ||
        !deepComposite(dst,1) || load32(dst,2*pos+4)!=4294967295) { [] return 4522; }
    [folderCreate,adjustAdd,setPaperTransparent,load32,paper,pos,outputTintSample,animationFrame,layerRead] if (!folderCreate() || !adjustAdd(2,0,0,0) || !setPaperTransparent(0) ||
        load32(paper[0],0)!=4278255615 || load32(paper[0],pos)!=4294967295 ||
        !setPaperTransparent(1) || load32(paper[0],pos) ||
        outputTintSample(animationFrame(0),0)!=4278255615 || outputTintSample(layerRead(0),pos)!=4294967295) { [] return 4523; }
    [] return 0;
}

unverified proc outputTintProjection() uses [createCanvas,outputTintSeed,layerSlot,outputTintSample,animationFrame,folderCreate,load32,paper,outputTintTransform,tileCount,msg,msg1,classOf,store64,matteEffectCommit,ns,matteFixture,adjustAdd,folderExit,layerAdd,docBytes,deepComposite,outputMatteAnimation,animationPixels,matteAction,paintUndo] {
    [createCanvas,outputTintSeed] if (createCanvas(160,64,1)!=1 || !outputTintSeed(4294901760,1)) { [] return 4530; }
    [layerSlot] var p = layerSlot(0);
    [] var src = 4*(160*10+24);
    [] var pos = 4*(160*50+104);
    [outputTintSample,animationFrame,src,pos,folderCreate,load32,paper,outputTintTransform,p,tileCount] if (outputTintSample(animationFrame(0),src)!=4294901760 || outputTintSample(animationFrame(0),pos) ||
        folderCreate()!=1 || folderCreate()!=2 || load32(paper[0],src)!=4294901760 ||
        !outputTintTransform(p,0) || load32(paper[0],src) || load32(paper[0],pos)!=4294901760 ||
        outputTintSample(animationFrame(0),pos)!=4294901760 || tileCount()) { [] return 4531; }
    // A post-transform invert yields cyan. The outer filter keeps only
    // red, giving half-covered black after the inner group's mask.
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",96),"mutableBytes");
    [spec] if (!spec) { [] return 4532; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,2);
    [store64,spec] store64(spec+80,100);
    [matteEffectCommit,p,spec,ns,load32,paper,pos,matteFixture,adjustAdd,folderExit,layerAdd,outputTintSample,animationFrame] if (!matteEffectCommit(p,1,spec,ns("Invert"),1) || load32(paper[0],pos)!=4278255615 ||
        !matteFixture(-2,128,ns("Group mask")) || !adjustAdd(5,100,0,0) ||
        !folderExit() || !layerAdd() || load32(paper[0],pos)!=128*16777216 ||
        outputTintSample(animationFrame(0),pos)!=128*16777216) { [] return 4533; }
    [msg,msg1,classOf,docBytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2),"mutableBytes");
    [out,deepComposite,load32,src,pos,outputMatteAnimation] if (!out || !deepComposite(out,0) || load32(out,2*src+4) || load32(out,2*pos) ||
        load32(out,2*pos+4)!=128*257*65536 || !outputMatteAnimation(0,out,src,pos) ||
        !outputMatteAnimation(1,out,src,pos)) { [] return 4534; }
    [animationPixels] var ghost = animationPixels(2,1);
    [ghost,load32,src,pos,matteAction,p,outputTintSample,animationPixels,paper,paintUndo] if (!ghost || load32(ghost,src) || load32(ghost,pos)/16777216<43 ||
        load32(ghost,pos)/16777216>46 || !matteAction(p,0,4,0) ||
        outputTintSample(animationPixels(2,1),pos) || load32(paper[0],pos) ||
        !paintUndo() || load32(paper[0],pos)!=128*16777216) { [] return 4535; }
    [] return 0;
}

// Use native color and alpha values between 8-bit steps. The first pixel
// is invisible in the BGRA8 preview. The translation crosses a folder
// span, and the second case has an opaque white sheet as the ground.
unverified proc outputTintNative(white) uses [createCanvas,msg1,classOf,docBytes,msg,abiCall,symbol,store32,layerSlot,deepBind,outputTintSeed,folderCreate,outputTintTransform,deepComposite,load32,matteAction] {
    [createCanvas] if (createCanvas(160,64,1)!=1) { [] return 4540; }
    [msg1,classOf,docBytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes());
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf,docBytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes()),"mutableBytes");
    [raw,out] if (!raw || !out) { [] return 4541; }
    [] var src = 8*(160*5+5);
    [] var pos = 8*(160*45+85);
    [white] if (white) { [abiCall,symbol,raw,docBytes] abiCall(symbol("memset"),raw,255,2*docBytes(),0,0,0,0); }
    [store32,raw,src,white] store32(raw,src,white ? 65534+65533*65536 : 1+5*65536);
    [store32,raw,src,white] store32(raw,src+4,white ? 65530+65535*65536 : 9+17*65536);
    [store32,raw,src,white] store32(raw,src+8,white ? 52179+47931*65536 : 12345+23456*65536);
    [store32,raw,src,white] store32(raw,src+12,white ? 30001+65535*65536 : 34567+45678*65536);
    [layerSlot] var p = layerSlot(0);
    [deepBind,data,p,outputTintSeed,folderCreate,outputTintTransform,deepComposite,out] if (!deepBind(data,p,100,100,100) || !outputTintSeed(4279457691,0) ||
        !folderCreate() || !outputTintTransform(p,0) || !deepComposite(out,0)) { [] return 4542; }
    [load32,out,src,pos,white] if (load32(out,src+4) || load32(out,pos)!=(white ? 4887+22360*65536 : 4883+22358*65536) ||
        load32(out,pos+4)!=(white ? 39832 : 39834)+65535*65536 ||
        load32(out,pos+8)!=(white ? 24413+28166*65536 : 13825+30231*65536) ||
        load32(out,pos+12)!=(white ? 18236 : 46637)+65535*65536) { [white] return 4543+white; }
    [matteAction,p,deepComposite,out,abiCall,symbol,raw,src,pos] if (!matteAction(p,0,4,0) || !deepComposite(out,0) ||
        abiCall(symbol("memcmp"),raw+src,out+pos,16,0,0,0,0)) { [] return 4545; }
    [] return 0;
}

// A centered 2x stretch samples the boundary between the red and clear
// cells at 1/4 and 3/4. Native alpha must interpolate before quantizing.
unverified proc outputTintEdge() uses [createCanvas,outputTintSeed,outputTintTransform,layerSlot,animationFrame,load32,paper,tileCount,msg,msg1,classOf,docBytes,deepComposite] {
    [createCanvas,outputTintSeed,outputTintTransform,layerSlot] if (!createCanvas(160,64,1) || !outputTintSeed(4294901760,1) ||
        !outputTintTransform(layerSlot(0),1)) { [] return 4550; }
    [] var pos = 4*(160*42+79);
    [animationFrame] var frame = animationFrame(0);
    [frame,load32,paper,pos,tileCount] if (!frame || load32(paper[0],pos)!=191*16842752 || load32(paper[0],pos+4)!=64*16842752 ||
        load32(frame,pos)!=191*16842752 || load32(frame,pos+4)!=64*16842752 || tileCount()) { [] return 4551; }
    [msg,msg1,classOf,docBytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*docBytes()),"mutableBytes");
    [out,deepComposite,load32,pos] if (!out || !deepComposite(out,0) || load32(out,2*pos)!=49151 ||
        load32(out,2*pos+4)!=49151*65536 || load32(out,2*pos+8)!=16384 ||
        load32(out,2*pos+12)!=16384*65536) { [] return 4552; }
    [] return 0;
}

unverified proc checkTintOutput() uses [outputTintSparse,outputTintPaper,outputTintProjection,outputTintEdge,outputTintNative,put] {
    [outputTintSparse] var status = outputTintSparse();
    [status] if (!status) { [outputTintPaper] status = outputTintPaper(); }
    [status] if (!status) { [outputTintProjection] status = outputTintProjection(); }
    [status] if (!status) { [outputTintEdge] status = outputTintEdge(); }
    [status] if (!status) { [outputTintNative] status = outputTintNative(0); }
    [status] if (!status) { [outputTintNative] status = outputTintNative(1); }
    [status] if (!status) { [put] put("Sparse colorization, white removal, projected cels, linked alpha and native RGBA16 OK\n"); }
    [status] return status;
}
