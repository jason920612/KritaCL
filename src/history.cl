// Rows use 64 or 128 KiB for the directory, document fields, twelve slot
// records and packed tags. Each additional twelve slots uses a 32 or 64 KiB
// extension. The table is reserved by layerReserve before any edit can change a slot.
// Earlier rows need only their original pages. Undoing the insertion
// which introduced a new page first restores its unused slot order.
buffer historyPages[100];
buffer historyPolicy[2];
buffer historyWarning[1];
buffer historyMove[1];    // pending selection, still owned by warp until commit
buffer historyMaskSize[100];
buffer historyStartSize[1];
buffer historyPresent[100];

unverified proc historySteps() uses [historyPolicy] {
    [historyPolicy] return historyPolicy[0] ? historyPolicy[0] : 12;
}
unverified proc historyMiB() uses [historyPolicy] {
    [historyPolicy] return historyPolicy[1] ? historyPolicy[1] : 480;
}
unverified proc historyValid(steps,mib) uses [] {
    [steps,mib] return steps>=1 && steps<=100 && mib>=1 && mib<=4096;
}

unverified proc historyPage(slot,page) uses [stackBank,tileState,undoPageBytes,undoRowBytes,undoHeader] {
    [page,stackBank,slot,tileState,undoPageBytes,undoRowBytes,undoHeader] return page ? stackBank[6]+((page-1)*100+slot)*undoPageBytes() :
        tileState[1]+undoRowBytes()*slot+undoHeader(slot)+128;
}
unverified proc savedRecord(slot,p) uses [historyPage] {
    [historyPage,slot,p] return historyPage(slot,p/12)+(p%12)*1792;
}

// Tags are grouped by tile, with one two-bit field per layer. Keep
// the low bit of the first page for repainting in either direction.
unverified proc historyTransfer(slot,save) uses [tileState,store64,editStack,stackInfo,load64,historyPages,historyPage,stackBank,copyMem,load32,editTiles,store32,undoRowBytes,tileCapacity,undoHeader,historySpan] {
    [tileState,slot,undoRowBytes] var row = tileState[1]+undoRowBytes()*slot;
    [] var i = 0;
    [i] while (i<11) {
        [row,i,undoHeader,slot] var at = row+undoHeader(slot)+8*i;
        [save] if (save) { [store64,at,editStack,i] store64(at,editStack[i]); }
        else {
            [stackInfo,i] var old = stackInfo[i];
            [stackInfo,i,load64,at] stackInfo[i] = load64(at);
            [store64,at,old] store64(at,old);
        }
        [i] i = i+1;
    }
    [] var page = 0;
    [page,historyPages,slot] while (page<historyPages[slot]) {
        [historyPage,slot,page] var block = historyPage(slot,page);
        [stackBank,page] var live = stackBank[1]+21504*page;
        [stackBank,page] var scratch = stackBank[3]+21504*page;
        [save] if (!save) {
            [copyMem,scratch,live] copyMem(scratch,live,21504);
            [copyMem,live,block] copyMem(live,block,21504);
        }
        [copyMem,block,scratch] copyMem(block,scratch,21504);
        [block] var codes = block+21504;
        [stackBank,save,page,tileCapacity] var source = stackBank[save ? 4 : 2]+page*(48*tileCapacity());
        [] i = 0;
        [i,historySpan,slot] while (i<historySpan[slot]) {
            [save,load32,codes,i] var word = save ? 0 : load32(codes,i*4);
            [save,page,editTiles,i,word] var packed = save ? (!page && editTiles[i]) : word%2;
            [] var weight = 2;
            [i] var offset = 4*i;
            [offset,tileCapacity] while (offset<(48*tileCapacity())) {
                [packed,weight,load32,source,offset] packed = packed+weight*load32(source,offset);
                [save] if (!save) { [store32,source,offset,word,weight] store32(source,offset,word/weight%4); }
                [offset,tileCapacity] offset = offset+(4*tileCapacity());
                [weight] weight = weight*4;
            }
            [store32,codes,i,packed] store32(codes,i*4,packed);
            [i] i = i+1;
        }
        [page] page = page+1;
    }
    [row] return row;
}

unverified proc historyStore(slot) uses [historyPresent,historyPages,layerCapacity,historyMaskSize,historyStartSize,historyTransfer] {
    [historyPresent,slot] historyPresent[slot] = 1;
    [historyPages,slot,layerCapacity] historyPages[slot] = layerCapacity()/12;
    [historyMaskSize,slot,historyStartSize] historyMaskSize[slot] = historyStartSize[0];
    [historyTransfer,slot] return historyTransfer(slot,1);
}

