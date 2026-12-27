// Extra history for changes affecting the complete canvas. The ordinary
// paint ring stores the corresponding stack metadata and revision. Each
// entry owns one directory of alternate tiles per physical slot. Undo
// and redo exchange ownership without copying the canvas or its padding.
// A later path edit may require a geometry bank on the first swap.
//
// Header (byte offsets) 0 width, 8 height, 16 tile count, 24 retained source,
// 32 history charge, 40 vector state, 104 sheet generation, 112 selection,
// 160 vector objects, 8352 vector undo ring, 205536 expected vector version,
// 205544 expected import generation, 205552 owned selection coverage map.
// Byte 205560 records the directory stride in tile pointers.
// Byte 205664 stores this row’s reserved slots. From 205672 onward,
// temporary opacity pointers are owned by the staged row until commit.
// 205656 holds an optional backup of path geometry and its undo ring.
// Directories start at a page boundary. Rows keep their original stride.
buffer canvasBook[102]; // slots 0..99, staged entry 100, total canvas bytes 101

unverified proc canvasOffsetBytes(n) uses [] { [n] return ((205672+8*n+4095)/4096)*4096; }
unverified proc canvasBytes(n,span) uses [canvasOffsetBytes] { [canvasOffsetBytes,n,span] return canvasOffsetBytes(n)+8*span*n; }
unverified proc canvasSwapCount(slot) uses [canvasBook,load64] { [canvasBook,slot,load64] return canvasBook[slot] ? load64(canvasBook[slot]+205560)*load64(canvasBook[slot]+205664) : 0; }

unverified proc canvasSwapDir(slot) uses [canvasBook,canvasDirectory] {
    [canvasBook,slot,canvasDirectory] return canvasBook[slot] ? canvasDirectory(canvasBook[slot],0) : 0;
}

unverified proc canvasDirectory(row,p) uses [canvasOffsetBytes,load64] {
    [row,p,canvasOffsetBytes,load64] return row+canvasOffsetBytes(load64(row+205664))+p*8*load64(row+205560);
}

// Deleting or flattening the protected layer detaches its raw source.
// Paint history retains it only while a saved stack can restore it in
// this extent. Other extents own their sources at row+24 independently.
unverified proc historyDeepBytes() uses [stackInfo,deepSource,msg] {
    [stackInfo,deepSource,msg] return !stackInfo[2] && deepSource[0] ? msg(deepSource[0],"length") : 0;
}

// The caller has already checked the retained undo and redo records.
unverified proc historyDropDeep() uses [stackInfo,deepSource,deepReset] {
    [stackInfo,deepSource] if (stackInfo[2] || !deepSource[0]) { [] return 0; }
    [deepReset] return deepReset();
}

// Only the exchanged side belongs to history. A resize can change the
// tile count, RGBA16 source length and selection coverage on every swap.
// Shared opacity masks are accounted for once by the paint history.
unverified proc canvasMeasure(row) uses [tileTally,canvasDirectory,load64,store64,msg,canvasBytes] {
    [tileTally,canvasDirectory,row,load64] var count = tileTally(canvasDirectory(row,0),load64(row+205560)*load64(row+205664));
    [count,canvasBytes,load64,row] var bytes = canvasBytes(load64(row+205664),load64(row+205560))+count*16384;
    [load64,row] var source = load64(row+24);
    [source] if (source) { [bytes,msg,source] bytes = bytes+msg(source,"length"); }
    [load64,row] if (load64(row+205552)) {
        [bytes,load64,row] bytes = bytes+load64(row)*load64(row+8)+4;
    }
    [load64,row] if (load64(row+205656)) { [bytes] bytes = bytes+2470400; }
    [store64,row,count] store64(row+16,count);
    [store64,row,bytes] store64(row+32,bytes);
    [bytes] return bytes;
}

// Cached per row so trimming the paint history and opening the memory
// panel do not scan every saved layer's directory on each operation.
unverified proc canvasHistoryBytes(slot) uses [canvasBook,load64] {
    [slot] if (slot<0 || slot>=100) { [] return 0; }
    [canvasBook,slot] var row = canvasBook[slot];
    [row,load64] return row ? load64(row+32) : 0;
}

unverified proc canvasHistoryTiles(slot) uses [canvasBook,load64] {
    [slot] if (slot<0 || slot>=100) { [] return 0; }
    [canvasBook,slot] var row = canvasBook[slot];
    [row,load64] return row ? load64(row+16) : 0;
}

