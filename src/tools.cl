// The marquee belongs to the workspace, independent of image undo/redo.
// Cache the inclusive span on each selected ellipse row. Rows near either
// tip of a very thin ellipse can be empty (left > right).
buffer ellipseLeft[4096];
buffer ellipseRight[4096];

unverified proc selectionLeft(y) uses [selection,ellipseLeft] {
    [selection] if (!selection[0]) { [] return 0; }
    [selection,y] if (y<selection[2] || y>selection[4]) { [selection] return selection[3]+1; }
    [selection,ellipseLeft,y] return selection[5] ? ellipseLeft[y] : selection[1];
}
unverified proc selectionRight(y) uses [selection,ellipseRight,docWidth] {
    [selection] if (!selection[0]) { [docWidth] return docWidth()-1; }
    [selection,y] if (y<selection[2] || y>selection[4]) { [selection] return selection[1]-1; }
    [selection,ellipseRight,y] return selection[5] ? ellipseRight[y] : selection[3];
}
unverified proc selectionContains(x,y) uses [selection,ellipseLeft,ellipseRight,load32,selectMap,docWidth] {
    [selection] if (!selection[0]) { [] return 1; }
    [selection,y] if (y<selection[2] || y>selection[4]) { [] return 0; }
    [selection] if (selection[5]==2) {
        [x,selection,y,load32,selectMap,docWidth] return x>=selection[1] && x<=selection[3] &&
            load32(selectMap[0],y*docWidth()+x)%256!=0;
    }
    [selection,x,y,ellipseLeft,ellipseRight] return selection[5] ?
        x>=ellipseLeft[y] && x<=ellipseRight[y] : x>=selection[1] && x<=selection[3];
}

// Test pixel centers against the inscribed ellipse. All distances are in
// half-pixel units. A binary search on the left half gives both edges.
unverified proc ellipseSpans(left,top,right,bottom) uses [ellipseLeft,ellipseRight] {
    [left,right] var w = right-left+1;
    [top,bottom] var h = bottom-top+1;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [y,top,bottom] var dy = 2*y-top-bottom;
        [w,h,dy] var room = w*w*(h*h-dy*dy);
        [left] var lo = left;
        [left,right] var hi = (left+right)/2+1;
        [lo,hi] while (lo<hi) {
            [lo,hi] var mid = (lo+hi)/2;
            [mid,left,right] var dx = 2*mid-left-right;
            [dx,h,room] if (dx*dx*h*h<=room) { [mid] hi = mid; }
            else { [mid] lo = mid+1; }
        }
        [ellipseLeft,y,lo] ellipseLeft[y] = lo;
        [ellipseRight,y,right,left,lo] ellipseRight[y] = right+left-lo;
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc deselect() uses [paintUp,selection,releaseSelection] {
    [paintUp] paintUp();
    [selection] var changed = selection[0];
    [releaseSelection] releaseSelection();
    [selection] selection[0] = 0;
    [selection] selection[5] = 0;
    [changed] return changed;
}

unverified proc selectMarquee(x0,y0,x1,y1,ellipse) uses [paintUp,selection,deselect,docWidth,docHeight,ellipseSpans,releaseSelection] {
    [ellipse] if (ellipse!=0 && ellipse!=1) { [] return 0; }
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [paintUp] paintUp();
    [x0,x1] var left = x0<x1 ? x0 : x1;
    [x0,x1] var right = x0>x1 ? x0 : x1;
    [y0,y1] var top = y0<y1 ? y0 : y1;
    [y0,y1] var bottom = y0>y1 ? y0 : y1;
    [left,right,top,bottom,width,height] if (right<0 || bottom<0 || left>=width || top>=height) {
        [deselect] return deselect();
    }
    [left] if (left<0) { [] left = 0; }
    [top] if (top<0) { [] top = 0; }
    [right,width] if (right>=width) { [width] right = width-1; }
    [bottom,height] if (bottom>=height) { [height] bottom = height-1; }
    [selection,left,top,right,bottom,ellipse] if (selection[0] && selection[5]==ellipse && selection[1]==left && selection[2]==top &&
        selection[3]==right && selection[4]==bottom) { [] return 0; }
    [releaseSelection] releaseSelection();
    [selection] selection[0] = 1;
    [selection,left] selection[1] = left;
    [selection,top] selection[2] = top;
    [selection,right] selection[3] = right;
    [selection,bottom] selection[4] = bottom;
    [selection,ellipse] selection[5] = ellipse;
    [ellipse] if (ellipse) { [ellipseSpans,left,top,right,bottom] ellipseSpans(left,top,right,bottom); }
    [] return 1;
}
unverified proc selectBox(x0,y0,x1,y1) uses [selectMarquee] {
    [selectMarquee,x0,y0,x1,y1] return selectMarquee(x0,y0,x1,y1,0);
}
unverified proc selectEllipse(x0,y0,x1,y1) uses [selectMarquee] {
    [selectMarquee,x0,y0,x1,y1] return selectMarquee(x0,y0,x1,y1,1);
}

unverified proc editablePlane() uses [folderContribution,paintUp,layerSlot,layerActive,stackInfo] {
    [paintUp] paintUp();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,stackInfo,folderContribution] return p>=0 && stackInfo[1202]!=p+1 && folderContribution(p,-1) ? p : -1;
}

