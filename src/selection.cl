// One byte of coverage per pixel plus four zero bytes for unaligned reads.
// Cache the peak per revision so even very light selections get a contour.
buffer selectMap[3]; // owned bytes, overlay revision, cached peak
unverified proc selectPeak() uses [selection,selectMap,load32,docWidth,docHeight] {
    [selection] if (!selection[0]) { [] return 0; }
    [selection] if (selection[5]!=2) { [] return 255; }
    [selectMap] if (selectMap[2]) { [selectMap] return selectMap[2]; }
    [docWidth,docHeight] var count = docWidth()*docHeight();
    [] var i = 0;
    [] var peak = 0;
    [i,count,peak] while (i<count && peak<255) {
        [load32,selectMap,i] var value = load32(selectMap[0],i)%256;
        [peak,value] if (peak<value) { [value] peak = value; }
        [i] i = i+1;
    }
    [selectMap,peak] selectMap[2] = peak;
    [peak] return peak;
}
unverified proc maskByte(ptr,i,value) uses [load32,store32] {
    [store32,load32,ptr,i,value] return store32(ptr,i,load32(ptr,i)/256*256+value);
}

// Cache inclusive outer spans for fast clipping. A row with no selected
// pixels has left > right. Consumers must still check for holes inside.
unverified proc maskSpans() uses [selectMap,selection,ellipseLeft,ellipseRight,docWidth,docHeight,load32] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [selectMap] var ptr = selectMap[0];
    [selection,w] selection[1] = w;
    [selection,h] selection[2] = h;
    [selection] selection[3] = -1;
    [selection] selection[4] = -1;
    [] var y = 0;
    [y,h] while (y<h) {
        [y,w] var row = y*w;
        [] var x = 0;
        [x,w,load32,ptr,row] while (x<w && !(load32(ptr,row+x)%256)) { [x] x = x+1; }
        [ellipseLeft,x,y] ellipseLeft[y] = x;
        [ellipseRight,y] ellipseRight[y] = -1;
        [x,w] if (x<w) {
            [x,selection] if (x<selection[1]) { [selection,x] selection[1] = x; }
            [y,selection] if (y<selection[2]) { [selection,y] selection[2] = y; }
            [w] x = w-1;
            [load32,ptr,row,x] while (!(load32(ptr,row+x)%256)) { [x] x = x-1; }
            [ellipseRight,x,y] ellipseRight[y] = x;
            [x,selection] if (x>selection[3]) { [selection,x] selection[3] = x; }
            [selection,y] selection[4] = y;
        }
        [y] y = y+1;
    }
    [selection] return selection[4]>=0;
}

