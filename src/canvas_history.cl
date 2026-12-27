// Extra history for changes affecting the complete canvas. The ordinary
// paint ring stores the corresponding stack metadata and revision. Each
// entry owns one directory of alternate tiles per physical slot. Undo
// and redo exchange ownership without copying the canvas or its padding.
// A later path edit may require a reserved geometry bank on first swap.
//
// Header (byte offsets) 0 width, 8 height, 16 max plane bytes, 24 retained source,
// 32 history charge, 40 vector state, 104 sheet generation, 112 selection,
// 160 vector objects, 8352 vector undo ring, 205536 expected vector version,
// 205544 expected import generation, 205552 owned selection coverage map.
// Bytes 205560..205655 own new transparency maps until commit.
// 205656 holds an optional backup of path geometry and its undo ring.
// At byte 208896 start 12 directories of 2432 tile pointers each.
buffer canvasBook[14]; // entries 0..11, staged entry 12, charged bytes 13

unverified proc canvasDirectory(row,p) uses [] {
    [row,p] return row+208896+p*19456;
}

unverified proc freeCanvasSlot(slot) uses [canvasBook,load64,msg,memFree,freeMovedSelection,tileFreePlane,canvasDirectory] {
    [freeMovedSelection,slot] freeMovedSelection(slot);
    [canvasBook,slot] var row = canvasBook[slot];
    [row] if (!row) { [] return 0; }
    [slot] if (slot<12) { [canvasBook,load64,row] canvasBook[13] = canvasBook[13]-load64(row+32); }
    [msg,load64,row] msg(load64(row+24),"release");
    [memFree,load64,row] memFree(load64(row+205552));
    [memFree,load64,row] memFree(load64(row+205656));
    // A failed transform may have populated only part of a directory.
    // Every untouched pointer is zero, including those of inactive slots.
    [] var i = 0;
    [i] while (i<12) {
        [tileFreePlane,canvasDirectory,row,i] tileFreePlane(canvasDirectory(row,i));
        [slot] if (slot==12) { [memFree,load64,row,i] memFree(load64(row+205560+8*i)); }
        [i] i = i+1;
    }
    [memFree,row] memFree(row);
    [canvasBook,slot] canvasBook[slot] = 0;
    [] return 1;
}

unverified proc clearCanvasHistory() uses [freeCanvasSlot] {
    [] var i = 0;
    [i] while (i<13) {
        [freeCanvasSlot,i] freeCanvasSlot(i);
        [i] i = i+1;
    }
    [] return 1;
}

// Consider reachable records only. A removed path may still appear on
// either side of the vector history cursor, including after vector undo.
unverified proc canvasHasPaths() uses [vectorState,vectorHistory,pathCount] {
    [] var i = 0;
    [i,vectorState] while (i<vectorState[0]) {
        [pathCount,i] if (pathCount(i)) { [] return 1; }
        [i] i = i+1;
    }
    [vectorState] var first = vectorState[5]+24-vectorState[6];
    [vectorState] var end = vectorState[5]+24+vectorState[7];
    [first,end] while (first<end) {
        [first] var base = first%24*1027;
        [] i = 0;
        [i,vectorHistory,base] while (i<vectorHistory[base]) {
            [vectorHistory,base,i] if (vectorHistory[base+3+8*i]>=20) { [] return 1; }
            [i] i = i+1;
        }
        [first] first = first+1;
    }
    [] return 0;
}

// A path can be added *after* a canvas change and then undone. Leave
// headroom for its redo geometry at every such boundary. Unused backups
// cost no allocation. One count and three 30-bit positions per node
// fit in 25 x 128 x 193 x 4 = 2470400 bytes per canvas transaction.
unverified proc canvasPathSlack() uses [canvasBook,load64] {
    [] var total = 0;
    [] var i = 0;
    [i] while (i<=12) {
        [canvasBook,i,load64] if (canvasBook[i] && !load64(canvasBook[i]+205656)) {
            [total] total = total+2470400;
        }
        [i] i = i+1;
    }
    [total] return total;
}
unverified proc canvasPathReserve(row,staging) uses [canvasBook,load64,store64,canvasHasPaths,memAlloc] {
    [load64,row,canvasHasPaths] if (load64(row+205656) || !canvasHasPaths()) { [] return 1; }
    [memAlloc] var bytes = memAlloc(2470400);
    [bytes] if (!bytes) { [] return 0; }
    [store64,row,bytes] store64(row+205656,bytes);
    [store64,row,load64] store64(row+32,load64(row+32)+2470400);
    [staging] if (!staging) { [canvasBook] canvasBook[13] = canvasBook[13]+2470400; }
    [] return 1;
}