unverified proc historySwap(slot,outgoing) uses [historyMaskSize,historyTransfer] {
    [historyMaskSize,slot,outgoing] historyMaskSize[slot] = outgoing;
    [historyTransfer,slot] return historyTransfer(slot,0);
}

// One hash entry per distinct mask. A worst case of 102 masks per
// slot including staging keeps the open-addressed table below half full.
buffer historyEpoch[1];
buffer historyUsage[1];
buffer historyRaw[1]; // detached RGBA16 source needed in the current extent

unverified proc historyHasMask(ptr,insert) uses [historyEpoch,maskEpoch,maskKey,putMaskKey,putMaskEpoch,layerCapacity] {
    [ptr] if (!ptr) { [] return 1; }
    [ptr,layerCapacity] var key = (ptr/16+ptr/16384)%(256*layerCapacity());
    [historyEpoch] var stamp = historyEpoch[0];
    [key,stamp,maskEpoch] while (maskEpoch(key)==stamp) {
        [key,ptr,maskKey] if (maskKey(key)==ptr) { [] return 1; }
        [key,layerCapacity] key = (key+1)%(256*layerCapacity());
    }
    [insert] if (insert) {
        [key,ptr,putMaskKey] putMaskKey(key,ptr);
        [key,stamp,putMaskEpoch] putMaskEpoch(key,stamp);
    }
    [] return 0;
}

// Merge and flatten leave the former upper layers in their physical
// slots. If only a saved stack needs one, count it against history.
unverified proc historyLayerCost(p) uses [historyEpoch,tileState,tileTally,planeEpoch,putPlaneEpoch,planeExtent,layerCapacity,tileDirBytes,tileCapacity] {
    [p,historyEpoch,planeEpoch,layerCapacity] if (p<0 || p>=layerCapacity() || planeEpoch(p)==historyEpoch[0]) { [] return 0; }
    [p,historyEpoch,putPlaneEpoch] putPlaneEpoch(p,historyEpoch[0]);
    [p,tileTally,tileState,planeExtent,tileDirBytes,tileCapacity] return planeExtent(p) ? 16384*tileTally(tileState[0]+tileDirBytes()*p,tileCapacity()) : 0;
}

unverified proc historyRowCost(slot) uses [historyMaskSize,tileSaved,canvasHistoryBytes,movedSelection,tileState,historyPlane,historyLayerCost,load64,historyHasMask,historyPages,savedRecord,undoRowBytes,pageCharge,undoHeader,matteCost,matteState,sourcePool,sourceCost] {
    [historyMaskSize,slot] var size = historyMaskSize[slot];
    [tileSaved,slot,canvasHistoryBytes,historyPages,pageCharge] var bytes = (historyPages[slot]+1)*pageCharge(slot)+16384*tileSaved[slot]+canvasHistoryBytes(slot);
    [movedSelection,slot] if (movedSelection[slot*8+7]) { [bytes,size] bytes = bytes+size; }
    [tileState,slot,undoRowBytes,undoHeader] var row = tileState[1]+undoRowBytes()*slot+undoHeader(slot);
    [historyPlane,slot] var plane = historyPlane[slot];
    [plane] if (plane>=0) { [bytes,historyLayerCost,plane] bytes = bytes+historyLayerCost(plane); }
    [load64,row] var count = load64(row);
    [] var i = 0;
    [i,count] while (i<count) {
        [load64,i,savedRecord,slot] var p = load64(savedRecord(slot,i));
        [bytes,historyLayerCost,p] bytes = bytes+historyLayerCost(p);
        [load64,p,savedRecord,slot] var ptr = load64(savedRecord(slot,p)+40);
        [sourcePool] if (sourcePool[0]) { [bytes,sourceCost,savedRecord,slot,p] bytes = bytes+sourceCost(savedRecord(slot,p)); }
        [load64,savedRecord,slot,p] var list = load64(savedRecord(slot,p)+120);
        [list] if (list) { [bytes,matteCost,list,size] bytes = bytes+matteCost(list,size); }
        else { [historyHasMask,ptr] if (!historyHasMask(ptr,1)) { [bytes,size] bytes = bytes+size; } }
        [i] i = i+1;
    }
    [matteState] if (matteState[0]) {
        [bytes,matteCost,load64,savedRecord,slot,size] bytes = bytes+matteCost(load64(savedRecord(slot,0)+1744),size);
        [] i = 0;
        [i,historyPages,slot] while (i<historyPages[slot]*12) {
            [savedRecord,slot,i] var record = savedRecord(slot,i);
            [load64,record] if (load64(record+912)) { [bytes,matteCost,load64,record,size] bytes = bytes+matteCost(load64(record+1736),size); }
            [i] i = i+1;
        }
    }
    [bytes] return bytes;
}

