// Whole-document transforms on one independent plane. Coordinates start
// at the upper left. All rows are tightly packed, with four BGRA8 bytes,
// four little-endian RGBA16 samples, or one byte per mask pixel. Byte
// planes have four padding bytes for unaligned loads at the last sample.

// The destination starts transparent. Clip in source coordinates and
// copy only the overlap. A fully clipped layer is a valid empty result.
unverified proc shiftCanvasPlane(src,dst,w,h,nw,nh,bytes,param) uses [copyMem] {
    [param] if (param<0 || param>=268435456) { [] return 0; }
    [param] var dx = param/16384-8192;
    [param] var dy = param%16384-8192;
    [dx] var left = dx<0 ? -dx : 0;
    [dy] var top = dy<0 ? -dy : 0;
    [nw,dx,w] var right = nw-dx<w ? nw-dx : w;
    [nh,dy,h] var bottom = nh-dy<h ? nh-dy : h;
    [left,right,top,bottom] if (left>=right || top>=bottom) { [] return 1; }
    [w,nw,dx] if (w==nw && !dx) {
        [copyMem,dst,top,dy,w,bytes,src,bottom] copyMem(dst+(top+dy)*w*bytes,
            src+top*w*bytes,(bottom-top)*w*bytes);
        [] return 1;
    }
    [right,left,bytes] var span = (right-left)*bytes;
    [top,bottom] while (top<bottom) {
        [copyMem,dst,top,dy,nw,left,dx,bytes,src,w,span] copyMem(dst+((top+dy)*nw+left+dx)*bytes,
            src+(top*w+left)*bytes,span);
        [top] top = top+1;
    }
    [] return 1;
}

// Exact pixel permutations. Process quarter turns in narrow strips so
// successive rows reuse the same source cache lines. A vertical flip
// can copy whole rows directly.
unverified proc turnCanvasPlane(src,dst,w,h,op,bytes) uses [maskByte,copyMem,load32,store32,load64,store64] {
    [op,w,h] var width = op<=4 ? h : w;
    [op,w,h] var height = op<=4 ? w : h;
    [op,bytes,w] var step = op==3 ? -w*bytes : op==4 ? w*bytes : -bytes;
    [] var left = 0;
    [left,width] while (left<width) {
        [op,left,width] var right = op<=4 && left+32<width ? left+32 : width;
        [] var y = 0;
        [y,height] while (y<height) {
            [dst,y,width,left,bytes] var out = dst+(y*width+left)*bytes;
            [op] if (op==7) {
                [copyMem,out,src,h,y,w,bytes] copyMem(out,src+(h-1-y)*w*bytes,w*bytes);
            } else {
                [op,w,h,y] var first = op==3 ? (h-1)*w+y : op==4 ? w-1-y :
                    op==5 ? (h-y)*w-1 : (y+1)*w-1;
                [src,first,bytes,left,step] var at = src+first*bytes+left*step;
                [out,right,left,bytes] var end = out+(right-left)*bytes;
                [out,end] while (out<end) {
                    [bytes] if (bytes==8) { [store64,out,load64,at] store64(out,load64(at)); }
                    else { [bytes] if (bytes==1) { [maskByte,out,load32,at] maskByte(out,0,load32(at,0)%256); }
                    else { [store32,out,load32,at] store32(out,0,load32(at,0)); } }
                    [out,bytes] out = out+bytes;
                    [at,step] at = at+step;
                }
            }
            [y] y = y+1;
        }
        [right] left = right;
    }
    [] return 1;
}