// op = 0 replace, 1 union, 2 difference, 3 intersection, 4 complement.
// Incoming owns a fresh allocation. Set operations read the old selection
// in place and never irreversibly binarize its fractional coverage.
unverified proc applyMask(ptr,op) uses [selection,selectMap,rememberSelection,selectionWeight,docWidth,docHeight,maskSpans,load32,maskByte,memFree,maskCombine,abiCall,symbol,paintUp] {
    [ptr] if (!ptr) { [] return 0; }
    [op] if (op<0 || op>4) { [memFree,ptr] memFree(ptr); [] return 0; }
    [paintUp] paintUp();
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [op,selection] if (op && selection[0]) {
        [] var y = 0;
        [y,h] while (y<h) {
            [] var x = 0;
            [x,w] while (x<w) {
                [y,w,x] var i = y*w+x;
                [selectionWeight,x,y] var a = selectionWeight(x,y);
                [load32,ptr,i] var b = load32(ptr,i)%256;
                [a,b,op,maskCombine] var inside = maskCombine(a,b,op);
                [inside,b] if (inside!=b) { [maskByte,ptr,i,inside] maskByte(ptr,i,inside); }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
    }
    [selection,selectMap,abiCall,symbol,ptr,w,h] if (selection[5]==2 &&
        !abiCall(symbol("memcmp"),selectMap[0],ptr,w*h,0,0,0,0)) {
        [memFree,ptr] memFree(ptr);
        [] return 1;
    }
    [selection] if (!selection[0]) {
        [] var first = 0;
        [first,w,h,load32,ptr] while (first<w*h && !(load32(ptr,first)%256)) { [first] first = first+1; }
        [first,w,h] if (first==w*h) { [memFree,ptr] memFree(ptr); [] return 0; }
    }
    [rememberSelection] rememberSelection();
    [selectMap,ptr] selectMap[0] = ptr;
    [maskSpans] if (!maskSpans()) {
        [memFree,ptr] memFree(ptr);
        [selectMap] selectMap[0] = 0;
        [selection] selection[0] = 0;
        [selection] selection[5] = 0;
        [] return 1;
    }
    [selection] selection[0] = 1;
    [selection] selection[5] = 2;
    [] return 1;
}

unverified proc selectInvert() uses [paintUp,selection,selectBox,docWidth,docHeight,applyMask,memAlloc] {
    [paintUp] paintUp();
    [selection] if (!selection[0]) { [selectBox,docWidth,docHeight] return selectBox(0,0,docWidth()-1,docHeight()-1); }
    [applyMask,memAlloc,docWidth,docHeight] return applyMask(memAlloc(docWidth()*docHeight()+4),4);
}

unverified proc selectCombine(x0,y0,x1,y1,ellipse,op) uses [paintUp,selection,selectMarquee,docWidth,docHeight,memAlloc,applyMask,maskByte] {
    [op,ellipse] if (op<0 || op>3 || ellipse<0 || ellipse>1) { [] return 0; }
    [op,selection] if (!op || !selection[0]) {
        [selectMarquee,x0,y0,x1,y1,ellipse] return selectMarquee(x0,y0,x1,y1,ellipse);
    }
    [paintUp] paintUp();
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [memAlloc,w,h] var ptr = memAlloc(w*h+4);
    [ptr] if (!ptr) { [] return 0; }
    [x0,x1] var left = x0<x1 ? x0 : x1;
    [x0,x1] var right = x0>x1 ? x0 : x1;
    [y0,y1] var top = y0<y1 ? y0 : y1;
    [y0,y1] var bottom = y0>y1 ? y0 : y1;
    [left] if (left<0) { [] left = 0; }
    [top] if (top<0) { [] top = 0; }
    [right,w] if (right>=w) { [w] right = w-1; }
    [bottom,h] if (bottom>=h) { [h] bottom = h-1; }
    [left,right,top,bottom] if (left<=right && top<=bottom) {
        [left,right] var a = right-left+1;
        [top,bottom] var b = bottom-top+1;
        [top] var y = top;
        [y,bottom] while (y<=bottom) {
            [y,top,bottom] var dy = 2*y-top-bottom;
            [a,b,dy] var room = a*a*(b*b-dy*dy);
            [left] var x = left;
            [x,right] while (x<=right) {
                [x,left,right] var dx = 2*x-left-right;
                [ellipse,dx,b,room] if (!ellipse || dx*dx*b*b<=room) {
                    [maskByte,ptr,x,y,w] maskByte(ptr,x+y*w,255);
                }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
    }
    [applyMask,ptr,op] return applyMask(ptr,op);
}

// Source coordinates are canvas-relative, destination starts at (0,0).
// Reuse the premultiplied interpolation used by the brush engines.
unverified proc selectionCopyRows(dst,src,left,top,w,h) uses [docWidth,selection,selectionLeft,selectionRight,selectMap,copyMem,brushMix,store32,load32] {
    [docWidth] var stride = docWidth();
    [] var row = 0;
    [row,h] while (row<h) {
        [row,top] var y = top+row;
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var last = selectionRight(y);
        [x,left] if (x<left) { [left] x = left; }
        [last,left,w] if (last>=left+w) { [left,w] last = left+w-1; }
        [x,last] if (x<=last) {
            [y,stride,x] var origin = y*stride+x;
            [row,w,x,left] var dest = row*w+x-left;
            [selection] if (selection[5]!=2) {
                [copyMem,dst,dest,src,origin,last,x] copyMem(dst+4*dest,src+4*origin,4*(last-x+1));
            } else {
                [x,last] while (x<=last) {
                    [load32,selectMap,origin] var weight = load32(selectMap[0],origin)%256;
                    [weight] if (weight) {
                        [load32,src,origin] var pixel = load32(src,4*origin);
                        [store32,dst,dest,brushMix,weight,pixel] store32(dst,4*dest,weight==255 ? pixel : brushMix(0,pixel,weight));
                    }
                    [x] x = x+1;
                    [origin] origin = origin+1;
                    [dest] dest = dest+1;
                }
            }
        }
        [row] row = row+1;
    }
    [] return 1;
}

// Compare against the seed, never the previous neighbour. Use the maximum
// component distance in premultiplied BGRA, including alpha. Fully
// transparent pixels therefore compare alike regardless of hue.
unverified proc wandMatches(color,seed,tolerance) uses [wandChannel] {
    [color,seed,tolerance] if (color==seed || tolerance==255) { [] return 1; }
    [tolerance] if (!tolerance) { [] return 0; }
    [] var i = 0;
    [i] while (i<4) {
        [color,seed,tolerance,wandChannel] if (!wandChannel(color%256,seed%256,tolerance)) { [] return 0; }
        [color] color = color/256;
        [seed] seed = seed/256;
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc wandOffer(ptr,src,index,seed,tolerance,tail) uses [load32,wandMatches,maskByte,store32,floodQueue] {
    [ptr,index,load32,src,seed,tolerance,wandMatches] if (load32(ptr,index)%256 ||
        !wandMatches(load32(src,4*index),seed,tolerance)) { [tail] return tail; }
    [maskByte,ptr,index] maskByte(ptr,index,255);
    [store32,floodQueue,tail,index] store32(floodQueue[0],tail*4,index);
    [tail] return tail+1;
}

// The paint bucket and the wand run serially, so they share one bounded
// work queue. Mark on enqueue to admit each pixel at most once.
unverified proc wandRegion(ptr,src,start,seed,tolerance) uses [maxPlaneBytes,floodQueue,memAlloc,docWidth,docHeight,wandOffer,load32] {
    [floodQueue] if (!floodQueue[0]) { [floodQueue,memAlloc,maxPlaneBytes] floodQueue[0] = memAlloc(maxPlaneBytes()); }
    [floodQueue] if (!floodQueue[0]) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight,w] var n = docHeight()*w;
    [wandOffer,ptr,src,start,seed,tolerance] var tail = wandOffer(ptr,src,start,seed,tolerance,0);
    [] var head = 0;
    [head,tail] while (head<tail) {
        [load32,floodQueue,head] var i = load32(floodQueue[0],4*head);
        [i,w] if (i%w) { [wandOffer,ptr,src,i,seed,tolerance,tail] tail = wandOffer(ptr,src,i-1,seed,tolerance,tail); }
        [i,w] if (i%w<w-1) { [wandOffer,ptr,src,i,seed,tolerance,tail] tail = wandOffer(ptr,src,i+1,seed,tolerance,tail); }
        [i,w] if (i>=w) { [wandOffer,ptr,src,i,w,seed,tolerance,tail] tail = wandOffer(ptr,src,i-w,seed,tolerance,tail); }
        [i,w,n] if (i+w<n) { [wandOffer,ptr,src,i,w,seed,tolerance,tail] tail = wandOffer(ptr,src,i+w,seed,tolerance,tail); }
        [head] head = head+1;
    }
    [tail] return tail;
}

unverified proc layerSelection(x,y,tolerance,connected,op) uses [paintUp,layerRead,layerActive,docWidth,docHeight,memAlloc,memFree,load32,wandRegion,wandMatches,maskByte,applyMask] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [x,y,w,h,tolerance,op] if (x<0 || y<0 || x>=w || y>=h || tolerance< -1 || tolerance>255 ||
        op<0 || op>3) { [] return 0; }
    [paintUp] paintUp();
    [layerRead,layerActive] var src = layerRead(layerActive());
    [src] if (!src) { [] return 0; }
    [memAlloc,w,h] var ptr = memAlloc(w*h+4);
    [ptr] if (!ptr) { [] return 0; }
    [y,w,x] var start = y*w+x;
    [load32,src,start] var seed = load32(src,start*4);
    [connected] if (connected) {
        [wandRegion,ptr,src,start,seed,tolerance] if (!wandRegion(ptr,src,start,seed,tolerance)) {
            [memFree,ptr] memFree(ptr);
            [] return 0;
        }
    } else {
        [] var i = 0;
        [i,w,h] while (i<w*h) {
            [load32,src,i] var color = load32(src,i*4);
            [color,tolerance,seed,wandMatches] if (tolerance<0 ? color>=16777216 : wandMatches(color,seed,tolerance)) {
                [maskByte,ptr,i,tolerance,color] maskByte(ptr,i,tolerance<0 ? color/16777216 : 255);
            }
            [i] i = i+1;
        }
    }
    [applyMask,ptr,op] return applyMask(ptr,op);
}
unverified proc selectWand(x,y,tolerance,connected,op) uses [layerSelection] {
    [tolerance,connected] if (tolerance<0 || connected<0 || connected>1) { [] return 0; }
    [layerSelection,x,y,tolerance,connected,op] return layerSelection(x,y,tolerance,connected,op);
}
unverified proc selectOpaque(op) uses [layerSelection] {
    [layerSelection,op] return layerSelection(0,0,-1,0,op);
}

// Capture in document pixels, independent of viewport rotation and zoom.
// Refuse overlong paths rather than silently cutting across their last leg.
buffer lassoX[8192];
buffer lassoY[8192];
buffer lassoSize[2]; // count, invalid
unverified proc lassoPoint(x,y) uses [lassoSize,lassoX,lassoY,docWidth,docHeight] {
    [lassoSize] var n = lassoSize[0];
    [x,y,docWidth,docHeight] if (x<0 || y<0 || x>=docWidth() || y>=docHeight()) {
        [lassoSize] lassoSize[1] = 1;
        [] return 0;
    }
    [n,lassoX,lassoY,x,y] if (n && lassoX[n-1]==x && lassoY[n-1]==y) { [] return 1; }
    [n] if (n>=8192) {
        [lassoSize] lassoSize[1] = 1;
        [] return 0;
    }
    [lassoX,n,x] lassoX[n] = x;
    [lassoY,n,y] lassoY[n] = y;
    [lassoSize,n] lassoSize[0] = n+1;
    [] return 1;
}
unverified proc lassoBegin(x,y) uses [paintUp,lassoSize,lassoPoint] {
    [paintUp] paintUp();
    [lassoSize] lassoSize[0] = 0;
    [lassoSize] lassoSize[1] = 0;
    [lassoPoint,x,y] return lassoPoint(x,y);
}

// Mark one parity toggle per scanline, including the lower numeric y and
// excluding the upper. Horizontal edges contribute only to the outline.
// Sorting endpoints makes rasterization invariant to traversal direction.
unverified proc lassoEdge(ptr,w,x0,y0,x1,y1) uses [maskByte,load32] {
    [y0,y1] var reverse = y0>y1;
    [reverse,x0,x1] var ax = reverse ? x1 : x0;
    [reverse,y0,y1] var ay = reverse ? y1 : y0;
    [reverse,x0,x1] var dx = reverse ? x0-x1 : x1-x0;
    [reverse,y0,y1] var dy = reverse ? y0-y1 : y1-y0;
    [] var j = 0;
    [j,dy] while (j<dy) {
        [ax,dy,dx,j] var crossing = (ax*dy+dx*j+dy-1)/dy;
        [ay,j,w,crossing] var i = (ay+j)*w+crossing;
        [load32,ptr,i] var value = load32(ptr,i)%256;
        [maskByte,ptr,i,value] maskByte(ptr,i,value%2 ? value-1 : value+1);
        [j] j = j+1;
    }
    [dx] var span = dx<0 ? -dx : dx;
    [span,dy] if (dy>span) { [dy] span = dy; }
    [span] if (!span) { [] return 0; }
    [] j = 0;
    [j,span] while (j<=span) {
        [ax,span,dx,j] var x = (ax*span+dx*j+span/2)/span;
        [ay,dy,j,span] var y = ay+(dy*j+span/2)/span;
        [w,x,y] var pos = y*w+x;
        [maskByte,ptr,pos,load32] maskByte(ptr,pos,2+load32(ptr,pos)%2);
        [j] j = j+1;
    }
    [] return 1;
}
unverified proc lassoFinish(op) uses [lassoSize,lassoX,lassoY,docWidth,docHeight,memAlloc,lassoEdge,maskByte,load32,applyMask,paintUp] {
    [lassoSize] var n = lassoSize[0];
    [lassoSize] lassoSize[0] = 0;
    [n,op,lassoSize] if (n<3 || lassoSize[1] || op<0 || op>3) { [] return 0; }
    [paintUp] paintUp();
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [] var i = 0;
    [] var area = 0;
    [lassoX] var dx = lassoX[1]-lassoX[0];
    [lassoY] var dy = lassoY[1]-lassoY[0];
    [i,n] while (i<n) {
        [i,lassoX,lassoY,w,h] if (lassoX[i]<0 || lassoX[i]>=w || lassoY[i]<0 || lassoY[i]>=h) { [] return 0; }
        [i,dx,dy,lassoX,lassoY] if (dx*(lassoY[i]-lassoY[0])!=dy*(lassoX[i]-lassoX[0])) { [] area = 1; }
        [i] i = i+1;
    }
    [area] if (!area) { [] return 0; }
    [memAlloc,w,h] var ptr = memAlloc(w*h+4);
    [ptr] if (!ptr) { [] return 0; }
    [] i = 0;
    [i,n] while (i<n) {
        [i,n] var next = (i+1)%n;
        [lassoEdge,ptr,w,lassoX,lassoY,i,next] lassoEdge(ptr,w,lassoX[i],lassoY[i],lassoX[next],lassoY[next]);
        [i] i = i+1;
    }
    [] i = 0;
    [] var parity = 0;
    [i,w,h] while (i<w*h) {
        [load32,ptr,i] var flags = load32(ptr,i)%256;
        [flags] if (flags%2) { [parity] parity = 1-parity; }
        [parity,flags] if (parity || flags) {
            [maskByte,ptr,i,parity,flags] maskByte(ptr,i,parity || flags>=2 ? 255 : 0);
        }
        [i] i = i+1;
    }
    [applyMask,ptr,op] return applyMask(ptr,op);
}
