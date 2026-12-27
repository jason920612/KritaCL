// One coverage path serves the eight editors, the live canvas and
// the isolated sample bitmap. Reflect after computing the footprint so
// even a one-pixel thread appears at exactly the corresponding position.
unverified proc artAngle() uses [art] { [art] return art[10]; }
unverified proc artMark(x,y,amount) uses [art,load32,store32,load64,coverageStamp,rasterOffset,pen,paintPixel] {
    [art] var flow = art[25];
    [art] if (art[3]) {
        [y,art,x] var pos = 4*(y*art[4]+x);
        [load32,art,pos] var old = load32(art[3],pos);
        [amount,old] if (amount<=old) { [] return 0; }
        [store32,art,pos,old,amount,flow] store32(art[3],pos,old+((amount-old)*flow+128)/256);
        [] return 1;
    }
    [flow] if (flow<256) {
        [load64,coverageStamp,rasterOffset,x,y,pen] var prior = load64(coverageStamp[0]+2*rasterOffset(x,y))-pen[7]*16777216;
        [prior] if (prior<0 || prior>255) { [] prior = 0; }
        [amount,prior] if (amount<=prior) { [] return 0; }
        [prior,amount,flow] amount = prior+((amount-prior)*flow+128)/256;
    }
    [amount,paintPixel,art,pen,x,y] return amount && paintPixel(art[13],art[14],art[15],art[11],pen[7],amount,x,y);
}
unverified proc artPlot(x,y,alpha) uses [art,artMark] {
    [x,art,y,alpha] if (x<0 || x>=art[4] || y<0 || y>=art[5] || alpha<=0) { [] return 0; }
    [alpha,art] var amount = ((alpha>255 ? 255 : alpha)*art[6]+127)/255;
    [amount] if (!amount) { [] return 0; }
    [artMark,x,y,amount] var ok = artMark(x,y,amount);
    [art] var branch = art[12];
    [branch] if (!branch) { [ok] return ok; }
    [art,x] var mx = art[4]-1-x;
    [art,y] var my = art[5]-1-y;
    [branch,mx,x,artMark,y,amount] if (branch%2 && mx!=x && artMark(mx,y,amount)) { [] ok = 1; }
    [branch,my,y,artMark,x,amount] if (branch>=2 && my!=y && artMark(x,my,amount)) { [] ok = 1; }
    [branch,mx,x,my,y,artMark,amount] if (branch==3 && mx!=x && my!=y && artMark(mx,my,amount)) { [] ok = 1; }
    [ok] return ok;
}

// A segment swept by a round nib. Split the long diagonal chords to
// avoid traversing their entire bounding boxes. Edge coverage uses
// quarter-pixel-squared distances to the closest point on the segment.
unverified proc artChord(ax,ay,bx,by,width,alpha) uses [art,artPlot] {
    [width] var r = width/2;
    [ax,bx,r] var left = (ax<bx ? ax : bx)-r;
    [ax,bx,r] var right = (ax>bx ? ax : bx)+r;
    [ay,by,r] var top = (ay<by ? ay : by)-r;
    [ay,by,r] var bottom = (ay>by ? ay : by)+r;
    [bx,ax] var dx = bx-ax;
    [by,ay] var dy = by-ay;
    [dx,dy] var n = dx*dx+dy*dy;
    [width] var outer = (width+1)*(width+1);
    [width] var edge = width*4;
    [] var changed = 0;
    [top] var y = top<0 ? 0 : top;
    [y,bottom,art] while (y<=bottom && y<art[5]) {
        [left] var x = left<0 ? 0 : left;
        [x,right,art] while (x<=right && x<art[4]) {
            [x,ax] var u = x-ax;
            [y,ay] var v = y-ay;
            [dx,u,dy,v] var t = dx*u+dy*v;
            [u,v] var d = 4*(u*u+v*v);
            [t,n] if (t>0 && t<n) {
                [dx,v,dy,u] var cross = dx*v-dy*u;
                [cross,n] d = (4*cross*cross+n/2)/n;
            } else {
                [t] if (t>0) { [x,bx,y,by] d = 4*((x-bx)*(x-bx)+(y-by)*(y-by)); }
            }
            [outer,d] var tail = outer-d;
            [tail,artPlot,x,y,edge,alpha] if (tail>0 && artPlot(x,y,tail>=edge ? alpha : (alpha*tail+edge/2)/edge)) { [] changed = 1; }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}

unverified proc artDot(x,y,width,alpha) uses [artPlot,artChord] {
    [width,alpha] if (width<1 || width>200 || alpha<=0) { [] return 0; }
    [width] if (width==1) { [artPlot,x,y,alpha] return artPlot(x,y,alpha); }
    [artChord,x,y,width,alpha] return artChord(x,y,x,y,width,alpha);
}
unverified proc artLine(ax,ay,bx,by,width,alpha) uses [artDot,artChord,brushSample] {
    [width,alpha] if (width<1 || width>200 || alpha<=0) { [] return 0; }
    [ax,bx,ay,by] if (ax==bx && ay==by) { [artDot,ax,ay,width,alpha] return artDot(ax,ay,width,alpha); }
    [ax,bx] var dx = ax<bx ? bx-ax : ax-bx;
    [ay,by] var dy = ay<by ? by-ay : ay-by;
    [dx,dy,width] var pieces = (dx>dy ? dx : dy)/(width+12)+1;
    [pieces,dx,dy] if (pieces==1 || !dx || !dy) { [artChord,ax,ay,bx,by,width,alpha] return artChord(ax,ay,bx,by,width,alpha); }
    [ax] var px = ax;
    [ay] var py = ay;
    [] var i = 1;
    [] var changed = 0;
    [i,pieces] while (i<=pieces) {
        [brushSample,ax,bx,i,pieces] var x = brushSample(ax,bx,i,pieces);
        [brushSample,ay,by,i,pieces] var y = brushSample(ay,by,i,pieces);
        [artChord,px,py,x,y,width,alpha] if (artChord(px,py,x,y,width,alpha)) { [] changed = 1; }
        [x] px = x;
        [y] py = y;
        [i] i = i+1;
    }
    [changed] return changed;
}