// Evaluate from the kept ends. The next redo must stay reachable before
// any later redo, and the newest undo before any older undo. Shrinking
// retires the oldest undo first, then the most distant redo. No operation
// is split. The preview and real trim share exactly the same traversal.
unverified proc historyWindow(steps,mib,futureCount) uses [historyValid,historyEpoch,historyHasMask,stackInfo,historyCursor,historyRowCost,historyUsage,historyDeepBytes,historyRaw,historyPlane,load64,tileState,orderSlot,putPlaneEpoch,slotMap,undoRowBytes,undoHeader,matteList,matteCost,matteState,layerCapacity,folderExists,sourcePool,sourceCost,stackBank] {
    [historyValid,steps,mib] if (!historyValid(steps,mib)) { [] return -1; }
    [historyEpoch] historyEpoch[0] = historyEpoch[0]+1;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,orderSlot] var p = orderSlot(i);
        [p,historyEpoch,putPlaneEpoch] putPlaneEpoch(p,historyEpoch[0]);
        [sourcePool] if (sourcePool[0]) { [sourceCost,stackBank,p] sourceCost(stackBank[1]+1792*p); }
        [matteList,p] if (matteList(p)) { [matteCost,matteList,p] matteCost(matteList(p),0); }
        else { [historyHasMask,slotMap,p] historyHasMask(slotMap(p),1); }
        [i] i = i+1;
    }
    [matteState] if (matteState[0]) {
        [matteCost,matteList] matteCost(matteList(-1000000),0);
        [] i = 1;
        [i,layerCapacity] while (i<=layerCapacity()) {
            [folderExists,i] if (folderExists(i)) { [matteCost,matteList,i] matteCost(matteList(-i),0); }
            [i] i = i+1;
        }
    }
    [historyDeepBytes] var raw = historyDeepBytes();
    [historyRaw] historyRaw[0] = 0;
    [] var local = 1;
    [mib] var remaining = mib*1048576;
    [historyCursor] var cursor = historyCursor[0];
    [] var redo = 0;
    [] var undo = 0;
    [historyUsage] historyUsage[0] = 0;
    [undo,redo,steps,historyCursor,futureCount] while (undo+redo<steps && undo+redo<historyCursor[1]+futureCount) {
        [redo,futureCount] var future = redo<futureCount;
        [cursor,future,redo,undo] var slot = (cursor+(future ? redo : 99-undo))%100;
        [historyRowCost,slot] var cost = historyRowCost(slot);
        // A canvas boundary swaps the source too. Search each direction
        // only as far as that boundary, and bill a detached source once.
        [future,undo] if (!future && !undo) { [] local = 1; }
        [historyPlane,slot] if (historyPlane[slot]== -2) { [] local = 0; }
        [raw,local,historyRaw,load64,tileState,slot,undoRowBytes,undoHeader] if (raw && local && !historyRaw[0] &&
            load64(tileState[1]+undoRowBytes()*slot+undoHeader(slot)+2*8)) {
            [cost,raw] cost = cost+raw;
            [historyRaw] historyRaw[0] = 1;
        }
        [cost,remaining] if (cost>remaining) { [undo,redo] return undo*1000+redo; }
        [historyUsage,cost] historyUsage[0] = historyUsage[0]+cost;
        [remaining,cost] remaining = remaining-cost;
        [future] if (future) { [redo] redo = redo+1; }
        else { [undo] undo = undo+1; }
    }
    [undo,redo] return undo*1000+redo;
}

// A single too-large next redo cuts off all later redos. Re-evaluate
// from scratch so previously visited shared masks do not undercount the
// undo side. A preview never changes any cursor or owned pointer.
unverified proc historyPreview(steps,mib) uses [historyWindow,historyCursor] {
    [historyWindow,steps,mib,historyCursor] var keep = historyWindow(steps,mib,historyCursor[2]);
    [keep,historyCursor,historyWindow,steps,mib] return !keep && historyCursor[2] && historyCursor[1] ?
        historyWindow(steps,mib,0) : keep;
}

unverified proc historyBytes() uses [historyUsage,historyPreview] {
    [historyPreview] historyPreview(100,4096);
    [historyUsage] return historyUsage[0];
}

