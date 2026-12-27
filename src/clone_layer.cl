// Words +219..223 in each 224-word row and word 113 in the first row
// are copied by the existing stack snapshots and history transactions.
// +219 is a stable identity. +220 is 1 for a clone, 2 for a file and
// 3 for a fill. A clone stores source slot plus 1, expected source UID
// and packed translation in words +221..223. Other kinds own these words.
// Clone identities are distinct from the stamp/clone paint tool.
buffer cloneLayerSerial[1];
buffer cloneLayerLive[1];

unverified proc cloneLayerCount() uses [stackBank,recordWord] {
    [stackBank,recordWord] return stackBank[1] ? recordWord(113) : 0;
}
unverified proc generatedKind(p) uses [layerCapacity,recordWord] {
    [p,layerCapacity,recordWord] return p>=0 && p<layerCapacity() ? recordWord(224*p+220) : 0;
}
unverified proc cloneLayerKind(p) uses [generatedKind] {
    [generatedKind,p] return generatedKind(p)==1;
}
unverified proc cloneLayerUID(p) uses [recordWord] {
    [recordWord,p] return recordWord(224*p+219);
}
unverified proc cloneLayerIssue(p) uses [cloneLayerUID,cloneLayerSerial,putRecordWord] {
    [cloneLayerUID,p] if (!cloneLayerUID(p)) {
        [cloneLayerSerial] cloneLayerSerial[0] = cloneLayerSerial[0]+1;
        [putRecordWord,p,cloneLayerSerial] putRecordWord(224*p+219,cloneLayerSerial[0]);
    }
    [cloneLayerUID,p] return cloneLayerUID(p);
}
unverified proc cloneLayerReset(p) uses [putRecordWord] {
    [p] var at = 224*p+219;
    [] var i = 0;
    [i] while (i<5) { [putRecordWord,at,i] putRecordWord(at+i,0); [i] i = i+1; }
    [] return 1;
}
unverified proc cloneLayerTarget(p) uses [cloneLayerKind,recordWord,layerCapacity,cloneLayerUID,slotFilter] {
    [cloneLayerKind,p] if (!cloneLayerKind(p)) { [] return -1; }
    [recordWord,p] var key = recordWord(224*p+221)-1;
    [key,p,layerCapacity] if (key<0 || key==p || key>=layerCapacity()) { [] return -1; }
    [recordWord,p] var uid = recordWord(224*p+222);
    [uid,cloneLayerUID,key,slotFilter] return uid && uid==cloneLayerUID(key) && !slotFilter(key) ? key : -1;
}
unverified proc cloneLayerSource(index) uses [layerSlot,cloneLayerKind,cloneLayerTarget,layerCount,orderSlot] {
    [layerSlot,index] var p = layerSlot(index);
    [cloneLayerKind,p] if (!cloneLayerKind(p)) { [] return -1; }
    [cloneLayerTarget,p] var target = cloneLayerTarget(p);
    [] var i = 0;
    [target,i,layerCount] while (target>=0 && i<layerCount()) {
        [orderSlot,i,target] if (orderSlot(i)==target) { [i] return i; }
        [i] i = i+1;
    }
    [] return -1;
}
unverified proc cloneLayerPack(dx,dy,effects) uses [] {
    [dx,dy,effects] if (dx< -15360 || dx>15360 || dy< -15360 || dy>15360 || effects<0 || effects>1) { [] return 0; }
    [dx,dy,effects] return dx+16384+32768*(dy+16384+32768*effects);
}
unverified proc cloneLayerOffset(p) uses [cloneLayerKind,recordWord] {
    [cloneLayerKind,p,recordWord] return cloneLayerKind(p) ? recordWord(224*p+223) : 0;
}
// Raw links may form a chain. Rendered links can end only at a paint
// source. This bounds resampling to one master projection and one local
// projection, even across long chains of shifted layers.
unverified proc cloneLayerAccept(p,src,params) uses [layerCapacity,slotFilter,cloneLayerKind,layerCount,cloneLayerTarget] {
    [params,src,layerCapacity,slotFilter,cloneLayerKind] if (!params || src<0 || src>=layerCapacity() || slotFilter(src) ||
        (params>=1073741824 && cloneLayerKind(src))) { [] return 0; }
    [layerCount] var n = layerCount();
    [src,p,n] while (src>=0 && src!=p && n>0) {
        [cloneLayerKind,src] if (!cloneLayerKind(src)) { [] return 1; }
        [cloneLayerTarget,src] src = cloneLayerTarget(src);
        [n] n = n-1;
    }
    [] return 0;
}
unverified proc cloneLayerAssign(p,src,params) uses [cloneLayerIssue,cloneLayerKind,putRecordWord,cloneLayerCount] {
    [cloneLayerIssue,p] cloneLayerIssue(p);
    [cloneLayerKind,p] if (!cloneLayerKind(p)) { [putRecordWord,cloneLayerCount] putRecordWord(113,cloneLayerCount()+1); }
    [putRecordWord,p] putRecordWord(224*p+220,1);
    [putRecordWord,p,src] putRecordWord(224*p+221,src+1);
    [putRecordWord,p,cloneLayerIssue,src] putRecordWord(224*p+222,cloneLayerIssue(src));
    [putRecordWord,p,params] putRecordWord(224*p+223,params);
    [] return 1;
}
unverified proc cloneLayerAdd(source,dx,dy,effects) uses [finishStroke,swapVerifyLayers,layerSlot,cloneLayerPack,cloneLayerAccept,opacityExit,layerInsert,cloneLayerAssign,markStack,editCommit] {
    [finishStroke,swapVerifyLayers] if (!finishStroke() || !swapVerifyLayers()) { [] return 0; }
    [layerSlot,source] var src = layerSlot(source);
    [cloneLayerPack,dx,dy,effects] var params = cloneLayerPack(dx,dy,effects);
    [cloneLayerAccept,src,params] if (!cloneLayerAccept(-1,src,params)) { [] return 0; }
    [opacityExit] opacityExit();
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [cloneLayerAssign,p,src,params] cloneLayerAssign(p,src,params);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc cloneLayerSet(index,source,dx,dy,effects) uses [finishStroke,swapVerifyLayers,layerSlot,cloneLayerPack,cloneLayerKind,cloneLayerAccept,cloneLayerTarget,cloneLayerOffset,opacityExit,editBegin,cloneLayerAssign,markStack,editCommit] {
    [finishStroke,swapVerifyLayers] if (!finishStroke() || !swapVerifyLayers()) { [] return 0; }
    [layerSlot,index] var p = layerSlot(index);
    [layerSlot,source] var src = layerSlot(source);
    [cloneLayerPack,dx,dy,effects] var params = cloneLayerPack(dx,dy,effects);
    [cloneLayerKind,p,cloneLayerAccept,src,params,cloneLayerTarget,cloneLayerOffset] if (!cloneLayerKind(p) || !cloneLayerAccept(p,src,params) ||
        (src==cloneLayerTarget(p) && params==cloneLayerOffset(p))) { [] return 0; }
    [opacityExit] opacityExit();
    [editBegin] editBegin(-1);
    [cloneLayerAssign,p,src,params] cloneLayerAssign(p,src,params);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
// File and fill records are immutable and traced through history. Copy
// their record reference without copying the source layer's identity.
unverified proc generatedCopySlot(p,src) uses [generatedKind,putRecordWord,cloneLayerCount,cloneLayerIssue,recordWord] {
    [generatedKind,src] var kind = generatedKind(src);
    [kind] if (!kind) { [] return 0; }
    [kind] if (kind==1) { [putRecordWord,cloneLayerCount] putRecordWord(113,cloneLayerCount()+1); }
    [cloneLayerIssue,p] cloneLayerIssue(p);
    [] var i = 220;
    [i] while (i<=223) { [putRecordWord,p,i,recordWord,src] putRecordWord(224*p+i,recordWord(224*src+i)); [i] i = i+1; }
    [] return 1;
}
unverified proc cloneLayerLinked(src) uses [cloneLayerCount,layerCount,orderSlot,cloneLayerKind,cloneLayerTarget] {
    [] var i = 0;
    [cloneLayerCount,i,layerCount] while (cloneLayerCount() && i<layerCount()) {
        [orderSlot,i] var p = orderSlot(i);
        [cloneLayerKind,p,cloneLayerTarget,src] if (cloneLayerKind(p) && cloneLayerTarget(p)==src) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}
// A missing source is explicit: do not silently link an unrelated layer
// when its physical slot is reused. Undo restores both sides atomically.
unverified proc generatedDeleteSlot(src) uses [cloneLayerCount,layerCount,orderSlot,cloneLayerKind,cloneLayerTarget,putRecordWord,markStack,cloneLayerReset] {
    [cloneLayerCount] if (cloneLayerCount()) {
        [] var i = 0;
        [i,layerCount] while (i<layerCount()) {
            [orderSlot,i] var p = orderSlot(i);
            [cloneLayerKind,p,cloneLayerTarget,src] if (cloneLayerKind(p) && cloneLayerTarget(p)==src) {
                [putRecordWord,p] putRecordWord(224*p+221,0);
                [markStack] markStack();
            }
            [i] i = i+1;
        }
        [cloneLayerKind,src] if (cloneLayerKind(src)) { [putRecordWord,cloneLayerCount] putRecordWord(113,cloneLayerCount()-1); }
    }
    [cloneLayerReset,src] return cloneLayerReset(src);
}
// Render the source's content before document opacity, visibility, group
// coverage and blend mode. Optionally apply its own masks in source space.
unverified proc cloneLayerInk(p,pos) uses [renderMaskMap,mattePivot,matteProjected,tilePixel,matteColor,tileCoverage,slotLink,brushMix] {
    [renderMaskMap,p] var map = renderMaskMap(p);
    [map,mattePivot] var pivot = map<0 ? mattePivot(-map) : 0;
    [pivot,matteProjected,p,pos,tilePixel] var color = pivot ? matteProjected(p,pos/4,pivot) : tilePixel(p,pos);
    [pivot,map] if (!pivot && map<0) { [matteColor,color,map,pos] color = matteColor(color,-map,pos/4); }
    [tileCoverage,slotLink,p,map,pos] var weight = tileCoverage(slotLink(p),map,pos);
    [weight,brushMix,color] return weight<255 ? brushMix(0,color,weight) : color;
}
unverified proc cloneLayerPixel(p,pos) uses [docWidth,layerCount,cloneLayerKind,cloneLayerOffset,cloneLayerTarget,docHeight,cloneLayerInk,tilePixel] {
    [docWidth] var w = docWidth();
    [pos,w] var x = pos/4%w;
    [pos,w] var y = pos/4/w;
    [layerCount] var n = layerCount();
    [n,cloneLayerKind,p] while (n>0 && cloneLayerKind(p)) {
        [cloneLayerOffset,p] var params = cloneLayerOffset(p);
        [x,params] x = x-(params%32768-16384);
        [y,params] y = y-(params/32768%32768-16384);
        [cloneLayerTarget,p] p = cloneLayerTarget(p);
        [p,x,y,w,docHeight] if (p<0 || x<0 || y<0 || x>=w || y>=docHeight()) { [] return 0; }
        [params] if (params>=1073741824) {
            [cloneLayerKind,p,cloneLayerInk,y,w,x] return cloneLayerKind(p) ? 0 : cloneLayerInk(p,4*(y*w+x));
        }
        [n] n = n-1;
    }
    [n,tilePixel,p,y,w,x] return n ? tilePixel(p,4*(y*w+x)) : 0;
}
// Bake the generated contents while retaining this layer's own masks,
// identity, position in the stack, blend and dependent clone references.
unverified proc cloneLayerBake(index) uses [finishStroke,swapVerifyLayers,layerSlot,cloneLayerKind,cloneLayerAccept,cloneLayerTarget,cloneLayerOffset,opacityExit,editBegin,planeAt,docBytes,store32,cloneLayerPixel,docTiles,putSlotTag,flattenedTag,cloneLayerUID,cloneLayerReset,putRecordWord,cloneLayerCount,markStack,editCommit] {
    [finishStroke,swapVerifyLayers] if (!finishStroke() || !swapVerifyLayers()) { [] return 0; }
    [layerSlot,index] var p = layerSlot(index);
    [cloneLayerKind,p,cloneLayerAccept,cloneLayerTarget,cloneLayerOffset] if (!cloneLayerKind(p) || !cloneLayerAccept(p,cloneLayerTarget(p),cloneLayerOffset(p))) { [] return 0; }
    [opacityExit] opacityExit();
    [editBegin,p] editBegin(p);
    [planeAt,p] var dst = planeAt(p);
    [docBytes] var size = docBytes();
    [] var pos = 0;
    [pos,size] while (pos<size) {
        [store32,dst,pos,cloneLayerPixel,p] store32(dst,pos,cloneLayerPixel(p,pos));
        [pos] pos = pos+4;
    }
    [] var t = 0;
    [t,docTiles] while (t<docTiles()) { [putSlotTag,p,t,flattenedTag,dst] putSlotTag(p,t,flattenedTag(dst,t)); [t] t = t+1; }
    [cloneLayerUID,p] var uid = cloneLayerUID(p);
    [cloneLayerReset,p] cloneLayerReset(p);
    [putRecordWord,p,uid] putRecordWord(224*p+219,uid);
    [putRecordWord,cloneLayerCount] putRecordWord(113,cloneLayerCount()-1);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// Resolve cumulative displacement in the direction of a source edit.
// Out-of-document branches need no paint storage. Raster reads still
// clip at every intermediate boundary if opposite offsets cancel.
unverified proc cloneLayerForward(p,source) uses [layerCount,cloneLayerKind,cloneLayerOffset,cloneLayerTarget,slotLink,cloneLayerPack] {
    [layerCount] var n = layerCount();
    [] var dx = 0;
    [] var dy = 0;
    [n,cloneLayerKind,p] while (n && cloneLayerKind(p)) {
        [cloneLayerOffset,p] var params = cloneLayerOffset(p);
        [dx,params] dx = dx+params%32768-16384;
        [dy,params] dy = dy+params/32768%32768-16384;
        [cloneLayerTarget,p] p = cloneLayerTarget(p);
        [p] if (p<0) { [] return 0; }
        [p,source,params,slotLink] if (p==source || (params>=1073741824 && slotLink(p)==source+1)) {
            [cloneLayerPack,dx,dy,p,source,params] return cloneLayerPack(dx,dy,p==source && params>=1073741824);
        }
        [n] n = n-1;
    }
    [] return 0;
}
// Live translated pixels are composited without allocating a clone
// plane. Projected bounds are also refreshed once per display frame.
unverified proc cloneLayerBrush(pos) uses [editPlane,pen,cloneLayerLive,docWidth,layerCount,orderSlot,cloneLayerForward,docHeight,store32,paper,folderPixel,docColumns] {
    [editPlane] var source = editPlane[0];
    [source,pen] if (source<0 || !pen[0]) { [] return 0; }
    [cloneLayerLive] cloneLayerLive[0] = 1;
    [] var i = 0;
    [docWidth] var w = docWidth();
    [i,layerCount] while (i<layerCount()) {
        [orderSlot,i] var p = orderSlot(i);
        [cloneLayerForward,p,source] var d = cloneLayerForward(p,source);
        [d] if (d) {
            [pos,w,d] var x = pos/4%w+d%32768-16384;
            [pos,w,d] var y = pos/4/w+d/32768%32768-16384;
            [x,y,w,docHeight] if (x>=0 && y>=0 && x<w && y<docHeight()) {
                [y,w,x] var offset = 4*(y*w+x);
                [store32,paper,offset,folderPixel,y,docColumns,x] store32(paper[0],offset,folderPixel(offset,y/64*docColumns()+x/64));
            }
        }
        [i] i = i+1;
    }
    [] return 1;
}
// Mark at most four translated tiles per dirty source tile. The value
// three distinguishes derived redraws from the original paint changes.
// Must run AFTER tilePrepare and BEFORE historyStore.
unverified proc cloneLayerDirty(d) uses [docTiles,docColumns,editTiles,docWidth,docHeight] {
    [] var t = 0;
    [docTiles] var n = docTiles();
    [docColumns] var cols = docColumns();
    [t,n] while (t<n) {
        [editTiles,t] if (editTiles[t] && editTiles[t]!=3) {
            [t,cols,d] var x = t%cols*64+d%32768-16384;
            [t,cols,d] var y = t/cols*64+d/32768%32768-16384;
            [x,y,docWidth,docHeight] if (x+63>=0 && y+63>=0 && x<docWidth() && y<docHeight()) {
                [y] var row = y<0 ? 0 : y/64;
                [row,y,docHeight] while (row<=(y+63)/64 && row*64<docHeight()) {
                    [x] var col = x<0 ? 0 : x/64;
                    [col,x,cols] while (col<=(x+63)/64 && col<cols) {
                        [row,cols,col] var k = row*cols+col;
                        [editTiles,k] if (!editTiles[k]) { [editTiles,k] editTiles[k] = 3; }
                        [col] col = col+1;
                    }
                    [row] row = row+1;
                }
            }
        }
        [t] t = t+1;
    }
    [] return 1;
}
unverified proc cloneLayerRedraw(slot) uses [cloneLayerCount,docTiles,editTiles,matteSpatial,markStack,layerCount,cloneLayerForward,orderSlot,cloneLayerDirty] {
    [cloneLayerCount] if (!cloneLayerCount()) { [] return 0; }
    [] var t = 0;
    [t,docTiles,editTiles] while (t<docTiles() && !editTiles[t]) { [t] t = t+1; }
    [t,docTiles] if (t>=docTiles()) { [] return 0; }
    [slot,matteSpatial] if (slot<0 || matteSpatial()) { [markStack] return markStack(); }
    [] var i = 0;
    [] var changed = 0;
    [i,layerCount] while (i<layerCount()) {
        [cloneLayerForward,orderSlot,i,slot] var d = cloneLayerForward(orderSlot(i),slot);
        [d] if (d) { [cloneLayerDirty,d] changed = cloneLayerDirty(d); }
        [i] i = i+1;
    }
    [changed] return changed;
}

// One reusable 8-bit plane only when a caller requests contiguous bytes.
// A subsequent layerRead invalidates the borrowed view.
buffer cloneLayerWindow[1];
unverified proc cloneLayerView(p) uses [cloneLayerKind,cloneLayerWindow,memAlloc,maxPlaneBytes,docBytes,store32,cloneLayerPixel] {
    [cloneLayerKind,p] if (!cloneLayerKind(p)) { [] return 0; }
    [cloneLayerWindow] if (!cloneLayerWindow[0]) { [cloneLayerWindow,memAlloc,maxPlaneBytes] cloneLayerWindow[0] = memAlloc(maxPlaneBytes()); }
    [cloneLayerWindow] var dst = cloneLayerWindow[0];
    [dst] if (!dst) { [] return 0; }
    [] var i = 0;
    [docBytes] var size = docBytes();
    [i,size] while (i<size) { [store32,dst,i,cloneLayerPixel,p] store32(dst,i,cloneLayerPixel(p,i)); [i] i = i+4; }
    [dst] return dst;
}

// Inverse translation of one destination tile intersects at most four
// source tiles. Respect clipping at intermediate clone boundaries. Colorize
// or transform masks can generate pixels outside the raw source occupancy.
unverified proc cloneLayerOccupies(p,tile) uses [cloneLayerCount,cloneLayerKind,layerGenerated,mattePivot,matteList,docColumns,docWidth,docHeight,tileEnd,layerCount,cloneLayerOffset,cloneLayerTarget,slotTag] {
    [cloneLayerCount,cloneLayerKind,p] if (!cloneLayerCount() || !cloneLayerKind(p)) { [layerGenerated,p] return layerGenerated(p); }
    [mattePivot,matteList,p] if (mattePivot(matteList(p))) { [] return 1; }
    [docColumns] var cols = docColumns();
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [tile,cols] var left = tile%cols*64;
    [tile,cols] var top = tile/cols*64;
    [tileEnd,left,w] var right = tileEnd(left,w)-1;
    [tileEnd,top,h] var bottom = tileEnd(top,h)-1;
    [layerCount] var n = layerCount();
    [n,cloneLayerKind,p] while (n && cloneLayerKind(p)) {
        [cloneLayerOffset,p] var d = cloneLayerOffset(p);
        [cloneLayerTarget,p] p = cloneLayerTarget(p);
        [p] if (p<0) { [] return 0; }
        [d] var dx = d%32768-16384;
        [d] var dy = d/32768%32768-16384;
        [left,dx] left = left-dx;
        [right,dx] right = right-dx;
        [top,dy] top = top-dy;
        [bottom,dy] bottom = bottom-dy;
        [right,bottom,left,w,top,h] if (right<0 || bottom<0 || left>=w || top>=h) { [] return 0; }
        [left] if (left<0) { [] left = 0; }
        [top] if (top<0) { [] top = 0; }
        [right,w] if (right>=w) { [w] right = w-1; }
        [bottom,h] if (bottom>=h) { [h] bottom = h-1; }
        [d,layerGenerated,p] if (d>=1073741824 && layerGenerated(p)) { [] return 1; }
        [n] n = n-1;
    }
    [n] if (!n) { [] return 0; }
    [top,cols] var a = top/64*cols;
    [bottom,cols] var b = bottom/64*cols;
    [slotTag,p,a,left,right,b] return slotTag(p,a+left/64) || slotTag(p,a+right/64) ||
        slotTag(p,b+left/64) || slotTag(p,b+right/64);
}

// Commit a replacement raster after editBegin(p) and updating the file
// or fill metadata. The caller owns src. A failed commit rolls back both
// the new directory and metadata. This never writes generated clone pixels.
unverified proc generatedCommitPixels(p,src) uses [layerCapacity,editPlane,generatedKind,tileRollback,cloneLayerIssue,planeAt,copyMem,docBytes,docTiles,putSlotTag,flattenedTag,editTiles,editCommit] {
    [p,layerCapacity,editPlane] if (p<0 || p>=layerCapacity() || editPlane[0]!=p) { [] return 0; }
    [generatedKind,p] var kind = generatedKind(p);
    [src,kind] if (!src || (kind!=2 && kind!=3)) { [tileRollback,p] return tileRollback(p); }
    [cloneLayerIssue,p] cloneLayerIssue(p);
    [planeAt,p] var dst = planeAt(p);
    [src,dst] if (src!=dst) { [copyMem,dst,src,docBytes] copyMem(dst,src,docBytes()); }
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [putSlotTag,p,t,flattenedTag,dst] putSlotTag(p,t,flattenedTag(dst,t));
        [editTiles,t] editTiles[t] = 1;
    }
    [editCommit] return editCommit(1);
}
