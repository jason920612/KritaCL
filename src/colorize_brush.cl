// Direct edits of the hint plane. No call here writes to the line art.
// Endpoints are stored in quarter pixels with (0,0) at the first center.
// Zero is reserved for an invalid endpoint. Outside points are meaningful.
unverified proc colorizeQuarter(x4,y4) uses [] {
    [x4,y4] if (x4< -1048576 || y4< -1048576 || x4>=1048576 || y4>=1048576) { [] return 0; }
    [y4,x4] return (y4+1048576)*2097152+x4+1048577;
}
unverified proc colorizePoint(x,y) uses [colorizeQuarter] {
    [x,y] if (x< -262144 || y< -262144 || x>=262144 || y>=262144) { [] return 0; }
    [colorizeQuarter,x,y] return colorizeQuarter(x*4,y*4);
}
unverified proc colorizeCode(value) uses [] {
    [value] return value==0 || value==1 || (value>=4278190080 && value<=4294967295);
}

// Exact rounded stroke between two event positions, including both caps.
// The major-axis scan is clipped to the canvas. The endpoints themselves
// stay unclamped so outside-to-inside drags never smear the border.
// At most 4*r+3 candidates per major coordinate even for long jumps.
// Returns changed pixels, zero for a no-op, or -1 for an invalid input.
unverified proc colorizeStroke(hints,w,h,from,to,r,color) uses [validExtent,colorizeCode,load32,store32] {
    [hints,validExtent,w,h,from,to,r,colorizeCode,color] if (!hints || !validExtent(w,h) || from<1 || to<1 ||
        from>4398046511104 || to>4398046511104 || r<1 || r>128 || !colorizeCode(color)) { [] return -1; }
    [from] var x = (from-1)%2097152-1048576;
    [from] var y = (from-1)/2097152-1048576;
    [to] var u = (to-1)%2097152-1048576;
    [to] var v = (to-1)/2097152-1048576;
    [v,y,u,x] var vertical = (v>y ? v-y : y-v)>(u>x ? u-x : x-u);
    [vertical,y,v,x,u] var reverse = vertical ? y>v : x>u;
    [vertical,reverse,v,y,u,x] var a = vertical ? (reverse ? v : y) : (reverse ? u : x);
    [vertical,reverse,u,x,v,y] var b = vertical ? (reverse ? u : x) : (reverse ? v : y);
    [vertical,reverse,y,v,x,u] var endA = vertical ? (reverse ? y : v) : (reverse ? x : u);
    [vertical,reverse,x,u,y,v] var endB = vertical ? (reverse ? x : u) : (reverse ? y : v);
    [endA,a] var da = endA-a;
    [endB,b] var db = endB-b;
    [vertical,h,w] var major = vertical ? h : w;
    [vertical,w,h] var minor = vertical ? w : h;
    [r] var radius = r*4;
    [radius] var radius2 = radius*radius;
    [da,db] var length2 = da*da+db*db;
    // |da|,|db| < 2^21. Reject far cross products before squaring.
    // bound < 2^31, and radius2*length2 < 2^61.
    [radius,da,db] var bound = radius*(da+(db<0 ? -db : db));
    [a,radius] var left = (a-radius)/4;
    [endA,radius] var right = (endA+radius)/4;
    [left] if (left<0) { [] left = 0; }
    [right,major] if (right>=major) { [major] right = major-1; }
    [] var changed = 0;
    [left,right] while (left<=right) {
        [left,a] var pa = 4*left-a;
        // Slope magnitude is at most one. A sample within a radius of
        // the segment lies within two radii of this center on this scan.
        [pa,b,da,endB,db] var center = pa<=0 ? b : pa>=da ? endB : b+pa*db/da;
        [center,r] var low = center/4-2*r-1;
        [center,r] var high = center/4+2*r+1;
        [low] if (low<0) { [] low = 0; }
        [high,minor] if (high>=minor) { [minor] high = minor-1; }
        [low,high] while (low<=high) {
            [low,b] var pb = 4*low-b;
            [pa,da,pb,db] var dot = pa*da+pb*db;
            [] var inside = 0;
            [dot] if (dot<=0) {
                [pa,pb,radius2] inside = pa*pa+pb*pb<=radius2;
            } else {
                [dot,length2] if (dot>=length2) {
                    [pa,da,pb,db,radius2] inside = (pa-da)*(pa-da)+(pb-db)*(pb-db)<=radius2;
                } else {
                    [pa,db,pb,da] var cross = pa*db-pb*da;
                    [cross,bound,radius2,length2] inside = cross>= -bound && cross<=bound && cross*cross<=radius2*length2;
                }
            }
            [inside] if (inside) {
                [vertical,left,w,low] var pos = 4*(vertical ? left*w+low : low*w+left);
                [load32,hints,pos,color] if (load32(hints,pos)!=color) {
                    [store32,hints,pos,color] store32(hints,pos,color);
                    [changed] changed = changed+1;
                }
            }
            [low] low = low+1;
        }
        [left] left = left+1;
    }
    [changed] return changed;
}

