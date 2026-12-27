// Free Transform owns temporary buffers until Apply. The document, undo
// ring, autosave and export paths always see the last committed version.
// [0] slot, [1] revision, [2] selection serial, [3] extent token,
// [4] mode (0 paint, 1 paint with mask, 2 mask only),
// [5..9] transformed BGRA, preview composite, selection, mask BGRA source,
// transformed mask. [10] mask BGRA output. [11] pixels differ, [12] mask
// differs, [13] valid preview, [14] timeline, [15] solo, [16..23] geometry.
// [24..27] Space, pan capture and the two pan anchors.
// [28] mask owner, [29] unpublished mask list used by the preview.
buffer warpJob[30];
buffer warpTiles[8448];

unverified proc warpCancel() uses [warp,warpJob,memFree,matteDiscard] {
    [matteDiscard,warpJob] matteDiscard(warpJob[29]);
    [warpJob] warpJob[29] = 0;
    [] var i = 5;
    [i] while (i<=10) {
        [memFree,warpJob,i] memFree(warpJob[i]);
        [warpJob,i] warpJob[i] = 0;
        [i] i = i+1;
    }
    [warp] warp[0] = 0;
    [warp] warp[13] = 0;
    [warpJob] warpJob[13] = 0;
    [warpJob] warpJob[24] = 0;
    [warpJob] warpJob[25] = 0;
    [] return 1;
}

unverified proc warpReset() uses [warp] {
    [warp] warp[5] = 2*warp[1]+warp[3];
    [warp] warp[6] = 2*warp[2]+warp[4];
    [warp] warp[7] = warp[3];
    [warp] warp[8] = warp[4];
    [warp] warp[9] = 0;
    [warp] warp[11] = 0;
    [warp] warp[12] = 0;
    [warp] warp[13] = 0;
    [] return 1;
}

unverified proc warpBounds(p,mode) uses [selection,warp,docWidth,docHeight,tileView,load32] {
    [selection] if (selection[0]) {
        [warp,selection] warp[1] = selection[1];
        [warp,selection] warp[2] = selection[2];
        [warp,selection] warp[3] = selection[3]-selection[1]+1;
        [warp,selection] warp[4] = selection[4]-selection[2]+1;
        [] return 1;
    }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [warp] warp[1] = 0;
    [warp] warp[2] = 0;
    [warp,w] warp[3] = w;
    [warp,h] warp[4] = h;
    // Unpainted parts of an attached mask may carry editable coverage.
    // Include the complete map even where the color plane is transparent.
    [mode] if (mode) { [] return 1; }
    [tileView,p] var src = tileView(p);
    [w] var left = w;
    [h] var top = h;
    [] var right = -1;
    [] var bottom = -1;
    [] var y = 0;
    [y,h] while (y<h) {
        [y,w] var lineStart = y*w;
        [] var x = 0;
        [x,w,load32,src,lineStart] while (x<w && !load32(src,(lineStart+x)*4)) { [x] x = x+1; }
        [x,w] if (x<w) {
            [x,left] if (x<left) { [x] left = x; }
            [y,top] if (y<top) { [y] top = y; }
            [y] bottom = y;
            [w] x = w-1;
            [x,right,load32,src,lineStart] while (x>right && !load32(src,(lineStart+x)*4)) { [x] x = x-1; }
            [x,right] if (x>right) { [x] right = x; }
        }
        [y] y = y+1;
    }
    [bottom] if (bottom<0) { [] return 0; }
    [warp,left] warp[1] = left;
    [warp,top] warp[2] = top;
    [warp,right,left] warp[3] = right-left+1;
    [warp,bottom,top] warp[4] = bottom-top+1;
    [] return 1;
}

