// Read adapter only for v0.30.0. Its layer pointers were permanent.
unverified proc layerRead(i) uses [layerPointer] { [layerPointer,i] return layerPointer(i); }
unverified proc tileReleaseViews(keep) uses [] { [] return 1; }

unverified proc slotMap(p) uses [stackInfo] { [stackInfo,p] return stackInfo[2468+p]; }