// Change only the exact four-connected hint component at (x,y).
// Empty space is never a valid fill target. Preflight before writing.
// Borrow w*h 32-bit workspace slots, or allocate a queue for this call.
unverified proc colorizeReplace(hints,w,h,x,y,color,workspace) uses [validExtent,colorizeCode,load32,memAlloc,store32,colorizeFlood,memFree] {
    [hints,validExtent,w,h,x,y,colorizeCode,color] if (!hints || !validExtent(w,h) || x<0 || y<0 || x>=w || y>=h ||
        !colorizeCode(color)) { [] return -1; }
    [w,h] var bytes = 4*w*h;
    [workspace,hints,bytes] if (workspace && workspace<hints+bytes && hints<workspace+bytes) { [] return -1; }
    [y,w,x] var pos = 4*(y*w+x);
    [load32,hints,pos] var old = load32(hints,pos);
    [colorizeCode,old] if (!colorizeCode(old)) { [] return -1; }
    [old,color] if (!old || old==color) { [] return 0; }
    [workspace,memAlloc,bytes] var q = workspace ? workspace : memAlloc(bytes);
    [q] if (!q) { [] return -1; }
    [store32,q,pos] store32(q,0,pos);
    [store32,hints,pos,color] store32(hints,pos,color);
    [colorizeFlood,hints,q,w,h,old] var count = colorizeFlood(hints,q,4,w,h,old)/4;
    [workspace] if (!workspace) { [memFree,q] memFree(q); }
    [count] return count;
}

// Preview only. Both inputs are premultiplied. White paper is factored
// out by removing the same minimum from RGB and alpha. Compositing the
// result over white reconstructs the appearance of the untouched sheet.
unverified proc colorizePreviewPixel(ink,base,whitePaper) uses [] {
    [ink] var a = ink/16777216;
    [ink] var r = ink/65536%256;
    [ink] var g = ink/256%256;
    [ink] var b = ink%256;
    [whitePaper] if (whitePaper) {
        [r,g] var m = r<g ? r : g;
        [b,m] if (b<m) { [b] m = b; }
        [a,m] a = a-m;
        [r,m] r = r-m;
        [g,m] g = g-m;
        [b,m] b = b-m;
    }
    [a] var inv = 255-a;
    [a,inv,base,r,g,b] return (a+(inv*(base/16777216)+127)/255)*16777216+
        (r+(inv*(base/65536%256)+127)/255)*65536+
        (g+(inv*(base/256%256)+127)/255)*256+b+(inv*(base%256)+127)/255;
}
unverified proc colorizePreviewAt(src,base,w,h,x,y,whitePaper) uses [validExtent,colorizePreviewPixel,load32] {
    [src,base,validExtent,w,h,x,y] if (!src || !base || !validExtent(w,h) || x<0 || x>=w || y<0 || y>=h) { [] return 0; }
    [w,y,x] var i = 4*(w*y+x);
    [colorizePreviewPixel,load32,src,i,base,whitePaper] return colorizePreviewPixel(load32(src,i),load32(base,i),whitePaper);
}
