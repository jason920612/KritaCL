// Integer-only inverse mapping. Coordinates use 24 fractional bits and
// the origin is the top-left pixel center of the selection. Rotation is
// clockwise in screen coordinates. Scale precedes rotation.

// Fold to [0,90] and evaluate sin(x) through x^17. Keep the accumulated
// series in Q31 and the multipliers in Q29 to leave room for x^3.
// The largest intermediate is below 4.5e18 even at pi/2. Return Q24.
// Keep exact half and whole turns for pixel-aligned transformations.
unverified proc affineSin(degrees) uses [] {
    [degrees] var angle = (degrees+720)%360;
    [angle] var sign = angle>=180 ? -1 : 1;
    [angle] angle = angle%180;
    [angle] if (angle>90) { [angle] angle = 180-angle; }
    [angle] if (!angle) { [] return 0; }
    [angle] if (angle==30) { [sign] return sign*8388608; }
    [angle] if (angle==90) { [sign] return sign*16777216; }
    [angle] var x = (angle*1686629713+90)/180;
    [angle] var term = (angle*6746518852+90)/180;
    [term] var sum = term;
    [] var n = 2;
    [term,n] while (term && n<=16) {
        [term,x] term = (term*x+268435456)/536870912;
        [term,x] term = (term*x+268435456)/536870912;
        [n] var divisor = n*(n+1);
        [term,divisor] term = (term+divisor/2)/divisor;
        [sum,term,n] sum = n%4 ? sum-term : sum+term;
        [n] n = n+2;
    }
    [sum,sign] return sign*((sum+64)/128);
}

// Sampling coordinates are relative to the selection's bounding box.
// Test every tap of an ellipse, so excluded corners never bleed inward.
unverified proc affineTap(src,x,y,stride) uses [selection,selectionContains,load32] {
    [selection,selectionContains,x,y] if (selection[5] &&
        !selectionContains(x+selection[1],y+selection[2])) { [] return 0; }
    [load32,src,x,y,stride] return load32(src,4*(y*stride+x));
}

unverified proc affineNearest(src,w,h,u,v,stride) uses [affineTap] {
    [u,v,w,h] if (u< -8388608 || v< -8388608 ||
        u>=w*16777216-8388608 || v>=h*16777216-8388608) { [] return 0; }
    [u] var x = (u+8388608)/16777216;
    [v] var y = (v+8388608)/16777216;
    [affineTap,src,x,y,stride] return affineTap(src,x,y,stride);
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

unverified proc affineLinear(src,w,h,u,v,stride) uses [affineTap,affineBlend] {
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
    [x,y,affineTap,src,stride] var a = x>=0 && y>=0 ? affineTap(src,x,y,stride) : 0;
    [fx,fy] if (!fx && !fy) { [a] return a; }
    // Each tap is checked independently. Pixels outside the source
    // selection contribute transparent black, even on a populated plane.
    [x,w,y,affineTap,src,stride] var b = x+1<w && y>=0 ? affineTap(src,x+1,y,stride) : 0;
    [x,y,h,affineTap,src,stride] var c = x>=0 && y+1<h ? affineTap(src,x,y+1,stride) : 0;
    [x,w,y,h,affineTap,src,stride] var d = x+1<w && y+1<h ? affineTap(src,x+1,y+1,stride) : 0;
    [affineBlend,a,b,c,d,fx,fy] return affineBlend(a,b,c,d,fx,fy);
}

// Percent scales are positive integers. The selection itself stays fixed.
// One immutable source and one edit transaction cover both transforms.
unverified proc affineLayer(scaleX,scaleY,degrees,bilinear) uses [editablePlane,stackInfo,selection,selectionLeft,selectionRight,affineSin,editBegin,original,affineLinear,affineNearest,load32,toolWrite,editCommit,docWidth,docHeight] {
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
            [cx,along,scaleX] var u = cx+along/scaleX;
            [cy,across,scaleY] var v = cy+across/scaleY;
            [bilinear,affineLinear,affineNearest,src,w,h,u,v,stride] var color = bilinear ?
                affineLinear(src,w,h,u,v,stride) : affineNearest(src,w,h,u,v,stride);
            [y,x,stride] var index = stride*y+x;
            [load32,src,index,color] if (load32(src,index*4)!=color) {
                [toolWrite,p,start,index,color] toolWrite(p,start+index,color);
                [] changed = 1;
            }
            [along,cosine] along = along+100*cosine;
            [across,sine] across = across-100*sine;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed,editCommit] return changed ? editCommit(1) : 0;
}
