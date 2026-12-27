// Extra history for changes affecting the complete canvas. The ordinary
// paint ring stores the corresponding stack metadata and revision. Each
// entry owns one alternate plane per active physical slot. Its stride is
// the larger of the two extents, so undo and redo need no new allocation.
//
// Header (byte offsets) 0 width, 8 height, 16 stride, 24 retained source,
// 32 history charge, 40 vector state, 104 sheet generation, 112 selection,
// 160 vector objects, 8352 vector undo ring, 205536 expected vector version,
// 205544 expected import generation, 205552 owned selection coverage map.
// Bytes 205560..205655 own new transparency maps until commit.
// Pixel planes begin at byte 208896.
buffer canvasBook[14]; // entries 0..11, staged entry 12, charged bytes 13

unverified proc freeCanvasSlot(slot) uses [canvasBook,load64,msg,memFree,freeMovedSelection] {
    [freeMovedSelection,slot] freeMovedSelection(slot);
    [canvasBook,slot] var row = canvasBook[slot];
    [row] if (!row) { [] return 0; }
    [slot] if (slot<12) { [canvasBook,load64,row] canvasBook[13] = canvasBook[13]-load64(row+32); }
    [msg,load64,row] msg(load64(row+24),"release");
    [memFree,load64,row] memFree(load64(row+205552));
    [slot] if (slot==12) {
        [] var i = 0;
        [i] while (i<12) {
            [memFree,load64,row,i] memFree(load64(row+205560+8*i));
            [i] i = i+1;
        }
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

// Discard abandoned redo entries on any new paint edit. Enforce the
// 480 MiB extra-history budget by retiring a contiguous oldest prefix.
// Never leave an older command reachable across a missing extent change.
unverified proc canvasCommitHook(next) uses [historyCursor,freeCanvasSlot,canvasBook,load64] {
    [] var i = 0;
    [i,historyCursor] while (i<historyCursor[2]) {
        [freeCanvasSlot,next,i] freeCanvasSlot((next+i)%12);
        [i] i = i+1;
    }
    [freeCanvasSlot,next] freeCanvasSlot(next);
    [canvasBook] var row = canvasBook[12];
    [row] if (!row) { [] return 0; }
    [canvasBook,load64,row] var needed = canvasBook[13]+load64(row+32);
    [needed,historyCursor] while (needed>503316480 && historyCursor[1]) {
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
unverified proc canvasSheet(row,exchange) uses [vectorState,vectorObjects,vectorHistory,selection,projectBaseline,store64,load64,ellipseSpans,selectMap,maskSpans] {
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

// The drawing plane addresses stay stable. No stack reorder occurs in a
// canvas edit, so both sides of this swap have identical physical slots.
unverified proc canvasSwapPlanes(row) uses [load64,store64,docWidth,docHeight,docBytes,layerCount,layerPointer,copyMem,original,deepSource,setExtent,alternate] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [docBytes] var bytes = docBytes();
    [load64,row] var nw = load64(row);
    [load64,row] var nh = load64(row+8);
    [load64,row] var stride = load64(row+16);
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerPointer,i] var ptr = layerPointer(i);
        [row,i,stride] var other = row+208896+i*stride;
        [copyMem,original,ptr,bytes] copyMem(original[0],ptr,bytes);
        [copyMem,ptr,other,nw,nh] copyMem(ptr,other,nw*nh*4);
        [copyMem,other,original,bytes] copyMem(other,original[0],bytes);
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

unverified proc canvasHistorySwap(slot,direction) uses [canvasBook,canvasBarrierMatches,canvasSwapPlanes,canvasSheet,canvasBarrier,clearSelectionSteps] {
    [canvasBook,slot] var row = canvasBook[slot];
    // Never redo over a divergent vector branch.
    [row,direction,canvasBarrierMatches] if (!row || (direction==2 && !canvasBarrierMatches(row))) { [] return 0; }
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
