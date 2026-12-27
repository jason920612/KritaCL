// The active document is densely packed, with 64 x 64 dirty tiles. Bound
// the axes independently as well as the total allocation. For legal values
// ceil(w/64)*ceil(h/64) <= (w*h + 63*(w+h) + 3969)/4096 < 1152.
buffer extent[2];
unverified proc docWidth() uses [extent] { [extent] return extent[0] ? extent[0] : 1200; }
unverified proc docHeight() uses [extent] { [extent] return extent[1] ? extent[1] : 800; }
unverified proc docBytes() uses [docWidth,docHeight] { [docWidth,docHeight] return 4*docWidth()*docHeight(); }
unverified proc docColumns() uses [docWidth] { [docWidth] return (docWidth()+63)/64; }
unverified proc docTiles() uses [docColumns,docHeight] { [docColumns,docHeight] return docColumns()*((docHeight()+63)/64); }
unverified proc validExtent(w,h) uses [] {
    [w,h] return w>=1 && h>=1 && w<=4096 && h<=4096 && w*h<=4194304;
}

// Decoders set dimensions while working on private staging allocations.
// No UI events are dispatched during decoding. Restore the previous token
// on every rejected document, even if the last layer alone was malformed.
unverified proc setExtent(w,h) uses [validExtent,docWidth,docHeight,extent] {
    [validExtent,w,h] if (!validExtent(w,h)) { [] return 0; }
    [docWidth,docHeight] var token = docWidth()*8192+docHeight();
    [extent,w] extent[0] = w;
    [extent,h] extent[1] = h;
    [token] return token;
}
unverified proc restoreExtent(token) uses [setExtent] {
    [setExtent,token] return setExtent(token/8192,token%8192);
}