unverified proc historyDiscard(slot) uses [historyPresent,tileEvictHistory,freeCanvasSlot,historyPlane,historyMaskSize,historyPages,historyPage,abiCall,tileState,blankPlanes,copyMem,undoPageBytes,historySpan] {
    [historyPresent,slot] if (!historyPresent[slot]) { [] return 0; }
    [freeCanvasSlot,slot] freeCanvasSlot(slot);
    [tileEvictHistory,slot] tileEvictHistory(slot);
    // Extension blocks have page-aligned bases, just like the main row.
    [] var page = 1;
    [page,historyPages,slot] while (page<historyPages[slot]) {
        [historyPage,slot,page] var block = historyPage(slot,page);
        [abiCall,tileState,blankPlanes,block,undoPageBytes] if (abiCall(tileState[5],tileState[4],blankPlanes[0],undoPageBytes(),block,0,0,0)) {
            [copyMem,block,blankPlanes,undoPageBytes] copyMem(block,blankPlanes[0],undoPageBytes());
        }
        [page] page = page+1;
    }
    [historySpan,slot] historySpan[slot] = 0;
    [historyPages,slot] historyPages[slot] = 0;
    [historyPresent,slot] historyPresent[slot] = 0;
    [historyPlane,slot] historyPlane[slot] = -1;
    [historyMaskSize,slot] historyMaskSize[slot] = 0;
    [] return 1;
}

unverified proc historyCut(undo,redo) uses [historyCursor,historyDiscard] {
    [historyCursor] var head = historyCursor[0];
    [historyCursor,undo] while (historyCursor[1]>undo) {
        [historyDiscard,head,historyCursor] historyDiscard((head+100-historyCursor[1])%100);
        [historyCursor] historyCursor[1] = historyCursor[1]-1;
    }
    [historyCursor,redo] while (historyCursor[2]>redo) {
        [historyCursor] historyCursor[2] = historyCursor[2]-1;
        [historyDiscard,head,historyCursor] historyDiscard((head+historyCursor[2])%100);
    }
    [] return 1;
}

unverified proc historyReset() uses [historyCut,historyCursor,historyWarning,historyMove,historyUsage] {
    [historyCut] historyCut(0,0);
    [historyCursor] historyCursor[0] = 0;
    [historyWarning] historyWarning[0] = 0;
    [historyMove] historyMove[0] = 0;
    [historyUsage] historyUsage[0] = 0;
    [] return 1;
}

// Never free the old branch before paint tile preparation succeeds.
unverified proc historyReserve() uses [historyCut,historyCursor,historySteps,historyDiscard] {
    [historyCut,historySteps] historyCut(historySteps()-1,0);
    [historyDiscard,historyCursor] historyDiscard(historyCursor[0]);
    [] return 1;
}

unverified proc historyTrim() uses [historyPreview,historySteps,historyMiB,historyCursor,historyCut,opacitySweep,tileCollectOrphans,historyRaw,historyDropDeep] {
    [historyPreview,historySteps,historyMiB] var keep = historyPreview(historySteps(),historyMiB());
    [keep,historyCursor] if (keep!=historyCursor[1]*1000+historyCursor[2]) {
        [historyCut,keep] historyCut(keep/1000,keep%1000);
        // Discard marks from the candidate which did not fit.
        [historyPreview] historyPreview(100,4096);
    }
    [historyRaw] if (!historyRaw[0]) { [historyDropDeep] historyDropDeep(); }
    [opacitySweep] opacitySweep(0);
    [tileCollectOrphans] tileCollectOrphans();
    [] return 1;
}

unverified proc historyConfigure(steps,mib) uses [historyValid,pen,historyPolicy,historyTrim] {
    [historyValid,steps,mib,pen] if (!historyValid(steps,mib) || pen[0]) { [] return 0; }
    [historyPolicy,steps] historyPolicy[0] = steps;
    [historyPolicy,mib] historyPolicy[1] = mib;
    [historyTrim] return historyTrim();
}

// A previously empty layer can become a large redo record on Undo.
// If even this one inverse operation cannot fit, discard its unreachable
// tail but preserve the older usable undo chain on the current side.
unverified proc historyAfterSwap(direction) uses [historyCursor,historyWarning,historyTrim] {
    [historyTrim] historyTrim();
    [direction,historyCursor] if (!historyCursor[3-direction]) {
        [historyWarning,direction] historyWarning[0] = 3-direction;
    }
    [] return 1;
}
