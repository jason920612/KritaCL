// Isolated plane tests link no AppKit document or vector model. Full
// integration tests link the real canvas transactions and UI dispatch.
unverified proc canvasCommitHook(next) uses [] { [] return 0; }
unverified proc canvasSwapDir(slot) uses [] { [] return 0; }
unverified proc canvasHistoryTiles(slot) uses [] { [] return 0; }
unverified proc canvasHistoryBytes(slot) uses [] { [] return 0; }
unverified proc historyDeepBytes() uses [] { [] return 0; }
unverified proc historyDropDeep() uses [] { [] return 0; }
unverified proc freeCanvasSlot(slot) uses [freeMovedSelection] {
    [freeMovedSelection,slot] return freeMovedSelection(slot);
}
unverified proc canvasHistorySwap(slot,direction) uses [] { [] return 0; }
unverified proc canvasHistoryAction(action,w,h) uses [] { [] return 0; }

unverified proc canvasSwapCount(slot) uses [] { [] return 0; }
