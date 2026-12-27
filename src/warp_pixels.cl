// A preview always starts from the immutable plane. The live selection
// stays in source coordinates until the caller accepts the transaction.
// Warp samples pack a byte of selection coverage above premultiplied BGRA.
unverified proc warpPick(src,x,y,stride) uses [warp,selectionWeight,load32,brushMix] {
    [x,y,warp] if (x<0 || y<0 || x>=warp[3] || y>=warp[4]) { [] return 0; }
    [selectionWeight,x,y,warp] var weight = selectionWeight(x+warp[1],y+warp[2]);
    [weight] if (!weight) { [] return 0; }
    [load32,src,x,y,stride] var pixel = load32(src,4*(x+y*stride));
    [weight,pixel,brushMix] return weight*4294967296+(weight==255 ? pixel : brushMix(0,pixel,weight));
}

// All taps, including transparent pixels inside a selection, carry the
// same interpolation weights for the color channels and for coverage.
unverified proc warpBilinear(src,u,v,stride) uses [warp,warpPick,affineBlend,selection,selectMap,load32,ellipseLeft,ellipseRight] {
    [u,v,warp] if (u<= -16777216 || v<= -16777216 ||
        u>=warp[3]*16777216 || v>=warp[4]*16777216) { [] return 0; }
    [u] var sx = (u+16777216+128)/256;
    [v] var sy = (v+16777216+128)/256;
    [sx] var x = sx/65536-1;
    [sy] var y = sy/65536-1;
    [sx] var fx = sx%65536;
    [sy] var fy = sy%65536;
    [x,y,warp] if (x>=0 && y>=0 && x+1<warp[3] && y+1<warp[4]) {
        // Most samples of large feathered selections are opaque. A row
        // pair can be sampled without four independent mask lookups.
        [selection] var full = !selection[5];
        [selection] if (selection[5]==1) {
            [warp,x] var col = warp[1]+x;
            [warp,y] var scanline = warp[2]+y;
            [col,scanline,ellipseLeft,ellipseRight] full = col>=ellipseLeft[scanline] && col+1<=ellipseRight[scanline] &&
                col>=ellipseLeft[scanline+1] && col+1<=ellipseRight[scanline+1];
        }
        [selection] if (selection[5]==2) {
            [x,y,warp,stride] var i = x+warp[1]+(y+warp[2])*stride;
            [load32,selectMap,i] var pair = load32(selectMap[0],i)%65536;
            [load32,selectMap,i,stride] var next = load32(selectMap[0],i+stride)%65536;
            [pair,next] if (!pair && !next) { [] return 0; }
            [pair,next] full = pair==65535 && next==65535;
        }
        [full] if (full) {
            [src,x,y,stride] var row = src+4*(x+y*stride);
            [affineBlend,load32,row,stride,fx,fy] return 255*4294967296+
                affineBlend(load32(row,0),load32(row,4),load32(row,4*stride),load32(row,4*stride+4),fx,fy);
        }
    }
    [warpPick,src,x,y,stride] var a = warpPick(src,x,y,stride);
    [fx,fy] if (!fx && !fy) { [a] return a; }
    [fx,warpPick,src,x,y,stride] var b = fx ? warpPick(src,x+1,y,stride) : 0;
    [fy,warpPick,src,x,y,stride] var c = fy ? warpPick(src,x,y+1,stride) : 0;
    [fx,fy,warpPick,src,x,y,stride] var d = fx && fy ? warpPick(src,x+1,y+1,stride) : 0;
    [a,b,c,d] if (!a && !b && !c && !d) { [] return 0; }
    [a,b,c,d,fx,fy] var weight = (a/4294967296*(65536-fx)*(65536-fy)+
        b/4294967296*fx*(65536-fy)+c/4294967296*(65536-fx)*fy+d/4294967296*fx*fy+2147483648)/4294967296;
    [weight,affineBlend,a,b,c,d,fx,fy] return weight*4294967296+
        affineBlend(a%4294967296,b%4294967296,c%4294967296,d%4294967296,fx,fy);
}