// Mask-only edits uncover black. Moving a complete layer and its mask
// together leaves white on the exposed canvas for subsequent painting.
// Encode the latter as inverse gray, so zero outside the sampling grid
// also yields the correct padding under bilinear interpolation.
unverified proc warpPrepareMask(p,mode,n) uses [warpJob,memAlloc,warpMaskSource,warpMaskInput] {
    [warpJob,memAlloc,n] warpJob[8] = memAlloc(n*4);
    [warpJob,memAlloc,n] warpJob[9] = memAlloc(n+4);
    [warpJob,memAlloc,n] warpJob[10] = memAlloc(n*4);
    [warpJob] if (!warpJob[8] || !warpJob[9] || !warpJob[10]) { [] return 0; }
    [warpMaskSource,warpMaskInput,mode,n] return warpMaskSource(warpMaskInput(),mode,n);
}
unverified proc warpMaskInput() uses [warpJob,mattePixels,matteActive] {
    [warpJob] var owner = warpJob[28];
    [mattePixels,owner,matteActive] return mattePixels(owner,matteActive(owner));
}
unverified proc warpMaskSource(src,mode,n) uses [load32,store32,warpJob] {
    [src] if (!src) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,src,i] var value = load32(src,i)%256;
        [mode] if (mode==1) { [value] value = 255-value; }
        [store32,warpJob,i,value] store32(warpJob[8],4*i,4278190080+65793*value);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc warpBegin() uses [warp,warpJob,state,finishStroke,pauseFrames,dismissPickers,cursorHide,layerSlot,layerActive,opacityEditing,stackInfo,selection,warpBounds,revision,selectMap,docWidth,docHeight,docBytes,memAlloc,warpPrepareMask,warpCancel,warpReset,timeline,opacitySolo,slotMap,slotFilter,slotLock,matteEditOwner,matteCanPaint,generatedKind] {
    [warp,state] if (warp[0] || state[19] || state[10] || state[13]) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [pauseFrames] pauseFrames();
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,matteCanPaint] if (p<0 || !matteCanPaint(p)) { [] return 0; }
    [opacityEditing,p,selection,slotMap] var mode = opacityEditing() ? 2 :
        (slotMap(p) && !selection[0] ? 1 : 0);
    [mode,p,stackInfo,slotFilter,slotLock,generatedKind] if (mode!=2 && (generatedKind(p) || slotFilter(p) || stackInfo[2]==p+1 || slotLock(p))) { [] return 0; }
    [warpBounds,p,mode] if (!warpBounds(p,mode)) { [] return 0; }
    [warpJob,p] warpJob[0] = p;
    [warpJob,mode,matteEditOwner,p] warpJob[28] = mode==2 ? matteEditOwner() : p;
    [warpJob,revision] warpJob[1] = revision[0];
    [warpJob,selectMap] warpJob[2] = selectMap[1];
    [warpJob,docWidth,docHeight] warpJob[3] = docWidth()*8192+docHeight();
    [warpJob,mode] warpJob[4] = mode;
    [docBytes] var bytes = docBytes();
    [warpJob,mode,memAlloc,bytes] warpJob[5] = mode!=2 ? memAlloc(bytes) : 0;
    [warpJob,memAlloc,bytes] warpJob[6] = memAlloc(bytes);
    [warpJob,selection,memAlloc,bytes] warpJob[7] = selection[0] ? memAlloc(bytes/4+4) : 0;
    [warpJob,mode,selection,warpPrepareMask,p,bytes] if ((mode!=2 && !warpJob[5]) || !warpJob[6] ||
        (selection[0] && !warpJob[7]) || (mode && !warpPrepareMask(p,mode,bytes/4))) {
        [warpCancel] warpCancel();
        [] return 0;
    }
    [warpJob] warpJob[13] = 0;
    [warpJob,timeline] warpJob[14] = timeline[0];
    [warpJob,opacitySolo] warpJob[15] = opacitySolo();
    [warp] warp[0] = 1;
    [warp] warp[10] = 1;
    [warpReset] return warpReset();
}

