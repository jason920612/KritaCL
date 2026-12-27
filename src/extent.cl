// The native composite is contiguous. Paint storage and redraw use 64 x 64
// tiles. Bound both dimensions and total allocation. For legal values
// ceil(w/64)*ceil(h/64) <= (w*h + 63*(w+h) + 3969)/4096 < 8448.
// The two products differ for partially occupied edge tiles. A 4353 by
// 7621 canvas has 8280 tiles, more than a 7680 by 4320 canvas (8160).
unverified proc maxCanvasSide() uses [] { [] return 7680; }
unverified proc maxPlaneBytes() uses [] { [] return 132710400; }
// ORA and KRA share a whole-archive ceiling. Use it for the canvas
// preflight too, before allocating enlarged copies of mask planes.
unverified proc projectFileLimit() uses [] { [] return 671088640; }
unverified proc tileCapacity() uses [] { [] return 8448; }
unverified proc tileDirBytes() uses [tileCapacity] { [tileCapacity] return 8*tileCapacity(); }

buffer extent[2];
unverified proc docWidth() uses [extent] { [extent] return extent[0] ? extent[0] : 1200; }
unverified proc docHeight() uses [extent] { [extent] return extent[1] ? extent[1] : 800; }
unverified proc docBytes() uses [docWidth,docHeight] { [docWidth,docHeight] return 4*docWidth()*docHeight(); }
unverified proc docColumns() uses [docWidth] { [docWidth] return (docWidth()+63)/64; }
unverified proc docTiles() uses [docColumns,docHeight] { [docColumns,docHeight] return docColumns()*((docHeight()+63)/64); }
unverified proc validExtent(w,h) uses [maxCanvasSide,maxPlaneBytes] {
    [w,h,maxCanvasSide,maxPlaneBytes] return w>=1 && h>=1 && w<=maxCanvasSide() && h<=maxCanvasSide() && w*h<=maxPlaneBytes()/4;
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