// Lifting a soft selection removes coverage C at the destination. Let
// the incoming coverage W first refill the hole. Only the excess
// max(W-C,0)/W covers surviving paint via source-over. This preserves
// partially transparent pixels when two matching soft edges coincide.
unverified proc warpPlace(src,dst,map,index,sample) uses [maskByte,load32,store32,selection,selectMap,brushMix,transparentOver] {
    [sample] var weight = sample/4294967296;
    [weight] if (!weight) { [] return 0; }
    [maskByte,map,index,weight] maskByte(map,index,weight);
    [sample] var pixel = sample%4294967296;
    [pixel] if (!pixel) { [] return 1; }
    [load32,dst,index] var base = load32(dst,index*4);
    [base,pixel] if (base && pixel<4278190080) {
        [selection,load32,selectMap,index] var cut = selection[5]==2 ? load32(selectMap[0],index)%256 : 0;
        [cut] if (!cut) {
            [transparentOver,base,pixel] pixel = transparentOver(base,pixel,25500,0);
        } else {
            [cut,weight] if (cut<weight) {
                [pixel,weight,cut] var overlap = (pixel/16777216*(weight-cut)+weight/2)/weight;
                [brushMix,load32,src,index,cut,overlap] base = brushMix(0,load32(src,4*index),255-cut-overlap);
            }
            // Each premultiplied channel is bounded by alpha. The base
            // alpha cannot exceed 255 minus the incoming alpha.
            [base,pixel] pixel = base+pixel;
        }
    }
    [store32,dst,index,pixel] store32(dst,4*index,pixel);
    [] return 1;
}

// Clear only the selected spans. Other pixels, including holes and
// elliptical corners, remain available for compositing.
unverified proc warpCut(src,dst,map,stride) uses [abiCall,symbol,docHeight,copyMem,warp,selection,selectionLeft,selectionRight,selectMap,load32,store32,store64,brushMix] {
    [symbol] var fill = symbol("memset");
    [stride,docHeight] var count = stride*docHeight();
    [map] if (!map) {
        [abiCall,fill,dst,count] abiCall(fill,dst,0,count*4,0,0,0,0);
        [] return 1;
    }
    [copyMem,dst,src,count] copyMem(dst,src,count*4);
    [abiCall,fill,map,count] abiCall(fill,map,0,count,0,0,0,0);
    [warp] var y = warp[2];
    [y,warp] while (y<warp[2]+warp[4]) {
        [stride,y,selectionLeft] var first = y*stride+selectionLeft(y);
        [stride,y,selectionRight] var last = y*stride+selectionRight(y);
        [first,last] if (first<=last) {
            [selection] if (selection[5]!=2) {
                [abiCall,fill,dst,first,last] abiCall(fill,dst+4*first,0,4*(last-first+1),0,0,0,0);
            } else {
                [first,last] while (first<=last) {
                    [load32,selectMap,first] var group = load32(selectMap[0],first);
                    [first,last,group] if (first+3<=last && (group==4294967295 || !group)) {
                        [group] if (group) {
                            [store64,dst,first] store64(dst+4*first,0);
                            [store64,dst,first] store64(dst+4*first+8,0);
                        }
                        [first] first = first+4;
                    } else {
                        [group] var weight = group%256;
                        [weight] if (weight) {
                            [store32,dst,first,brushMix,load32,src,weight] store32(dst,4*first,
                                weight==255 ? 0 : brushMix(load32(src,4*first),0,weight));
                        }
                        [first] first = first+1;
                    }
                }
            }
        }
        [y] y = y+1;
    }
    [] return 1;
}

// A binary marquee leaves a completely transparent hole. The overlap
// between old and new spans can therefore use a single row copy.
unverified proc warpBinaryRow(src,dst,first,last,delta,stride) uses [selectionLeft,selectionRight,copyMem,load32,store32,transparentOver] {
    [first,delta,stride] var row = (first+delta)/stride;
    [row,stride,selectionLeft,delta] var begin = row*stride+selectionLeft(row)-delta;
    [row,stride,selectionRight,delta] var end = row*stride+selectionRight(row)-delta;
    [end,last] if (end>last) { [last] end = last; }
    [first,last] while (first<=last) {
        [first,begin,end] if (first>=begin && first<=end) {
            [copyMem,dst,first,delta,src,end] copyMem(dst+4*(first+delta),src+4*first,4*(end-first+1));
            [end] first = end+1;
        } else {
            [load32,src,first] var pixel = load32(src,4*first);
            [pixel] if (pixel) {
                [first,delta] var off = 4*(first+delta);
                [store32,dst,off,pixel,transparentOver,load32] store32(dst,off,pixel>=4278190080 ?
                    pixel : transparentOver(load32(dst,off),pixel,25500,0));
            }
            [first] first = first+1;
        }
    }
    [] return 1;
}

