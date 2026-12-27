// Swap transactions do not change any directory until the last I/O
// completes. The pending list contains pairs (cell address, new owner).
// On success retire the old owners. On failure discard only the staged
// ones. At no time can a short write overwrite a reachable disk slot.
//
// Target store, outstanding evictions, list, length, capacity, migrating.
buffer swapPlan[6];

unverified proc swapTiles() uses [tileCount,tileHistoryCount,canvasHistoryTiles] {
    [tileCount,tileHistoryCount] var sum = tileCount()+tileHistoryCount();
    [] var i = 0;
    [i] while (i<100) {
        [sum,canvasHistoryTiles,i] sum = sum+canvasHistoryTiles(i);
        [i] i = i+1;
    }
    [sum] return sum;
}
unverified proc swapRamTiles() uses [swapTiles,swapDiskTiles] {
    [swapTiles,swapDiskTiles] return swapTiles()-swapDiskTiles();
}

unverified proc swapBeginPlan(target,need,capacity,migrating) uses [swapPlan,memAlloc,swapReject,load64] {
    [swapPlan,need,capacity] if (swapPlan[2] || need<0 || capacity<need) { [swapReject] return swapReject(1); }
    [need,target,load64] if (need && (!target || need>load64(target+16)-load64(target+24))) {
        [swapReject] return swapReject(3);
    }
    [swapPlan,memAlloc,capacity] swapPlan[2] = memAlloc(16*(capacity+1));
    [swapPlan] if (!swapPlan[2]) { [swapReject] return swapReject(1); }
    [swapPlan,target] swapPlan[0] = target;
    [swapPlan,need] swapPlan[1] = need;
    [swapPlan] swapPlan[3] = 0;
    [swapPlan,capacity] swapPlan[4] = capacity;
    [swapPlan,migrating] swapPlan[5] = migrating;
    [] return 1;
}

unverified proc swapRecord(cell,next) uses [swapPlan,store64,swapDrop,swapReject] {
    [next] if (!next) { [] return 0; }
    [swapPlan] if (swapPlan[3]>=swapPlan[4]) {
        [swapDrop,swapPlan,next] swapDrop(swapPlan[0],next);
        [swapReject] return swapReject(1);
    }
    [swapPlan] var at = swapPlan[2]+16*swapPlan[3];
    [store64,at,cell] store64(at,cell);
    [store64,at,next] store64(at+8,next);
    [swapPlan] swapPlan[3] = swapPlan[3]+1;
    [] return 1;
}

unverified proc swapFinishPlan(ok) uses [swapPlan,swapState,swapDrop,load64,store64,memFree,swapReject] {
    [ok,swapPlan] if (ok && swapPlan[1]) { [swapReject] ok = swapReject(3); }
    [swapPlan] while (swapPlan[3]) {
        [swapPlan] swapPlan[3] = swapPlan[3]-1;
        [swapPlan] var at = swapPlan[2]+16*swapPlan[3];
        [load64,at] var cell = load64(at);
        [load64,at] var next = load64(at+8);
        [ok] if (ok) {
            [swapDrop,swapState,load64,cell] swapDrop(swapState[0],load64(cell));
            [store64,cell,next] store64(cell,next);
        } else { [swapDrop,swapPlan,next] swapDrop(swapPlan[0],next); }
    }
    [memFree,swapPlan] memFree(swapPlan[2]);
    [swapPlan] swapPlan[2] = 0;
    [ok] return ok;
}

