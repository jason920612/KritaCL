// The v0.30.0 baseline (3cfe25f) used oraSelectionCRC(layerPointer(i),n)
// over all row-major bytes, including transparent pixels. Here compare
// both the current view and a fresh copy unpacked from the directory.
// Drop the view again so the next command must handle a cold layer.
unverified proc tileReferencePlane(i,n,expected) uses [layerSlot,oraSelectionCRC,tileView,tilePark] {
    [layerSlot,i] var p = layerSlot(i);
    [p,oraSelectionCRC,tileView,n,expected] if (p<0 || oraSelectionCRC(tileView(p),n)!=expected) { [] return 0; }
    [tilePark,p] if (!tilePark(p)) { [] return 0; }
    [oraSelectionCRC,tileView,p,n,expected] var ok = oraSelectionCRC(tileView(p),n)==expected;
    [tilePark,p,ok] return tilePark(p) && ok;
}

// A CRC of -1 denotes an absent layer or mask.
unverified proc tileReference(w,h,active,base,upper,alpha,pick,merged) uses [docWidth,docHeight,layerActive,layerCount,layerSlot,stackInfo,tileReferencePlane,oraSelectionCRC,paper,selectMap,selection] {
    [w,h,docWidth,docHeight,layerActive,active,layerCount,upper] if (docWidth()!=w || docHeight()!=h ||
        layerActive()!=active || layerCount()!=1+(upper>=0)) { [] return 0; }
    [w,h] var n = w*h;
    [stackInfo,layerSlot,active] var map = stackInfo[2468+layerSlot(active)];
    [selection] if (selection[0] && selection[5]!=2) { [] return 0; }
    [selection,selectMap] var weights = selection[0] ? selectMap[0] : 0;
    [map,alpha,weights,pick] if ((map!=0)!=(alpha>=0) || (weights!=0)!=(pick>=0)) { [] return 0; }
    [tileReferencePlane,oraSelectionCRC,n,base,upper,map,alpha,weights,pick,merged,paper] return
        tileReferencePlane(0,4*n,base) && (upper<0 || tileReferencePlane(1,4*n,upper)) &&
        (!map || oraSelectionCRC(map,n)==alpha) && (!weights || oraSelectionCRC(weights,n)==pick) &&
        oraSelectionCRC(paper[0],4*n)==merged;
}

