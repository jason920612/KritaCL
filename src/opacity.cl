// A transparency mask is a private, padded byte plane. White reveals the
// associated layer. The layer's BGRA plane and any linked alpha source are
// independent. Pointers are immutable after a command or stroke commits.
//
// A paint history entry already owns its stack metadata. Share unchanged
// masks with those snapshots and duplicate layers until the next edit.
// At most 12 live maps, 12 per undo/redo step, and 12 staged canvas maps.
buffer opacityPool[168];
buffer opacityState[6]; // edit slot + 1, wet map, gray surface, surface key, pool size, solo

unverified proc opacityEditing() uses [opacityState,stackInfo] {
    [stackInfo] var p = stackInfo[2+stackInfo[1]];
    [opacityState,p,stackInfo] return opacityState[0]==p+1 && stackInfo[2468+p] && !stackInfo[2480+p];
}
unverified proc opacityExit() uses [paintUp,opacityState] {
    [paintUp] paintUp();
    [opacityState] var changed = opacityState[0]!=0;
    [opacityState] opacityState[0] = 0;
    [opacityState] opacityState[5] = 0;
    [changed] return changed;
}
unverified proc opacityAdopt(p,ptr,disabled) uses [stackInfo,opacityState,opacityPool] {
    [p,ptr,disabled,opacityState] if (p<0 || p>=12 || !ptr || disabled<0 || disabled>1 || opacityState[4]>=168) { [] return 0; }
    [opacityPool,opacityState,ptr] opacityPool[opacityState[4]] = ptr;
    [opacityState] opacityState[4] = opacityState[4]+1;
    [stackInfo,p,ptr] stackInfo[2468+p] = ptr;
    [stackInfo,p,disabled] stackInfo[2480+p] = disabled;
    [] return 1;
}
unverified proc opacityRetained(ptr) uses [stackInfo,historyCursor,historyStack] {
    [] var p = 0;
    [p] while (p<12) {
        [stackInfo,p,ptr] if (stackInfo[2468+p]==ptr) { [] return 1; }
        [p] p = p+1;
    }
    [historyCursor] var i = 12-historyCursor[1];
    [i,historyCursor] while (i<12+historyCursor[2]) {
        [historyCursor,i] var row = ((historyCursor[0]+i)%12)*32234+2468;
        [] p = 0;
        [p] while (p<12) {
            [historyStack,row,p,ptr] if (historyStack[row+p]==ptr) { [] return 1; }
            [p] p = p+1;
        }
        [i] i = i+1;
    }
    [] return 0;
}

// Call after publishing the new stack and undo counts. An abandoned
// redo branch, an evicted snapshot and a flattened stack are all handled.
unverified proc opacityCollect(reset) uses [opacityState,opacityPool,opacityRetained,opacityEditing,memFree] {
    [reset,opacityEditing] if (reset || !opacityEditing()) { [opacityState] opacityState[0] = 0; [opacityState] opacityState[5] = 0; }
    [] var kept = 0;
    [] var i = 0;
    [i,opacityState] while (i<opacityState[4]) {
        [opacityPool,i] var ptr = opacityPool[i];
        [reset,opacityRetained,ptr] if (!reset && opacityRetained(ptr)) {
            [opacityPool,kept,ptr] opacityPool[kept] = ptr;
            [kept] kept = kept+1;
        } else {
            [opacityState,ptr] if (opacityState[3]==ptr) { [opacityState] opacityState[3] = 0; }
            [memFree,ptr] memFree(ptr);
        }
        [i] i = i+1;
    }
    [opacityState,kept] opacityState[4] = kept;
    [] return 1;
}

unverified proc opacityGray(pixel) uses [maskLuma] {
    [maskLuma,pixel] return maskLuma(pixel/65536%256,pixel/256%256,pixel%256);
}