// Each successful edit is a single transaction, recomposed only once.
unverified proc toolWrite(p,index,color) uses [store32,planes,stackInfo,editTiles,brushTile,docWidth] {
    [docWidth] var width = docWidth();
    [store32,planes,p,index,color] store32(planes[p],index*4,color);
    [brushTile,index,width] var t = brushTile(index%width,index/width);
    [editTiles,t] editTiles[t] = 1;
    [stackInfo,p,t] stackInfo[3050+p*1152+t] = 1;
    [] return 1;
}

unverified proc toolColor(base,color,alpha,locked) uses [brushMix] {
    [locked,brushMix,color,base] var target = locked ? brushMix(0,color,base/16777216) : color;
    [brushMix,base,target,alpha] return brushMix(base,target,alpha);
}

// Exact-match, four-connected flood fill. Paint before enqueuing, so each
// pixel can be queued once at most. Fixed space avoids recursion on large fills.
buffer floodQueue[1]; // One 32-bit index for every pixel of the largest document.
unverified proc floodOffer(p,index,hit,color,tail) uses [load32,planes,toolWrite,floodQueue,store32,selection,selectionContains,docWidth] {
    [load32,planes,p,index,hit] if (load32(planes[p],index*4)!=hit) { [tail] return tail; }
    [selection,selectionContains,index,docWidth] if (selection[5] &&
        !selectionContains(index%docWidth(),index/docWidth())) { [tail] return tail; }
    [toolWrite,p,index,color] toolWrite(p,index,color);
    [store32,floodQueue,tail,index] store32(floodQueue[0],4*tail,index);
    [tail] return tail+1;
}

unverified proc bucket(x,y,rgb,opacity) uses [editablePlane,selection,selectionContains,load32,planes,toolColor,stackInfo,editBegin,floodOffer,floodQueue,editCommit,docWidth,docHeight,memAlloc] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [editablePlane] var p = editablePlane();
    [p,rgb,opacity] if (p<0 || rgb<0 || opacity<1 || opacity>100) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [selection,width] var right = selection[0] ? selection[3] : width-1;
    [selection,height] var bottom = selection[0] ? selection[4] : height-1;
    [x,y,left,right,top,bottom,selectionContains] if (x<left || x>right || y<top || y>bottom ||
        !selectionContains(x,y)) { [] return 0; }
    [x,y,width] var start = width*y+x;
    [load32,p,planes,start] var hit = load32(planes[p],4*start);
    [toolColor,hit,rgb,opacity,stackInfo,p] var color = toolColor(hit,4278190080+rgb%16777216,
        (255*opacity+50)/100,stackInfo[3014+p]);
    [color,hit] if (color==hit) { [] return 0; }
    [floodQueue] if (!floodQueue[0]) { [floodQueue,memAlloc] floodQueue[0] = memAlloc(16777216); }
    [floodQueue] if (!floodQueue[0]) { [] return 0; }
    [editBegin,p] editBegin(p);
    [floodOffer,p,start,hit,color] var tail = floodOffer(p,start,hit,color,0);
    [] var head = 0;
    [head,tail] while (head<tail) {
        [load32,floodQueue,head] var idx = load32(floodQueue[0],4*head);
        [idx,left,width] if (idx%width>left) { [floodOffer,p,idx,hit,color,tail] tail = floodOffer(p,idx-1,hit,color,tail); }
        [idx,right,width] if (idx%width<right) { [floodOffer,p,idx,hit,color,tail] tail = floodOffer(p,idx+1,hit,color,tail); }
        [idx,top,width] if (idx/width>top) { [floodOffer,p,idx,hit,color,tail,width] tail = floodOffer(p,idx-width,hit,color,tail); }
        [idx,bottom,width] if (idx/width<bottom) { [floodOffer,p,idx,hit,color,tail,width] tail = floodOffer(p,idx+width,hit,color,tail); }
        [head] head = head+1;
    }
    [editCommit] return editCommit(1);
}

