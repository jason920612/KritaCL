// A physical ring of 100 page-aligned rows, shared by undo and redo.
// The retention policy changes without moving a live cursor or renumbering
// references to masks, selection transfers, deep sources or canvas rows.
// A row is 64 KiB. Bytes 0..19455 hold the ordinary tile directory,
// 19456..43855 hold the 3050 layer metadata cells, 43856..53583 hold
// one packed word for each of 2432 tile positions. The low bit is dirty
// in both directions, followed by twelve two-bit occupancy tags.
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

unverified proc historyStore(slot) uses [tileState,historyPresent,historyMaskSize,historyStartSize,store64,editStack,editTiles,store32] {
    [tileState,slot] var row = tileState[1]+65536*slot;
    [historyPresent,slot] historyPresent[slot] = 1;
    [historyMaskSize,slot,historyStartSize] historyMaskSize[slot] = historyStartSize[0];
    [] var i = 0;
    [i] while (i<3050) {
        [store64,row,i,editStack] store64(row+19456+8*i,editStack[i]);
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<2432) {
        [] var tags = 0;
        [] var p = 12;
        [p] while (p) {
            [p] p = p-1;
            [tags,editStack,p,i] tags = 4*tags+editStack[3050+2432*p+i];
        }
        [store32,row,i,tags,editTiles] store32(row,43856+4*i,2*tags+(editTiles[i]!=0));
        [i] i = i+1;
    }
    [] return 1;
}

// Only tags change direction. Keep the dirty bits for a later redo.
// The outgoing extent determines the size of its padded mask planes.
unverified proc historySwap(slot,outgoing) uses [tileState,historyMaskSize,stackInfo,store64,load64,load32,store32] {
    [tileState,slot] var row = tileState[1]+65536*slot;
    [historyMaskSize,slot,outgoing] historyMaskSize[slot] = outgoing;
    [] var i = 0;
    [i] while (i<3050) {
        [row,i] var at = row+19456+8*i;
        [stackInfo,i] var old = stackInfo[i];
        [stackInfo,i,load64,at] stackInfo[i] = load64(at);
        [store64,at,old] store64(at,old);
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<2432) {
        [load32,row,i] var word = load32(row,43856+4*i);
        [word] var packed = word%2;
        [] var weight = 2;
        [] var p = 0;
        [p] while (p<12) {
            [p,i] var key = 3050+2432*p+i;
            [packed,weight,stackInfo,key] packed = packed+weight*stackInfo[key];
            [stackInfo,key,word,weight] stackInfo[key] = word/weight%4;
            [weight] weight = 4*weight;
            [p] p = p+1;
        }
        [store32,row,i,packed] store32(row,43856+4*i,packed);
        [i] i = i+1;
    }
    [row] return row;
}

// Account for each retained plane only once. A stack may share a mask
// across several layers and many snapshots. At most 1212 distinct live
// and historical maps fit. Generation stamps keep sparse edits cheap.
buffer historyEpoch[1];
buffer historyKeys[4096];
buffer historyMarks[4096];
buffer historyLayers[12];
buffer historyUsage[1];
buffer historyRaw[1]; // detached RGBA16 source needed in the current extent

unverified proc historyHasMask(ptr,insert) uses [historyKeys,historyMarks,historyEpoch] {
    [ptr] if (!ptr) { [] return 1; }
    [ptr] var key = (ptr/16+ptr/16384)%4096;
    [historyEpoch] var stamp = historyEpoch[0];
    [historyMarks,key,stamp] while (historyMarks[key]==stamp) {
        [historyKeys,key,ptr] if (historyKeys[key]==ptr) { [] return 1; }
        [key] key = (key+1)%4096;
    }
    [insert] if (insert) {
        [historyKeys,key,ptr] historyKeys[key] = ptr;
        [historyMarks,key,stamp] historyMarks[key] = stamp;
    }
    [] return 0;
}

// Merge and flatten leave the former upper layers in their physical
// slots. If only a saved stack needs one, count it against history.
unverified proc historyLayerCost(p) uses [historyLayers,historyEpoch,tileSize,tileState,tileTally] {
    [p,historyLayers,historyEpoch] if (p<0 || p>=12 || historyLayers[p]==historyEpoch[0]) { [] return 0; }
    [historyLayers,p,historyEpoch] historyLayers[p] = historyEpoch[0];
    [tileSize,p,tileTally,tileState] return tileSize[p] ? 16384*tileTally(tileState[0]+19456*p,2432) : 0;
}

unverified proc historyRowCost(slot) uses [historyMaskSize,tileSaved,canvasHistoryBytes,movedSelection,tileState,historyPlane,historyLayerCost,load64,historyHasMask] {
    [historyMaskSize,slot] var size = historyMaskSize[slot];
    [tileSaved,slot,canvasHistoryBytes] var bytes = 65536+16384*tileSaved[slot]+canvasHistoryBytes(slot);
    [movedSelection,slot] if (movedSelection[slot*8+7]) { [bytes,size] bytes = bytes+size; }
    [tileState,slot] var row = tileState[1]+65536*slot+19456;
    [historyPlane,slot] var plane = historyPlane[slot];
    [plane] if (plane>=0) { [bytes,historyLayerCost,plane] bytes = bytes+historyLayerCost(plane); }
    [load64,row] var count = load64(row);
    [] var i = 0;
    [i,count] while (i<count) {
        [load64,row,i] var p = load64(row+16+8*i);
        [bytes,historyLayerCost,p] bytes = bytes+historyLayerCost(p);
        [load64,row,p] var ptr = load64(row+8*(2468+p));
        [historyHasMask,ptr] if (!historyHasMask(ptr,1)) { [bytes,size] bytes = bytes+size; }
        [i] i = i+1;
    }
    [bytes] return bytes;
}

// Evaluate from the kept ends. The next redo must stay reachable before
// any later redo, and the newest undo before any older undo. Shrinking
// retires the oldest undo first, then the most distant redo. No operation
// is split. The preview and real trim share exactly the same traversal.
unverified proc historyWindow(steps,mib,futureCount) uses [historyValid,historyEpoch,historyHasMask,stackInfo,historyLayers,historyCursor,historyRowCost,historyUsage,historyDeepBytes,historyRaw,historyPlane,load64,tileState] {
    [historyValid,steps,mib] if (!historyValid(steps,mib)) { [] return -1; }
    [historyEpoch] historyEpoch[0] = historyEpoch[0]+1;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i] var p = stackInfo[2+i];
        [historyLayers,p,historyEpoch] historyLayers[p] = historyEpoch[0];
        [historyHasMask,stackInfo,p] historyHasMask(stackInfo[2468+p],1);
        [i] i = i+1;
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
        [raw,local,historyRaw,load64,tileState,slot] if (raw && local && !historyRaw[0] &&
            load64(tileState[1]+65536*slot+19456+1202*8)) {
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

unverified proc historyDiscard(slot) uses [historyPresent,tileEvictHistory,freeCanvasSlot,historyPlane,historyMaskSize] {
    [historyPresent,slot] if (!historyPresent[slot]) { [] return 0; }
    [freeCanvasSlot,slot] freeCanvasSlot(slot);
    [tileEvictHistory,slot] tileEvictHistory(slot);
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
