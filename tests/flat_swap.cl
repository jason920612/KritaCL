// Standalone codec fixtures provide immutable sample planes in RAM.
// tests/swap.cl exercises the real storage guard with a damaged file.
unverified proc swapVerifyLayers() uses [] { [] return 1; }
unverified proc openExtent(w,h) uses [setExtent] { [setExtent,w,h] return setExtent(w,h); }
