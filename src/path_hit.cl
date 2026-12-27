// Hit tests stay independent of a graphics context or a raster preview.
// Work in Q12 relative to the pointer. Split only subcurves whose control
// hull can still touch the brush footprint or change the winding number.
// A depth-first walk needs just one extra record per split.
buffer pathHull[120];

unverified proc pathSide(a,b,c,d,r) uses [] {
    [a,b,c,d,r] return a>r && b>r && c>r && d>r ? 1 :
        a< -r && b< -r && c< -r && d< -r ? -1 : 0;
}

// A cubic's maximum deviation from its chord is bounded componentwise
// by 3/4 of the maximum second control difference. Each split divides
// this bound by four. Degenerate lines with collapsed handles are exact.
unverified proc pathStraight(a,b,c,d) uses [] {
    [a,b,c] var left = a-2*b+c;
    [b,c,d] var right = b-2*c+d;
    [left,right] return left>= -16 && left<=16 && right>= -16 && right<=16;
}
unverified proc pathBisect(k) uses [pathHull] {
    [pathHull,k] var a = pathHull[k];
    [pathHull,k] var b = pathHull[k+2];
    [pathHull,k] var c = pathHull[k+4];
    [pathHull,k] var d = pathHull[k+6];
    [pathHull,k,a,b] pathHull[k+2] = (a+b)/2;
    [pathHull,k,a,b,c] pathHull[k+4] = (a+2*b+c)/4;
    [pathHull,k,a,b,c,d] pathHull[k+6] = (a+3*b+3*c+d)/8;
    [pathHull,k] pathHull[k+8] = pathHull[k+6];
    [pathHull,k,b,c,d] pathHull[k+10] = (b+2*c+d)/4;
    [pathHull,k,c,d] pathHull[k+12] = (c+d)/2;
    [pathHull,k,d] pathHull[k+14] = d;
    [] return 1;
}

// Test the round-ended stroke at the closest point. Squaring the cross
// product overflows for large cropped shapes. A Q30 projection computed
// six bits at a time keeps each intermediate below 2^62 even across the
// entire [-16384,16383] workspace.
unverified proc pathNearSegment(ax,ay,bx,by,r) uses [] {
    [ax,bx] var dx = bx-ax;
    [ay,by] var dy = by-ay;
    [ax,ay,dx,dy] var dot = -ax*dx-ay*dy;
    [dx,dy] var norm = dx*dx+dy*dy;
    [dot] if (dot<=0) { [ax,ay,r] return ax*ax+ay*ay<=r*r; }
    [dot,norm] if (dot>=norm) { [bx,by,r] return bx*bx+by*by<=r*r; }
    [] var u = 0;
    [] var i = 0;
    [i] while (i<5) {
        [u,dot,norm] u = u*64+dot*64/norm;
        [dot,norm] dot = dot*64%norm;
        [i] i = i+1;
    }
    [ax,dx,u] var x = ax+dx*u/1073741824;
    [ay,dy,u] var y = ay+dy*u/1073741824;
    [x,y,r] return x*x+y*y<=r*r;
}

