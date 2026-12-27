// Keep document alignment for broad strokes. For a tip narrower than
// the gap, center one stripe on touchdown and retain that origin.
buffer artHatchOrigin[2];
// Two parallel-line fields. High
// pressure adds a second family of lines at right angles. Angles come
// from the five-point response when the artist activates that output.
unverified proc artStripe(axis,period,width) uses [] {
    [axis,period] var pos = axis%period;
    [pos] if (pos<0) { [pos] pos = -pos; }
    [pos,period] if (pos>period/2) { [period,pos] pos = period-pos; }
    [width,pos] var alpha = (width+1)*128-pos;
    [alpha] return alpha<0 ? 0 : alpha>255 ? 255 : alpha;
}
unverified proc artHatch(cx,cy,r,pressure) uses [artParam,artAngle,affineSin,artStripe,artPlot,art,artHatchOrigin] {
    [artParam,artAngle] var theta = (artParam(2,0)+artAngle())%180;
    [artParam] var period = artParam(2,1)*256;
    [artParam] var width = artParam(2,2);
    [affineSin,theta] var s = affineSin(theta);
    [affineSin,theta] var c = affineSin(90+theta);
    [art] if (!art[2]) {
        [artHatchOrigin,r,period,cx] artHatchOrigin[0] = 2*r*256<period ? cx : 0;
        [artHatchOrigin,r,period,cy] artHatchOrigin[1] = 2*r*256<period ? cy : 0;
    }
    [pressure] var cross = pressure>128 ? pressure*2-257 : 0;
    [] var changed = 0;
    [cy,r] var y = cy-r;
    [y,cy,r] while (y<=cy+r) {
        [cx,r] var x = cx-r;
        [x,cx,r] while (x<=cx+r) {
            [r,x,cx,y,cy] var edge = (2*r+1)*(2*r+1)-4*((x-cx)*(x-cx)+(y-cy)*(y-cy));
            [edge] if (edge>0) {
                [x,artHatchOrigin] var u = x-artHatchOrigin[0];
                [y,artHatchOrigin] var v = y-artHatchOrigin[1];
                [artStripe,c,v,s,u,period,width] var cover = artStripe((c*v-s*u)/65536,period,width);
                [cross] if (cross) {
                    [artStripe,c,s,period,width,cross,u,v] var alt = (artStripe((c*u+s*v)/65536,period,width)*cross+127)/255;
                    [alt,cover] if (alt>cover) { [alt] cover = alt; }
                }
                [edge,r] if (edge<8*r) { [cover,edge,r] cover = cover*edge/(8*r); }
                [cover,artPlot,x,y] if (cover && artPlot(x,y,cover)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}

// Rasterize a complete cell when its center enters the brush. Corners
// interpolate from square to circular, with a one-pixel transition.
unverified proc artCell(x,y,size,gap,rounding) uses [artPlot] {
    [size,gap] var w = (size*(100-gap)+50)/100;
    [w] if (w<1) { [] w = 1; }
    [size,w] var a = (size-w)/2;
    [w,rounding] var corner = w*rounding/100;
    [corner] var outer = (corner+1)*(corner+1);
    [] var changed = 0;
    [] var i = 0;
    [i,w] while (i<w) {
        [i,w] var v = 2*i+1-w;
        [v,w,corner] v = (v<0 ? -v : v)-w+corner;
        [v] if (v<0) { [] v = 0; }
        [] var j = 0;
        [j,w] while (j<w) {
            [j,w] var u = 2*j+1-w;
            [u,w,corner] u = (u<0 ? -u : u)-w+corner;
            [u] if (u<0) { [] u = 0; }
            [outer,u,v] var edge = outer-u*u-v*v;
            [edge,corner] var alpha = edge>=corner*4 ? 255 : edge<=0 ? 0 : edge*255/(corner*4);
            [alpha,artPlot,x,j,a,y,i] if (alpha && artPlot(x+j+a,y+i+a,alpha)) { [] changed = 1; }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [changed] return changed;
}
unverified proc artGrid(cx,cy,r) uses [artParam,art,artCell] {
    [artParam] var size = artParam(6,0);
    [artParam] var gap = artParam(6,1);
    [artParam] var rounding = artParam(6,2);
    [cx,r,size] var left = cx<r ? 0 : (cx-r)/size*size;
    [cy,r,size] var y = cy<r ? 0 : (cy-r)/size*size;
    [] var changed = 0;
    [y,cy,r,art] while (y<=cy+r && y<art[5]) {
        [left] var x = left;
        [x,cx,r,art] while (x<=cx+r && x<art[4]) {
            [x,cx,size] var u = 2*(x-cx)+size-1;
            [y,cy,size] var v = 2*(y-cy)+size-1;
            [u,v,r,x,cx,size,y,cy] if (u*u+v*v<=4*r*r || (x<=cx && cx<x+size && y<=cy && cy<y+size)) {
                [x,art,size] var dx = 2*(x-art[7])+size-1;
                [y,art,size] var dy = 2*(y-art[8])+size-1;
                [art,dx,dy] if (!art[2] || art[19]<art[6] || dx*dx+dy*dy>4*art[9]*art[9]) {
                    [artCell,x,y,size,gap,rounding] if (artCell(x,y,size,gap,rounding)) { [] changed = 1; }
                }
            }
            [x,size] x = x+size;
        }
        [y,size] y = y+size;
    }
    [changed] return changed;
}

// Axially symmetric marker. Its hardness controls the inner plateau,
// flow limits each deposit and spacing is a fraction of its diameter.
unverified proc artQuick(cx,cy,r) uses [artParam,artPlot,art] {
    [artParam] var h = artParam(8,0);
    [r] var outer = (2*r+1)*(2*r+1);
    [r,h] var inner = (2*r-1)*(2*r-1)*h*h/10000;
    [art,h] var prior = art[2] && art[19]>=art[6] ? (2*art[9]-1)*(2*art[9]-1)*h*h/10000 : -1;
    [] var changed = 0;
    [cy,r] var y = cy-r;
    [y,cy,r] while (y<=cy+r) {
        [y,cy] var dy = y-cy;
        [y,art] var py = y-art[8];
        [prior,py] var limit = prior-4*py*py;
        [cx,r] var x = cx-r;
        [x,cx,r] while (x<=cx+r) {
            [x,cx] var dx = x-cx;
            [dx,dy] var d = 4*(dx*dx+dy*dy);
            [x,art] var px = x-art[7];
            [d,outer,px,limit] if (d<outer && 4*px*px>limit) {
                [d,inner,outer] var opacity = d<=inner ? 255 : (outer-d)*255/(outer-inner);
                [artPlot,x,y,opacity] if (artPlot(x,y,opacity)) { [] changed = 1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] return changed;
}