// Swap the current sheet followed by its 24 undo states. Skip unused
// tails of every path. Neither a read-only preflight nor restoring
// an old canvas touches the independent, uncommitted pen draft.
unverified proc canvasPathSwap(row,exchange) uses [pathData,pathHistory,load64,load32,store32] {
    [load64,row] var ptr = load64(row+205656);
    [ptr] if (!ptr) { [] return 0; }
    [] var k = 0;
    [k] while (k<617600) {
        [k,pathData,pathHistory] var current = k<24704 ? pathData[k] : pathHistory[k-24704];
        [load32,ptr,k] var prior = load32(ptr,k*4);
        [current,prior] var n = current>prior ? current : prior;
        [] var p = 0;
        [p,n] while (n && p<=n*3) {
            [k,p] var at = k+p;
            [load32,ptr,at] var old = load32(ptr,at*4);
            [store32,ptr,at,pathData,pathHistory] store32(ptr,at*4,at<24704 ? pathData[at] : pathHistory[at-24704]);
            [exchange] if (exchange) {
                [at] if (at<24704) { [pathData,at,old] pathData[at] = old; }
                else { [pathHistory,at,old] pathHistory[at-24704] = old; }
            }
            [p] p = p+1;
        }
        [k] k = k+193;
    }
    [] return 1;
}

// Discard abandoned redo entries on any new paint edit. Enforce the
// 480 MiB extra-history target by retiring a contiguous oldest prefix.
// A large, fully masked document can exceed the target in a single
// transaction. Always retain that whole transaction as one undo step.
// Never leave an older command reachable across a missing extent change.
unverified proc canvasCommitHook(next) uses [canvasPathSlack,historyCursor,freeCanvasSlot,canvasBook,load64] {
    [] var i = 0;
    [i,historyCursor] while (i<historyCursor[2]) {
        [freeCanvasSlot,next,i] freeCanvasSlot((next+i)%12);
        [i] i = i+1;
    }
    [freeCanvasSlot,next] freeCanvasSlot(next);
    [canvasBook] var row = canvasBook[12];
    [row] if (!row) { [] return 0; }
    [canvasBook,load64,row] var needed = canvasBook[13]+load64(row+32);
    [needed,historyCursor,canvasPathSlack] while (needed+canvasPathSlack()>503316480 && historyCursor[1]) {
        [freeCanvasSlot,next,historyCursor] freeCanvasSlot((next+12-historyCursor[1])%12);
        [historyCursor] historyCursor[1] = historyCursor[1]-1;
        [canvasBook,load64,row] needed = canvasBook[13]+load64(row+32);
    }
    [canvasBook,needed] canvasBook[13] = needed;
    [canvasBook,next,row] canvasBook[next] = row;
    [canvasBook] canvasBook[12] = 0;
    [] return 1;
}