// If the destination is a new store, transfer every old disk tile.
// Promote the ones in the hot end of the walk back into memory.
unverified proc swapVisit(dir,n) uses [swapPlan,swapState,load64,swapMapped,swapReadBlock,swapRecord,swapWriteBlock,memAlloc,memFree,swapReject] {
    [dir] if (!dir) { [] return 1; }
    [swapState] var s = swapState[0];
    [n,swapPlan] while (n>0 && (swapPlan[1] || swapPlan[5])) {
        [n] n = n-1;
        [dir,n] var cell = dir+8*n;
        [load64,cell] var ptr = load64(cell);
        [ptr] if (ptr>0) {
            [swapMapped,s,ptr] var scratch = swapMapped(s,ptr);
            [scratch,swapPlan] if (scratch && swapPlan[5]) {
                [swapPlan,swapState,memAlloc] var dst = swapPlan[1] ? swapState[8] : memAlloc(16384);
                [dst] if (!dst) { [swapReject] return swapReject(1); }
                [swapReadBlock,s,ptr,dst] if (!swapReadBlock(s,ptr,dst)) {
                    [swapPlan] if (!swapPlan[1]) { [memFree,dst] memFree(dst); }
                    [] return 0;
                }
                [dst] ptr = dst;
                [swapPlan,swapRecord,cell,dst] if (!swapPlan[1] && !swapRecord(cell,dst)) { [] return 0; }
            }
            [swapPlan,scratch] if (swapPlan[1] && (!scratch || swapPlan[5])) {
                [swapRecord,cell,swapWriteBlock,swapPlan,ptr] if (!swapRecord(cell,swapWriteBlock(swapPlan[0],ptr))) { [] return 0; }
                [swapPlan] swapPlan[1] = swapPlan[1]-1;
            }
        }
    }
    [] return 1;
}

unverified proc swapVisitRow(slot) uses [tileSaved,tileState,swapVisit,canvasSwapDir,canvasSwapCount,undoRowBytes,historySpan] {
    [tileSaved,slot] if (tileSaved[slot]) { [swapVisit,tileState,slot,undoRowBytes,historySpan] return swapVisit(tileState[1]+undoRowBytes()*slot,historySpan[slot]); }
    [swapVisit,canvasSwapDir,slot,canvasSwapCount] return swapVisit(canvasSwapDir(slot),canvasSwapCount(slot));
}

// A pinned writer gathered an independent prior image. Its superseded
// dirty blocks are about to be freed, so do not evict them in place of
// real retained data or charge them a second time.
unverified proc swapVisitLayer(p,edited) uses [tileState,swapVisit,swapPlan,load64,planeState,tileDirBytes,tileCapacity] {
    [tileState,p,tileDirBytes] var dir = tileState[0]+tileDirBytes()*p;
    [p,edited,planeState] if (p!=edited || planeState(p)!=2) { [swapVisit,dir,tileCapacity] return swapVisit(dir,tileCapacity()); }
    [] var at = 0;
    [at,swapPlan,tileDirBytes] while (at<tileDirBytes() && swapPlan[1]) {
        [load64,tileState,at,swapVisit,dir] if (!load64(tileState[2]+at) && !swapVisit(dir+at,1)) { [] return 0; }
        [at] at = at+8;
    }
    [] return 1;
}

// Oldest undo first, then farthest redo, parked layers, active layer,
// and finally the newly staged image. Changing the limits also relocates
// disk tiles on both branches. A new edit skips rows it will retire.
unverified proc swapWalk(skip,active,edited) uses [historyCursor,swapVisitRow,swapVisitLayer,swapPlan,layerCapacity] {
    [historyCursor] var head = historyCursor[0];
    [historyCursor,skip] var i = historyCursor[1]-skip;
    [i,swapPlan] while (i>0 && (swapPlan[1] || swapPlan[5])) {
        [swapVisitRow,head,i] if (!swapVisitRow((head+100-i)%100)) { [] return 0; }
        [i] i = i-1;
    }
    [swapPlan,historyCursor] i = swapPlan[5] ? historyCursor[2] : 0;
    [i] while (i>0) {
        [i] i = i-1;
        [swapVisitRow,head,i] if (!swapVisitRow((head+i)%100)) { [] return 0; }
    }
    [] i = 0;
    [i,swapPlan,layerCapacity] while (i<layerCapacity() && (swapPlan[1] || swapPlan[5])) {
        [i,active,swapVisitLayer,edited] if (i!=active && !swapVisitLayer(i,edited)) { [] return 0; }
        [i] i = i+1;
    }
    [active,swapVisitLayer,edited] return active<0 || swapVisitLayer(active,edited);
}

