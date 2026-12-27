// A transparency mask is a private, padded byte plane. White reveals the
// associated layer. The layer's BGRA plane and any linked alpha source are
// independent. Pointers are immutable after a command or stroke commits.
//
// A paint history entry already owns its stack metadata. Share unchanged
// masks with those snapshots and duplicate layers until the next edit.
// Reserve for the live stack, 100 historical versions and one staged canvas.
buffer opacityState[6]; // edit slot + 1, wet map, gray surface, surface key, pool size, solo

unverified proc opacityEditing() uses [opacityState,stackInfo,orderSlot,slotMap,slotDisabled,folderContains,layerActive,matteEnabled,matteActive,matteEffectKind] {
    [stackInfo,opacityState] if (!stackInfo[0] || !opacityState[0]) { [] return 0; }
    [opacityState] if (opacityState[0]<0) {
        [opacityState] var group = opacityState[0];
        [folderContains,group,layerActive,matteEnabled,matteActive] return folderContains(-group,layerActive()) && matteEnabled(group,matteActive(group));
    }
    [stackInfo,orderSlot] var p = orderSlot(stackInfo[1]);
    [opacityState,p,slotMap,slotDisabled,matteEffectKind,matteActive] return opacityState[0]==p+1 && slotMap(p) && !slotDisabled(p) && matteEffectKind(p,matteActive(p))<2;
}
unverified proc opacityExit() uses [finishStroke,opacityState] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [opacityState] var changed = opacityState[0]!=0;
    [opacityState] opacityState[0] = 0;
    [opacityState] opacityState[5] = 0;
    [changed] return changed;
}
unverified proc opacityAdopt(p,ptr,disabled) uses [opacityState,layerCapacity,putPooledMap,putSlotMap,putSlotDisabled] {
    [p,ptr,disabled,opacityState,layerCapacity] if (p<0 || p>=layerCapacity() || !ptr || disabled<0 || disabled>1 || opacityState[4]>=102*layerCapacity()) { [] return 0; }
    [opacityState,ptr,putPooledMap] putPooledMap(opacityState[4],ptr);
    [opacityState] opacityState[4] = opacityState[4]+1;
    [p,ptr,putSlotMap] putSlotMap(p,ptr);
    [p,disabled,putSlotDisabled] putSlotDisabled(p,disabled);
    [] return 1;
}
// Accounting already visited the current stack and every retained stack.
// The same set protects shared masks when a branch or its prefix retires.
unverified proc opacityCollect(reset) uses [historyPreview,opacitySweep] {
    [reset] if (!reset) { [historyPreview] historyPreview(100,4096); }
    [opacitySweep,reset] return opacitySweep(reset);
}

// Call after publishing the new stack and undo counts. An abandoned
// redo branch, an evicted snapshot and a flattened stack are all handled.
unverified proc opacitySweep(reset) uses [opacityState,historyHasMask,opacityEditing,memFree,pooledMap,putPooledMap,matteSweep,sourceSweep] {
    [reset,opacityEditing] if (reset || !opacityEditing()) { [opacityState] opacityState[0] = 0; [opacityState] opacityState[5] = 0; }
    [] var kept = 0;
    [] var i = 0;
    [i,opacityState] while (i<opacityState[4]) {
        [i,pooledMap] var ptr = pooledMap(i);
        [reset,historyHasMask,ptr] if (!reset && historyHasMask(ptr,0)) {
            [kept,ptr,putPooledMap] putPooledMap(kept,ptr);
            [kept] kept = kept+1;
        } else {
            [opacityState,ptr] if (opacityState[3]==ptr) { [opacityState] opacityState[3] = 0; }
            [memFree,ptr] memFree(ptr);
        }
        [i] i = i+1;
    }
    [opacityState,kept] opacityState[4] = kept;
    [matteSweep,reset] matteSweep(reset);
    [sourceSweep,reset] sourceSweep(reset);
    [] return 1;
}

unverified proc opacityGray(pixel) uses [maskLuma] {
    [maskLuma,pixel] return maskLuma(pixel/65536%256,pixel/256%256,pixel%256);
}

