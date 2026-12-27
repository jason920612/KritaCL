// A bristle can mix three times per dab (load, pickup and deposit).
// Share the weights across channels with the same rounding as brushMix.
unverified proc smudgeMix(a,b,t) uses [] {
    [t] if (t==255) { [b] return b; }
    [t] var inv = 255-t;
    [a,b,t,inv] var alpha = a>=4278190080 && b>=4278190080 ? 255 :
        (a/16777216*inv+b/16777216*t+127)/255;
    [alpha,a,b,t,inv] return alpha*16777216+
        ((a/65536%256*inv+b/65536%256*t+127)/255)*65536+
        ((a/256%256*inv+b/256%256*t+127)/255)*256+
        (a%256*inv+b%256*t+127)/255;
}

// Each bristle carries a local premultiplied sample from the preceding
// dab. A fixed 201 x 201 grid per reflected path keeps the same bristles
// under pressure changes. The high word records the last contact, so a
// clipped, lifted or retracted bristle starts dry when it touches again.
buffer smudgeCells[161604];
buffer smudgeState[2]; // contact serial, foreground load in 0..255
// Defer the writes until all four paths have sampled the same image.
// A record packs the linear pixel index above the final BGRA8 pixel.
buffer smudgeChanges[161604];

// Replenish a fifth of a wet sample with pigment at the new location.
// Dry the last two alpha levels explicitly so rounding cannot create a
// permanent low-alpha trail on a clear layer.
unverified proc smudgePickup(held,base) uses [smudgeMix] {
    [held,base] if (!base && held<50331648) { [] return 0; }
    [smudgeMix,held,base] return smudgeMix(held,base,51);
}

// A drier brush tints existing pigment instead of cutting holes in it.
// In that case reduce transfer by the available pigment and match the
// target alpha. Alpha lock uses the same normalization on wetter paint.
unverified proc smudgeTransfer(base,held,amount,locked) uses [smudgeMix] {
    [base] var a = base/16777216;
    [held] var wet = held/16777216;
    [wet,locked,a] if (!wet || (locked && !a)) { [base] return base; }
    [wet,a] if (wet<a) { [amount,wet,a] amount = (amount*wet+a/2)/a; }
    [amount] if (!amount) { [base] return base; }
    [locked,wet,a] if (wet<a || (locked && wet!=a)) {
        [held,a,wet] var r = (held/65536%256*a+wet/2)/wet;
        [held,a,wet] var g = (held/256%256*a+wet/2)/wet;
        [held,a,wet] var b = (held%256*a+wet/2)/wet;
        [a,r,g,b] held = a*16777216+r*65536+g*256+b;
    }
    [smudgeMix,base,held,amount] return smudgeMix(base,held,amount);
}

