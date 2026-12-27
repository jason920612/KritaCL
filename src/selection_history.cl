// A selection step stores six descriptor fields and owns its map until
// swapped back or evicted. The brush history remains independent. Canvas
// resize/crop entries exchange the current map separately in canvasSheet.
buffer selectSteps[84];
buffer selectCursor[3]; // next, undo count, redo count

unverified proc clearSelectionSteps() uses [selectSteps,selectCursor,memFree] {
    [] var i = 0;
    [i] while (i<12) {
        [selectSteps,i] var ptr = selectSteps[i*7+6];
        [ptr] if (ptr) { [memFree,ptr] memFree(ptr); }
        [selectSteps,i] selectSteps[i*7+6] = 0;
        [i] i = i+1;
    }
    [selectCursor] selectCursor[0] = 0;
    [selectCursor] selectCursor[1] = 0;
    [selectCursor] selectCursor[2] = 0;
    [] return 1;
}

unverified proc resetSelection() uses [clearSelectionSteps,selection,selectMap,memFree] {
    [clearSelectionSteps] clearSelectionSteps();
    [selectMap] if (selectMap[0]) { [memFree,selectMap] memFree(selectMap[0]); }
    [selectMap] selectMap[0] = 0;
    [selectMap] selectMap[1] = selectMap[1]+1;
    [selectMap] selectMap[2] = 0;
    [selection] selection[0] = 0;
    [selection] selection[5] = 0;
    [] return 1;
}

// An edit after undo transfers ownership of the current map to the first
// obsolete redo slot. All later redo slots need to release their maps too.
unverified proc rememberSelection() uses [selectSteps,selectCursor,selectMap,selection,memFree] {
    [selectCursor] var next = selectCursor[0];
    [] var i = 0;
    [i,selectCursor] while (!i || i<selectCursor[2]) {
        [next,i] var k = ((next+i)%12)*7+6;
        [selectSteps,k] if (selectSteps[k]) {
            [memFree,selectSteps,k] memFree(selectSteps[k]);
            [selectSteps,k] selectSteps[k] = 0;
        }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<6) {
        [selectSteps,next,selection,i] selectSteps[next*7+i] = selection[i];
        [i] i = i+1;
    }
    [selectSteps,next,selectMap] selectSteps[next*7+6] = selectMap[0];
    [selectMap] selectMap[0] = 0;
    [selectMap] selectMap[1] = selectMap[1]+1;
    [selectMap] selectMap[2] = 0;
    [selectCursor,next] selectCursor[0] = (next+1)%12;
    [selectCursor] if (selectCursor[1]<12) { [selectCursor] selectCursor[1] = selectCursor[1]+1; }
    [selectCursor] selectCursor[2] = 0;
    [] return 1;
}

unverified proc selectionSwap(direction) uses [selectCursor,selectSteps,selection,selectMap,ellipseSpans,maskSpans,finishStroke] {
    [direction,selectCursor] if (!selectCursor[direction]) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [selectCursor,direction] var slot = (selectCursor[0]+(direction==1 ? 11 : 0))%12;
    [] var i = 0;
    [i] while (i<6) {
        [selection,i] var old = selection[i];
        [selection,selectSteps,slot,i] selection[i] = selectSteps[slot*7+i];
        [selectSteps,slot,i,old] selectSteps[slot*7+i] = old;
        [i] i = i+1;
    }
    [selectMap] var ptr = selectMap[0];
    [selectMap,selectSteps,slot] selectMap[0] = selectSteps[slot*7+6];
    [selectSteps,slot,ptr] selectSteps[slot*7+6] = ptr;
    [selectMap] selectMap[1] = selectMap[1]+1;
    [selectMap] selectMap[2] = 0;
    [selection] if (selection[5]==1) {
        [ellipseSpans,selection] ellipseSpans(selection[1],selection[2],selection[3],selection[4]);
    }
    [selection] if (selection[5]==2) { [maskSpans] maskSpans(); }
    [direction,slot,selectCursor] selectCursor[0] = direction==1 ? slot : (slot+1)%12;
    [selectCursor,direction] selectCursor[direction] = selectCursor[direction]-1;
    [selectCursor,direction] selectCursor[3-direction] = selectCursor[3-direction]+1;
    [] return 1;
}
unverified proc canSelectUndo() uses [selectCursor] { [selectCursor] return selectCursor[1]>0; }
unverified proc canSelectRedo() uses [selectCursor] { [selectCursor] return selectCursor[2]>0; }
unverified proc selectUndo() uses [selectionSwap] { [selectionSwap] return selectionSwap(1); }
unverified proc selectRedo() uses [selectionSwap] { [selectionSwap] return selectionSwap(2); }

// A Free Transform moves both the paint and its selection. Keep the
// alternative selection in the matching paint-history slot, separate
// from the selection-only undo ring. The pointers have a single owner.
// Each row holds presence, six selection fields and the padded mask.
buffer movedSelection[800];

unverified proc freeMovedSelection(slot) uses [movedSelection,memFree] {
    [slot] if (slot<0 || slot>=100) { [] return 0; }
    [slot] var k = slot*8;
    [movedSelection,k] if (!movedSelection[k]) { [] return 0; }
    [memFree,movedSelection,k] memFree(movedSelection[k+7]);
    [movedSelection,k] movedSelection[k] = 0;
    [movedSelection,k] movedSelection[k+7] = 0;
    [] return 1;
}

unverified proc swapMovedSelection(slot) uses [movedSelection,selection,selectMap,maskSpans,ellipseSpans,memFree] {
    [slot] var k = slot*8;
    [movedSelection,k] if (!movedSelection[k]) { [] return 0; }
    [] var i = 0;
    [i] while (i<6) {
        [selection,i] var value = selection[i];
        [selection,i,movedSelection,k] selection[i] = movedSelection[k+1+i];
        [movedSelection,k,i,value] movedSelection[k+1+i] = value;
        [i] i = i+1;
    }
    [selectMap] var ptr = selectMap[0];
    [selectMap,movedSelection,k] selectMap[0] = movedSelection[k+7];
    [movedSelection,k,ptr] movedSelection[k+7] = ptr;
    [selectMap] selectMap[1] = selectMap[1]+1;
    [selectMap] selectMap[2] = 0;
    [selection] if (selection[0] && selection[5]==1) {
        [ellipseSpans,selection] ellipseSpans(selection[1],selection[2],selection[3],selection[4]);
    }
    [selection,maskSpans] if (selection[0] && selection[5]==2 && !maskSpans()) {
        [selection] selection[0] = 0;
        [selection] selection[5] = 0;
        [memFree,selectMap] memFree(selectMap[0]);
        [selectMap] selectMap[0] = 0;
    }
    [] return 1;
}

unverified proc installMovedSelection(slot,ptr) uses [movedSelection,swapMovedSelection] {
    [slot] var k = slot*8;
    [movedSelection,k] movedSelection[k] = 1;
    [movedSelection,k] movedSelection[k+1] = 1;
    [movedSelection,k] movedSelection[k+6] = 2;
    [movedSelection,k,ptr] movedSelection[k+7] = ptr;
    [swapMovedSelection,slot] return swapMovedSelection(slot);
}
