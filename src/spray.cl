// Continuous deposits use the same 64-bit coverage buffer as dry brushes.
// The low 16 bits retain subpixel contributions between timer pulses.
// [0] frozen flow, [1] next monotonic deadline in nanoseconds.
// [2] whether this stroke began with the physical left button down.
buffer sprayState[3];

unverified proc sprayBegin() uses [sprayState,sprayFlow] {
    [sprayState,sprayFlow] sprayState[0] = sprayFlow();
    [sprayState] sprayState[1] = 0;
    [sprayState] sprayState[2] = 0;
    [] return 1;
}
unverified proc sprayActive() uses [pen,myb,mybParam] { [pen,myb,mybParam] return pen[0] && (pen[11]==5 || (myb[1] && mybParam[19]>0)); }

unverified proc sprayPixel(p,dst,x,y,weight,cap,base) uses [selection,selectionContains,rasterOffset,coverageStamp,sprayDeposit,load64,store64,load32,original,pen,brushMix,wetWrite,slotLock] {
    [selection,selectionContains,x,y] if (selection[0] && !selectionContains(x,y)) { [] return 0; }
    [rasterOffset,x,y] var offset = rasterOffset(x,y);
    [coverageStamp,offset] var stamp = coverageStamp[0]+offset*2;
    [load64,stamp,base] var old = load64(stamp)-base;
    [old] if (old<0) { [] old = 0; }
    [old,cap] if (old>=cap) { [] return 0; }
    [old,cap,weight,sprayDeposit] var amount = old+sprayDeposit(cap-old,weight);
    [amount,old] if (amount<=old) { [] return 0; }
    [store64,stamp,base,amount] store64(stamp,base+amount);
    [amount] var alpha = (amount+32768)/65536;
    [alpha,old] if (alpha==(old+32768)/65536) { [] return 0; }
    [load32,original,offset] var before = load32(original[0],offset);
    [p,pen,brushMix,before,slotLock] var ink = slotLock(p) ? brushMix(0,pen[5],before/16777216) : pen[5];
    [wetWrite,p,dst,x,y,brushMix,before,ink,alpha] return wetWrite(p,dst,x,y,brushMix(before,ink,alpha));
}

// Clip each symmetric footprint to the half-plane nearest its center.
// Reflect each surviving pixel once, even if the brush straddles an axis.
unverified proc sprayDab(cx,cy,radius,pressure) uses [sprayState,pen,editPlane,brushSurface,docWidth,docHeight,sprayPixel] {
    [sprayState] sprayState[1] = 0;
    [pen,cx] pen[22] = cx;
    [pen,cy] pen[23] = cy;
    [pressure] if (!pressure) { [] return 0; }
    [editPlane] var p = editPlane[0];
    [brushSurface,p] var dst = brushSurface(p);
    [pen] var mirror = pen[12];
    [docWidth] var mx = docWidth()-1;
    [docHeight] var my = docHeight()-1;
    [cx,radius] var left = cx>radius ? cx-radius : 0;
    [cy,radius] var top = cy>radius ? cy-radius : 0;
    [cx,radius,mx] var right = cx+radius<mx ? cx+radius : mx;
    [cy,radius,my] var bottom = cy+radius<my ? cy+radius : my;
    [mirror] if (mirror%2) {
        [cx,mx,right] if (2*cx<=mx && 2*right>mx) { [mx] right = mx/2; }
        [cx,mx,left] if (2*cx>mx && 2*left<mx) { [mx] left = (mx+1)/2; }
    }
    [mirror] if (mirror>=2) {
        [cy,my,bottom] if (2*cy<=my && 2*bottom>my) { [my] bottom = my/2; }
        [cy,my,top] if (2*cy>my && 2*top<my) { [my] top = (my+1)/2; }
    }
    [pen] var cap = (pen[6]*255*65536+50)/100;
    [pen] var base = pen[7]*16777216;
    [radius] var limit = (radius*2+1)*(radius*2+1);
    [sprayState,pressure] var flow = sprayState[0]*pressure;
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [limit,y,cy] var row = limit-4*(y-cy)*(y-cy);
        [mirror,y,my] var reflectY = mirror>=2 && y*2!=my;
        [left] var x = left;
        [x,right] while (x<=right) {
            [row,x,cx] var rem = row-4*(x-cx)*(x-cx);
            [rem] if (rem>0) {
                [flow,rem,limit] var weight = (flow*rem*rem+limit*limit/2)/(limit*limit);
                [weight] if (weight) {
                    [mirror,x,mx] var reflectX = mirror%2 && x*2!=mx;
                    [sprayPixel,p,dst,x,y,weight,cap,base] if (sprayPixel(p,dst,x,y,weight,cap,base)) { [] changed = 1; }
                    [reflectX,sprayPixel,p,dst,mx,x,y,weight,cap,base] if (reflectX && sprayPixel(p,dst,mx-x,y,weight,cap,base)) { [] changed = 1; }
                    [reflectY,sprayPixel,p,dst,x,my,y,weight,cap,base] if (reflectY && sprayPixel(p,dst,x,my-y,weight,cap,base)) { [] changed = 1; }
                    [reflectX,reflectY,sprayPixel,p,dst,mx,x,my,y,weight,cap,base] if (reflectX && reflectY && sprayPixel(p,dst,mx-x,my-y,weight,cap,base)) { [] changed = 1; }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}

// Any distance-based dab restarts the clock. Holding still then adds
// 30 deposits per second. Limit catch-up after a stalled event loop.
unverified proc sprayTick(now) uses [sprayActive,sprayState,pen,sprayDab,dynStroke,dynSpray,myb,mybPulse] {
    [sprayActive] if (!sprayActive()) { [] return 0; }
    [sprayState] var due = sprayState[1];
    [due] if (!due) { [sprayState,now] sprayState[1] = now+33333333; [] return 0; }
    [] var changed = 0;
    [] var count = 0;
    [now,due,count] while (now>=due && count<3) {
        [sprayDab,pen,dynStroke,dynSpray,myb,mybPulse] if (myb[1] ? mybPulse() : dynStroke[0] ? dynSpray() : sprayDab(pen[2],pen[3],pen[8],pen[17])) { [] changed = 1; }
        [due] due = due+33333333;
        [count] count = count+1;
    }
    [sprayState,due,now] sprayState[1] = due>now ? due : now+33333333;
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}