// Save or exchange the sheet and its dimension-specific undo records.
// Saved version and monotonically increasing serial belong to the open
// project and must not move backwards across a canvas edit.
unverified proc canvasSheet(row,exchange) uses [canvasPathSwap,vectorState,vectorObjects,vectorHistory,selection,projectBaseline,store64,load64,ellipseSpans,selectMap,maskSpans] {
    [canvasPathSwap,row,exchange] canvasPathSwap(row,exchange);
    [] var i = 0;
    [i] while (i<8) {
        [row,i] var cell = row+40+8*i;
        [load64,cell] var value = load64(cell);
        [store64,cell,vectorState,i] store64(cell,vectorState[i]);
        [exchange,i] if (exchange && i!=3 && i!=4) { [vectorState,i,value] vectorState[i] = value; }
        [i] i = i+1;
    }
    [load64,row] var generation = load64(row+104);
    [store64,row,projectBaseline] store64(row+104,projectBaseline[4]);
    [exchange] if (exchange) { [projectBaseline,generation] projectBaseline[4] = generation; }
    [] i = 0;
    [i] while (i<6) {
        [row,i] var selField = row+112+i*8;
        [load64,selField] var old = load64(selField);
        [store64,selField,selection,i] store64(selField,selection[i]);
        [exchange] if (exchange) { [selection,i,old] selection[i] = old; }
        [i] i = i+1;
    }
    // Transfer ownership even on the initial save. If staging is rolled
    // back, the same exchange recovers this map without reallocating it.
    [load64,row] var map = load64(row+205552);
    [store64,row,selectMap] store64(row+205552,selectMap[0]);
    [selectMap,map] selectMap[0] = map;
    [selectMap] selectMap[1] = selectMap[1]+1;
    [selectMap] selectMap[2] = 0;
    [exchange,selection] if (exchange && selection[0] && selection[5]==1) {
        [ellipseSpans,selection] ellipseSpans(selection[1],selection[2],selection[3],selection[4]);
    }
    [exchange,selection] if (exchange && selection[5]==2) { [maskSpans] maskSpans(); }
    [] i = 0;
    [i] while (i<1024) {
        [row,i] var field = row+160+8*i;
        [load64,field] var coord = load64(field);
        [store64,field,vectorObjects,i] store64(field,vectorObjects[i]);
        [exchange] if (exchange) { [vectorObjects,i,coord] vectorObjects[i] = coord; }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<24648) {
        [row,i] var entry = row+8352+8*i;
        [load64,entry] var undo = load64(entry);
        [store64,entry,vectorHistory,i] store64(entry,vectorHistory[i]);
        [exchange] if (exchange) { [vectorHistory,i,undo] vectorHistory[i] = undo; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc canvasBarrier(row) uses [store64,vectorState,projectBaseline] {
    [store64,row,vectorState] store64(row+205536,vectorState[2]);
    [store64,row,projectBaseline] store64(row+205544,projectBaseline[4]);
    [] return 1;
}
unverified proc canvasBarrierMatches(row) uses [load64,vectorState,projectBaseline] {
    [load64,row,vectorState,projectBaseline] return load64(row+205536)==vectorState[2] &&
        load64(row+205544)==projectBaseline[4];
}

// No stack reorder occurs in a canvas edit. Each physical slot swaps
// its tiles with the corresponding directory on the other side.
unverified proc canvasSwapPlanes(row) uses [load64,store64,docWidth,docHeight,layerCount,layerSlot,tileSwapPlane,canvasDirectory,deepSource,setExtent,alternate] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [load64,row] var nw = load64(row);
    [load64,row] var nh = load64(row+8);
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var p = layerSlot(i);
        [tileSwapPlane,p,canvasDirectory,row,nw,nh] tileSwapPlane(p,canvasDirectory(row,p),nw,nh);
        [i] i = i+1;
    }
    [load64,row] var source = load64(row+24);
    [store64,row,deepSource] store64(row+24,deepSource[0]);
    [deepSource,source] deepSource[0] = source;
    [store64,row,w] store64(row,w);
    [store64,row,h] store64(row+8,h);
    [alternate] alternate[3] = 0;
    [setExtent,nw,nh] return setExtent(nw,nh);
}

unverified proc canvasHistorySwap(slot,direction) uses [canvasPathReserve,canvasBook,canvasBarrierMatches,canvasSwapPlanes,canvasSheet,canvasBarrier,clearSelectionSteps] {
    [canvasBook,slot] var row = canvasBook[slot];
    // Never redo over a divergent vector branch.
    [row,direction,canvasBarrierMatches] if (!row || (direction==2 && !canvasBarrierMatches(row))) { [] return 0; }
    [canvasPathReserve,row] if (!canvasPathReserve(row,0)) { [] return 0; }
    [clearSelectionSteps] clearSelectionSteps();
    [canvasSwapPlanes,row] canvasSwapPlanes(row);
    [canvasSheet,row] canvasSheet(row,1);
    [canvasBarrier,row] return canvasBarrier(row);
}

// Called before the ordinary mode-specific Cmd-Z dispatch. Keep vector
// edits in their own coordinate space, including while the strip is open.
unverified proc canvasHistoryAction(action,w,h) uses [historyCursor,historyPlane,vectorState,vectorHistoryCommand,paintHistory,controlResize,paintUp,vectorEditing,vectorReadStyle,canvasBook,canvasBarrierMatches] {
    [paintUp] paintUp();
    [action] var dir = action-1;
    [historyCursor,dir] if (!historyCursor[dir]) { [] return 0; }
    [historyCursor,dir] var slot = (historyCursor[0]+(dir==1 ? 11 : 0))%12;
    [historyPlane,slot] if (historyPlane[slot]!= -2) { [] return 0; }
    [dir,vectorState] if (dir==1 && vectorState[6]) { [vectorHistoryCommand] return vectorHistoryCommand(0); }
    [dir,canvasBook,canvasBarrierMatches,slot] if (dir==2 && !canvasBarrierMatches(canvasBook[slot])) {
        [vectorHistoryCommand] return vectorHistoryCommand(1);
    }
    [paintHistory,dir] if (!paintHistory(dir)) { [] return 1; }
    [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
    [controlResize,w,h] return controlResize(w,h);
}
