// Flat color underpainting from sparse hints. Original and hint planes
// are read only. Each pass borrows dst as a label map. Four-connected
// regions cannot leak through one-pixel diagonal strokes.
// 0 open, 1 transparent hint, 2 ink, 3 temporary gap repair.
// Assigned colors are opaque ARGB even when two differ by only one bit.
unverified proc colorizeInk(pixel) uses [] {
    [pixel] var a = pixel/16777216;
    // Contrast on white, taking the strongest channel so saturated
    // yellow and cyan lines remain barriers even at high luminance.
    [pixel] var r = pixel/65536%256;
    [pixel] var g = pixel/256%256;
    [pixel] var b = pixel%256;
    [r,g] var m = r<g ? r : g;
    [a,b,m] return a-(b<m ? b : m);
}

// Follow original ink along rows, columns and both diagonals.
// A bridge needs a continuing stroke on both sides of a break, or
// the canvas edge. A user hint always protects its passage. Repaired
// pixels never qualify as original ink in subsequent tests.
unverified proc colorizeBridge(dst,hints,i,stride,room,limit) uses [load32,store32] {
    [room,load32,dst,i,stride] if (!room || load32(dst,i-stride)!=2 || load32(dst,i+stride)==2) { [] return 0; }
    [] var j = 1;
    [j,room,limit,load32,dst,i,stride] while (j<=room && j<=limit+1 && load32(dst,i+j*stride)!=2) {
        [load32,hints,i,j,stride] if (load32(hints,i+j*stride)) { [] return 0; }
        [j] j = j+1;
    }
    [j,limit,room,load32,dst,i,stride] if (j>limit+1 || (j<room && load32(dst,i+(j+1)*stride)!=2)) { [] return 0; }
    [j] while (j>1) {
        [j] j = j-1;
        [store32,dst,i,j,stride] store32(dst,i+j*stride,3);
    }
    [] return 1;
}

