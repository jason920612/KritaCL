// Set once per tip, after reflecting the stroke motion for symmetry.
// The caller defers all writes until every branch has sampled this dab.
buffer localDelta[2];
buffer localWindow[7]; // source, width, height, left, right, span, last y
unverified proc localBrushMotion(mx,my) uses [localDelta,localWindow] {
    [localWindow] localWindow[0] = 0;
    [localDelta,mx] localDelta[0] = mx;
    [localDelta,my] localDelta[1] = my;
    [] return 1;
}

// Clamp the inverse map before building the taps. A pixel on the last
// column or row must never read across the edge, even at zero weight.
unverified proc localBilinear(src,w,h,u,v) uses [load32] {
    [u,w] u = u<0 ? 0 : u>(w-1)*65536 ? (w-1)*65536 : u;
    [v,h] v = v<0 ? 0 : v>(h-1)*65536 ? (h-1)*65536 : v;
    [u,v,w] var offset = 4*(u/65536+v/65536*w);
    [load32,src,offset] var a = load32(src,offset);
    [u] var fx = u%65536;
    [v] var fy = v%65536;
    [fx,fy] if (!fx && !fy) { [a] return a; }
    [fx,load32,src,offset,a] var b = fx ? load32(src,offset+4) : a;
    [fy,load32,src,offset,w,a] var c = fy ? load32(src,offset+4*w) : a;
    [fx,fy,load32,src,offset,w,c] var d = fx && fy ? load32(src,offset+4*w+4) : c;
    [a,b,c,d] if (a==b && a==c && a==d) { [a] return a; }
    // The four Q32 weights sum to one. Round once, after both axes,
    // with identical weights for all four premultiplied channels.
    [fx,fy] var wa = (65536-fx)*(65536-fy);
    [fx,fy] var wb = fx*(65536-fy);
    [fx,fy] var wc = (65536-fx)*fy;
    [fx,fy] var wd = fx*fy;
    [a,b,c,d,wa,wb,wc,wd] var alpha = (a/16777216*wa+b/16777216*wb+c/16777216*wc+d/16777216*wd+2147483648)/4294967296;
    [alpha] if (!alpha) { [] return 0; }
    [a,b,c,d,wa,wb,wc,wd] var red = (a/65536%256*wa+b/65536%256*wb+c/65536%256*wc+d/65536%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var green = (a/256%256*wa+b/256%256*wb+c/256%256*wc+d/256%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var blue = (a%256*wa+b%256*wb+c%256*wc+d%256*wd+2147483648)/4294967296;
    [alpha,red,green,blue] return alpha*16777216+red*65536+green*256+blue;
}

// Keep up to seven horizontally filtered rows for this dab. The largest
// scanline is a 201-pixel diameter plus three taps beyond either end.
// Each 15-bit lane holds up to 255*121, including the second pass.
buffer localRows[1407];
buffer localTags[7];
buffer localSlots[7];
buffer localTemp[207];
unverified proc localBlurRow(src,w,y,left,right,span,base) uses [localTemp,localRows,load32] {
    [src,w,y] var row = src+4*w*y;
    [left,span] var x = left-span;
    [x,right,span] while (x<=right+span) {
        [load32,row,x,w] var pixel = load32(row,4*(x<0 ? 0 : x>=w ? w-1 : x));
        [localTemp,x,left,pixel] localTemp[x-left+3] =
            ((pixel/16777216*32768+pixel/65536%256)*32768+pixel/256%256)*32768+pixel%256;
        [x] x = x+1;
    }
    [] x = 3;
    [x,right,left] while (x<=right-left+3) {
        [localTemp,x] var sum = localTemp[x-1]+2*localTemp[x]+localTemp[x+1];
        [span] if (span>1) {
            [sum,localTemp,x] sum = 2*sum-localTemp[x]+localTemp[x-2]+localTemp[x+2];
            [span] if (span==3) { [sum,localTemp,x] sum = sum+localTemp[x-3]+localTemp[x+3]; }
        }
        [localRows,base,x,sum] localRows[base+x-3] = sum;
        [x] x = x+1;
    }
    [] return 0;
}

// The pen can skip rows and selections can have holes. Identify rows by
// canvas coordinate, clamping out-of-bounds taps to the closest edge.
unverified proc localBlurWindow(src,w,h,left,right,y,span) uses [localWindow,localTags,localBlurRow,localSlots] {
    [] var i = 0;
    [localWindow,src,w,h,left,right,span] if (localWindow[0]!=src || localWindow[1]!=w || localWindow[2]!=h ||
        localWindow[3]!=left || localWindow[4]!=right || localWindow[5]!=span) {
        [localWindow,src] localWindow[0] = src;
        [localWindow,w] localWindow[1] = w;
        [localWindow,h] localWindow[2] = h;
        [localWindow,left] localWindow[3] = left;
        [localWindow,right] localWindow[4] = right;
        [localWindow,span] localWindow[5] = span;
        [i] while (i<7) { [localTags,i] localTags[i] = 0; [i] i = i+1; }
    } else {
        [localWindow,y] if (localWindow[6]==y) { [] return 0; }
    }
    [localWindow,y] localWindow[6] = y;
    [span] i = -span;
    [i,span] while (i<=span) {
        [y,i,h] var row = y+i<0 ? 0 : y+i>=h ? h-1 : y+i;
        [row] var slot = row%7;
        [localSlots,i,slot] localSlots[i+3] = 201*slot;
        [localTags,slot,row] if (localTags[slot]!=row+1) {
            [localBlurRow,src,w,row,left,right,span,slot] localBlurRow(src,w,row,left,right,span,201*slot);
            [localTags,slot,row] localTags[slot] = row+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

// Dense symmetric kernels [1 2 1], [1 2 3 2 1], [1 1 2 3 2 1 1].
// Round once after both passes to preserve premultiplied color and alpha.
unverified proc localBlur(src,x,y,w,h,span,left,right) uses [localBlurWindow,localRows,localSlots] {
    [localBlurWindow,src,w,h,left,right,y,span] localBlurWindow(src,w,h,left,right,y,span);
    [x,left] x = x-left;
    [localRows,localSlots,x] var center = localRows[localSlots[3]+x];
    [localRows,localSlots,x,center] var sum = localRows[localSlots[2]+x]+2*center+localRows[localSlots[4]+x];
    [span] if (span>1) {
        [sum,center,localRows,localSlots,x] sum = 2*sum-center+localRows[localSlots[1]+x]+localRows[localSlots[5]+x];
        [span] if (span==3) { [sum,localRows,localSlots,x] sum = sum+localRows[localSlots[0]+x]+localRows[localSlots[6]+x]; }
    }
    [span] var denom = span==1 ? 16 : span==2 ? 81 : 121;
    [denom] var half = denom/2;
    [sum,half,denom] return (sum/35184372088832+half)/denom*16777216+
        (sum/1073741824%32768+half)/denom*65536+(sum/32768%32768+half)/denom*256+
        (sum%32768+half)/denom;
}

unverified proc localBrushPixel(kind,src,x,y,dx,dy,r,strength) uses [docWidth,docHeight,load32,localDelta,localBilinear,localBlur] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [src,x,y,w,h] if (!src || x<0 || y<0 || x>=w || y>=h) { [] return 0; }
    [r,strength,kind] if (r<1 || r>100 || strength<1 || strength>100 || kind<2 || kind>4) {
        [load32,src,x,y,w] return load32(src,4*(x+y*w));
    }
    [kind] if (kind==4) {
        [strength] var span = strength<=33 ? 1 : strength<=66 ? 2 : 3;
        [x,dx,r] var left = x-dx-r;
        [x,dx,r] var right = x-dx+r;
        [left,x] left = left<0 ? 0 : left>x ? x : left;
        [right,w,x] right = right>=w ? w-1 : right<x ? x : right;
        [right,left] if (right-left>200) { [x] left = x; [x] right = x; }
        [localBlur,src,x,y,w,h,r,span,left,right] return localBlur(src,x,y,w,h,span>r ? r : span,left,right);
    }
    // The quartic falloff has zero slope both at the tip and at its
    // edge. Pull toward the previous tip to push, or toward the present
    // tip by at most half the radial distance for 2x magnification.
    [r] var rr = r*r;
    [rr,dx,dy] var weight = rr-dx*dx-dy*dy;
    [weight] if (weight<=0) { [load32,src,x,y,w] return load32(src,4*(x+y*w)); }
    [rr,kind] var divisor = rr*rr*(kind==2 ? 100 : 200);
    [weight,strength,divisor] var scale = (weight*weight*strength*65536+divisor/2)/divisor;
    [x,kind,localDelta,dx,scale] var u = x*65536-(kind==2 ? localDelta[0] : dx)*scale;
    [y,kind,localDelta,dy,scale] var v = y*65536-(kind==2 ? localDelta[1] : dy)*scale;
    [localBilinear,src,w,h,u,v] return localBilinear(src,w,h,u,v);
}
