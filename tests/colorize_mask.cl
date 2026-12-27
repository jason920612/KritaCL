// Two regions on a transparent paint layer. The second hint explicitly
// asks for transparency. All comparisons read the actual document.
unverified proc tintMaskFixture(white) uses [createCanvas,memAlloc,docBytes,abiCall,symbol,store32,layerImport,memFree,paintSaved,tintBeginEdit,layerSlot,colorizePoint,tintWhite,tintBegin,tintStroke,tintFinish,tintCommit,tintUpdate,revision,projectDirty] {
    [createCanvas] if (!createCanvas(160,64,1)) { [] return 0; }
    [memAlloc,docBytes] var src = memAlloc(docBytes());
    [src] if (!src) { [] return 0; }
    [white] if (white) { [abiCall,symbol,src,docBytes] abiCall(symbol("memset"),src,255,docBytes(),0,0,0,0); }
    [] var y = 0;
    [y] while (y<64) {
        [store32,src,y] store32(src,4*(160*y+78),4278190080);
        [y] y = y+1;
    }
    [layerImport,src] var ok = layerImport(src);
    [memFree,src] memFree(src);
    [ok,paintSaved] if (!ok || !paintSaved()) { [] return 0; }
    [tintBeginEdit,layerSlot] var draft = tintBeginEdit(layerSlot(0));
    [colorizePoint] var a = colorizePoint(16,25);
    [colorizePoint] var b = colorizePoint(125,26);
    [draft,tintWhite,white,tintBegin,tintStroke,a,b,tintFinish,tintCommit,tintUpdate,revision,layerSlot] if (!draft || tintWhite(draft)!=white || !tintBegin(draft) ||
        tintStroke(draft,a,a,2,4294934528)<1 || tintStroke(draft,b,b,2,1)<1 ||
        !tintFinish(draft,1) || tintCommit(0,draft) ||
        !tintUpdate(draft,revision[0],0) || !tintCommit(layerSlot(0),draft)) { [] return 0; }
    [projectDirty] return projectDirty();
}
unverified proc tintMaskPixel(ptr,x,y) uses [load32,docWidth] {
    [load32,ptr,y,docWidth,x] return load32(ptr,4*(y*docWidth()+x));
}
unverified proc tintMaskState() uses [tintMaskFixture,layerSlot,matteTintOn,matteList,tintMaskPixel,layerRead,paper,matteTintHints,matteLiveParity,revision,tintBeginEdit,tintRecolor,tintUpdate,tintDrop,tintRebuild,opacityCommand,matteAction,ns,layerDuplicate,tintCommit,oraIs,matteTitle,matteTintBase,matteTint,paintUndo,paintRedo,layerDelete,paintDown,paintMove,paintUp] {
    [tintMaskFixture] if (!tintMaskFixture(0)) { [] return 141; }
    [layerSlot] var p = layerSlot(0);
    [matteTintOn,matteList,p] var row = matteTintOn(matteList(p));
    [row,tintMaskPixel,layerRead,paper,matteTintHints,matteLiveParity] if (!row || tintMaskPixel(layerRead(0),16,25) || tintMaskPixel(paper[0],16,25)!=4294934528 ||
        tintMaskPixel(paper[0],78,30)!=4278190080 || tintMaskPixel(paper[0],125,26) ||
        tintMaskPixel(matteTintHints(row),125,26)!=1 || !matteLiveParity()) { [] return 142; }
    [revision] var stamp = revision[0];
    [tintBeginEdit,p] var draft = tintBeginEdit(p);
    [draft,tintRecolor,tintUpdate,stamp,tintDrop,tintMaskPixel,paper,tintRebuild,p,revision,opacityCommand,matteAction,ns] if (!draft || tintRecolor(draft,16,25,4278255360,0)<1 ||
        !tintUpdate(draft,stamp,0) || !tintDrop(draft) || tintMaskPixel(paper[0],16,25)!=4294934528 ||
        !tintRebuild(p) || revision[0]!=stamp || opacityCommand(5) || opacityCommand(6) ||
        opacityCommand(7) || matteAction(p,0,5,ns("Duplicate")) || matteAction(p,0,10,0)) { [] return 143; }
    [matteAction,p,ns,layerDuplicate] if (!matteAction(p,0,0,ns("Upper mask")) || matteAction(p,0,6,0) || matteAction(p,1,7,0) ||
        !matteAction(p,1,8,0) || !matteAction(p,0,3,ns("Hair")) || !layerDuplicate()) { [] return 144; }
    [layerSlot] var copy = layerSlot(1);
    [tintBeginEdit,copy] draft = tintBeginEdit(copy);
    [tintRecolor,draft,tintUpdate,revision,tintCommit,copy,oraIs,matteTitle,tintMaskPixel,paper,matteTintBase,matteTint,matteList,p,paintUndo,paintRedo] if (tintRecolor(draft,16,25,4278255360,0)<1 || !tintUpdate(draft,revision[0],0) ||
        !tintCommit(copy,draft) || !oraIs(matteTitle(copy,0),"Hair") ||
        tintMaskPixel(paper[0],16,25)!=4278255360 ||
        tintMaskPixel(matteTintBase(matteTint(matteList(p))),16,25)!=4294934528 ||
        !paintUndo() || tintMaskPixel(paper[0],16,25)!=4294934528 ||
        !paintRedo() || tintMaskPixel(paper[0],16,25)!=4278255360) { [] return 145; }
    [tintBeginEdit,copy] draft = tintBeginEdit(copy);
    [tintUpdate,draft,revision,matteAction,copy,tintCommit,tintDrop,paintUndo,layerDelete] if (!tintUpdate(draft,revision[0],0) || !matteAction(copy,0,4,0) ||
        tintCommit(copy,draft) || !tintDrop(draft) || !paintUndo() || !layerDelete()) { [] return 146; }
    // A new closed area without a hint becomes clear on Update. The line
    // itself immediately shows through on top of the old result.
    [paintDown,paintMove,paintUp,tintMaskPixel,paper,tintRebuild,p,layerRead,paintUndo,paintRedo] if (!paintDown(38,0,4,0,100,0) || !paintMove(38,63) || !paintUp() ||
        tintMaskPixel(paper[0],54,23)!=4294934528 || !tintRebuild(p) || tintMaskPixel(paper[0],54,23) ||
        !tintMaskPixel(layerRead(0),38,23) || tintMaskPixel(layerRead(0),16,25) ||
        !paintUndo() || tintMaskPixel(paper[0],54,23)!=4294934528 ||
        !paintRedo() || tintMaskPixel(paper[0],54,23)) { [] return 147; }
    [] return 0;
}
unverified proc tintMaskConvert(white) uses [tintMaskFixture,layerSlot,matteTint,matteList,tintConvert,layerCount,layerActive,matteTintOn,layerMode,tintMaskPixel,layerRead,paper,matteLiveParity,paintUndo,matteTintHints,paintRedo] {
    [tintMaskFixture,white] if (!tintMaskFixture(white)) { [] return 148; }
    [layerSlot] var p = layerSlot(0);
    [matteTint,matteList,p] var row = matteTint(matteList(p));
    [tintConvert,p] if (!tintConvert(p)) { [] return 160; }
    [layerCount,layerActive,white,layerSlot,p] if (layerCount()!=2 || layerActive()!=white || layerSlot(1-white)!=p) { [] return 161; }
    [matteTintOn,matteList,p,matteTint,layerMode,white] if (matteTintOn(matteList(p)) || !matteTint(matteList(p)) || layerMode(white)!=white) { [] return 162; }
    [tintMaskPixel,layerRead,white] if (tintMaskPixel(layerRead(white),16,25)!=4294934528 || tintMaskPixel(layerRead(white),125,26)) { [] return 163; }
    [tintMaskPixel,layerRead,white] if (tintMaskPixel(layerRead(1-white),16,25)!=(white ? 4294967295 : 0)) { [] return 164; }
    [tintMaskPixel,paper] if (tintMaskPixel(paper[0],16,25)!=4294934528) { [] return 165; }
    [matteLiveParity] if (!matteLiveParity()) { [] return 166; }
    [paintUndo,layerCount,matteTintOn,matteList,p,row,tintMaskPixel,matteTintHints,paintRedo,matteLiveParity] if (!paintUndo() || layerCount()!=1 || matteTintOn(matteList(p))!=row ||
        tintMaskPixel(matteTintHints(row),125,26)!=1 || !paintRedo() || layerCount()!=2 ||
        !matteLiveParity()) { [] return 151; }
    [] return 0;
}
unverified proc tintMaskGeometry() uses [tintMaskFixture,canvasTransform,layerSlot,matteTint,matteList,tintMaskPixel,matteTintHints,paper,canvasChange,paintUndo,warpBegin,warp,warpPreview,warpApply,matteLiveParity,matteTintBase,paintRedo] {
    [tintMaskFixture,canvasTransform] if (!tintMaskFixture(0) || !canvasTransform(6)) { [] return 152; }
    [layerSlot] var p = layerSlot(0);
    [matteTint,matteList,p] var row = matteTint(matteList(p));
    [row,tintMaskPixel,matteTintHints,paper,canvasChange] if (!row || tintMaskPixel(matteTintHints(row),143,25)!=4294934528 ||
        tintMaskPixel(matteTintHints(row),34,26)!=1 || tintMaskPixel(paper[0],143,25)!=4294934528 ||
        !canvasChange(320,128,2,0)) { [] return 153; }
    [matteTint,matteList,p] row = matteTint(matteList(p));
    [tintMaskPixel,matteTintHints,row,paintUndo,warpBegin] if (tintMaskPixel(matteTintHints(row),68,52)!=1 || !paintUndo() || !paintUndo() ||
        !warpBegin()) { [] return 154; }
    [warp] warp[5] = warp[5]+18;
    [warpPreview] var dst = warpPreview();
    [dst,tintMaskPixel,warpApply,matteLiveParity] if (!dst || tintMaskPixel(dst,8,25) || tintMaskPixel(dst,9,25)!=4294934528 ||
        !warpApply() || !matteLiveParity()) { [] return 155; }
    [matteTint,matteList,p] row = matteTint(matteList(p));
    [tintMaskPixel,matteTintHints,row,matteTintBase,paintUndo,matteLiveParity,paintRedo] if (tintMaskPixel(matteTintHints(row),25,25)!=4294934528 ||
        tintMaskPixel(matteTintHints(row),134,26)!=1 || tintMaskPixel(matteTintBase(row),8,25) ||
        !paintUndo() || !matteLiveParity() || !paintRedo() || !matteLiveParity()) { [] return 156; }
    [] return 0;
}
unverified proc checkTintMask() uses [tintMaskState,tintMaskConvert,tintMaskGeometry,put,num] {
    [tintMaskState] var code = tintMaskState();
    [code] if (!code) { [tintMaskConvert] code = tintMaskConvert(0); }
    [code] if (!code) { [tintMaskConvert] code = tintMaskConvert(1); }
    [code] if (!code) { [tintMaskGeometry] code = tintMaskGeometry(); }
    [code] if (code) { [put] put("Colorize mask failure "); [num,code] num(code); [put] put("\n"); }
    else { [put] put("Colorize source edits, draft, undo, conversion, duplicate and geometry OK\n"); }
    [code] return code;
}
