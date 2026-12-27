// One opaque 1200 x 800 BGRA8 raster. The display always holds the same
// pointer. The adjacent buffers hold a pre-stroke image and twelve snapshots.
// history cursor = insertion index, number of undo slots, number of redo slots.
buffer paper[1];
buffer original[1];
buffer snapshots[12];
buffer historyCursor[3];
// Revision IDs follow their snapshots through undo/redo. A new edit made
// after undo receives a fresh ID even when it has the same history depth.
// revision = current, saved, highest assigned. Zero is the untouched paper.
buffer revision[3];
buffer snapshotVersion[12];

// Pen state = down, changed, last X/Y, radius, opaque color, opacity, epoch.
// One stamp per pixel records the strongest coverage seen in this stroke.
// The epoch increments by 256 so advancing a stroke needs no mask clear.
buffer pen[8];
buffer coverageStamp[960000];

unverified proc paintInit() uses [memAlloc,paper,original,snapshots,store32,copyMem] {
    [paper] if (paper[0]) { [paper] return paper[0]; }
    [memAlloc] var start = memAlloc(53760000);
    [start] if (!start) { [] return 0; }
    [paper,start] paper[0] = start;
    [original,start] original[0] = start+3840000;
    [] var i = 0;
    [i] while (i<12) {
        [snapshots,i,start] snapshots[i] = start+(i+2)*3840000;
        [i] i = i+1;
    }
    // Double the initialized prefix. The source and destination never overlap.
    [store32,start] store32(start,0,4294967295);
    [] var filled = 4;
    [filled] while (filled<3840000) {
        [filled] var length = filled>3840000-filled ? 3840000-filled : filled;
        [copyMem,start,filled,length] copyMem(start+filled,start,length);
        [filled,length] filled = filled+length;
    }
    [start] return start;
}

// Undo and redo both exchange a snapshot with the visible image, recycling
// the spare buffer. A new edit only invalidates redo when a pixel changes.
unverified proc paintUp() uses [pen,historyCursor,snapshots,original,revision,snapshotVersion] {
    [pen] if (!pen[0]) { [] return 0; }
    [pen] pen[0] = 0;
    [pen] if (!pen[1]) { [] return 0; }
    [historyCursor] var next = historyCursor[0];
    [snapshotVersion,next,revision] snapshotVersion[next] = revision[0];
    [revision] revision[2] = revision[2]+1;
    [revision] revision[0] = revision[2];
    [snapshots,next] var spare = snapshots[next];
    [snapshots,next,original] snapshots[next] = original[0];
    [original,spare] original[0] = spare;
    [historyCursor,next] historyCursor[0] = (next+1)%12;
    [historyCursor] if (historyCursor[1]<12) { [historyCursor] historyCursor[1] = historyCursor[1]+1; }
    [historyCursor] historyCursor[2] = 0;
    [] return 1;
}

unverified proc paintDirty() uses [pen,revision] {
    [pen,revision] return (pen[0] && pen[1]) || revision[0]!=revision[1];
}

// Called only after the current raster has been successfully persisted.
unverified proc paintSaved() uses [paintUp,revision] {
    [paintUp] paintUp();
    [revision] revision[1] = revision[0];
    [] return 1;
}

unverified proc paintHistory(direction) uses [paintUp,historyCursor,snapshots,copyMem,paper,original,revision,snapshotVersion] {
    [paintUp] paintUp();
    [historyCursor,direction] if (!historyCursor[direction]) { [] return 0; }
    [historyCursor,direction] var chosen = (historyCursor[0]+(direction==1 ? 11 : 0))%12;
    [revision] var current = revision[0];
    [revision,snapshotVersion,chosen] revision[0] = snapshotVersion[chosen];
    [snapshotVersion,chosen,current] snapshotVersion[chosen] = current;
    [snapshots,chosen] var destination = snapshots[chosen];
    [copyMem,original,paper] copyMem(original[0],paper[0],3840000);
    [copyMem,paper,destination] copyMem(paper[0],destination,3840000);
    [snapshots,chosen,original] snapshots[chosen] = original[0];
    [original,destination] original[0] = destination;
    [historyCursor,direction,chosen] historyCursor[0] = direction==1 ? chosen : (chosen+1)%12;
    [historyCursor,direction] historyCursor[direction] = historyCursor[direction]-1;
    [historyCursor,direction] historyCursor[3-direction] = historyCursor[3-direction]+1;
    [] return 1;
}

unverified proc paintUndo() uses [paintHistory] { [paintHistory] return paintHistory(1); }
unverified proc paintRedo() uses [paintHistory] { [paintHistory] return paintHistory(2); }

unverified proc paintClear() uses [paintUp,paper,original,copyMem,load32,store32,pen] {
    [paintUp] paintUp();
    [paper] var dst = paper[0];
    [dst] if (!dst) { [] return 0; }
    [] var offset = 0;
    [offset,load32,dst] while (offset<3840000 && load32(dst,offset)==4294967295) {
        [offset] offset = offset+4;
    }
    [offset] if (offset==3840000) { [] return 0; }
    [copyMem,original,dst] copyMem(original[0],dst,3840000);
    [offset] while (offset<3840000) {
        [store32,dst,offset] store32(dst,offset,4294967295);
        [offset] offset = offset+4;
    }
    [pen] pen[0] = 1;
    [pen] pen[1] = 1;
    [paintUp] return paintUp();
}