unverified proc freeCanvasSlot(slot) uses [canvasBook,load64,msg,memFree,freeMovedSelection,canvasDirectory,tileFreeCells] {
    [slot] if (slot<0 || slot>100) { [] return 0; }
    [slot] if (slot<100) { [freeMovedSelection,slot] freeMovedSelection(slot); }
    [canvasBook,slot] var row = canvasBook[slot];
    [row] if (!row) { [] return 0; }
    [slot] if (slot<100) { [canvasBook,load64,row] canvasBook[101] = canvasBook[101]-load64(row+32); }
    [msg,load64,row] msg(load64(row+24),"release");
    [memFree,load64,row] memFree(load64(row+205552));
    [memFree,load64,row] memFree(load64(row+205656));
    // A failed transform may have populated only part of a directory.
    // Every untouched pointer is zero, including those of inactive slots.
    [] var i = 0;
    [i,load64,row] while (i<load64(row+205664)) {
        [canvasDirectory,row,i,tileFreeCells,load64] tileFreeCells(canvasDirectory(row,i),load64(row+205560));
        [slot] if (slot==100) { [memFree,load64,row,i] memFree(load64(row+205672+8*i)); }
        [i] i = i+1;
    }
    [memFree,row] memFree(row);
    [canvasBook,slot] canvasBook[slot] = 0;
    [] return 1;
}

unverified proc clearCanvasHistory() uses [freeCanvasSlot] {
    [] var i = 0;
    [i] while (i<=100) {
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

// A path can be added after a canvas change and then undone. Reserve
// its redo geometry before exchanging anything. Unused backups cost no
// allocation. One count and three 30-bit positions per node
// fit in 25 x 128 x 193 x 4 = 2470400 bytes per canvas transaction.
unverified proc canvasPathReserve(row) uses [load64,store64,canvasHasPaths,memAlloc,swapReject] {
    [load64,row,canvasHasPaths] if (load64(row+205656) || !canvasHasPaths()) { [] return 1; }
    [memAlloc] var bytes = memAlloc(2470400);
    [bytes] if (!bytes) { [swapReject] return swapReject(1); }
    [store64,row,bytes] store64(row+205656,bytes);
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

// Paint history retires the old destination and abandoned redo records
// before this hook, then applies the combined budget to the new state.
unverified proc canvasCommitHook(next) uses [canvasBook,canvasMeasure] {
    [canvasBook] var row = canvasBook[100];
    [row] if (!row) { [] return 0; }
    [canvasBook,canvasMeasure,row] canvasBook[101] = canvasBook[101]+canvasMeasure(row);
    [canvasBook,next,row] canvasBook[next] = row;
    [canvasBook] canvasBook[100] = 0;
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
unverified proc canvasSwapPlanes(row) uses [load64,store64,docWidth,docHeight,layerCount,layerSlot,canvasDirectory,deepSource,setExtent,alternate,tileSwapCells] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [load64,row] var nw = load64(row);
    [load64,row] var nh = load64(row+8);
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i] var p = layerSlot(i);
        [p,canvasDirectory,row,nw,nh,tileSwapCells,load64] tileSwapCells(p,canvasDirectory(row,p),nw,nh,load64(row+205560));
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

unverified proc canvasHistorySwap(slot,direction) uses [canvasPathReserve,canvasBook,canvasBarrierMatches,canvasSwapPlanes,canvasSheet,canvasBarrier,clearSelectionSteps,load64,canvasMeasure] {
    [canvasBook,slot] var row = canvasBook[slot];
    // Never redo over a divergent vector branch.
    [row,direction,canvasBarrierMatches] if (!row || (direction==2 && !canvasBarrierMatches(row))) { [] return 0; }
    [canvasPathReserve,row] if (!canvasPathReserve(row)) { [] return 0; }
    [load64,row] var prior = load64(row+32);
    [clearSelectionSteps] clearSelectionSteps();
    [canvasSwapPlanes,row] canvasSwapPlanes(row);
    [canvasSheet,row] canvasSheet(row,1);
    [canvasBook,prior,canvasMeasure,row] canvasBook[101] = canvasBook[101]-prior+canvasMeasure(row);
    [canvasBarrier,row] return canvasBarrier(row);
}

// Called before the ordinary mode-specific Cmd-Z dispatch. Keep vector
// edits in their own coordinate space, including while the strip is open.
unverified proc canvasHistoryAction(action,w,h) uses [historyCursor,historyPlane,vectorState,vectorHistoryCommand,paintHistory,controlResize,finishStroke,vectorEditing,vectorReadStyle,canvasBook,canvasBarrierMatches] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [action] var dir = action-1;
    [historyCursor,dir] if (!historyCursor[dir]) { [] return 0; }
    [historyCursor,dir] var slot = (historyCursor[0]+(dir==1 ? 99 : 0))%100;
    [historyPlane,slot] if (historyPlane[slot]!= -2) { [] return 0; }
    [dir,vectorState] if (dir==1 && vectorState[6]) { [vectorHistoryCommand] return vectorHistoryCommand(0); }
    [dir,canvasBook,canvasBarrierMatches,slot] if (dir==2 && !canvasBarrierMatches(canvasBook[slot])) {
        [vectorHistoryCommand] return vectorHistoryCommand(1);
    }
    [paintHistory,dir] if (!paintHistory(dir)) { [] return 1; }
    [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
    [controlResize,w,h] return controlResize(w,h);
}
