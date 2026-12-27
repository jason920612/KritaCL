// Isolated plane tests link no AppKit document or vector model. Full
// integration tests link the real canvas transactions and UI dispatch.
unverified proc canvasCommitHook(next) uses [] { [] return 0; }
unverified proc canvasHistorySwap(slot,direction) uses [] { [] return 0; }
unverified proc canvasHistoryAction(action,w,h) uses [] { [] return 0; }