unverified proc warpCurrent() uses [warp,warpJob,revision,selectMap,layerSlot,layerActive,docWidth,docHeight,opacityEditing,opacitySolo,timeline,matteEditOwner] {
    [warp,warpJob,revision,selectMap,layerSlot,layerActive,docWidth,docHeight,opacityEditing,opacitySolo,timeline,matteEditOwner]
        return warp[0] && warpJob[1]==revision[0] && warpJob[2]==selectMap[1] &&
        warpJob[0]==layerSlot(layerActive()) && warpJob[3]==docWidth()*8192+docHeight() &&
        (warpJob[4]==2)==opacityEditing() && (warpJob[4]!=2 || warpJob[28]==matteEditOwner()) && warpJob[14]==timeline[0] && warpJob[15]==opacitySolo();
}

// Compare tile rows to the original, including source tiles vacated by a
// move. Unchanged tiles already have the right composite in paper[0].
unverified proc warpTileChanged(t,src,dst,compare,bytes) uses [docColumns,docWidth,docHeight,tileEnd,abiCall] {
    [t,docColumns] var left = t%docColumns()*64;
    [t,docColumns] var y = t/docColumns()*64;
    [docWidth] var stride = docWidth();
    [tileEnd,left,stride,bytes] var width = (tileEnd(left,stride)-left)*bytes;
    [tileEnd,y,docHeight] var end = tileEnd(y,docHeight());
    [y,end] while (y<end) {
        [y,stride,left,bytes] var pos = (y*stride+left)*bytes;
        [abiCall,compare,src,dst,pos,width] if (abiCall(compare,src+pos,dst+pos,width,0,0,0,0)) { [] return 1; }
        [y] y = y+1;
    }
    [] return 0;
}

// Substitute the staged pointers only for the duration of synchronous
// composition. No callbacks, window messages or document edits run here.
// Use the existing compositors, including linked masks, folders and cels.
unverified proc warpCompose(p) uses [layerActive,celLinked,onionCache,warpJob,tileView,paper,copyMem,docBytes,docTiles,layerTile,warpTiles,framePixels,slotMap,putPlaneAt,putSlotMap,slotTag,putSlotTag,matteList,putRecordWord,matteWord,mattePivot] {
    [tileView,p] var src = tileView(p);
    [paper] var canvas = paper[0];
    [p,slotMap] var map = slotMap(p);
    [warpJob] var owner = warpJob[28];
    [matteList,owner] var list = matteList(owner);
    [warpJob] if (warpJob[5]) { [p,warpJob,putPlaneAt] putPlaneAt(p,warpJob[5]); }
    [warpJob] if (warpJob[29]) { [putRecordWord,matteWord,owner,warpJob] putRecordWord(matteWord(owner),warpJob[29]); }
    else { [warpJob] if (warpJob[9]) { [putSlotMap,p,warpJob] putSlotMap(p,warpJob[9]); } }
    [] var ok = 1;
    [warpJob] if (warpJob[14]) {
        // An adjacent cel may use the moving plane's alpha as a mask.
        // Its onion pixels then change without a document revision.
        [layerActive] var index = layerActive();
        [warpJob,index,celLinked,owner] var linked = (warpJob[5] && celLinked(index)) || (owner<0 && warpJob[29]);
        [linked] if (linked) { [onionCache] onionCache[3] = 0; }
        [framePixels] var frame = framePixels();
        [linked] if (linked) { [onionCache] onionCache[3] = 0; }
        [frame] if (frame) { [copyMem,warpJob,frame,docBytes] copyMem(warpJob[6],frame,docBytes()); }
        else { [] ok = 0; }
    } else {
        [paper,warpJob] paper[0] = warpJob[6];
        [copyMem,paper,canvas,docBytes] copyMem(paper[0],canvas,docBytes());
        [docTiles] var count = docTiles();
        [] var t = 0;
        // The projected ink can land outside every changed source tile.
        [mattePivot,matteList,p] var spatial = mattePivot(matteList(p));
        [t,count] while (t<count) {
            [spatial,warpTiles,t] if (spatial || warpTiles[t]) {
                [slotTag,p,t] var tag = slotTag(p,t);
                [putSlotTag,p,t] putSlotTag(p,t,1);
                [layerTile,t] layerTile(t);
                [tag,putSlotTag,p,t] putSlotTag(p,t,tag);
            }
            [t] t = t+1;
        }
        [paper,canvas] paper[0] = canvas;
    }
    [p,src,putPlaneAt] putPlaneAt(p,src);
    [p,map,putSlotMap] putSlotMap(p,map);
    [warpJob] if (warpJob[29]) { [putRecordWord,matteWord,owner,list] putRecordWord(matteWord(owner),list); }
    [ok] return ok;
}

