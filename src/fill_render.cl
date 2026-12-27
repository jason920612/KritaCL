// Runtime snapshot. The first 208 bytes are the unchanged record.
// 208/212 premultiplied colors, 216/224 axis or Q24 cos/sin,
// 232/240 squared length and Q14 length OR period in Q8,
// 248/256 motif widths in Q8, 264 allocation size. Gradient samples
// start at byte 272. Plans own their snapshots and share no color state.
unverified proc fillPremul(pixel) uses [] {
    [pixel] var a = pixel/16777216;
    [a] if (a==255) { [pixel] return pixel; }
    [a,pixel] return a*16777216+((pixel/65536%256*a+127)/255)*65536+
        ((pixel/256%256*a+127)/255)*256+(pixel%256*a+127)/255;
}
unverified proc fillBake(plan) uses [load32,store64,rampRoot,rampAngles,rampBetween,store32,fillPremul] {
    [load32,plan] var dx = load32(plan,32)-load32(plan,24);
    [load32,plan] var dy = load32(plan,36)-load32(plan,28);
    [dx,dy] var norm = dx*dx+dy*dy;
    [load32,plan] var shape = load32(plan,40);
    [store64,plan,dx] store64(plan+216,dx);
    [store64,plan,dy] store64(plan+224,dy);
    [store64,plan,norm] store64(plan+232,norm);
    [shape] if (shape==1 || shape==5) {
        [dx,dy] var bound = (dx<0 ? -dx : dx)+(dy<0 ? -dy : dy);
        [store64,plan,rampRoot,norm,bound] store64(plan+240,rampRoot(norm*268435456,bound*16384));
    }
    [shape] if (shape>=4) { [rampAngles] rampAngles(); }
    [load32,plan] var n = load32(plan,52);
    [] var i = 1;
    [i,n] while (i<n) {
        [i] var stop = 64+12*i;
        [load32,plan,stop] var first = load32(plan,stop-12)*128;
        [load32,plan,stop,first] var span = load32(plan,stop)*128-first;
        [load32,plan,stop] var rgb0 = load32(plan,stop-8);
        [load32,plan,stop] var alpha0 = load32(plan,stop-4);
        [load32,plan,stop] var rgb1 = load32(plan,stop+4);
        [load32,plan,stop] var alpha1 = load32(plan,stop+8);
        [] var j = 0;
        [j,span] while (j<=span) {
            [rampBetween,rgb0,alpha0,rgb1,alpha1,span,j] var color = rampBetween(rgb0,alpha0,rgb1,alpha1,span,j);
            [store32,plan,first,j,fillPremul,color] store32(plan,272+4*(first+j),fillPremul(color));
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc fillPrepare(s) uses [fillValid,load32,memAlloc,copyMem,store64,fillBake,store32,fillPremul,affineSin] {
    [fillValid,s] if (!fillValid(s,208)) { [] return 0; }
    [load32,s] var kind = load32(s,4);
    [kind] var bytes = kind==2 ? 512276 : 272;
    [memAlloc,bytes] var plan = memAlloc(bytes);
    [plan] if (!plan) { [] return 0; }
    [copyMem,plan,s] copyMem(plan,s,208);
    [store64,plan,bytes] store64(plan+264,bytes);
    [kind] if (kind==2) {
        [fillBake,plan] fillBake(plan);
    } else {
        [store32,plan,fillPremul,load32,s] store32(plan,208,fillPremul(((load32(s,72)*255+50)/100)*16777216+load32(s,68)));
        [kind] if (kind==3) {
            [store32,plan,fillPremul,load32,s] store32(plan,212,fillPremul(((load32(s,84)*255+50)/100)*16777216+load32(s,80)));
            [load32,s] var angle = load32(s,44);
            [store64,plan,affineSin,angle] store64(plan+216,affineSin(angle+90));
            [store64,plan,affineSin,angle] store64(plan+224,affineSin(angle));
            [load32,s] var w = load32(s,32)*256;
            [load32,s] var h = load32(s,36)*256;
            [load32,s] var duty = load32(s,48);
            [store64,plan,w] store64(plan+232,w);
            [store64,plan,h] store64(plan+240,h);
            [store64,plan,w,duty] store64(plan+248,(w*duty+50)/100);
            [store64,plan,h,duty] store64(plan+256,(h*duty+50)/100);
        }
    }
    [plan] return plan;
}
// Reuse the existing projection arithmetic. Do not replace the active
// editing ramp, its palette, the shared baked palette, or the drag axis.
unverified proc fillGradientPixel(plan,x,y) uses [load32,load64,rampFold,rampRadius,rampBearing] {
    [load32,plan] var mode = load32(plan,40);
    [load32,plan] var spread = load32(plan,44);
    [load64,plan] var dx = load64(plan+216);
    [load64,plan] var dy = load64(plan+224);
    [load64,plan] var norm = load64(plan+232);
    [] var idx = 0;
    [mode] if (mode==1) {
        [spread,x,y,norm] if (!spread && x*x+y*y>=norm) { [] idx = 128000; }
        else { [rampFold,rampRadius,x,y,norm,load64,plan,spread] idx = rampFold(rampRadius(x,y,norm,load64(plan+240)),131072000,spread); }
    } else {
        [x,dx,y,dy] var dot = x*dx+y*dy;
        [mode] if (mode<3) { [rampFold,mode,dot,norm,spread] idx = rampFold(mode==2 && dot<0 ? -dot : dot,norm,spread); }
        else {
            [y,dx,x,dy] var cross = y*dx-x*dy;
            [mode] if (mode==3) {
                [rampFold,dot,cross,norm,spread] idx = rampFold((dot<0 ? -dot : dot)+(cross<0 ? -cross : cross),norm,spread);
            } else {
                [rampBearing,dot,cross] var angle = rampBearing(dot,cross);
                [mode] if (mode==5) {
                    [rampRadius,x,y,norm,load64,plan,angle] angle = (rampRadius(x,y,norm,load64(plan+240))+131072000-angle)%131072000;
                }
                [spread] if (spread==2) { [angle] angle = 2*(angle>65536000 ? 131072000-angle : angle); }
                [angle] idx = (angle+512)/1024;
            }
        }
    }
    [load32,plan,idx] return load32(plan,272+4*(load32(plan,48) ? 128000-idx : idx));
}

// Integrate the periodic stripe within [q-128,q+128]. Include either
// neighbour across the seam, including duty close to 0% or 100%.
unverified proc fillBand(q,period,span) uses [] {
    [q] var low = q>128 ? q-128 : 0;
    [q,span] var high = q+128<span ? q+128 : span;
    [high,low] var amount = high>low ? high-low : 0;
    [q,period,span] if (q+period-128<span) { [amount,span,q,period] amount = amount+span-(q+period-128); }
    [q,period] if (q+128>period) { [amount,q,period,span] amount = amount+(q+128-period<span ? q+128-period : span); }
    [amount] return amount;
}
// Ellipses and diamonds are bounded in the shorter axis. Only a one-pixel
// fringe requires 4x4 sampling. Intermediate products stay below 2^44.
unverified proc fillSpot(u,v,w,h,r,diamond) uses [] {
    [w,h] var side = w<h ? w : h;
    [u,w] var x = u-w/2;
    [v,h] var y = v-h/2;
    [x,side,w] var a = (x<0 ? -x : x)*side/w;
    [y,side,h] var b = (y<0 ? -y : y)*side/h;
    [diamond] if (diamond) {
        [a,b,r] if (a+b<=r-256) { [] return 256; }
        [a,b,r] if (a+b>=r+256) { [] return 0; }
    } else {
        [a,b] var square = a*a+b*b;
        [r,square] if (r>=182 && square<=(r-182)*(r-182)) { [] return 256; }
        [square,r] if (square>=(r+182)*(r+182)) { [] return 0; }
    }
    // A nearly full dot can intersect the neighbouring period. Fold
    // every subpixel before testing so rotated cell edges do not open.
    [] var coverage = 0;
    [] var j = -96;
    [j] while (j<=96) {
        [y,j] var cy = y+j;
        [cy] if (cy<0) { [cy] cy = -cy; }
        [cy,h,side] cy = (cy>h/2 ? h-cy : cy)*side/h;
        [] var i = -96;
        [i] while (i<=96) {
            [x,i] var cx = x+i;
            [cx] if (cx<0) { [cx] cx = -cx; }
            [cx,w,side] cx = (cx>w/2 ? w-cx : cx)*side/w;
            [diamond,cx,cy,r] if (diamond ? cx+cy<=r : cx*cx+cy*cy<=r*r) { [coverage] coverage = coverage+16; }
            [i] i = i+64;
        }
        [j] j = j+64;
    }
    [coverage] return coverage;
}
unverified proc fillMix(a,b,coverage) uses [] {
    [coverage] if (!coverage) { [b] return b; }
    [coverage] if (coverage==256) { [a] return a; }
    [coverage] var remain = 256-coverage;
    [a,coverage,b,remain] return ((a/16777216*coverage+b/16777216*remain+128)/256)*16777216+
        ((a/65536%256*coverage+b/65536%256*remain+128)/256)*65536+
        ((a/256%256*coverage+b/256%256*remain+128)/256)*256+
        (a%256*coverage+b%256*remain+128)/256;
}
unverified proc fillPatternPixel(plan,x,y) uses [load64,load32,fillSpot,fillBand,fillMix] {
    [load64,plan] var cos = load64(plan+216);
    [load64,plan] var sin = load64(plan+224);
    [load64,plan] var w = load64(plan+232);
    [load64,plan] var h = load64(plan+240);
    [load64,plan] var dx = load64(plan+248);
    [load64,plan] var dy = load64(plan+256);
    // World pixels have centres at integer coordinates. The first
    // unrotated pixel spans [0,256] in motif coordinates.
    [x,cos,y,sin] var px = x*cos+y*sin;
    [y,cos,x,sin] var py = y*cos-x*sin;
    [px,w] var u = (128+(px+(px<0 ? -32768 : 32768))/65536)%w;
    [py,h] var v = (128+(py+(py<0 ? -32768 : 32768))/65536)%h;
    [u] if (u<0) { [u,w] u = u+w; }
    [v] if (v<0) { [v,h] v = v+h; }
    [load32,plan] var motif = load32(plan,40);
    [] var alpha = 0;
    [motif] if (motif==2 || motif==4) {
        [fillSpot,u,v,w,h,dx,dy,motif] alpha = fillSpot(u,v,w,h,(dx<dy ? dx : dy)/2,motif==4);
    } else {
        [fillBand,u,w,dx] var horizontal = fillBand(u,w,dx);
        [fillBand,v,h,dy] var vertical = fillBand(v,h,dy);
        [motif] if (!motif) { [horizontal,vertical] alpha = (horizontal*vertical+(256-horizontal)*(256-vertical)+128)/256; }
        [motif] if (motif==1) { [horizontal] alpha = horizontal; }
        [motif] if (motif==3) { [horizontal,vertical] alpha = 256-((256-horizontal)*(256-vertical)+128)/256; }
    }
    [fillMix,load32,plan,alpha] return fillMix(load32(plan,208),load32(plan,212),alpha);
}
// One document-space sample, expressed as premultiplied AARRGGBB.
// Accept only prepared, immutable snapshots from fillPrepare.
unverified proc fillPixel(plan,x,y) uses [maxCanvasSide,load32,fillGradientPixel,fillPatternPixel] {
    [plan,x,y,maxCanvasSide] if (!plan || x<0 || y<0 || x>=maxCanvasSide() || y>=maxCanvasSide()) { [] return 0; }
    [load32,plan] if (load32(plan,16)) {
        [load32,plan] var left = load32(plan,8)-16384;
        [load32,plan] var top = load32(plan,12)-16384;
        [x,left,y,top,load32,plan] if (x<left || y<top || x>=left+load32(plan,16) || y>=top+load32(plan,20)) { [] return 0; }
    }
    [load32,plan] var kind = load32(plan,4);
    [kind] if (kind==1) { [load32,plan] return load32(plan,208); }
    [x,load32,plan] x = x+16384-load32(plan,24);
    [y,load32,plan] y = y+16384-load32(plan,28);
    [kind,fillGradientPixel,plan,x,y,fillPatternPixel] return kind==2 ? fillGradientPixel(plan,x,y) : fillPatternPixel(plan,x,y);
}
// Writes the entire requested rectangle, transparent outside the box.
// The caller supplies byte capacity. The same API can render a complete
// plane, an edge tile or a tightly packed preview crop.
unverified proc fillRender(plan,dst,bytes,x0,y0,w,h) uses [validExtent,maxCanvasSide,load64,store32,fillPixel,load32,copyMem] {
    [plan,dst,validExtent,w,h,bytes,x0,y0,maxCanvasSide,load64] if (!plan || !dst || !validExtent(w,h) || bytes<4*w*h ||
        x0<0 || y0<0 || x0>maxCanvasSide()-w || y0>maxCanvasSide()-h ||
        (dst<plan+load64(plan+264) && plan<dst+4*w*h)) { [] return 0; }
    // Share a single period for exact axis-aligned repeats. Grow the
    // initialized prefix by doubling. No overlapping memcpy, even at
    // the last cropped tile. A finite clip may interrupt the period.
    [w] var cols = w;
    [h] var rows = h;
    [load32,plan] if (!load32(plan,16)) {
        [load32,plan] var kind = load32(plan,4);
        [kind] if (kind==1) { [] cols = 1; [] rows = 1; }
        [kind,load32,plan] if (kind==2 && (load32(plan,40)==0 || load32(plan,40)==2)) {
            [load64,plan] if (!load64(plan+224)) { [] rows = 1; }
            [load64,plan] if (!load64(plan+216)) { [] cols = 1; }
        }
        [kind,load32,plan] if (kind==3 && load32(plan,44)%90==0) {
            [load32,plan] var turn = load32(plan,44)%180!=0;
            [load32,plan,turn] var periodX = load32(plan,turn ? 36 : 32);
            [load32,plan,turn] var periodY = load32(plan,turn ? 32 : 36);
            [periodX,w] if (periodX<w) { [periodX] cols = periodX; }
            [periodY,h] if (periodY<h) { [periodY] rows = periodY; }
        }
    }
    [] var y = 0;
    [y,rows] while (y<rows) {
        [w,y] var pos = 4*w*y;
        [] var x = 0;
        [x,cols] while (x<cols) {
            [store32,dst,pos,x,fillPixel,plan,x0,y,y0] store32(dst,pos+4*x,fillPixel(plan,x+x0,y+y0));
            [x] x = x+1;
        }
        [x,w] while (x<w) {
            [x,w] var n = x<w-x ? x : w-x;
            [copyMem,dst,pos,x,n] copyMem(dst+pos+4*x,dst+pos,n*4);
            [x,n] x = x+n;
        }
        [y] y = y+1;
    }
    [y,h] while (y<h) {
        [y,h] var batch = y<h-y ? y : h-y;
        [copyMem,dst,w,y,batch] copyMem(dst+4*w*y,dst,batch*w*4);
        [y,batch] y = y+batch;
    }
    [] return 1;
}