unverified proc warpShift(src,dst,map,stride,dx,dy) uses [warp,docHeight,selectionLeft,selectionRight,copyMem,load32,selectMap,selection,brushMix,warpPlace,warpBinaryRow,abiCall,symbol,load64,store64,store32] {
    [symbol] var fill = symbol("memset");
    [warp,dy] var y = warp[2]< -dy ? -dy : warp[2];
    [docHeight,dy] var end = docHeight()-dy;
    [end,warp] if (end>warp[2]+warp[4]) { [warp] end = warp[2]+warp[4]; }
    [dy,stride,dx] var delta = dy*stride+dx;
    [y,end] while (y<end) {
        [map,selectionLeft,y,warp] var left = map ? selectionLeft(y) : warp[1];
        [map,selectionRight,y,warp] var right = map ? selectionRight(y) : warp[1]+warp[3]-1;
        [left,dx] if (left< -dx) { [dx] left = -dx; }
        [right,dx,stride] if (right>=stride-dx) { [stride,dx] right = stride-dx-1; }
        [right,left] if (right>=left) {
            [y,stride,left] var i = y*stride+left;
            [map] if (!map) {
                [copyMem,dst,i,delta,src,right,left] copyMem(dst+4*(i+delta),src+4*i,4*(right-left+1));
            } else {
                [y,stride,right] var last = y*stride+right;
                [selection] if (selection[5]!=2) {
                    [abiCall,fill,map,i,delta,last] abiCall(fill,map+i+delta,255,last-i+1,0,0,0,0);
                    [warpBinaryRow,src,dst,i,last,delta,stride] warpBinaryRow(src,dst,i,last,delta,stride);
                } else {
                    [i,last] while (i<=last) {
                        [load32,selectMap,i] var group = load32(selectMap[0],i);
                        [i,last,group,load32,selectMap,delta] if (i+3<=last && (!group ||
                            group==4294967295 && load32(selectMap[0],i+delta)==4294967295)) {
                            [group] if (group) {
                                [store64,dst,i,delta,load64,src] store64(dst+4*(i+delta),load64(src+4*i));
                                [store64,dst,i,delta,load64,src] store64(dst+4*(i+delta)+8,load64(src+4*i+8));
                                [store32,map,i,delta,group] store32(map,i+delta,group);
                            }
                            [i] i = i+4;
                        } else {
                            [group] var weight = group%256;
                            [weight] if (weight) {
                                [load32,src,i] var pixel = load32(src,4*i);
                                [warpPlace,src,dst,map,i,delta,weight,pixel,brushMix] warpPlace(src,dst,map,i+delta,
                                    weight*4294967296+(weight==255 ? pixel : brushMix(0,pixel,weight)));
                            }
                            [i] i = i+1;
                        }
                    }
                }
            }
        }
        [y] y = y+1;
    }
    [] return 1;
}

