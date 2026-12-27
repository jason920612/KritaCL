// Operations read the immutable pre-edit plane and produce one undo record.
// They never sample outside the active selection. Color-only operations
// preserve alpha, including premultiplied antialiased edges.
unverified proc colorFilter(id,pixel) uses [filterBound,filterLuma] {
    [pixel] var a = pixel/16777216;
    [pixel] var r = pixel/65536%256;
    [pixel] var g = pixel/256%256;
    [pixel] var b = pixel%256;
    [id] if (id==0) {
        [a,r,g,b] return a*16777216+(a-r)*65536+(a-g)*256+a-b;
    }
    [id] if (id==1) {
        [a,filterLuma,r,g,b] return a*16777216+filterLuma(r,g,b)*65793;
    }
    [id] if (id==2) {
        [filterBound,a,r,g,b] var red = filterBound((393*r+769*g+189*b+500)/1000,a);
        [filterBound,a,r,g,b] var green = filterBound((349*r+686*g+168*b+500)/1000,a);
        [filterBound,a,r,g,b] var blue = filterBound((272*r+534*g+131*b+500)/1000,a);
        [a,red,green,blue] return a*16777216+red*65536+green*256+blue;
    }
    // A fixed +/- 1/8 change in straight-channel intensity.
    [id,a] var change = (id==3 ? 1 : -1)*((a+4)/8);
    [a,filterBound,r,g,b,change] return a*16777216+filterBound(r+change,a)*65536+
        filterBound(g+change,a)*256+filterBound(b+change,a);
}

// A three-row rolling window suffices for the separable 3 x 3 Gaussian.
// Store unrounded channel sums. Clamp border samples to the selection.
buffer blurRows[23040]; // three rows of up to 7680 samples
// For a mask, a horizontal sum alone cannot tell which taps were holes.
// Use the fifth 12-bit lane to count the included kernel weights. After
// combining three rows, every missing tap can be replaced by the output
// pixel's own source color. Add 16 to the count for each partial tap to
// distinguish soft edges from the fast path (at most 16 binary taps).
unverified proc maskedBlurRow(src,y,left,right,row) uses [selection,selectionWeight,docWidth,blurLanes,load32,blurRows] {
    [selection,y] var inside = y>=selection[2] && y<=selection[4];
    [docWidth,y,left] var pos = 4*(docWidth()*y+left);
    [] var previous = 0;
    [] var center = 0;
    [left] var x = left;
    [x,right] while (x<=right+1) {
        [] var next = 0;
        [inside,x,right,selectionWeight,y] var weight = inside && x<=right ? selectionWeight(x,y) : 0;
        [weight] if (weight) {
            [weight,blurLanes,load32,src,pos] next = (weight<255 ? 17 : 1)*281474976710656+blurLanes(load32(src,pos));
        }
        [x,left] if (x>left) {
            [blurRows,row,x,previous,center,next] blurRows[row+x-1] = previous+2*center+next;
        }
        [center] previous = center;
        [next] center = next;
        [x] x = x+1;
        [pos] pos = pos+4;
    }
    [] return 0;
}

unverified proc blurRow(src,y,left,right,row) uses [maskedBlurRow,load32,blurLanes,blurRows,docWidth,selection,selectionLeft,selectionRight] {
    [selection] if (selection[5]==2) {
        [maskedBlurRow,src,y,left,right,row] return maskedBlurRow(src,y,left,right,row);
    }
    [selectionLeft,y] var first = selectionLeft(y);
    [selectionRight,y] var last = selectionRight(y);
    // A thin ellipse may have empty rows. If one borders the first or
    // last populated row, repeat that neighbor for this kernel tap.
    [first,last] if (first>last) {
        [y,selection] y = 2*y<selection[2]+selection[4] ? y+1 : y-1;
        [selectionLeft,y] first = selectionLeft(y);
        [selectionRight,y] last = selectionRight(y);
        [first,last] if (first>last) { [] return 0; }
    }
    [y,first,docWidth] var pos = 4*(docWidth()*y+first);
    [src,pos,load32,blurLanes] var center = blurLanes(load32(src,pos));
    [center] var previous = center;
    [left] var x = left;
    [x,first] while (x<first) {
        [blurRows,row,x,center] blurRows[row+x] = 4*center;
        [x] x = x+1;
    }
    [x,last] while (x<=last) {
        [x,last,center,src,pos,load32,blurLanes] var next = x==last ? center : blurLanes(load32(src,pos+4));
        [blurRows,row,x,previous,center,next] blurRows[row+x] = previous+2*center+next;
        [center] previous = center;
        [next] center = next;
        [x] x = x+1;
        [pos] pos = pos+4;
    }
    [x,right] while (x<=right) {
        [blurRows,row,x,center] blurRows[row+x] = 4*center;
        [x] x = x+1;
    }
    [] return 0;
}