unverified proc warpUnpackMask(dst) uses [warpJob,docBytes,maskByte,load32,store32] {
    [docBytes] var n = docBytes()/4;
    [warpJob] var inverse = warpJob[4]==1;
    [warpJob] var solo = warpJob[15];
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,warpJob,i] var sample = load32(warpJob[10],4*i);
        [sample] var value = sample%256;
        [inverse] if (inverse) {
            // Color alpha already includes fractional coverage at the
            // transformed boundary. Recover the gray value of only the
            // contributing taps to avoid exposing hidden colors twice.
            [sample] var support = sample/16777216;
            [support,value] value = support ? 255-(value*255+support/2)/support : 255;
        }
        [maskByte,i,value,dst] maskByte(dst,i,value);
        [solo] if (solo) { [store32,warpJob,i,value] store32(warpJob[6],4*i,4278190080+65793*value); }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc warpRefresh() uses [warpCurrent,warpJob,warp,warpRaster,warpUnpackMask,tileView,docTiles,symbol,warpTiles,warpTileChanged,warpCompose,memAlloc,docBytes,warpMaskInput,matteList,warpMattePreview] {
    [warpCurrent] if (!warpCurrent()) { [] return 0; }
    [] var i = 0;
    [warpJob,i,warp] while (warpJob[13] && i<8 && warpJob[16+i]==warp[5+i]) { [i] i = i+1; }
    [i] if (i==8) { [] return 1; }
    [warpJob] warpJob[13] = 0;
    [warpJob] var p = warpJob[0];
    [warpJob,tileView,p] var src = warpJob[5] ? tileView(p) : 0;
    [warpJob,warpRaster,src] if (src && !warpRaster(src,warpJob[5],warpJob[7])) { [] return 0; }
    [warpJob] warpJob[11] = 0;
    [warpJob] warpJob[12] = 0;
    [warpJob] if (warpJob[8]) {
        // A failed commit releases the adopted map. Rebuild it from
        // the original gray surface so Apply can be retried safely.
        [warpJob] if (!warpJob[9]) {
            [warpJob,memAlloc,docBytes] warpJob[9] = memAlloc(docBytes()/4+4);
            [warpJob] if (!warpJob[9]) { [] return 0; }
        }
        [warpRaster,warpJob] if (!warpRaster(warpJob[8],warpJob[10],warpJob[7])) { [] return 0; }
        [warpUnpackMask,warpJob] warpUnpackMask(warpJob[9]);
    }
    [docTiles] var count = docTiles();
    [symbol] var compare = symbol("memcmp");
    [] i = 0;
    [i,count] while (i<count) {
        [warpJob,warpTileChanged,i,src,compare] var changed = src && warpTileChanged(i,src,warpJob[5],compare,4);
        [changed] if (changed) { [warpJob] warpJob[11] = 1; }
        [warpJob,warpTileChanged,i,compare,warpMaskInput] var mask = warpJob[9] &&
            warpTileChanged(i,warpMaskInput(),warpJob[9],compare,1);
        [mask] if (mask) { [warpJob] warpJob[12] = 1; }
        [warpTiles,i,changed,mask] warpTiles[i] = changed || mask;
        [i] i = i+1;
    }
    [warpJob,matteList,warpMattePreview,compare] if (warpJob[9] && matteList(warpJob[28]) && !warpMattePreview(compare)) { [] return 0; }
    [warpJob,warpCompose,p] if (!warpJob[15] && !warpCompose(p)) { [] return 0; }
    [] i = 0;
    [i] while (i<8) {
        [warpJob,i,warp] warpJob[16+i] = warp[5+i];
        [i] i = i+1;
    }
    [warpJob] warpJob[13] = 1;
    [] return 1;
}