// Failure after staging either a joint paint+mask move or a paint+selection
// move must leave the preview reusable and transfer no selection ownership.
unverified proc tileRetryWarp(selected) uses [createCanvas,bucket,selectBox,opacityCommand,opacityExit,deselect,selectFeather,paintSaved,layerSetOpacity,paintUndo,paintRedo,paintDirty,revision,warpBegin,warp,warpJob,warpPreview,warpApply,tileFailAfter,oraSelectionCRC,docBytes,layerPointer,paper,stackInfo,layerSlot,selectMap,opacityState,historyCursor] {
    [createCanvas,bucket,selectBox,opacityCommand,opacityExit] if (createCanvas(137,69,1)!=1 ||
        !bucket(0,0,16711680,100) || !selectBox(4,1,69,62) || !opacityCommand(2) || !opacityExit()) { [] return 3521; }
    [selected,selectFeather,deselect] if (!(selected ? selectFeather(2) : deselect())) { [] return 3522; }
    [paintSaved,layerSetOpacity,paintUndo,warpBegin,warpJob,selected] if (!paintSaved() || !layerSetOpacity(30) ||
        !paintUndo() || !warpBegin() || warpJob[4]!=1-selected) { [] return 3523; }
    [warp] warp[5] = warp[5]+130;
    [warpPreview,warpJob,selected] if (!warpPreview() || !warpJob[11] || warpJob[12]!=1-selected) { [] return 3524; }
    [docBytes] var n = docBytes();
    [oraSelectionCRC,layerPointer,n] var base = oraSelectionCRC(layerPointer(0),n);
    [oraSelectionCRC,paper,n] var before = oraSelectionCRC(paper[0],n);
    [oraSelectionCRC,warpJob,n] var preview = oraSelectionCRC(warpJob[6],n);
    [layerSlot] var slot = layerSlot(0);
    [stackInfo,slot] var map = stackInfo[2468+slot];
    [selectMap] var old = selectMap[0];
    [warpJob] var pending = warpJob[7];
    [oraSelectionCRC,n,selected,pending,warpJob] var moved = oraSelectionCRC(selected ? pending : warpJob[9],n/4);
    [opacityState] var held = opacityState[4];
    [revision] var version = revision[0];
    [tileFailAfter] tileFailAfter(0);
    [warpApply] var applied = warpApply();
    [tileFailAfter] tileFailAfter(-1);
    [applied,warp,warpJob,paintDirty,revision,version,historyCursor,opacityState,held] if (
        applied || !warp[0] || warpJob[13] || paintDirty() || revision[0]!=version ||
        historyCursor[2]!=1 || opacityState[4]!=held) { [] return 3525; }
    [oraSelectionCRC,layerPointer,n,base,paper,before,stackInfo,slot,map,selectMap,old,warpJob,pending] if (
        oraSelectionCRC(layerPointer(0),n)!=base || oraSelectionCRC(paper[0],n)!=before ||
        stackInfo[2468+slot]!=map || selectMap[0]!=old || warpJob[7]!=pending) { [] return 3526; }
    [warpPreview,warpApply,warp,paintDirty,paintRedo] if (!warpPreview() || !warpApply() ||
        warp[0] || !paintDirty() || paintRedo()) { [] return 3527; }
    [selected,selectMap,stackInfo,slot] var next = selected ? selectMap[0] : stackInfo[2468+slot];
    [next,oraSelectionCRC,n,moved,paper,preview,paintUndo,paintDirty,selectMap,old,stackInfo,slot,map,paintRedo] if (
        !next || oraSelectionCRC(next,n/4)!=moved || oraSelectionCRC(paper[0],n)!=preview ||
        !paintUndo() || paintDirty() || selectMap[0]!=old || stackInfo[2468+slot]!=map ||
        !paintRedo() || oraSelectionCRC(paper[0],n)!=preview) { [] return 3528; }
    [] return 0;
}

unverified proc testTileRetry() uses [tileRetryWarp,createCanvas,bucket,rampPreset,rampProof,rampFill,tileFailAfter,paintSaved,paintDirty,tilePark,tileReferencePlane,docBytes,oraSelectionCRC,paper,paintUndo] {
    [tileRetryWarp] var code = tileRetryWarp(0);
    [code] if (!code) { [tileRetryWarp] code = tileRetryWarp(1); }
    [code] if (code) { [code] return code; }
    [createCanvas,bucket,paintSaved,rampPreset] if (createCanvas(131,79,1)!=1 ||
        !bucket(0,0,1579776,100) || !paintSaved() || !rampPreset(2,0,16777215)) { [] return 3529; }
    [docBytes] var n = docBytes();
    [oraSelectionCRC,paper,n] var initial = oraSelectionCRC(paper[0],n);
    [tilePark] tilePark(0);
    [rampProof] var preview = rampProof(0,0,130,78,75,0);
    [preview] if (!preview) { [] return 3530; }
    [oraSelectionCRC,preview,n] var expected = oraSelectionCRC(preview,n);
    [tilePark] tilePark(0);
    [tileFailAfter] tileFailAfter(1);
    [rampFill] var result = rampFill(0,0,130,78,75);
    [tileFailAfter] tileFailAfter(-1);
    [result,paintDirty,tileReferencePlane,n,initial,oraSelectionCRC,paper] if (
        result || paintDirty() || !tileReferencePlane(0,n,initial) ||
        oraSelectionCRC(paper[0],n)!=initial) { [] return 3531; }
    [rampFill,oraSelectionCRC,paper,n,expected,paintUndo,paintDirty,tileReferencePlane,initial] if (
        rampFill(0,0,130,78,75)!=2 || oraSelectionCRC(paper[0],n)!=expected ||
        !paintUndo() || paintDirty() || !tileReferencePlane(0,n,initial)) { [] return 3532; }
    [] return 0;
}