// Apply a folder change or disk disable atomically even with an existing
// redo branch. Do not close or reuse the old file until every tile has
// been read, checked, and copied to its new home.
unverified proc swapConfigure(ram,scratch,folder) uses [pen,abiCall,symbol,memAlloc,memFree,copyMem,swapTakeError,swapState,swapReject,swapOpenStore,swapTiles,swapBeginPlan,swapFinishPlan,swapWalk,layerActive,layerSlot,swapCloseStore,tileState] {
    [swapTakeError] swapTakeError();
    [pen,ram,scratch] if (pen[0] || ram<1 || ram>4096 || scratch<0 || scratch>16384) { [swapReject] return swapReject(5); }
    [] var copy = 0;
    [folder] if (folder) {
        [abiCall,symbol,folder] var length = abiCall(symbol("strnlen"),folder,1024,0,0,0,0,0);
        [length] if (!length || length>=1024) { [swapReject] return swapReject(5); }
        [memAlloc,length] copy = memAlloc(length+1);
        [copy] if (!copy) { [swapReject] return swapReject(1); }
        [copyMem,copy,folder,length] copyMem(copy,folder,length);
    }
    [swapOpenStore,scratch,copy] var target = swapOpenStore(scratch,copy);
    [target,scratch] if (!target && scratch) { [memFree,copy] memFree(copy); [] return 0; }
    [tileState,swapTiles] var total = tileState[0] ? swapTiles() : 0;
    [scratch,total,ram] var need = scratch && total>64*ram ? total-64*ram : 0;
    [total] if (total) {
        [swapBeginPlan,target,need,total] var ok = swapBeginPlan(target,need,total,1);
        [ok] if (ok) {
            [swapFinishPlan,swapWalk,layerSlot,layerActive] ok = swapFinishPlan(swapWalk(0,layerSlot(layerActive()),-1));
        }
        [ok] if (!ok) {
            [swapCloseStore,target] swapCloseStore(target);
            [memFree,copy] memFree(copy);
            [] return 0;
        }
    }
    [swapCloseStore,swapState] swapCloseStore(swapState[0]);
    [memFree,swapState] memFree(swapState[1]);
    [swapState,target] swapState[0] = target;
    [swapState,copy] swapState[1] = copy;
    [swapState,ram] swapState[2] = ram;
    [swapState,scratch] swapState[3] = scratch;
    [] return 1;
}

// Count RAM that is about to leave the stack. It must never be written
// just to discard it on the first successful edit after Undo.
unverified proc swapResidentCount(dir,n) uses [load64,swapState,swapMapped] {
    [dir] if (!dir) { [] return 0; }
    [] var total = 0;
    [n] while (n>0) {
        [n] n = n-1;
        [load64,dir,n] var ptr = load64(dir+8*n);
        [ptr,swapMapped,swapState] if (ptr>0 && !swapMapped(swapState[0],ptr)) { [total] total = total+1; }
    }
    [total] return total;
}

unverified proc swapRowRam(slot) uses [tileSaved,swapResidentCount,tileState,canvasSwapDir,canvasSwapCount,undoRowBytes,historySpan] {
    [tileSaved,slot] if (tileSaved[slot]) { [swapResidentCount,tileState,slot,undoRowBytes,historySpan] return swapResidentCount(tileState[1]+undoRowBytes()*slot,historySpan[slot]); }
    [swapResidentCount,canvasSwapDir,slot,canvasSwapCount] return swapResidentCount(canvasSwapDir(slot),canvasSwapCount(slot));
}