unverified proc warpPreview() uses [warpRefresh,warpJob] {
    [warpRefresh,warpJob] return warpRefresh() ? warpJob[6] : 0;
}

unverified proc warpIsIdentity() uses [warp] {
    [warp] return warp[5]==2*warp[1]+warp[3] && warp[6]==2*warp[2]+warp[4] &&
        warp[3]==warp[7] && warp[4]==warp[8] && !warp[9] && !warp[11] && !warp[12];
}

unverified proc warpApply() uses [swapVerifyLayers,warpCurrent,warpRefresh,warpIsIdentity,warpCancel,warpJob,opacityState,applyMask,historyMove,editBegin,opacityAdopt,copyMem,tileView,docBytes,docTiles,editTiles,warpTiles,flattenedTag,editCommit,layerCapacity,slotDisabled,putSlotTag,matteInstall,mattePivot,matteList,markStack] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [warpCurrent] if (!warpCurrent()) { [] return 0; }
    [warpIsIdentity] if (warpIsIdentity()) { [warpCancel] return warpCancel(); }
    [warpRefresh] if (!warpRefresh()) { [] return 0; }
    [warpJob] var p = warpJob[0];
    [warpJob] var ptr = warpJob[7];
    // Moving a marquee over an empty area is a selection-only operation.
    [warpJob] if (!warpJob[11] && !warpJob[12]) {
        [ptr] if (ptr) {
            [warpJob] warpJob[7] = 0;
            [applyMask,ptr] applyMask(ptr,0);
        }
        [warpCancel] return warpCancel();
    }
    [warpJob,opacityState,layerCapacity] if (warpJob[12] && !warpJob[29] && opacityState[4]>=102*layerCapacity()) { [] return 0; }
    [editBegin,p,warpJob] editBegin(warpJob[11] ? p : -1);
    [warpJob] if (warpJob[12]) {
        [warpJob] if (warpJob[29]) {
            [matteInstall,warpJob] matteInstall(warpJob[28],warpJob[29]);
            [warpJob] warpJob[29] = 0;
        } else {
            [opacityAdopt,p,warpJob,slotDisabled] if (!opacityAdopt(p,warpJob[9],slotDisabled(p))) { [] return 0; }
            [warpJob] warpJob[9] = 0;
        }
    }
    [warpJob,tileView,p] var dst = warpJob[11] ? tileView(p) : 0;
    [dst] if (dst) { [copyMem,dst,warpJob,docBytes] copyMem(dst,warpJob[5],docBytes()); }
    [docTiles] var count = docTiles();
    [] var i = 0;
    [i,count] while (i<count) {
        [editTiles,i,warpTiles] editTiles[i] = warpTiles[i];
        [warpTiles,i,dst] if (warpTiles[i] && dst) {
            [p,i,flattenedTag,dst,putSlotTag] putSlotTag(p,i,flattenedTag(dst,i));
        }
        [i] i = i+1;
    }
    [dst,mattePivot,matteList,p] if (!dst && mattePivot(matteList(p))) { [markStack] markStack(); }
    // Selection ownership follows the successful history entry only.
    [historyMove,ptr] historyMove[0] = ptr;
    [editCommit] if (!editCommit(1)) {
        [warpJob] warpJob[13] = 0;
        [] return 0;
    }
    [ptr] if (ptr) {
        [warpJob] warpJob[7] = 0;
    }
    [warpCancel] return warpCancel();
}