unverified proc brushMix(base,ink,alpha) uses [brushChannel] {
    [alpha] if (alpha==255) { [ink] return ink; }
    [base,ink,alpha,brushChannel] var red = brushChannel(base/65536%256,ink/65536%256,alpha);
    [base,ink,alpha,brushChannel] var green = brushChannel(base/256%256,ink/256%256,alpha);
    [base,ink,alpha,brushChannel] var blue = brushChannel(base%256,ink%256,alpha);
    [red,green,blue] return 4278190080+65536*red+256*green+blue;
}

// Rasterize the exact swept circle (capsule) between successive samples.
// Its continuous footprint cannot leave gaps even on sparse input. Compute
// squared distance to the segment in quarter-pixel-squared units.
unverified proc paintSegment(x0,y0,x1,y1) uses [pen,coverageStamp,brushCoverage,rasterOffset,original,paper,load32,store32,brushMix] {
    [pen] var r = pen[4];
    [pen] var ink = pen[5];
    [pen] var opacity = pen[6];
    [pen] var epoch = pen[7];
    [x1,x0] var dx = x1-x0;
    [y1,y0] var dy = y1-y0;
    [dx,dy] var norm = dx*dx+dy*dy;
    [x0,x1,r] var left = (x0<x1 ? x0 : x1)-r;
    [x0,x1,r] var right = (x0>x1 ? x0 : x1)+r;
    [y0,y1,r] var top = (y0<y1 ? y0 : y1)-r;
    [y0,y1,r] var bottom = (y0>y1 ? y0 : y1)+r;
    [left] if (left<0) { [] left = 0; }
    [right] if (right>1199) { [] right = 1199; }
    [top] if (top<0) { [] top = 0; }
    [bottom] if (bottom>799) { [] bottom = 799; }
    [left,right,opacity] if (left>right || !opacity) { [] return 0; }
    [r] var outer = (2*r+1)*(2*r+1);
    [opacity] var solid = (255*opacity+50)/100;
    [] var changed = 0;
    [top] var y = top;
    [y,bottom] while (y<=bottom) {
        [y,y0] var py = y-y0;
        [left] var x = left;
        [right] var end = right;
        // On a diagonal only visit pixels near the path. One extra column
        // on each side accounts for signed integer division truncation.
        [dy] if (dy) {
            [x0,dx,py,r,dy] var a = x0+dx*(py-r-1)/dy;
            [x0,dx,py,r,dy] var b = x0+dx*(py+r+1)/dy;
            [a,b,r] var lo = (a<b ? a : b)-r-1;
            [a,b,r] var hi = (a>b ? a : b)+r+1;
            [lo,x] if (lo>x) { [lo] x = lo; }
            [hi,end] if (hi<end) { [hi] end = hi; }
        }
        [x,end] while (x<=end) {
            [x,x0] var px = x-x0;
            [px,py,dx,dy] var dot = px*dx+py*dy;
            [px,py,dx,dy] var cross = px*dy-py*dx;
            [dot,norm,px,py,dx,dy,cross] var dist = dot<=0 ? 4*(px*px+py*py) :
                dot>=norm ? 4*((px-dx)*(px-dx)+(py-dy)*(py-dy)) : (4*cross*cross+norm/2)/norm;
            [outer,dist] var tail = outer-dist;
            [tail] if (tail>0) {
                [tail,r,solid,brushCoverage,opacity] var alpha = tail>=8*r ? solid : brushCoverage(r,tail,opacity);
                [x,y] var index = 1200*y+x;
                [alpha,coverageStamp,index,epoch] if (alpha && coverageStamp[index]<epoch+alpha) {
                    [coverageStamp,index,epoch,alpha] coverageStamp[index] = epoch+alpha;
                    [rasterOffset,x,y] var pos = rasterOffset(x,y);
                    [brushMix,load32,original,pos,ink,alpha] var color = brushMix(load32(original[0],pos),ink,alpha);
                    [load32,paper,pos,color] if (load32(paper[0],pos)!=color) {
                        [store32,paper,pos,color] store32(paper[0],pos,color);
                        [] changed = 1;
                    }
                }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] if (changed) { [pen] pen[1] = 1; }
    [changed] return changed;
}

unverified proc paintDown(x,y,radius,rgb,opacity,erase) uses [paintUp,paper,pen,original,copyMem,brushCoord,paintSegment] {
    [paintUp] paintUp();
    [paper,radius,opacity,rgb] if (!paper[0] || radius<1 || radius>100 || opacity<1 || opacity>100 || rgb<0) { [] return 0; }
    [copyMem,original,paper] copyMem(original[0],paper[0],3840000);
    [pen] pen[0] = 1;
    [pen] pen[1] = 0;
    [pen,brushCoord,x] pen[2] = brushCoord(x);
    [pen,brushCoord,y] pen[3] = brushCoord(y);
    [pen,radius] pen[4] = radius;
    [pen,erase,rgb] pen[5] = erase ? 4294967295 : 4278190080+rgb%16777216;
    [pen,opacity] pen[6] = opacity;
    [pen] pen[7] = pen[7]+256;
    [paintSegment,pen] return paintSegment(pen[2],pen[3],pen[2],pen[3]);
}

unverified proc paintMove(x,y) uses [pen,brushCoord,paintSegment] {
    [pen] if (!pen[0]) { [] return 0; }
    [brushCoord,x] var xx = brushCoord(x);
    [brushCoord,y] var yy = brushCoord(y);
    [pen,xx,yy] if (pen[2]==xx && pen[3]==yy) { [] return 0; }
    [paintSegment,pen,xx,yy] var changed = paintSegment(pen[2],pen[3],xx,yy);
    [pen,xx] pen[2] = xx;
    [pen,yy] pen[3] = yy;
    [changed] return changed;
}
