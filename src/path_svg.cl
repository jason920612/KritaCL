// Separate staging prevents a failed SVG or ORA load from disturbing
// the live sheet, in-progress pen gesture, selection or vector history.
buffer svgKnots[24704];

unverified proc svgKnot(offset,pending) uses [svgKnots,pathData] {
    [pending,svgKnots,pathData,offset] return pending ? svgKnots[offset] : pathData[offset];
}
unverified proc svgPair(point,display) uses [svgHalf,pathX,svgPut,pathY] {
    [svgHalf,pathX,point,display] svgHalf(2*pathX(point)+display);
    [svgPut] svgPut(" ");
    [svgHalf,pathY,point,display] return svgHalf(2*pathY(point)+display);
}

// Keep both unused endpoint handles of an open path in the metadata.
// Ordinary SVG readers see only the visible cubic segments. The final
// segment of a closed contour also has two handles, before the Z join.
unverified proc svgPath(index,pending,kind) uses [svgKnot,svgPut,svgPair] {
    [index] var start = index*193;
    [svgKnot,start,pending] var count = svgKnot(start,pending);
    [count] if (count<2 || count>64) { [] return 0; }
    [svgPut] svgPut("' data-nodes='");
    [] var i = 0;
    [i,count] while (i<count*3) {
        [i] if (i) { [svgPut] svgPut(" "); }
        [svgPair,svgKnot,start,i,pending] svgPair(svgKnot(start+1+i,pending),0);
        [i] i = i+1;
    }
    [svgPut] svgPut("' stroke-linecap='round' stroke-linejoin='round' d='M ");
    [svgPair,svgKnot,start,pending] svgPair(svgKnot(start+1,pending),1);
    [] i = 1;
    [i,count,kind] while (i<count+(kind==21)) {
        [start,i,count] var next = start+3*(i%count);
        [svgPut] svgPut(" C ");
        [svgPair,svgKnot,start,i,pending] svgPair(svgKnot(start+3*i,pending),1);
        [svgPut] svgPut(" ");
        [svgPair,svgKnot,next,pending] svgPair(svgKnot(next+2,pending),1);
        [svgPut] svgPut(" ");
        [svgPair,svgKnot,next,pending] svgPair(svgKnot(next+1,pending),1);
        [i] i = i+1;
    }
    [kind] if (kind==21) { [svgPut] svgPut(" Z"); }
    [] return 1;
}

// data-nodes stores six signed decimal coordinates per anchor. Recompute
// the hull rather than accepting a forged clipping or selection box.
unverified proc svgPathRow(parts,k) uses [svgPending,pathValid,msg,msg1,ns,svgKnots,pathPoint] {
    [svgPending,pathValid,k,msg,parts] if (msg(parts,"count")<5 ||
        !pathValid(svgPending[k],svgPending[k+1],svgPending[k+2],svgPending[k+3],svgPending[k+4],
            svgPending[k+5],svgPending[k+6],svgPending[k+7])) { [] return 0; }
    [msg1,parts,ns] var fields = msg1(msg1(parts,"objectAtIndex:",3),"componentsSeparatedByString:",ns(" "));
    [msg,fields] var n = msg(fields,"count");
    [n] if (n<12 || n>384 || n%6) { [] return 0; }
    [k] var start = k/8*193;
    [] var x0 = 16384;
    [] var y0 = 16384;
    [] var x1 = -16385;
    [] var y1 = -16385;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,fields,i] var a = msg1(fields,"objectAtIndex:",i);
        [msg1,fields,i] var b = msg1(fields,"objectAtIndex:",i+1);
        [msg,a,b] if (!msg(a,"length") || msg(a,"length")>6 || !msg(b,"length") || msg(b,"length")>6) { [] return 0; }
        [msg,a] var x = msg(a,"integerValue");
        [msg,b] var y = msg(b,"integerValue");
        [pathPoint,x,y] var point = pathPoint(x,y);
        [point] if (point<0) { [] return 0; }
        [x,x0] if (x<x0) { [x] x0 = x; }
        [y,y0] if (y<y0) { [y] y0 = y; }
        [x,x1] if (x>x1) { [x] x1 = x; }
        [y,y1] if (y>y1) { [y] y1 = y; }
        [svgKnots,start,i,point] svgKnots[start+1+i/2] = point;
        [i] i = i+2;
    }
    [svgKnots,start,n] svgKnots[start] = n/6;
    [svgPending,k,x0,y0,x1,y1] return svgPending[k+1]==x0 && svgPending[k+2]==y0 &&
        svgPending[k+3]==x1 && svgPending[k+4]==y1;
}

unverified proc svgInstallPath(index) uses [pathData,svgKnots,svgPending] {
    [index] var start = index*193;
    [svgPending,index,svgKnots,start] var n = svgPending[index*8]>=20 ? svgKnots[start] : 0;
    [pathData,start,n] pathData[start] = n;
    [] var i = 1;
    [i,n] while (i<=n*3) {
        [pathData,start,i,svgKnots] pathData[start+i] = svgKnots[start+i];
        [i] i = i+1;
    }
    [] return 1;
}