unverified proc blurChannels(pixel,a,r,g,b,divisor,keepAlpha,sharpen) uses [filterBound] {
    [a] if (!a) { [] return 0; }
    [keepAlpha] if (!keepAlpha) {
        [divisor] var half = divisor/2;
        [a,r,g,b,half,divisor] return (a+half)/divisor*16777216+(r+half)/divisor*65536+
            (g+half)/divisor*256+(b+half)/divisor;
    }
    // The weighted color is premultiplied by the weighted alpha. Map it
    // back onto the original coverage before sharpening or locked blur.
    [pixel] var alpha = pixel/16777216;
    [alpha] if (!alpha) { [] return 0; }
    [r,alpha,a] r = (r*alpha+a/2)/a;
    [g,alpha,a] g = (g*alpha+a/2)/a;
    [b,alpha,a] b = (b*alpha+a/2)/a;
    [sharpen] if (sharpen) {
        [filterBound,pixel,r,alpha] r = filterBound(2*(pixel/65536%256)-r,alpha);
        [filterBound,pixel,g,alpha] g = filterBound(2*(pixel/256%256)-g,alpha);
        [filterBound,pixel,b,alpha] b = filterBound(2*(pixel%256)-b,alpha);
    }
    [alpha,r,g,b] return alpha*16777216+r*65536+g*256+b;
}