// A one-pixel stroke tip has exactly one original 8-neighbor. Return
// its direction encoded on a three-by-three grid, or zero otherwise.
unverified proc colorizeTip(dst,w,h,x,y) uses [load32] {
    [y,w,x] var i = (y*w+x)*4;
    [x,w,load32,dst,i,y,h] if ((x && x+1<w && load32(dst,i-4)==2 && load32(dst,i+4)==2) ||
        (y && y+1<h && load32(dst,i-4*w)==2 && load32(dst,i+4*w)==2)) { [] return 0; }
    [] var k = 0;
    [] var tip = 0;
    [k] while (k<9) {
        [x,k] var tx = x+k%3-1;
        [y,k] var ty = y+k/3-1;
        [k,tx,ty,w,h,load32,dst] if (k!=4 && tx>=0 && ty>=0 && tx<w && ty<h && load32(dst,4*(ty*w+tx))==2) {
            [tip] if (tip) { [] return 0; }
            [k] tip = k+1;
        }
        [k] k = k+1;
    }
    [tip] return tip;
}
unverified proc colorizeFaces(tip,dx,dy) uses [] {
    [tip] var vx = 1-(tip-1)%3;
    [tip] var vy = 1-(tip-1)/3;
    [vx,dx,vy,dy] var dot = vx*dx+vy*dy;
    [vx,dy,vy,dx] var cross = vx*dy-vy*dx;
    [dot,cross] return dot>0 && cross>= -dot && cross<=dot;
}
// Join mutually facing tips on irregular curves. Limit this secondary
// search to eight missing pixels. Long repairs stay strictly directional.
// Only search the forward half-plane, processing each pair once.
unverified proc colorizeCurve(dst,hints,w,h,x,y,limit) uses [colorizeTip,load32,colorizeFaces,store32] {
    [colorizeTip,dst,w,h,x,y] var tip = colorizeTip(dst,w,h,x,y);
    [tip] if (!tip) { [] return 0; }
    [limit] var reach = limit<8 ? limit+1 : 9;
    [] var dy = 0;
    [] var best = 1000;
    [] var bx = 0;
    [] var by = 0;
    [dy,reach,y,h] while (dy<=reach && y+dy<h) {
        [dy,reach] var dx = dy ? -reach : 2;
        [dx,reach,x,w] while (dx<=reach && x+dx<w) {
            [dx,dy] var ds = dx*dx+dy*dy;
            [x,dx,ds,best,load32,dst,y,dy,w,colorizeFaces,tip] if (x+dx>=0 && ds>2 && ds<best && load32(dst,4*((y+dy)*w+x+dx))==2 &&
                colorizeFaces(tip,dx,dy)) {
                [colorizeTip,dst,w,h,x,dx,y,dy] var other = colorizeTip(dst,w,h,x+dx,y+dy);
                [other,colorizeFaces,dx,dy] if (other && colorizeFaces(other,-dx,-dy)) {
                    [ds] best = ds;
                    [dx] bx = dx;
                    [dy] by = dy;
                }
            }
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [best] if (best==1000) { [] return 0; }
    [bx] var steps = bx<0 ? -bx : bx;
    [steps,by] if (steps<by) { [by] steps = by; }
    // First check the entire bridge. Only the second pass writes it.
    [] var pass = 0;
    [pass] while (pass<2) {
        [] var k = 1;
        [k,steps] while (k<steps) {
            [x,k,bx,steps] var tx = x+(k*bx+(bx<0 ? -(steps/2) : steps/2))/steps;
            [y,k,by,steps] var ty = y+(k*by+steps/2)/steps;
            [ty,w,tx] var pos = 4*(ty*w+tx);
            [load32,dst,pos,hints] if (load32(dst,pos)==2 || load32(hints,pos)) { [] return 0; }
            [pass] if (pass) { [store32,dst,pos] store32(dst,pos,3); }
            [k] k = k+1;
        }
        [pass] pass = pass+1;
    }
    [] return 1;
}

// Original ink locations occupy the unused far end of the same queue.
unverified proc colorizeMend(dst,hints,q,ink,w,h,limit) uses [load32,colorizeBridge,colorizeCurve] {
    [w,h] var offset = 4*w*h;
    [ink] while (ink) {
        [offset] offset = offset-4;
        [load32,q,offset] var i = load32(q,offset);
        [i,w] var x = i/4%w;
        [i,w] var y = i/4/w;
        [w,x] var right = w-1-x;
        [h,y] var down = h-1-y;
        [x] if (x) { [colorizeBridge,dst,hints,i,right,limit] colorizeBridge(dst,hints,i,4,right,limit); }
        [x,limit,right] if (x<=limit && right) { [colorizeBridge,dst,hints,i,x,limit] colorizeBridge(dst,hints,i,-4,x,limit); }
        [y,limit,down] if (y<=limit && down) { [colorizeBridge,dst,hints,i,w,y,limit] colorizeBridge(dst,hints,i,-4*w,y,limit); }
        [y] if (y) {
            [colorizeBridge,dst,hints,i,w,down,limit] colorizeBridge(dst,hints,i,4*w,down,limit);
            [x] if (x) { [colorizeBridge,dst,hints,i,w,right,down,limit] colorizeBridge(dst,hints,i,4*(w+1),right<down ? right : down,limit); }
            [right] if (right) { [colorizeBridge,dst,hints,i,w,x,down,limit] colorizeBridge(dst,hints,i,4*(w-1),x<down ? x : down,limit); }
        }
        [right,down,x,limit,y] if (right && down && (x<=limit || y<=limit)) {
            [colorizeBridge,dst,hints,i,w,x,y,limit] colorizeBridge(dst,hints,i,-4*(w+1),x<y ? x : y,limit);
        }
        [x,down,right,limit,y] if (x && down && (right<=limit || y<=limit)) {
            [colorizeBridge,dst,hints,i,w,right,y,limit] colorizeBridge(dst,hints,i,-4*(w-1),right<y ? right : y,limit);
        }
        [colorizeCurve,dst,hints,w,h,x,y,limit] colorizeCurve(dst,hints,w,h,x,y,limit);
        [ink] ink = ink-1;
    }
    [] return 1;
}

// All hints are enqueued before any propagation. The first paint wins
// exact geodesic ties in row-major order. Each pixel enters at most once
// per pass, independent of the number of distinct hint colors.
unverified proc colorizeFlood(dst,q,tail,w,h,target) uses [load32,store32] {
    [w] var pitch = 4*w;
    [pitch,h] var bytes = pitch*h;
    [] var head = 0;
    [head,tail] while (head<tail) {
        [load32,q,head] var i = load32(q,head);
        [load32,dst,i] var color = load32(dst,i);
        [i,pitch] var x = i%pitch;
        [x,load32,dst,i,target] if (x && load32(dst,i-4)==target) {
            [store32,dst,i,color] store32(dst,i-4,color);
            [store32,q,tail,i] store32(q,tail,i-4);
            [tail] tail = tail+4;
        }
        [x,pitch,load32,dst,i,target] if (x+4<pitch && load32(dst,i+4)==target) {
            [store32,dst,i,color] store32(dst,i+4,color);
            [store32,q,tail,i] store32(q,tail,i+4);
            [tail] tail = tail+4;
        }
        [i,pitch,load32,dst,target] if (i>=pitch && load32(dst,i-pitch)==target) {
            [store32,dst,i,pitch,color] store32(dst,i-pitch,color);
            [store32,q,tail,i,pitch] store32(q,tail,i-pitch);
            [tail] tail = tail+4;
        }
        [i,pitch,bytes,load32,dst,target] if (i+pitch<bytes && load32(dst,i+pitch)==target) {
            [store32,dst,i,pitch,color] store32(dst,i+pitch,color);
            [store32,q,tail,i,pitch] store32(q,tail,i+pitch);
            [tail] tail = tail+4;
        }
        [head] head = head+4;
    }
    [tail] return tail;
}

// Select the initial under-ink fringe without a directional bias from
// earlier assignments. Pending fringe labels use 3 for transparent and
// 4+RGB for opaque. Unseeded regions remain transparent. Colored fill
// wins an equal-distance tie with transparency under a thin contour.
unverified proc colorizeFringe(dst,q,w,h) uses [load32,store32,colorizeFlood] {
    [w] var pitch = w*4;
    [pitch,h] var bytes = pitch*h;
    [] var i = 0;
    [] var tail = 0;
    [i,bytes] while (i<bytes) {
        [load32,dst,i] var wall = load32(dst,i);
        [wall] if (wall==2 || wall==3) {
            [i,pitch] var x = i%pitch;
            [x,load32,dst,i] var a = x ? load32(dst,i-4) : 2;
            [x,pitch,load32,dst,i] var b = x+4<pitch ? load32(dst,i+4) : 2;
            [i,pitch,load32,dst] var c = i>=pitch ? load32(dst,i-pitch) : 2;
            [i,pitch,bytes,load32,dst] var d = i+pitch<bytes ? load32(dst,i+pitch) : 2;
            [a,b,c,d] var color = a>=4278190080 ? a : b>=4278190080 ? b : c>=4278190080 ? c : d>=4278190080 ? d : 0;
            [color,a,b,c,d] if (color || a<2 || b<2 || c<2 || d<2) {
                [store32,dst,i,color] store32(dst,i,color ? color-4278190080+4 : 3);
                [store32,q,tail,i] store32(q,tail,i);
                [tail] tail = tail+4;
            } else { [wall] if (wall==3) { [store32,dst,i] store32(dst,i,2); } }
        }
        [i] i = i+4;
    }
    [] i = 0;
    [i,tail] while (i<tail) {
        [load32,q,i] var pos = load32(q,i);
        [load32,dst,pos] var value = load32(dst,pos);
        [store32,dst,pos,value] store32(dst,pos,value==3 ? 1 : value-4+4278190080);
        [i] i = i+4;
    }
    [colorizeFlood,dst,q,tail,w,h] return colorizeFlood(dst,q,tail,w,h,2);
}

// Detect the more common clear or white ground while validating every
// hint. On ties, use white-paper contrast. Stop before writing on error.
unverified proc colorizeGround(src,hints,bytes) uses [load32] {
    [] var i = 0;
    [] var ground = 0;
    [i,bytes] while (i<bytes) {
        [load32,hints,i] var hint = load32(hints,i);
        [hint] if (hint>1 && hint<4278190080) { [] return -1; }
        [load32,src,i] var pixel = load32(src,i);
        [pixel] if (!pixel) { [ground] ground = ground+1; }
        [pixel] if (pixel==4294967295) { [ground] ground = ground-1; }
        [i] i = i+4;
    }
    [ground] return ground>0;
}

// Returns 1 on success, 0 on invalid input or allocation failure.
// dst must be a separate tightly packed plane. Use threshold 1..255
// and gap 0..32 in source pixels. Suggested settings are 96 and 2.
// A nonzero workspace borrows exactly w*h 32-bit slots, e.g. a ready
// floodQueue when the host is not otherwise using it. It must be separate
// from all three planes. Passing zero requests temporary storage.
unverified proc colorizeWithQueue(src,hints,dst,w,h,threshold,gap,workspace) uses [validExtent,colorizeGround,memAlloc,colorizeInk,load32,store32,abiCall,symbol,memFree,colorizeMend,colorizeFlood,colorizeFringe] {
    [src,hints,dst,validExtent,w,h,threshold,gap] if (!src || !hints || !dst || !validExtent(w,h) ||
        threshold<1 || threshold>255 || gap<0 || gap>32) { [] return 0; }
    [w,h] var bytes = w*h*4;
    [dst,src,bytes,hints] if ((dst<src+bytes && src<dst+bytes) || (dst<hints+bytes && hints<dst+bytes)) { [] return 0; }
    [workspace,src,bytes,hints,dst] if (workspace && ((workspace<src+bytes && src<workspace+bytes) ||
        (workspace<hints+bytes && hints<workspace+bytes) ||
        (workspace<dst+bytes && dst<workspace+bytes))) { [] return 0; }
    [colorizeGround,src,hints,bytes] var alphaMode = colorizeGround(src,hints,bytes);
    [alphaMode] if (alphaMode<0) { [] return 0; }
    [memAlloc,bytes,workspace] var q = workspace ? workspace : memAlloc(bytes);
    [q] if (!q) { [] return 0; }
    [] var i = 0;
    [] var tail = 0;
    [] var ink = 0;
    [i,bytes] while (i<bytes) {
        [load32,src,i] var raw = load32(src,i);
        [raw,alphaMode,threshold,colorizeInk] if (raw && (alphaMode ? raw/16777216>=threshold :
            raw!=4294967295 && colorizeInk(raw)>=threshold)) {
            [store32,dst,i] store32(dst,i,2);
            [ink] ink = ink+1;
            [gap] if (gap) { [store32,q,bytes,ink,i] store32(q,bytes-ink*4,i); }
        } else {
            [load32,hints,i] var color = load32(hints,i);
            [store32,dst,i,color] store32(dst,i,color);
            [color] if (color) {
                [store32,q,tail,i] store32(q,tail,i);
                [tail] tail = tail+4;
            }
        }
        [i] i = i+4;
    }
    [tail] if (!tail) {
        [abiCall,symbol,dst,bytes] abiCall(symbol("memset"),dst,0,bytes,0,0,0,0);
        [workspace] if (!workspace) { [memFree,q] memFree(q); }
        [] return 1;
    }
    [ink,gap] if (ink && gap) { [colorizeMend,dst,hints,q,ink,w,h,gap] colorizeMend(dst,hints,q,ink,w,h,gap); }
    [colorizeFlood,dst,q,tail,w,h] colorizeFlood(dst,q,tail,w,h,0);
    [ink] if (ink) { [colorizeFringe,dst,q,w,h] colorizeFringe(dst,q,w,h); }
    [workspace] if (!workspace) { [memFree,q] memFree(q); }
    [] i = 0;
    [i,bytes] while (i<bytes) {
        [load32,dst,i] if (load32(dst,i)<4278190080) { [store32,dst,i] store32(dst,i,0); }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc colorizeRaster(src,hints,dst,w,h,threshold,gap) uses [colorizeWithQueue] {
    [colorizeWithQueue,src,hints,dst,w,h,threshold,gap] return colorizeWithQueue(src,hints,dst,w,h,threshold,gap,0);
}