// When a native alias is pinned, the prepared prior directory replaces
// the old committed bytes on dirty tiles instead of transferring them.
unverified proc swapPinnedOld(p) uses [tileState,load64,swapMapped,swapState,tileDirBytes] {
    [tileState,p,tileDirBytes] var live = tileState[0]+tileDirBytes()*p;
    [] var total = 0;
    [] var at = 0;
    [at,tileDirBytes] while (at<tileDirBytes()) {
        [load64,tileState,at] if (load64(tileState[2]+at)) {
            [load64,live,at] var ptr = load64(live+at);
            [ptr,swapMapped,swapState] if (ptr>0 && !swapMapped(swapState[0],ptr)) { [total] total = total+1; }
        }
        [at] at = at+8;
    }
    [total] return total;
}

// Newly transformed layers have separate ownership until commit. Spill
// excess tiles as soon as each layer is ready so a full 8K image need not
// coexist with a RAM copy of every other new layer. If a later step fails,
// freeCanvasSlot releases these blocks without touching the old document.
unverified proc swapStageLayer(dir,n,staged) uses [swapState,tileTally,swapRamMiB,swapOpenStore,swapBeginPlan,swapFinishPlan,swapVisit] {
    [swapState] if (!swapState[3]) { [] return 0; }
    [staged,tileTally,dir,n] var total = staged+tileTally(dir,n);
    [total,swapRamMiB] var excess = total-64*swapRamMiB();
    [excess] if (excess<=0) { [total] return total; }
    [swapState] if (!swapState[0]) { [swapState,swapOpenStore] swapState[0] = swapOpenStore(swapState[3],swapState[1]); }
    [swapState,swapBeginPlan,excess,swapFinishPlan,swapVisit,dir,n] if (!swapState[0] || !swapBeginPlan(swapState[0],excess,excess,0) ||
        !swapFinishPlan(swapVisit(dir,n))) { [] return -1; }
    [total,excess] return total-excess;
}

// Called before historyReserve, and before any irreversible canvas
// change. Staged new data and the complete old branch coexist here.
unverified proc swapBeforeEdit(p,canvas) uses [swapCheckPlane,swapState,swapTakeError,swapRamTiles,swapRamMiB,tileTally,tileState,swapPinnedOld,historyCursor,historySteps,swapRowRam,swapOpenStore,swapBeginPlan,swapWalk,swapVisit,swapFinishPlan,layerSlot,layerActive,planeState,tileCapacity,canvasSwapCount] {
    [swapState] if (!swapState[3]) { [] return 1; }
    [swapTakeError] swapTakeError();
    [p,swapCheckPlane] if (p>=0 && !swapCheckPlane(p,1)) { [] return 0; }
    [swapRamTiles,swapRamMiB] var need = swapRamTiles()-swapRamMiB()*64;
    // swapRamTiles subtracts all disk slots, including staged owners.
    // Adding the full staged count therefore charges only its RAM tiles.
    [canvas] if (canvas) { [need,tileTally,canvas,canvasSwapCount] need = need+tileTally(canvas,canvasSwapCount(100)); }
    else {
        [need,tileTally,tileState,tileCapacity] need = need+tileTally(tileState[2],tileCapacity());
        [p,planeState] if (planeState(p)==2) {
            [need,tileTally,tileState,swapPinnedOld,p,tileCapacity] need = need+tileTally(tileState[3],tileCapacity())-swapPinnedOld(p);
        }
    }
    [need] if (need<=0) { [] return 1; }
    [historyCursor] var head = historyCursor[0];
    [historyCursor,historySteps] var skip = historyCursor[1]>=historySteps() ? 1 : 0;
    [skip] if (skip) { [need,swapRowRam,head,historyCursor] need = need-swapRowRam((head+100-historyCursor[1])%100); }
    [] var i = 0;
    [i,historyCursor,need] while (i<historyCursor[2] && need>0) {
        [need,swapRowRam,head,i] need = need-swapRowRam((head+i)%100);
        [i] i = i+1;
    }
    [need] if (need<=0) { [] return 1; }
    [swapState] if (!swapState[0]) { [swapState,swapOpenStore] swapState[0] = swapOpenStore(swapState[3],swapState[1]); }
    [swapState,swapBeginPlan,need] if (!swapState[0] || !swapBeginPlan(swapState[0],need,need,0)) { [] return 0; }
    [swapWalk,skip,layerSlot,layerActive,p] var ok = swapWalk(skip,layerSlot(layerActive()),p);
    [ok,canvas] if (ok && canvas) { [swapVisit,canvas,canvasSwapCount] ok = swapVisit(canvas,canvasSwapCount(100)); }
    [ok,canvas] if (ok && !canvas) {
        [swapVisit,tileState,tileCapacity] ok = swapVisit(tileState[3],tileCapacity()) && swapVisit(tileState[2],tileCapacity());
    }
    [swapFinishPlan,ok] return swapFinishPlan(ok);
}