unverified proc smudgePath(cx,cy,r,branch,dst,locked,count) uses [docWidth,docHeight,selectionLeft,selectionRight,selection,selectionContains,coverageStamp,load64,pen,smudgeState,smudgeCells,smudgeChanges,load32,smudgeMix,smudgePickup,smudgeTransfer] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [smudgeState] var stamp = smudgeState[0]*4294967296;
    [pen] var inkEpoch = pen[7]*16777216;
    [smudgeState] var pigment = smudgeState[1];
    [pen] var strength = (pen[6]*255+50)/100;
    [r] var edge = (2*r+1)*(2*r+1);
    [edge] var denom = edge*edge;
    // The nearest reflected centre has the greatest radial weight. Each
    // owns its half of the overlap, including when two centres coincide.
    // All bristles still pick up paint, even outside their write region.
    [cx,w,branch] var right = 2*cx>w-1 || (2*cx==w-1 && branch%2);
    [cy,h,branch] var bottom = 2*cy>h-1 || (2*cy==h-1 && branch>=2);
    [pen,right,w] var minX = pen[12]%2 && right ? (w+1)/2 : 0;
    [pen,right,w] var maxX = pen[12]%2 && !right ? (w-1)/2 : w-1;
    [cy,r] var y = cy<r ? 0 : cy-r;
    [cy,r,h] var end = cy+r<h ? cy+r : h-1;
    [y,end] while (y<=end) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var last = selectionRight(y);
        [cx,r,x] if (cx-r>x) { [cx,r] x = cx-r; }
        [cx,r,last] if (cx+r<last) { [cx,r] last = cx+r; }
        [pen,y,h,bottom] var row = pen[12]<2 || (2*y>=h)==bottom;
        [y,cy] var dy = y-cy;
        [edge,dy] var span = edge-4*dy*dy;
        [branch,dy,cx] var cellRow = branch*40401+(dy+100)*201+100-cx;
        [x,last] while (x<=last) {
            [x,cx] var dx = x-cx;
            [span,dx] var tail = span-4*dx*dx;
            [tail,selection,selectionContains,x,y] if (tail>0 && (selection[5]!=2 || selectionContains(x,y))) {
                [load32,dst,y,w,x] var base = load32(dst,(y*w+x)*4);
                // Partial pixels on the live layer already include the feather.
                // Continue bristle mixing with their full-strength stroke result.
                [selection] if (selection[5]==2) {
                    [load64,coverageStamp,y,w,x] var saved = load64(coverageStamp[0]+(y*w+x)*8);
                    [saved,inkEpoch] if (saved>=inkEpoch) { [saved,inkEpoch] base = saved-inkEpoch; }
                }
                [smudgeCells,cellRow,x] var cell = smudgeCells[cellRow+x];
                [cell,stamp] var held = cell>=stamp-4294967296 ? cell%4294967296 : 0;
                [held] if (!held) { [base] held = base; }
                [pigment] if (pigment) { [smudgeMix,held,pen,pigment] held = smudgeMix(held,pen[5],pigment); }
                [held,base] if (held==base) {
                    [smudgeCells,cellRow,x,stamp,base] smudgeCells[cellRow+x] = stamp+base;
                } else {
                    [smudgeCells,cellRow,x,stamp,smudgePickup,held,base] smudgeCells[cellRow+x] = stamp+smudgePickup(held,base);
                    [row,x,minX,maxX] if (row && x>=minX && x<=maxX) {
                        // Smooth, zero-slope falloff at the centre and rim.
                        [tail,strength,denom] var amount = (tail*tail*strength+denom/2)/denom;
                        [smudgeTransfer,base,held,amount,locked] var out = smudgeTransfer(base,held,amount,locked);
                        [out,base] if (out!=base) {
                            [smudgeChanges,count,y,w,x,out] smudgeChanges[count] = (y*w+x)*4294967296+out;
                            [count] count = count+1;
                        }
                    }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [count] return count;
}

unverified proc smudgeDab(x,y,radius) uses [pen,editPlane,brushSurface,smudgeState,smudgeCells,smudgePath,docWidth,docHeight,smudgeChanges,wetWrite,slotLock,layerCapacity] {
    [editPlane] var p = editPlane[0];
    [p,radius,pen,layerCapacity] if (p<0 || p>=layerCapacity() || radius<1 || radius>100 || !pen[0]) { [] return 0; }
    [brushSurface,p] var dst = brushSurface(p);
    [p,slotLock] var locked = slotLock(p);
    [smudgeState] if (smudgeState[0]>=2147483646) {
        [] var clear = 0;
        [clear] while (clear<161604) {
            [smudgeCells,clear] smudgeCells[clear] = 0;
            [clear] clear = clear+1;
        }
        [smudgeState] smudgeState[0] = 1;
    }
    [smudgeState] smudgeState[0] = smudgeState[0]+1;
    // A lift without a mouse-up also releases all carried pigment.
    [pen] if (!pen[21]) { [] return 0; }
    [smudgePath,x,y,radius,dst,locked] var count = smudgePath(x,y,radius,0,dst,locked,0);
    [pen] var mirror = pen[12];
    [mirror] if (mirror%2) {
        [smudgePath,docWidth,x,y,radius,dst,locked,count] count = smudgePath(docWidth()-1-x,y,radius,1,dst,locked,count);
    }
    [mirror] if (mirror>=2) {
        [smudgePath,x,docHeight,y,radius,dst,locked,count] count = smudgePath(x,docHeight()-1-y,radius,2,dst,locked,count);
    }
    [mirror] if (mirror==3) {
        [smudgePath,docWidth,x,docHeight,y,radius,dst,locked,count] count = smudgePath(docWidth()-1-x,docHeight()-1-y,radius,3,dst,locked,count);
    }
    [docWidth] var stride = docWidth();
    [] var changed = 0;
    [] var i = 0;
    [i,count] while (i<count) {
        [smudgeChanges,i] var record = smudgeChanges[i];
        [record] var point = record/4294967296;
        [wetWrite,p,dst,point,stride,record] if (wetWrite(p,dst,point%stride,point/stride,record%4294967296)) { [] changed = 1; }
        [i] i = i+1;
    }
    [changed] return changed;
}

unverified proc smudgeBegin(x,y,radius) uses [smudgeState,smudgeLoad,smudgeDab] {
    // Skip a contact number so no earlier stroke can supply pigment.
    [smudgeState] smudgeState[0] = smudgeState[0]+1;
    [smudgeState,smudgeLoad] smudgeState[1] = (smudgeLoad()*255+50)/100;
    [smudgeDab,x,y,radius] return smudgeDab(x,y,radius);
}
