// A guide and up to 63 suspended particles. Positions and velocities are
// in 1/256 px. Each particle has a rotating rest offset in 1/65536 radii.
// The stroke sampler advances this system by distance, never by wall time.
buffer strandState[8]; // count, epoch, plane, destination, x/y limits, lock, previous pressure
buffer strands[384]; // x, y, vx, vy, rest x/y for each particle

// Mirror the same sample, including its coverage. paintPixel keeps the
// strongest deposit in a stroke and applies selection and alpha lock.
unverified proc strandPoint(x,y,alpha) uses [strandState,pen,paintPixel] {
    [strandState] var mx = strandState[4];
    [strandState] var my = strandState[5];
    [alpha,x,y,mx,my] if (!alpha || x<0 || y<0 || x>mx || y>my) { [] return 0; }
    [strandState] var p = strandState[2];
    [strandState] var dst = strandState[3];
    [strandState] var locked = strandState[6];
    [pen] var ink = pen[5];
    [pen] var epoch = pen[7];
    [pen,mx,x] var flipX = pen[12]%2 && 2*x!=mx;
    [pen,my,y] var flipY = pen[12]>=2 && 2*y!=my;
    [paintPixel,p,dst,ink,locked,epoch,alpha,x,y] var changed = paintPixel(p,dst,ink,locked,epoch,alpha,x,y);
    [flipX,paintPixel,p,dst,ink,locked,epoch,alpha,mx,x,y] if (flipX &&
        paintPixel(p,dst,ink,locked,epoch,alpha,mx-x,y)) { [] changed = 1; }
    [flipY,paintPixel,p,dst,ink,locked,epoch,alpha,x,my,y] if (flipY &&
        paintPixel(p,dst,ink,locked,epoch,alpha,x,my-y)) { [] changed = 1; }
    [flipX,flipY,paintPixel,p,dst,ink,locked,epoch,alpha,mx,x,my,y] if (flipX && flipY &&
        paintPixel(p,dst,ink,locked,epoch,alpha,mx-x,my-y)) { [] changed = 1; }
    [changed] return changed;
}