// Stroke engines see opaque gray pixels, including for smudge and wet
// pickup. The compositor always sees the original color plane, modulated
// by the live coverage map. Cache at most one expanded full-size surface.
unverified proc brushSurface(p) uses [opacityState,planeAt] {
    [opacityState,p,planeAt] return opacityState[1] ? opacityState[2] : planeAt(p);
}
unverified proc opacityExpand(p) uses [maxPlaneBytes,opacityState,memAlloc,docBytes,store32,load32,slotMap,mattePixels,matteActive] {
    [opacityState] if (!opacityState[2]) { [opacityState,memAlloc,maxPlaneBytes] opacityState[2] = memAlloc(maxPlaneBytes()); }
    [opacityState] if (!opacityState[2]) { [] return 0; }
    [opacityState,mattePixels,matteActive,slotMap,p] var old = opacityState[0]<0 ? mattePixels(opacityState[0],matteActive(opacityState[0])) : slotMap(p);
    [old] if (!old) { [] return 0; }
    [opacityState,old] if (opacityState[3]!=old) {
        [docBytes] var n = docBytes()/4;
        [] var i = 0;
        [i,n] while (i<n) {
            [store32,opacityState,i,load32,old] store32(opacityState[2],i*4,4278190080+(load32(old,i)%256)*65793);
            [i] i = i+1;
        }
        [opacityState,old] opacityState[3] = old;
    }
    [opacityState] return opacityState[2];
}

// Isolation is strictly for the viewport and eyedropper. It never changes
// the document, project preview, exports, animation or clipboard.
unverified proc opacitySolo() uses [opacityState,opacityEditing] {
    [opacityState,opacityEditing] return opacityState[5] && opacityEditing();
}
unverified proc opacityPixels() uses [opacitySolo,opacityExpand,layerSlot,layerActive] {
    [opacitySolo,opacityExpand,layerSlot,layerActive] return opacitySolo() ? opacityExpand(layerSlot(layerActive())) : 0;
}
unverified proc opacityDown(p) uses [opacityState,opacityExpand,memAlloc,docBytes,copyMem,editBegin,editPlane,original,layerCapacity,slotMap,putSlotMap,matteList,matteDown] {
    [opacityState,p] var owner = opacityState[0]<0 ? opacityState[0] : p;
    [matteList,owner] if (matteList(owner)) { [matteDown,p,owner] return matteDown(p,owner); }
    [opacityExpand,p,opacityState,layerCapacity] if (!opacityExpand(p) || opacityState[4]>=102*layerCapacity()) { [] return 0; }
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var ptr = memAlloc(n+4);
    [ptr] if (!ptr) { [] return 0; }
    [copyMem,ptr,p,n,slotMap] copyMem(ptr,slotMap(p),n);
    [editBegin] editBegin(-1);
    [editPlane,p] editPlane[0] = p;
    [copyMem,original,opacityState,n] copyMem(original[0],opacityState[2],n*4);
    [opacityState,ptr] opacityState[1] = ptr;
    [opacityState,ptr] opacityState[3] = ptr;
    [p,ptr,putSlotMap] putSlotMap(p,ptr);
    [] return 1;
}
unverified proc opacityUp(changed) uses [editPlane,opacityState,opacityAdopt,editCommit,memFree,abiCall,symbol,docBytes,load64,stackBank,putSlotMap,matteState,matteUp] {
    [matteState] if (matteState[2]) { [matteUp,changed] return matteUp(changed); }
    [editPlane] var p = editPlane[0];
    [editPlane] editPlane[0] = -1;
    [opacityState] var ptr = opacityState[1];
    [opacityState] opacityState[1] = 0;
    [p,load64,stackBank] var old = load64(stackBank[3]+1792*p+40);
    [changed,abiCall,symbol,old,ptr,docBytes] if (!changed || !abiCall(symbol("memcmp"),old,ptr,docBytes()/4,0,0,0,0)) {
        [p,old,putSlotMap] putSlotMap(p,old);
        [opacityState,old] opacityState[3] = old;
        [memFree,ptr] memFree(ptr);
        [] return 0;
    }
    [opacityAdopt,p,ptr] opacityAdopt(p,ptr,0);
    [editCommit] return editCommit(0);
}

// Bake only the attached coverage into the premultiplied raster. Linked
// alpha, layer opacity, blending and the selection remain independent.
unverified proc opacityBake(p) uses [stackInfo,editBegin,docBytes,load32,brushMix,store32,markStack,docTiles,editCommit,slotFilter,slotLock,slotDisabled,planeAt,slotMap,putSlotMap,slotTag,putSlotTag,putRecordWord,matteWord,generatedKind] {
    [stackInfo,p,slotFilter,slotLock,slotDisabled,generatedKind] if (generatedKind(p) || slotFilter(p) || stackInfo[2]==p+1 || slotLock(p) || slotDisabled(p)) { [] return 0; }
    [editBegin,p] editBegin(p);
    [p,planeAt] var pixels = planeAt(p);
    [p,slotMap] var ptr = slotMap(p);
    [docBytes] var n = docBytes()/4;
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,ptr,i] var value = load32(ptr,i)%256;
        [value] if (value<255) {
            [store32,pixels,i,brushMix,load32,value] store32(pixels,4*i,brushMix(0,load32(pixels,4*i),value));
        }
        [i] i = i+1;
    }
    [p,putSlotMap] putSlotMap(p,0);
    [putRecordWord,matteWord,p] putRecordWord(matteWord(p),0);
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [p,i,slotTag] if (slotTag(p,i)==2) { [p,i,putSlotTag] putSlotTag(p,i,1); }
        [i] i = i+1;
    }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// IDs 0 and 1 reveal/hide the entire layer. 2 and 9 copy the current