// Stroke engines see opaque gray pixels, including for smudge and wet
// pickup. The compositor always sees the original color plane, modulated
// by the live coverage map. Cache at most one expanded 36 MiB surface.
unverified proc brushSurface(p) uses [opacityState,planes] {
    [opacityState,planes,p] return opacityState[1] ? opacityState[2] : planes[p];
}
unverified proc opacityExpand(p) uses [opacityState,memAlloc,stackInfo,docBytes,store32,load32] {
    [opacityState] if (!opacityState[2]) { [opacityState,memAlloc] opacityState[2] = memAlloc(37748736); }
    [opacityState] if (!opacityState[2]) { [] return 0; }
    [stackInfo,p] var old = stackInfo[2468+p];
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
unverified proc opacityDown(p) uses [opacityState,opacityExpand,memAlloc,docBytes,copyMem,stackInfo,editBegin,editPlane,original] {
    [opacityExpand,p,opacityState] if (!opacityExpand(p) || opacityState[4]>=168) { [] return 0; }
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var ptr = memAlloc(n+4);
    [ptr] if (!ptr) { [] return 0; }
    [copyMem,ptr,stackInfo,p,n] copyMem(ptr,stackInfo[2468+p],n);
    [editBegin] editBegin(-1);
    [editPlane,p] editPlane[0] = p;
    [copyMem,original,opacityState,n] copyMem(original[0],opacityState[2],n*4);
    [opacityState,ptr] opacityState[1] = ptr;
    [opacityState,ptr] opacityState[3] = ptr;
    [stackInfo,p,ptr] stackInfo[2468+p] = ptr;
    [] return 1;
}
unverified proc opacityUp(changed) uses [editPlane,opacityState,editStack,stackInfo,opacityAdopt,editCommit,memFree,abiCall,symbol,docBytes] {
    [editPlane] var p = editPlane[0];
    [editPlane] editPlane[0] = -1;
    [opacityState] var ptr = opacityState[1];
    [opacityState] opacityState[1] = 0;
    [editStack,p] var old = editStack[2468+p];
    [changed,abiCall,symbol,old,ptr,docBytes] if (!changed || !abiCall(symbol("memcmp"),old,ptr,docBytes()/4,0,0,0,0)) {
        [stackInfo,p,old] stackInfo[2468+p] = old;
        [opacityState,old] opacityState[3] = old;
        [memFree,ptr] memFree(ptr);
        [] return 0;
    }
    [opacityAdopt,p,ptr] opacityAdopt(p,ptr,0);
    [editCommit] return editCommit(0);
}

// Bake only the attached coverage into the premultiplied raster. Linked
// alpha, layer opacity, blending and the selection remain independent.
unverified proc opacityBake(p) uses [stackInfo,editBegin,planes,docBytes,load32,brushMix,store32,markStack,docTiles,editCommit] {
    [stackInfo,p] if (stackInfo[2492+p] || stackInfo[1202]==p+1 || stackInfo[3014+p] || stackInfo[2480+p]) { [] return 0; }
    [editBegin,p] editBegin(p);
    [planes,p] var pixels = planes[p];
    [stackInfo,p] var ptr = stackInfo[2468+p];
    [docBytes] var n = docBytes()/4;
    [] var i = 0;
    [i,n] while (i<n) {
        [load32,ptr,i] var value = load32(ptr,i)%256;
        [value] if (value<255) {
            [store32,pixels,i,brushMix,load32,value] store32(pixels,4*i,brushMix(0,load32(pixels,4*i),value));
        }
        [i] i = i+1;
    }
    [stackInfo,p] stackInfo[2468+p] = 0;
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [stackInfo,p,i] if (stackInfo[3050+2432*p+i]==2) { [stackInfo,p,i] stackInfo[3050+2432*p+i] = 1; }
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

unverified proc opacityCommand(id) uses [opacityEditing,opacityExpand,paintUp,layerSlot,layerActive,stackInfo,selection,opacityState,editBegin,editCommit,markLayer,opacityBake,memAlloc,docBytes,copyMem,applyMask,opacityBuild,opacityAdopt,memFree,abiCall,symbol] {
    [paintUp] paintUp();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [id,p] if (id<0 || id>12 || p<0) { [] return 0; }
    [stackInfo,p] var old = stackInfo[2468+p];
    [id,old,selection] if ((id<=2 && old) || (id>=3 && !old) || ((id==2 || id==9) && !selection[0])) { [] return 0; }
    [id] if (id==12) {
        [opacityEditing,opacityExpand,p] if (!opacityEditing() || !opacityExpand(p)) { [] return 0; }
        [opacityState] opacityState[5] = !opacityState[5];
        [] return 1;
    }
    [id] if (id==3) {
        [opacityState] opacityState[5] = 0;
        [stackInfo,p] if (stackInfo[2480+p]) { [] return 0; }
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
        [id] if (id==8) { [stackInfo,p] stackInfo[2468+p] = 0; }
        [stackInfo,p,id] stackInfo[2480+p] = id==4 && !stackInfo[2480+p];
        [markLayer,p] markLayer(p);
        [editCommit] return editCommit(1);
    }
    [id,stackInfo,p,opacityState] if ((id>=10 && stackInfo[2480+p]) || opacityState[4]>=168) { [] return 0; }
    [opacityBuild,id,old] var ptr = opacityBuild(id,old);
    [ptr] if (!ptr) { [] return 0; }
    [old,abiCall,symbol,ptr,docBytes] if (old && !abiCall(symbol("memcmp"),ptr,old,docBytes()/4,0,0,0,0)) {
        [memFree,ptr] memFree(ptr);
        [] return 0;
    }
    [editBegin] editBegin(-1);
    [opacityAdopt,p,ptr,stackInfo] opacityAdopt(p,ptr,stackInfo[2480+p]);
    [id] if (id<=2) { [opacityState,p] opacityState[0] = p+1; }
    [markLayer,p] markLayer(p);
    [editCommit] return editCommit(1);
}