// Walk the longer axis with a one-pixel antialiasing ramp across the
// other. A 45-degree line needs about 40% more cross-section. The
// largest half-width is 161 * 1.4, so three samples cover the full ramp.
unverified proc strandScan(x0,y0,x1,y1,a0,a1,width,vertical) uses [strandState,strandPoint] {
    [x1,x0] var dx = x1-x0;
    [y1,y0] var dy = y1-y0;
    [dx] if (dx) { [width,dy,dx] width = width+width*2*dy*dy/(5*dx*dx); }
    [width] var outside = width+128;
    [strandState,vertical] var last = vertical ? strandState[5] : strandState[4];
    [x0] var x = x0<0 ? 0 : (x0+128)/256;
    [x1] if (x1< -128) { [] return 0; }
    [x1] var end = (x1+128)/256;
    [last,end] if (end>last) { [last] end = last; }
    [] var changed = 0;
    [x,end] while (x<=end) {
        [x,x0] var t = x*256-x0;
        [dx,t,y0,y1,dy] var at = !dx || t>=dx ? y1 : t<=0 ? y0 : y0+dy*t/dx;
        [dx,t,a1,a0] var alpha = !dx || t>=dx ? a1 : t<=0 ? a0 : (a0*(dx-t)+a1*t+dx/2)/dx;
        [at] var y = (at+128)/256-1;
        [y] var stop = y+3;
        [y,stop,alpha] while (y<stop && alpha) {
            [y,at] var d = y*256-at;
            [outside,d] var coverage = outside-(d<0 ? -d : d);
            [coverage] if (coverage>0) {
                [coverage,alpha] var pigment = coverage>=256 ? alpha : (coverage*alpha+128)/256;
                [strandPoint,vertical,x,y,pigment] if (strandPoint(vertical ? y : x,vertical ? x : y,pigment)) { [] changed = 1; }
            }
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [changed] return changed;
}

unverified proc strandLine(x0,y0,x1,y1,a0,a1,width) uses [strandScan] {
    [a0,a1] if (!a0 && !a1) { [] return 0; }
    [x0,x1] var dx = x1>x0 ? x1-x0 : x0-x1;
    [y0,y1] var dy = y1>y0 ? y1-y0 : y0-y1;
    [dy,dx] if (dy>dx) {
        [y0,y1,strandScan,x0,x1,a0,a1,width] return y0<y1 ?
            strandScan(y0,x0,y1,x1,a0,a1,width,1) : strandScan(y1,x1,y0,x0,a1,a0,width,1);
    }
    [x0,x1,strandScan,y0,y1,a0,a1,width] return x0<=x1 ?
        strandScan(x0,y0,x1,y1,a0,a1,width,0) : strandScan(x1,y1,x0,y0,a1,a0,width,0);
}

// A tap leaves distinct round specks, growing from a half-pixel point
// to a 1.66 px radius across the size range. Preserve subpixel centers.
unverified proc strandSeed(x,y,radius,alpha) uses [strandPoint] {
    [alpha] if (!alpha) { [] return 0; }
    [radius] var r = 128+3*(radius-1);
    [r] var outer = (r+128)*(r+128);
    [r] var span = 512*r;
    [x] var cx = (x+128)/256;
    [y] var cy = (y+128)/256;
    [] var changed = 0;
    [cy] var row = cy-2;
    [row,cy] while (row<=cy+2) {
        [row,y] var dy = row*256-y;
        [cx] var col = cx-2;
        [col,cx] while (col<=cx+2) {
            [col,x] var dx = col*256-x;
            [outer,dx,dy] var weight = outer-dx*dx-dy*dy;
            [weight] if (weight>0) {
                [weight,span,alpha] var value = weight>=span ? alpha : (weight*alpha+span/2)/span;
                [strandPoint,col,row,value] if (strandPoint(col,row,value)) { [] changed = 1; }
            }
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [changed] return changed;
}

unverified proc strandStep(i,cx,cy,radius,pressure,initial) uses [strands,strandState,pen,strandLine,strandSeed] {
    [i] var k = i*6;
    [strands,k] var ox = strands[k+4];
    [strands,k] var oy = strands[k+5];
    [i,initial] if (i && !initial) {
        // Alternating angular velocities let strands cross slowly. The
        // second shear uses the new X, avoiding outward spiral drift.
        [i] var spin = (i%5<2 ? -1 : 1)*(23+i*37%57);
        [ox,spin,oy] ox = ox-spin*oy/1024;
        [oy,spin,ox] oy = oy+spin*ox/1024;
        [strands,k,ox] strands[k+4] = ox;
        [strands,k,oy] strands[k+5] = oy;
    }
    [cx,ox,radius] var x = cx*256+ox*radius/256;
    [cy,oy,radius] var y = cy*256+oy*radius/256;
    [initial,x,strands,k] var beforeX = initial ? x : strands[k];
    [initial,y,strands,k] var beforeY = initial ? y : strands[k+1];
    [i,initial] if (i && !initial) {
        // Vary spring stiffness and drag between particles. During a
        // turn the lighter strands lead and the heavier ones swing out.
        [i] var spring = 46+i*29%61;
        [i] var drag = 142+i*17%63;
        [strands,k,drag,x,beforeX,spring] var vx = (strands[k+2]*drag+(x-beforeX)*spring)/256;
        [strands,k,drag,y,beforeY,spring] var vy = (strands[k+3]*drag+(y-beforeY)*spring)/256;
        [strands,k,vx] strands[k+2] = vx;
        [strands,k,vy] strands[k+3] = vy;
        [beforeX,vx] x = beforeX+vx;
        [beforeY,vy] y = beforeY+vy;
    }
    [strands,k,x] strands[k] = x;
    [strands,k,y] strands[k+1] = y;
    [i] var tone = i ? 90+i*71%153 : 256;
    [pen,tone] var pigment = (pen[6]*255*tone+12800)/25600;
    [pigment,strandState] var a0 = (pigment*strandState[7]+128)/256;
    [pigment,pressure] var a1 = (pigment*pressure+128)/256;
    [initial] if (initial) { [strandSeed,x,y,radius,a1] return strandSeed(x,y,radius,a1); }
    [i,radius] var width = i ? 84+i*23%41+radius/4 : 128+radius/3;
    [strandLine,beforeX,beforeY,x,y,a0,a1,width] return strandLine(beforeX,beforeY,x,y,a0,a1,width);
}

unverified proc particleDab(x,y,radius,pressure) uses [pen,strandState,strandStep] {
    [pen,strandState] if (!pen[0] || pen[11]!=9 || pen[7]!=strandState[1]) { [] return 0; }
    [] var changed = 0;
    [] var i = 0;
    [i,strandState] while (i<strandState[0]) {
        [strandStep,i,x,y,radius,pressure] if (strandStep(i,x,y,radius,pressure,0)) { [] changed = 1; }
        [i] i = i+1;
    }
    [strandState,pressure] strandState[7] = pressure;
    [changed] return changed;
}

// A sunflower spiral spreads particles across the disk. Radius follows
// the square root of index/count, evaluated only once per particle.
unverified proc strandSpread(i,n) uses [] {
    [] var lo = 0;
    [] var hi = 225;
    [lo,hi] while (lo+1<hi) {
        [lo,hi] var mid = (lo+hi)/2;
        [mid,n,i] if (mid*mid*n<=224*224*i) { [mid] lo = mid; } else { [mid] hi = mid; }
    }
    [lo] return lo;
}

unverified proc particleBegin(x,y,radius,pressure) uses [pen,particleCount,strandState,editPlane,brushSurface,docWidth,docHeight,strands,strandSpread,strandStep,slotLock,layerCapacity] {
    [editPlane] var p = editPlane[0];
    [pen,p,layerCapacity] if (!pen[0] || pen[11]!=9 || p<0 || p>=layerCapacity()) { [] return 0; }
    [particleCount] var n = particleCount();
    [n] if (n<1 || n>64) { [] return 0; }
    [strandState,n] strandState[0] = n;
    [strandState,pen] strandState[1] = pen[7];
    [strandState,p] strandState[2] = p;
    [strandState,p,brushSurface] strandState[3] = brushSurface(p);
    [strandState,docWidth] strandState[4] = docWidth()-1;
    [strandState,docHeight] strandState[5] = docHeight()-1;
    [strandState,p,slotLock] strandState[6] = slotLock(p);
    [strandState,pressure] strandState[7] = pressure;
    [] var ux = 65536;
    [] var uy = 0;
    [] var i = 0;
    [] var changed = 0;
    [i,n] while (i<n) {
        [strandSpread,i,n] var spread = strandSpread(i,n);
        [strands,i] strands[6*i+2] = 0;
        [strands,i] strands[6*i+3] = 0;
        [strands,i,ux,spread] strands[6*i+4] = ux*spread/256;
        [strands,i,uy,spread] strands[6*i+5] = uy*spread/256;
        [strandStep,i,x,y,radius,pressure] if (strandStep(i,x,y,radius,pressure,1)) { [] changed = 1; }
        // Rotate the unit vector by the golden angle (about 137.5°).
        [ux,uy] var next = (-48325*ux-44269*uy)/65536;
        [ux,uy] uy = (44269*ux-48325*uy)/65536;
        [next] ux = next;
        [i] i = i+1;
    }
    [changed] return changed;
}