// A verified read can promote the tile if pressure has subsided. At the
// limit its read-only page stays file-backed. Read all requested slots
// before changing even a single owner or any logical document state.
unverified proc swapFetch(dir,n) uses [swapState,swapDiskTiles,swapTakeError,swapRamMiB,swapRamTiles,swapBeginPlan,swapFinishPlan,swapPlan,load64,swapMapped,swapReadBlock,swapReject,swapRecord,memAlloc,memFree] {
    [dir,swapDiskTiles] if (!dir || !swapDiskTiles()) { [] return 1; }
    [swapTakeError] swapTakeError();
    [swapRamMiB,swapRamTiles] var free = swapRamMiB()*64-swapRamTiles();
    [free] if (free<0) { [] free = 0; }
    [swapState] var s = swapState[0];
    [swapBeginPlan,s,free,n] if (!swapBeginPlan(s,0,free<n ? free : n,0)) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [dir,i] var cell = dir+8*i;
        [load64,cell] var ptr = load64(cell);
        [swapMapped,s,ptr] if (swapMapped(s,ptr)) {
            [swapPlan,free] var promote = swapPlan[3]<free;
            [promote,memAlloc,swapState] var dst = promote ? memAlloc(16384) : swapState[8];
            [dst] if (!dst) { [swapReject] swapReject(1); [swapFinishPlan] return swapFinishPlan(0); }
            [swapReadBlock,s,ptr,dst] if (!swapReadBlock(s,ptr,dst)) {
                [promote] if (promote) { [memFree,dst] memFree(dst); }
                [swapFinishPlan] return swapFinishPlan(0);
            }
            [promote,swapRecord,cell,dst] if (promote && !swapRecord(cell,dst)) { [swapFinishPlan] return swapFinishPlan(0); }
        }
        [i] i = i+1;
    }
    [swapFinishPlan] return swapFinishPlan(1);
}

