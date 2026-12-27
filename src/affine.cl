// Integer-only inverse mapping. Coordinates use 24 fractional bits and
// the origin is the top-left pixel center of the selection. Rotation is
// clockwise in screen coordinates. Scale precedes rotation.

// Sampling coordinates are relative to the selection's bounding box.
// Test every tap so excluded corners and holes never bleed inward.
unverified proc affineTap(src,x,y,stride,weight) uses [selection,selectedSample,load32] {
    [load32,src,x,y,stride] var color = load32(src,4*(y*stride+x));
    [selection,selectedSample,color,x,y,weight] return selection[5] ?
        selectedSample(color,x+selection[1],y+selection[2],weight) : color;
}

unverified proc affineNearest(src,w,h,u,v,stride,weight) uses [affineTap] {
    [u,v,w,h] if (u< -8388608 || v< -8388608 ||
        u>=w*16777216-8388608 || v>=h*16777216-8388608) { [] return 0; }
    [u] var x = (u+8388608)/16777216;
    [v] var y = (v+8388608)/16777216;
    [affineTap,src,x,y,stride,weight] return affineTap(src,x,y,stride,weight);
}

// Interpolate premultiplied channels independently with the same four
// nonnegative weights. The weights sum to 2^32, so one final rounding
// keeps every channel <= alpha and avoids a dark transparent fringe.
unverified proc affineBlend(a,b,c,d,fx,fy) uses [] {
    [a,b,c,d] if (a==b && a==c && a==d) { [a] return a; }
    [fx,fy] var wa = (65536-fx)*(65536-fy);
    [fx,fy] var wb = fx*(65536-fy);
    [fx,fy] var wc = (65536-fx)*fy;
    [fx,fy] var wd = fx*fy;
    [a,b,c,d,wa,wb,wc,wd] var alpha = (a/16777216*wa+b/16777216*wb+
        c/16777216*wc+d/16777216*wd+2147483648)/4294967296;
    [alpha] if (!alpha) { [] return 0; }
    [a,b,c,d,wa,wb,wc,wd] var red = (a/65536%256*wa+b/65536%256*wb+
        c/65536%256*wc+d/65536%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var green = (a/256%256*wa+b/256%256*wb+
        c/256%256*wc+d/256%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var blue = (a%256*wa+b%256*wb+c%256*wc+d%256*wd+2147483648)/4294967296;
    [alpha,red,green,blue] return alpha*16777216+red*65536+green*256+blue;
}

unverified proc affineLinear(src,w,h,u,v,stride,weight) uses [affineTap,affineBlend] {
    [u,v,w,h] if (u<= -16777216 || v<= -16777216 || u>=w*16777216 || v>=h*16777216) { [] return 0; }
    // Add one pixel before rounding to Q16. This makes division floor
    // correctly on the left and top borders despite signed truncation.
    [u] var sx = (u+16777216+128)/256;
    [v] var sy = (v+16777216+128)/256;
    [sx] var x = sx/65536-1;
    [sy] var y = sy/65536-1;
    [x,y,w,h] if (x>=w || y>=h) { [] return 0; }
    [sx] var fx = sx%65536;
    [sy] var fy = sy%65536;
    [x,y,affineTap,src,stride,weight] var a = x>=0 && y>=0 ? affineTap(src,x,y,stride,weight) : 0;
    [fx,fy] if (!fx && !fy) { [a] return a; }
    // Each tap is checked independently. Pixels outside the source
    // selection contribute transparent black, even on a populated plane.
    [x,w,y,affineTap,src,stride,weight] var b = x+1<w && y>=0 ? affineTap(src,x+1,y,stride,weight) : 0;
    [x,y,h,affineTap,src,stride,weight] var c = x>=0 && y+1<h ? affineTap(src,x,y+1,stride,weight) : 0;
    [x,w,y,h,affineTap,src,stride,weight] var d = x+1<w && y+1<h ? affineTap(src,x+1,y+1,stride,weight) : 0;
    [affineBlend,a,b,c,d,fx,fy] return affineBlend(a,b,c,d,fx,fy);
}

// Percent scales are positive integers. The selection itself stays fixed.
// One immutable source and one edit transaction cover both transforms.
unverified proc affineLayer(scaleX,scaleY,degrees,bilinear) uses [editablePlane,stackInfo,selection,selectionLeft,selectionRight,selectionWeight,affineSin,editBegin,original,affineLinear,affineNearest,selectedWrite,editCommit,docWidth,docHeight] {
    [scaleX,scaleY,degrees,bilinear] if (scaleX<1 || scaleX>1000 || scaleY<1 || scaleY>1000 ||
        degrees< -360 || degrees>360 || bilinear<0 || bilinear>1 ||
        (scaleX==100 && scaleY==100 && !(degrees%360))) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p,stackInfo] if (p<0 || stackInfo[3014+p]) { [] return 0; }
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection] var top = selection[0] ? selection[2] : 0;
    [docWidth] var stride = docWidth();
    [selection,stride] var w = selection[0] ? selection[3]-selection[1]+1 : stride;
    [selection,docHeight] var h = selection[0] ? selection[4]-selection[2]+1 : docHeight();
    [w,h] if (w==1 && h==1) { [] return 0; }
    [affineSin,degrees] var sine = affineSin(degrees);
    [affineSin,degrees] var cosine = affineSin(degrees+90);
    [w] var cx = (w-1)*8388608;
    [h] var cy = (h-1)*8388608;
    [left,top,stride] var start = top*stride+left;
    [editBegin,p] editBegin(p);
    [original,start] var src = original[0]+4*start;
    [] var changed = 0;
    [] var y = 0;
    [y,h] while (y<h) {
        // Twice the distance from the geometric center handles even and
        // odd dimensions uniformly. Advance unrounded numerators per row.
        [selectionLeft,y,top,left] var x = selectionLeft(top+y)-left;
        [selectionRight,y,top,left] var end = selectionRight(top+y)-left;
        [x,w] var dx = 2*x+1-w;
        [y,h] var dy = 2*y+1-h;
        [cosine,sine,dx,dy] var along = 50*(cosine*dx+sine*dy);
        [cosine,sine,dx,dy] var across = 50*(cosine*dy-sine*dx);
        [x,end] while (x<=end) {
            [selection,selectionWeight,left,top,x,y] var weight = selection[5]==2 ? selectionWeight(left+x,top+y) : 255;
            [weight] if (weight) {
                [cx,along,scaleX] var u = cx+along/scaleX;
                [cy,across,scaleY] var v = cy+across/scaleY;
                [bilinear,affineLinear,affineNearest,src,w,h,u,v,stride,weight] var color = bilinear ?
                    affineLinear(src,w,h,u,v,stride,weight) : affineNearest(src,w,h,u,v,stride,weight);
                [y,x,stride] var index = stride*y+x;
                [selectedWrite,p,start,index,color] if (selectedWrite(p,start+index,color)) {
                    [] changed = 1;
                }
            }
            [along,cosine] along = along+100*cosine;
            [across,sine] across = across-100*sine;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}