// Precompute the 256 colors along the linear gradient. Projection is
// clamped to the endpoints and rounded to the nearest ramp sample.
buffer gradientColors[256];
unverified proc gradient(x0,y0,x1,y1,startRGB,endRGB,opacity) uses [editablePlane,brushCoord,gradientColors,brushMix,stackInfo,planes,selection,selectionLeft,selectionRight,editBegin,load32,toolColor,toolWrite,editCommit,docWidth,docHeight,selectionContains] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [editablePlane] var p = editablePlane();
    [p,x0,y0,startRGB,endRGB,opacity,width,height] if (p<0 || x0<0 || x0>=width || y0<0 || y0>=height ||
        startRGB<0 || endRGB<0 || opacity<1 || opacity>100) { [] return 0; }
    [brushCoord,x1,x0] var dx = brushCoord(x1)-x0;
    [brushCoord,y1,y0] var dy = brushCoord(y1)-y0;
    [dx,dy] var norm = dx*dx+dy*dy;
    [norm] if (!norm) { [] return 0; }
    [startRGB] var a = 4278190080+startRGB%16777216;
    [endRGB] var b = 4278190080+endRGB%16777216;
    [] var i = 0;
    [i] while (i<256) {
        [gradientColors,i,brushMix,a,b] gradientColors[i] = brushMix(a,b,i);
        [i] i = i+1;
    }
    [stackInfo,p] var locked = stackInfo[3014+p];
    [planes,p] var dst = planes[p];
    [opacity] var alpha = (255*opacity+50)/100;
    [selection] var y = selection[0] ? selection[2] : 0;
    [selection,height] var bottom = selection[0] ? selection[4] : height-1;
    [editBegin,p] editBegin(p);
    [] var changed = 0;
    [y,bottom] while (y<=bottom) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var right = selectionRight(y);
        [x,x0,dx,y,y0,dy] var dot = (x-x0)*dx+(y-y0)*dy;
        [x,right] while (x<=right) {
            [x,y,width] var idx = y*width+x;
            [dot,norm] var t = dot<=0 ? 0 : dot>=norm ? 255 : (dot*255+norm/2)/norm;
            [load32,dst,idx] var base = load32(dst,idx*4);
            [toolColor,base,gradientColors,t,alpha,locked] var color = toolColor(base,gradientColors[t],alpha,locked);
            [base,color,selection,selectionContains,x,y] if (base!=color && (selection[5]!=2 || selectionContains(x,y))) {
                [toolWrite,p,idx,color] toolWrite(p,idx,color);
                [] changed = 1;
            }
            [x] x = x+1;
            [dot,dx] dot = dot+dx;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}

unverified proc flipLayer(vertical) uses [editablePlane,stackInfo,planes,selection,selectionLeft,selectionRight,editBegin,load32,toolWrite,editCommit,docWidth,docHeight,original,selectionContains] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [editablePlane] var p = editablePlane();
    [p,stackInfo] if (p<0 || stackInfo[3014+p]) { [] return 0; }
    [planes,p] var dst = planes[p];
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [selection,width] var right = selection[0] ? selection[3] : width-1;
    [selection,height] var bottom = selection[0] ? selection[4] : height-1;
    // Always read the original plane. A reflected hole contributes
    // transparency but cannot itself be overwritten by the reflection.
    [editBegin,p] editBegin(p);
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var end = selectionRight(y);
        [x,end] while (x<=end) {
            [x,y,width] var idx = y*width+x;
            [vertical,top,bottom,y,x,left,right,width] var opposite = vertical ?
                (top+bottom-y)*width+x : y*width+left+right-x;
            [load32,dst,idx] var a = load32(dst,idx*4);
            [load32,original,opposite,selection,selectionContains,width] var b = selection[5]==2 &&
                !selectionContains(opposite%width,opposite/width) ? 0 : load32(original[0],opposite*4);
            [a,b,selection,selectionContains,x,y] if (a!=b && (selection[5]!=2 || selectionContains(x,y))) {
                [toolWrite,p,idx,b] toolWrite(p,idx,b);
                [] changed = 1;
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}

unverified proc clearSelected() uses [editablePlane,stackInfo,planes,selection,selectionLeft,selectionRight,paintClear,editBegin,load32,toolWrite,editCommit,docWidth,selectionContains] {
    [docWidth] var width = docWidth();
    [editablePlane] var p = editablePlane();
    [p,stackInfo] if (p<0 || stackInfo[3014+p]) { [] return 0; }
    [selection] if (!selection[0]) { [paintClear] return paintClear(); }
    [editBegin,p] editBegin(p);
    [planes,p] var dst = planes[p];
    [] var changed = 0;
    [selection] var y = selection[2];
    [y,selection] while (y<=selection[4]) {
        [selectionLeft,y,width] var idx = y*width+selectionLeft(y);
        [y,selectionRight,width] var end = y*width+selectionRight(y);
        [idx,end] while (idx<=end) {
            [load32,dst,idx,selection,selectionContains,width,y] if (load32(dst,idx*4) &&
                (selection[5]!=2 || selectionContains(idx%width,y))) {
                [toolWrite,p,idx] toolWrite(p,idx,0);
                [] changed = 1;
            }
            [idx] idx = idx+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}
