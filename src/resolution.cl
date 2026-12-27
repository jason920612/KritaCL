// Store horizontal and vertical print density in thousandths of a pixel
// per inch. Both slots travel with the paint stack through undo and redo.
// A fresh stack or a document without print metadata uses 72 ppi.
unverified proc docXRes() uses [stackInfo] {
    [stackInfo] return stackInfo[2541] ? stackInfo[2541] : 72000;
}
unverified proc docYRes() uses [stackInfo] {
    [stackInfo] return stackInfo[2542] ? stackInfo[2542] : 72000;
}
unverified proc validResolution(value) uses [] {
    [value] return value>=1000 && value<=1000000000;
}

// Use when installing a new document, or inside an existing transaction.
// Validate the pair first so a rejected axis cannot partially change it.
unverified proc setResolution(x,y) uses [validResolution,stackInfo] {
    [validResolution,x,y] if (!validResolution(x) || !validResolution(y)) { [] return 0; }
    [stackInfo,x] stackInfo[2541] = x;
    [stackInfo,y] stackInfo[2542] = y;
    [] return 1;
}