// A merge or flatten can hide an upper plane in its physical slot.
// Validate it before a previous stack makes it visible again, even
// when the modified plane's own history row happens to be all in RAM.
unverified proc swapCheckRestored(slot) uses [load64,tileState,layerCount,layerSlot,swapCheckPlane,savedRecord,undoRowBytes,undoHeader] {
    [tileState,slot,undoRowBytes,undoHeader] var row = tileState[1]+undoRowBytes()*slot+undoHeader(slot);
    [load64,row] var count = load64(row);
    [] var i = 0;
    [i,count] while (i<count) {
        [load64,i,savedRecord,slot] var p = load64(savedRecord(slot,i));
        [] var j = 0;
        [j,layerCount,layerSlot,p] while (j<layerCount() && layerSlot(j)!=p) { [j] j = j+1; }
        [j,layerCount,swapCheckPlane,p] if (j==layerCount() && !swapCheckPlane(p,0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc swapFetchHistory(slot) uses [swapDiskTiles,swapCheckRestored,canvasSwapDir,swapFetch,tileSaved,tileState,canvasSwapCount,undoRowBytes,historySpan] {
    [swapDiskTiles] if (!swapDiskTiles()) { [] return 1; }
    [swapCheckRestored,slot] if (!swapCheckRestored(slot)) { [] return 0; }
    [tileSaved,slot] if (tileSaved[slot]) { [swapFetch,tileState,slot,undoRowBytes,historySpan] return swapFetch(tileState[1]+undoRowBytes()*slot,historySpan[slot]); }
    [swapFetch,canvasSwapDir,slot,canvasSwapCount] return swapFetch(canvasSwapDir(slot),canvasSwapCount(slot));
}

// File loads cannot borrow the current document's scratch slots. The
// caller installs these directories only after every new write succeeds.
// The old file stays alive through retirement of both history stacks.
unverified proc swapStageDocument(dirs) uses [swapState,swapRamMiB,tileTally,swapOpenStore,swapBeginPlan,swapVisit,swapFinishPlan,swapCloseStore,swapTakeError,layerCapacity,tileCapacity] {
    [swapTakeError] swapTakeError();
    [swapState] if (!swapState[3]) { [] return 1; }
    [tileTally,dirs,swapRamMiB,layerCapacity,tileCapacity] var need = tileTally(dirs,tileCapacity()*layerCapacity())-64*swapRamMiB();
    [need] if (need<=0) { [] return 1; }
    [swapOpenStore,swapState] var target = swapOpenStore(swapState[3],swapState[1]);
    [target] if (!target) { [] return 0; }
    [swapBeginPlan,target,need,swapFinishPlan,swapVisit,dirs,layerCapacity,tileCapacity] if (!swapBeginPlan(target,need,need,0) ||
        !swapFinishPlan(swapVisit(dirs,tileCapacity()*layerCapacity()))) {
        [swapCloseStore,target] swapCloseStore(target);
        [] return 0;
    }
    [swapState,target] swapState[7] = target;
    [] return 1;
}

unverified proc swapInstallDocument() uses [swapState,swapCloseStore,load64] {
    [swapCloseStore,swapState] swapCloseStore(swapState[0]);
    [swapState] swapState[0] = swapState[7];
    [swapState] swapState[7] = 0;
    [swapState] swapState[4] = 0;
    [swapState,load64] swapState[5] = swapState[0] ? load64(swapState[0]+24) : 0;
    [] return 1;
}

// Validate current document tiles before encoding a working file or a
// recovery copy. Damage confined to an old history row must not prevent
// saving the live painting. Never change the hot set during a save.
unverified proc swapVerifyLayers() uses [swapDiskTiles,layerCount,layerSlot,swapCheckPlane] {
    [swapDiskTiles] if (!swapDiskTiles()) { [] return 1; }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [swapCheckPlane,layerSlot,i] if (!swapCheckPlane(layerSlot(i),0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// A modified block can become the next clean owner. Verify its mapped
// source before committing so bad bytes cannot acquire a fresh checksum.
// Brush strokes only pay for changed blocks, even on a large image.
unverified proc swapCheckPlane(p,dirtyOnly) uses [swapDiskTiles,tileState,load64,swapState,swapMapped,swapReadBlock,tileDirBytes] {
    [swapDiskTiles] if (!swapDiskTiles()) { [] return 1; }
    [swapState] var s = swapState[0];
    [tileState,p,tileDirBytes] var live = tileState[0]+tileDirBytes()*p;
    [] var at = 0;
    [at,tileDirBytes] while (at<tileDirBytes()) {
        [dirtyOnly,tileState,load64,at] if (!dirtyOnly || load64(tileState[2]+at)) {
            [load64,live,at] var ptr = load64(live+at);
            [swapMapped,s,ptr,swapReadBlock,swapState] if (swapMapped(s,ptr) &&
                !swapReadBlock(s,ptr,swapState[8])) { [] return 0; }
        }
        [at] at = at+8;
    }
    [] return 1;
}