// selection. 5 inverts the whole mask. 10 and 11 fill through selection.
unverified proc opacityBuild(id,old) uses [docWidth,docHeight,memAlloc,abiCall,symbol,selectionWeight,load32,maskByte,brushChannel] {
    [docWidth] var w = docWidth();
    [docHeight,w] var n = docHeight()*w;
    [memAlloc,n] var ptr = memAlloc(n+4);
    [ptr] if (!ptr) { [] return 0; }
    [id] if (id<2) {
        [id] if (!id) { [abiCall,symbol,ptr,n] abiCall(symbol("memset"),ptr,255,n,0,0,0,0); }
        [ptr] return ptr;
    }
    [] var i = 0;
    [i,n] while (i<n) {
        [id,load32,old,i,selectionWeight,w] var value = id==5 ? 255-load32(old,i)%256 : selectionWeight(i%w,i/w);
        [id] if (id>=10) {
            [brushChannel,load32,old,i,id,value] value = brushChannel(load32(old,i)%256,id==11 ? 255 : 0,value);
        }
        [maskByte,ptr,i,value] maskByte(ptr,i,value);
        [i] i = i+1;
    }
    [ptr] return ptr;
}

unverified proc opacityCommand(id) uses [opacityEditing,opacityExpand,finishStroke,layerSlot,layerActive,selection,opacityState,editBegin,editCommit,markLayer,opacityBake,memAlloc,docBytes,copyMem,applyMask,opacityBuild,opacityAdopt,memFree,abiCall,symbol,slotMap,slotDisabled,putSlotMap,putSlotDisabled,layerCapacity,matteList,matteCommand,matteFits,docWidth,docHeight] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [id,p] if (id<0 || id>12 || p<0) { [] return 0; }
    [opacityState,opacityEditing,p] var owner = opacityState[0]<0 && opacityEditing() ? opacityState[0] : p;
    [matteList,owner] if (matteList(owner)) { [matteCommand,owner,id] return matteCommand(owner,id); }
    [p,slotMap] var old = slotMap(p);
    [id,old,selection] if ((id<=2 && old) || (id>=3 && !old) || ((id==2 || id==9) && !selection[0])) { [] return 0; }
    [id,matteFits,docWidth,docHeight] if (id<=2 && !matteFits(docWidth(),docHeight(),1)) { [] return 0; }
    [id] if (id==12) {
        [opacityEditing,opacityExpand,p] if (!opacityEditing() || !opacityExpand(p)) { [] return 0; }
        [opacityState] opacityState[5] = !opacityState[5];
        [] return 1;
    }
    [id] if (id==3) {
        [opacityState] opacityState[5] = 0;
        [p,slotDisabled] if (slotDisabled(p)) { [] return 0; }
        [opacityState,p] opacityState[0] = opacityState[0]==p+1 ? 0 : p+1;
        [] return 1;
    }
    [id] if (id==6) {
        [memAlloc,docBytes] var mask = memAlloc(docBytes()/4+4);
        [mask] if (!mask) { [] return 0; }
        [copyMem,mask,old,docBytes] copyMem(mask,old,docBytes()/4);
        [applyMask,mask] return applyMask(mask,0);
    }
    [id] if (id==7) { [opacityBake,p] return opacityBake(p); }
    [id] if (id==4 || id==8) {
        [editBegin] editBegin(-1);
        [id] if (id==8) { [p,putSlotMap] putSlotMap(p,0); }
        [p,id,putSlotDisabled,slotDisabled] putSlotDisabled(p,id==4 && !slotDisabled(p));
        [markLayer,p] markLayer(p);
        [editCommit] return editCommit(1);
    }
    [id,p,opacityState,slotDisabled,layerCapacity] if ((id>=10 && slotDisabled(p)) || opacityState[4]>=102*layerCapacity()) { [] return 0; }
    [opacityBuild,id,old] var ptr = opacityBuild(id,old);
    [ptr] if (!ptr) { [] return 0; }
    [old,abiCall,symbol,ptr,docBytes] if (old && !abiCall(symbol("memcmp"),ptr,old,docBytes()/4,0,0,0,0)) {
        [memFree,ptr] memFree(ptr);
        [] return 0;
    }
    [editBegin] editBegin(-1);
    [opacityAdopt,p,ptr,slotDisabled] opacityAdopt(p,ptr,slotDisabled(p));
    [id] if (id<=2) { [opacityState,p] opacityState[0] = p+1; }
    [markLayer,p] markLayer(p);
    [editCommit] return editCommit(1);
}