// A layer move includes every attached map, including disabled rows.
// A stroke in mask-only mode instead changes just the active row.
unverified proc warpMattePreview(compare) uses [warpJob,matteDiscard,matteCopy,matteWithPlane,memFree,load64,docBytes,mattePixels,warpMaskSource,warpRaster,memAlloc,matteBind,matteRow,warpUnpackMask,docTiles,warpTileChanged,warpTiles,warpMaskInput,matteReused,matteList,matteTint,warpTintPlanes] {
    [warpJob] var owner = warpJob[28];
    [matteDiscard,warpJob] matteDiscard(warpJob[29]);
    [warpJob] warpJob[29] = 0;
    [matteCopy,warpJob] var plane = matteCopy(warpJob[9]);
    [plane] if (!plane) { [] return 0; }
    [matteWithPlane,owner,plane] var list = matteWithPlane(owner,plane);
    [list] if (!list) { [memFree,plane] memFree(plane); [] return 0; }
    [warpJob,list] warpJob[29] = list;
    [warpJob,load64,list,matteTint] if (warpJob[4]==2 || (load64(list)==1 && !matteTint(list))) { [] return 1; }
    [] var ok = 1;
    [docBytes] var n = docBytes()/4;
    [] var i = 0;
    [ok,i,load64,list] while (ok && i<load64(list)) {
        [i,load64,list,matteReused,matteList,owner] if (i!=load64(list+8) && !matteReused(matteList(owner),list,i)) {
            [mattePixels,owner,i] var src = mattePixels(owner,i);
            [warpMaskSource,src,n,warpRaster,warpJob] ok = warpMaskSource(src,1,n) && warpRaster(warpJob[8],warpJob[10],0);
            [ok] if (ok) {
                [memAlloc,n] var ptr = memAlloc(n+4);
                [ptr,matteBind,matteRow,list,i] if (!ptr || !matteBind(matteRow(list,i),ptr)) {
                    [ptr] if (ptr) { [memFree,ptr] memFree(ptr); }
                    [] ok = 0;
                } else {
                    [warpUnpackMask,ptr] warpUnpackMask(ptr);
                    [] var t = 0;
                    [t,docTiles] while (t<docTiles()) {
                        [warpTileChanged,t,src,ptr,compare] if (warpTileChanged(t,src,ptr,compare,1)) {
                            [warpTiles,t] warpTiles[t] = 1;
                            [warpJob] warpJob[12] = 1;
                        }
                        [t] t = t+1;
                    }
                }
            }
        }
        [i] i = i+1;
    }
    [warpMaskSource,warpMaskInput,n] warpMaskSource(warpMaskInput(),1,n);
    [ok,matteTint,list,warpTintPlanes,owner,compare] return ok && (!matteTint(list) || warpTintPlanes(owner,list,compare));
}

// Free Transform of an entire layer carries both hint and base planes,
// even when the colorize mask is disabled. Label values are categorical.
unverified proc warpTintPlanes(owner,list,compare) uses [matteTint,matteList,memAlloc,docBytes,matteTintAdopt,memFree,warp,warpRaster,matteTintHints,matteTintBase,docTiles,warpTileChanged,warpTiles,warpJob] {
    [matteTint,matteList,owner] var old = matteTint(matteList(owner));
    [memAlloc,docBytes] var hints = memAlloc(docBytes());
    [memAlloc,docBytes] var base = memAlloc(docBytes());
    [matteTintAdopt,matteTint,list,hints,base] if (!matteTintAdopt(matteTint(list),hints,base)) {
        [hints] if (hints) { [memFree,hints] memFree(hints); }
        [base] if (base) { [memFree,base] memFree(base); }
        [] return 0;
    }
    [warp] var mode = warp[10];
    [warp] warp[10] = 0;
    [warpRaster,matteTintHints,old,hints,matteTintBase,base] var ok = warpRaster(matteTintHints(old),hints,0) && warpRaster(matteTintBase(old),base,0);
    [warp,mode] warp[10] = mode;
    [docTiles] var t = docTiles();
    [ok,t] while (ok && t) {
        [t] t = t-1;
        [warpTileChanged,t,matteTintHints,old,hints,compare,matteTintBase,base] if (warpTileChanged(t,matteTintHints(old),hints,compare,4) ||
            warpTileChanged(t,matteTintBase(old),base,compare,4)) {
            [warpTiles,t] warpTiles[t] = 1;
            [warpJob] warpJob[12] = 1;
        }
    }
    [ok] return ok;
}