// Return 100 for a boundary hit. Otherwise return the signed number of
// rightward ray crossings. Half-open intervals avoid counting a shared
// anchor twice when the pointer lies exactly at its y coordinate.
unverified proc pathHitCubic(a,b,c,d,x,y,r,fill) uses [pathHull,pathX,pathY,pathSide,pathStraight,pathBisect,pathNearSegment] {
    [pathHull,pathX,a,x] pathHull[0] = (pathX(a)-x)*4096;
    [pathHull,pathY,a,y] pathHull[1] = (pathY(a)-y)*4096;
    [pathHull,pathX,b,x] pathHull[2] = (pathX(b)-x)*4096;
    [pathHull,pathY,b,y] pathHull[3] = (pathY(b)-y)*4096;
    [pathHull,pathX,c,x] pathHull[4] = (pathX(c)-x)*4096;
    [pathHull,pathY,c,y] pathHull[5] = (pathY(c)-y)*4096;
    [pathHull,pathX,d,x] pathHull[6] = (pathX(d)-x)*4096;
    [pathHull,pathY,d,y] pathHull[7] = (pathY(d)-y)*4096;
    [] var k = 0;
    [] var winding = 0;
    [k] while (k>=0) {
        [pathHull,k] var ax = pathHull[k];
        [pathHull,k] var ay = pathHull[k+1];
        [pathHull,k] var bx = pathHull[k+6];
        [pathHull,k] var by = pathHull[k+7];
        [k] var next = k-8;
        [pathSide,ay,pathHull,k,by,r] if (!pathSide(ay,pathHull[k+3],pathHull[k+5],by,r)) {
            [pathSide,ax,pathHull,k,bx,r] var side = pathSide(ax,pathHull[k+2],pathHull[k+4],bx,r);
            [side] if (side==1) {
                // To the right of the footprint all internal reversals cancel.
                [winding,by,ay] winding = winding+(by>0)-(ay>0);
            }
            [side] if (!side) {
                [ax,ay,r] if (ax*ax+ay*ay<=r*r) { [] return 100; }
                [ax,ay,bx,by,k,pathHull] var collapsed = ax==pathHull[k+2] && ay==pathHull[k+3] &&
                    bx==pathHull[k+4] && by==pathHull[k+5];
                [k,pathStraight,ax,ay,bx,by,pathHull,collapsed] if (k>=112 || collapsed ||
                    (pathStraight(ax,pathHull[k+2],pathHull[k+4],bx) &&
                     pathStraight(ay,pathHull[k+3],pathHull[k+5],by))) {
                    [pathNearSegment,ax,ay,bx,by,r] if (pathNearSegment(ax,ay,bx,by,r)) { [] return 100; }
                    [fill] if (fill) {
                        [ax,ay,bx,by] var sign = ax*by-ay*bx;
                        [ay,by,sign] if (ay<=0 && by>0 && sign>0) { [winding] winding = winding+1; }
                        [ay,by,sign] if (by<=0 && ay>0 && sign<0) { [winding] winding = winding-1; }
                    }
                } else {
                    [pathBisect,k] pathBisect(k);
                    [pathBisect,k] pathBisect(k+1);
                    [k] next = k+8;
                }
            }
        }
        [next] k = next;
    }
    [fill,winding] return fill ? winding : 0;
}

unverified proc pathContains(i,x,y,tolerance) uses [pathCount,vectorGet,pathGet,pathHitCubic] {
    [pathCount,i] var n = pathCount(i);
    [n,x,y,tolerance] if (n<2 || n>64 || x< -16384 || x>16383 || y< -16384 || y>16383 ||
        tolerance<0 || tolerance>4096) { [] return 0; }
    [vectorGet,i] var radius = vectorGet(i,5);
    [radius,tolerance] var pad = radius+tolerance;
    [x,y,pad,vectorGet,i] if (x<vectorGet(i,1)-pad || y<vectorGet(i,2)-pad ||
        x>vectorGet(i,3)+pad || y>vectorGet(i,4)+pad) { [] return 0; }
    [n,vectorGet,i] var end = n-1+(vectorGet(i,0)==21);
    [] var winding = 0;
    [] var j = 0;
    [j,end] while (j<end) {
        [j,n] var next = (j+1)%n;
        // Reserve less than 1/128 pixel for rounding and the chord bound.
        [pathHitCubic,pathGet,i,j,next,x,y,pad,radius] var hit = pathHitCubic(pathGet(i,j,0),pathGet(i,j,2),
            pathGet(i,next,1),pathGet(i,next,0),x,y,pad*4096+30,!radius);
        [hit] if (hit==100) { [] return 1; }
        [winding,hit] winding = winding+hit;
        [j] j = j+1;
    }
    [winding] return winding!=0;
}