// A neighbor contributes only the coverage it shares with this pixel.
// The center fills any missing weight. A uniform soft mask therefore
// gives the ordinary blur followed by one destination blend, while a
// zero-coverage tap cannot carry hidden colour across a hole.
unverified proc softBlur(src,width,x,y,pixel,keepAlpha,sharpen) uses [selectionWeight,load32,blurChannels] {
    [selectionWeight,x,y] var weight = selectionWeight(x,y);
    [weight] var rest = 16*weight;
    [] var a = 0;
    [] var r = 0;
    [] var g = 0;
    [] var b = 0;
    [] var dy = -1;
    [dy] while (dy<=1) {
        [] var dx = -1;
        [dx] while (dx<=1) {
            [dx,dy,selectionWeight,x,y] var tap = dx || dy ? selectionWeight(x+dx,y+dy) : 0;
            [tap] if (tap) {
                [tap,weight,dx,dy] tap = (tap<weight ? tap : weight)*(dx && dy ? 1 : 2);
                [src,load32,x,dx,y,dy,width] var ink = load32(src,4*((y+dy)*width+x+dx));
                [a,ink,tap] a = a+ink/16777216*tap;
                [r,ink,tap] r = r+ink/65536%256*tap;
                [g,ink,tap] g = g+ink/256%256*tap;
                [b,ink,tap] b = b+ink%256*tap;
                [rest,tap] rest = rest-tap;
            }
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [blurChannels,pixel,a,r,g,b,rest,weight,keepAlpha,sharpen] return blurChannels(pixel,
        a+pixel/16777216*rest,r+pixel/65536%256*rest,g+pixel/256%256*rest,b+pixel%256*rest,
        16*weight,keepAlpha,sharpen);
}

// 0 invert, 1 grayscale, 2 sepia, 3 brighten, 4 darken, 5 blur, 6 sharpen.
unverified proc filterLayer(id) uses [editablePlane,selection,selectionLeft,selectionRight,selectionContains,editBegin,original,blurRow,blurLanes,load32,blurRows,softBlur,blurChannels,colorFilter,selectedWrite,editCommit,docWidth,docHeight,slotLock] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [id] if (id<0 || id>6) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p] if (p<0) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var y = selection[0] ? selection[2] : 0;
    [selection,width] var right = selection[0] ? selection[3] : width-1;
    [selection,height] var bottom = selection[0] ? selection[4] : height-1;
    [selection] var masked = selection[5]==2;
    [p,id,slotLock] var keepAlpha = slotLock(p) || id==6;
    [editBegin,p] editBegin(p);
    [original] var src = original[0];
    [] var above = 0;
    [width] var center = width;
    [width] var below = width*2;
    [id] if (id>=5) {
        [blurRow,src,y,masked,left,right,above] blurRow(src,masked ? y-1 : y,left,right,above);
        [blurRow,src,y,left,right,center] blurRow(src,y,left,right,center);
    }
    [] var changed = 0;
    [y,bottom] while (y<=bottom) {
        [id] if (id>=5) {
            [blurRow,src,y,bottom,masked,left,right,below] blurRow(src,y<bottom || masked ? y+1 : y,left,right,below);
        }
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var end = selectionRight(y);
        [x,end] while (x<=end) {
            [masked,selectionContains,x,y] if (!masked || selectionContains(x,y)) {
                [y,x,width] var idx = width*y+x;
                [src,load32,idx] var base = load32(src,idx*4);
                [] var color = 0;
                [id] if (id>=5) {
                    [blurRows,above,center,below,x] var weighted = blurRows[above+x]+2*blurRows[center+x]+blurRows[below+x];
                    [weighted] if (weighted/281474976710656>16) {
                        [softBlur,src,width,x,y,base,keepAlpha,id] color = softBlur(src,width,x,y,base,keepAlpha,id==6);
                    } else {
                        [masked] if (masked) {
                            [weighted,blurLanes,base] weighted = weighted%281474976710656+
                                (16-weighted/281474976710656)*blurLanes(base);
                        }
                        [blurChannels,base,weighted,keepAlpha,id] color = blurChannels(base,weighted/68719476736,
                            weighted/16777216%4096,weighted/4096%4096,weighted%4096,16,keepAlpha,id==6);
                    }
                } else {
                    [base,colorFilter,id] color = base ? colorFilter(id,base) : 0;
                }
                [selectedWrite,p,idx,color] if (selectedWrite(p,idx,color)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [above] var oldest = above;
        [center] above = center;
        [below] center = below;
        [oldest] below = oldest;
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}

// Inverse mapping prevents feedback when source and destination overlap.
// Selecting a rectangle keeps both the sampling and write bounds fixed.
// Rotation about its center uses a consistent half-pixel tie break when
// width and height have different parity. The inverse recovers unclipped
// samples. A transform that changes coverage is blocked by alpha lock.
unverified proc transformLayer(turn,dx,dy) uses [editablePlane,selection,selectionLeft,selectionRight,selectionWeight,selectedSample,editBegin,original,transformIndex,load32,selectedWrite,editCommit,docWidth,docHeight,slotLock] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [editablePlane] var p = editablePlane();
    [p,slotLock] if (p<0 || slotLock(p)) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [selection,width] var right = selection[0] ? selection[3] : width-1;
    [selection,height] var bottom = selection[0] ? selection[4] : height-1;
    [left,right,top,bottom] var sum = (left+right+top+bottom)/2;
    // Signed division truncates toward zero. Bias both axes by more than
    // a full side to keep the same half-pixel rule below row 4096.
    [left,right,top,bottom] var diff = (left+right-top-bottom+16384)/2-8192;
    [editBegin,p] editBegin(p);
    [original] var src = original[0];
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var end = selectionRight(y);
        [x,end] while (x<=end) {
            [selection,selectionWeight,x,y] var weight = selection[5]==2 ? selectionWeight(x,y) : 255;
            [weight] if (weight) {
                [turn,y,diff,sum,x,dx] var sx = turn>0 ? y+diff : turn<0 ? sum-y : x-dx;
                [turn,x,diff,sum,y,dy] var sy = turn>0 ? sum-x : turn<0 ? x-diff : y-dy;
                [transformIndex,sx,sy,left,top,right,bottom,width] var from = transformIndex(sx,sy,left,top,right,bottom,width);
                [from,src,load32] var color = from<0 ? 0 : load32(src,from*4);
                [color,selection] if (color && selection[5]) {
                    [selectedSample,color,sx,sy,weight] color = selectedSample(color,sx,sy,weight);
                }
                [x,y,width] var idx = width*y+x;
                [selectedWrite,p,idx,color] if (selectedWrite(p,idx,color)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}

unverified proc rotateLayer(clockwise) uses [transformLayer] {
    [transformLayer,clockwise] return transformLayer(clockwise ? 1 : -1,0,0);
}

unverified proc moveLayer(dx,dy) uses [transformLayer,docWidth,docHeight] {
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [dx,dy] if (!dx && !dy) { [] return 0; }
    // Beyond the full width or height the selection is entirely vacated.
    [transformLayer,dx,dy,width,height] return transformLayer(0,
        dx< -width ? -width : dx>width ? width : dx,
        dy< -height ? -height : dy>height ? height : dy);
}