// Inverse-map only the output footprint. At worst a doubled offset is
// 48127, so a rotated Q24 numerator times a 7680 px width fits 64 bits.
// Advance unrounded numerators to avoid cumulative drift on long rows.
unverified proc warpResample(src,dst,map,stride) uses [warp,affineSin,docHeight,warpBilinear,warpPick,warpPlace,store32,load32] {
    [warp] var w = warp[3];
    [warp] var h = warp[4];
    [warp] var nw = warp[7];
    [warp] var nh = warp[8];
    [warp] var bilinear = warp[10];
    [warp,affineSin] var sin = affineSin(warp[9]);
    [warp,affineSin] var cos = affineSin(warp[9]+90);
    [sin] var s = sin<0 ? -sin : sin;
    [cos] var c = cos<0 ? -cos : cos;
    // Bilinear taps may still reach a source center half a source
    // pixel beyond the box. Round the padding outward before rotating.
    [bilinear,nw,w] var across = nw+(bilinear ? (nw+w-1)/w : 0);
    [bilinear,nh,h] var down = nh+(bilinear ? (nh+h-1)/h : 0);
    [across,down,c,s] var rx = (across*c+down*s+16777215)/16777216;
    [across,down,c,s] var ry = (across*s+down*c+16777215)/16777216;
    [warp,rx] var left = (warp[5]-rx)/2;
    [warp,rx] var right = (warp[5]+rx)/2;
    [warp,ry] var y = (warp[6]-ry)/2;
    [warp,ry] var last = (warp[6]+ry)/2;
    [left] if (left<0) { [] left = 0; }
    [right,stride] if (right>=stride) { [stride] right = stride-1; }
    [y] if (y<0) { [] y = 0; }
    [last,docHeight] if (last>=docHeight()) { [docHeight] last = docHeight()-1; }
    [right,left,y,last] if (right<left || last<y) { [] return 1; }
    [src,warp,stride] var origin = src+4*(warp[1]+warp[2]*stride);
    [left,warp] var dx = 2*left+1-warp[5];
    [warp,w] var width = warp[11] ? -w : w;
    [warp,h] var height = warp[12] ? -h : h;
    [width,cos] var du = 2*width*cos;
    [height,sin] var dv = -2*height*sin;
    [y,last] while (y<=last) {
        [y,warp] var dy = 2*y+1-warp[6];
        [width,dx,dy,cos,sin] var a = width*(dx*cos+dy*sin);
        [height,dx,dy,cos,sin] var b = height*(dy*cos-dx*sin);
        [y,stride,left] var i = y*stride+left;
        [y,stride,right] var end = y*stride+right;
        [i,end] while (i<=end) {
            [w,a,nw] var u = (w-1)*8388608+a/(2*nw);
            [h,b,nh] var v = (h-1)*8388608+b/(2*nh);
            [] var tap = 0;
            [bilinear] if (bilinear) {
                [warpBilinear,origin,u,v,stride] tap = warpBilinear(origin,u,v,stride);
            } else {
                [u,v,w,h] if (u>= -8388608 && v>= -8388608 && u<w*16777216-8388608 && v<h*16777216-8388608) {
                    [u] var tx = (u+8388608)/16777216;
                    [v] var ty = (v+8388608)/16777216;
                    [map,warpPick,origin,tx,ty,stride,load32] tap = map ? warpPick(origin,tx,ty,stride) :
                        load32(origin,4*(tx+ty*stride));
                }
            }
            [map] if (map) {
                [tap] if (tap) { [warpPlace,src,dst,map,i,tap] warpPlace(src,dst,map,i,tap); }
            } else {
                [store32,dst,i,tap] store32(dst,4*i,tap%4294967296);
            }
            [a,du] a = a+du;
            [b,dv] b = b+dv;
            [i] i = i+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc warpRaster(src,dst,map) uses [warp,selection,selectMap,docWidth,docHeight,warpCut,warpShift,warpResample] {
    [docWidth] var stride = docWidth();
    [src,dst,map,selection,selectMap,warp,stride,docHeight] if (src<=0 || dst<=0 || src==dst ||
        (selection[0] ? map<=0 || map==src || map==dst || map==selectMap[0] : map!=0) ||
        (selection[5]==2 && (!selectMap[0] || src==selectMap[0] || dst==selectMap[0])) ||
        !warp[0] || warp[1]<0 || warp[2]<0 || warp[3]<1 || warp[4]<1 ||
        warp[3]>stride || warp[4]>docHeight() || warp[1]>stride-warp[3] || warp[2]>docHeight()-warp[4] ||
        warp[5]< -32768 || warp[5]>32768 || warp[6]< -32768 || warp[6]>32768 ||
        warp[7]<1 || warp[7]>10*warp[3] || warp[8]<1 || warp[8]>10*warp[4] ||
        warp[9]< -360 || warp[9]>360 || warp[10]<0 || warp[10]>1 ||
        warp[11]<0 || warp[11]>1 || warp[12]<0 || warp[12]>1) { [] return 0; }
    [map,warp,selection] if (map && (warp[1]!=selection[1] || warp[2]!=selection[2] ||
        warp[3]!=selection[3]-selection[1]+1 || warp[4]!=selection[4]-selection[2]+1)) { [] return 0; }
    [warpCut,src,dst,map,stride] warpCut(src,dst,map,stride);
    [warp] var dx = warp[5]-warp[3]-2*warp[1];
    [warp] var dy = warp[6]-warp[4]-2*warp[2];
    [warp,dx,dy] if (warp[3]==warp[7] && warp[4]==warp[8] && !(dx%2) && !(dy%2) &&
        !warp[9] && !warp[11] && !warp[12]) {
        [warpShift,src,dst,map,stride,dx,dy] return warpShift(src,dst,map,stride,dx/2,dy/2);
    }
    [warpResample,src,dst,map,stride] return warpResample(src,dst,map,stride);
}