// The nearest integer to (x+1/2)*w/nw - 1/2, breaking ties toward the
// larger sample index. This always lands inside the original image.
unverified proc nearestCanvasPlane(src,dst,w,h,nw,nh,bytes) uses [maskByte,load32,store32,load64,store64,copyMem] {
    [] var y = 0;
    [y,nh] while (y<nh) {
        [y,h,nh] var sy = ((2*y+1)*h)/(2*nh);
        [src,sy,w,bytes] var row = src+sy*w*bytes;
        [dst,y,nw,bytes] var out = dst+y*nw*bytes;
        [w,nw] if (w==nw) {
            [copyMem,out,row,w,bytes] copyMem(out,row,w*bytes);
        } else {
            [] var x = 0;
            [x,nw] while (x<nw) {
                [x,w,nw,bytes] var offset = ((2*x+1)*w/(2*nw))*bytes;
                [bytes] if (bytes==8) { [store64,out,x,load64,row,offset] store64(out+8*x,load64(row+offset)); }
                else { [bytes] if (bytes==1) { [maskByte,out,x,load32,row,offset] maskByte(out,x,load32(row,offset)%256); }
                else { [store32,out,x,load32,row,offset] store32(out,4*x,load32(row,offset)); } }
                [x] x = x+1;
            }
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Interpolate an RG or BA pair without reducing its precision. All four
// weights sum to 4*nw*nh <= 2^24. Each numerator fits in 40 bits.
unverified proc linearWord16(a,b,c,d,wa,wb,wc,wd) uses [] {
    [a,b,c,d] if (a==b && a==c && a==d) { [a] return a; }
    [wa,wb,wc,wd] var sum = wa+wb+wc+wd;
    [a,b,c,d,wa,wb,wc,wd,sum] return
        (a%65536*wa+b%65536*wb+c%65536*wc+d%65536*wd+sum/2)/sum+
        ((a/65536*wa+b/65536*wb+c/65536*wc+d/65536*wd+sum/2)/sum)*65536;
}

// Work with the exact center coordinate in units of 1/(2*nw) or 1/(2*nh).
// Clamp before division so the left and top edges never truncate inward.
// The four nonnegative weights are shared across premultiplied channels.
// A single final rounding keeps colors bounded by their interpolated alpha.
unverified proc linearCanvasPlane(src,dst,w,h,nw,nh,bytes) uses [maskByte,load32,store32,linearWord16] {
    [nw] var sx = 2*nw;
    [nh] var sy = 2*nh;
    [w,sx] var xmax = (w-1)*sx;
    [h,sy] var ymax = (h-1)*sy;
    [sx,sy] var sum = sx*sy;
    [] var y = 0;
    [y,nh] while (y<nh) {
        [y,h,nh] var v = (2*y+1)*h-nh;
        [v,ymax] v = v<0 ? 0 : v>ymax ? ymax : v;
        [v,sy] var fy = v%sy;
        [src,v,sy,w,bytes] var upper = src+(v/sy)*w*bytes;
        [upper,fy,w,bytes] var lower = fy ? upper+w*bytes : upper;
        [dst,y,nw,bytes] var out = dst+y*nw*bytes;
        [] var x = 0;
        [x,nw] while (x<nw) {
            [x,w,nw] var u = (2*x+1)*w-nw;
            [u,xmax] u = u<0 ? 0 : u>xmax ? xmax : u;
            [u,sx] var fx = u%sx;
            [u,sx,bytes] var left = u/sx*bytes;
            [left,fx,bytes] var right = fx ? left+bytes : left;
            [load32,upper,left] var a = load32(upper,left);
            [load32,upper,right] var b = load32(upper,right);
            [load32,lower,left] var c = load32(lower,left);
            [load32,lower,right] var d = load32(lower,right);
            [bytes,a,b,c,d] if (bytes==4 && a==b && a==c && a==d) {
                [store32,out,a] store32(out,0,a);
            } else {
                [sx,fx,sy,fy] var wa = (sx-fx)*(sy-fy);
                [fx,sy,fy] var wb = fx*(sy-fy);
                [sx,fx,fy] var wc = (sx-fx)*fy;
                [fx,fy] var wd = fx*fy;
                [bytes] if (bytes==8) {
                    [store32,out,linearWord16,a,b,c,d,wa,wb,wc,wd] store32(out,0,linearWord16(a,b,c,d,wa,wb,wc,wd));
                    [store32,out,linearWord16,load32,upper,left,right,lower,wa,wb,wc,wd]
                        store32(out,4,linearWord16(load32(upper,left+4),load32(upper,right+4),
                            load32(lower,left+4),load32(lower,right+4),wa,wb,wc,wd));
                } else {
                    [bytes] if (bytes==1) {
                        [maskByte,out,a,b,c,d,wa,wb,wc,wd,sum] maskByte(out,0,
                            (a%256*wa+b%256*wb+c%256*wc+d%256*wd+sum/2)/sum);
                    } else {
                        [store32,out,a,b,c,d,wa,wb,wc,wd,sum] store32(out,0,
                            ((a/16777216*wa+b/16777216*wb+c/16777216*wc+d/16777216*wd+sum/2)/sum)*16777216+
                            ((a/65536%256*wa+b/65536%256*wb+c/65536%256*wc+d/65536%256*wd+sum/2)/sum)*65536+
                            ((a/256%256*wa+b/256%256*wb+c/256%256*wc+d/256%256*wd+sum/2)/sum)*256+
                            (a%256*wa+b%256*wb+c%256*wc+d%256*wd+sum/2)/sum);
                    }
                }
            }
            [out,bytes] out = out+bytes;
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

// op 0 translates by (param/16384-8192, param%16384-8192).
// 1 nearest, 2 bilinear, 3 clockwise, 4 counterclockwise, 5 half turn,
// 6 mirror left/right, 7 mirror top/bottom. Add 8 for RGBA16LE.
// The caller supplies independent, full-size spans and a zero-filled dst.
unverified proc canvasPlane(src,dst,w,h,nw,nh,op,param) uses [validExtent,shiftCanvasPlane,turnCanvasPlane,copyMem,nearestCanvasPlane,linearCanvasPlane] {
    [src,dst,op,validExtent,w,h,nw,nh] if (src<=0 || dst<=0 || op<0 || op>15 ||
        !validExtent(w,h) || !validExtent(nw,nh)) { [] return 0; }
    [op] var bytes = op>=8 ? 8 : 4;
    [src,dst,w,h,nw,nh,bytes] if (src<=dst ? dst-src<w*h*bytes : src-dst<nw*nh*bytes) { [] return 0; }
    [op] var kind = op%8;
    [kind] if (!kind) { [shiftCanvasPlane,src,dst,w,h,nw,nh,bytes,param] return shiftCanvasPlane(src,dst,w,h,nw,nh,bytes,param); }
    [kind] if (kind>=3) {
        [kind,nw,nh,w,h] if (kind<=4 ? nw!=h || nh!=w : nw!=w || nh!=h) { [] return 0; }
        [turnCanvasPlane,src,dst,w,h,kind,bytes] return turnCanvasPlane(src,dst,w,h,kind,bytes);
    }
    [w,nw,h,nh] if (w==nw && h==nh) {
        [copyMem,dst,src,w,h,bytes] copyMem(dst,src,w*h*bytes);
        [] return 1;
    }
    [kind,nearestCanvasPlane,src,dst,w,h,nw,nh,bytes,linearCanvasPlane] return kind==1 ?
        nearestCanvasPlane(src,dst,w,h,nw,nh,bytes) : linearCanvasPlane(src,dst,w,h,nw,nh,bytes);
}
