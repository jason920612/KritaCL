// Inverse sampling for a non-destructive transform mask. Pixel (0,0)
// is the top left pixel center. Center coordinates by subtracting
// ((w-1)/2, (h-1)/2). Parameters are eight consecutive signed i64s:
// tx, ty, width %, height %, clockwise degrees, X shear %, perspX %, perspY %.
// Forward mapping of centered source (s,t), with a downward Y axis:
//   d = 1 + 2*(perspX*s/w + perspY*t/h)/100
//   a = s*widthPct/(100*d), b = t*heightPct/(100*d)
//   output = center + (tx,ty) + rotate(a + shear*b/100, b).
// The perspective bound keeps d >= 0.2 across the source rectangle.
//
// A zero result means no bilinear tap can contribute, or invalid input.
// Otherwise u = packed % 536870912 - 65536, v = packed / 536870912 - 65536
// are signed Q16 pixel-center coordinates. For bilinear interpolation:
//   left = (u+65536)/65536-1, fx = (u+65536)%65536, likewise for v.
// Check each tap against the image. For nearest use (u+32768)/65536
// only if -32768 <= u < w*65536-32768, and similarly for v.
//
// Pass a readable 64-byte parameter block. For raster loops, validate it
// once per image, compute c=affineSin(angle+90), s=affineSin(angle) once,
// then use matteProjectTrig with the same valid dimensions and pixels.
unverified proc matteProjectValid(params) uses [load64] {
    [params] if (!params) { [] return 0; }
    [load64,params] var tx = load64(params);
    [load64,params] var ty = load64(params+8);
    [load64,params] var sx = load64(params+16);
    [load64,params] var sy = load64(params+24);
    [load64,params] var angle = load64(params+32);
    [load64,params] var shear = load64(params+40);
    [load64,params] var px = load64(params+48);
    [load64,params] var py = load64(params+56);
    [tx,ty,sx,sy,angle,shear,px,py] if (tx< -15360 || tx>15360 || ty< -15360 || ty>15360 ||
        sx<10 || sx>1600 || sy<10 || sy>1600 || angle< -360 || angle>360 ||
        shear< -200 || shear>200 || px< -80 || px>80 || py< -80 || py>80) { [] return 0; }
    [px,py] return (px<0 ? -px : px)+(py<0 ? -py : py)<=80;
}

// Q25 is twice Q24 so that half-pixel centers are exact on even sizes.
// For valid inputs |dx|,|dy| < 38400. With Q24 trig, |rx|,|ry| < 1.29e12,
// |a|,|b| < 3.87e13 and |d| < 6.20e13. The Q16 numerator plus half
// the denominator stays below 2.54e18, including nearly singular rays.
unverified proc matteProjectTrig(params,w,h,x,y,c,s) uses [load64] {
    [x,load64,params,w] var dx = 2*(x-load64(params))+1-w;
    [y,load64,params,h] var dy = 2*(y-load64(params+8))+1-h;
    [dx,c,dy,s] var rx = dx*c+dy*s;
    [dy,c,dx,s] var ry = dy*c-dx*s;
    [rx,load64,params,ry] var a = (100*rx-load64(params+40)*ry)/load64(params+16);
    [ry,load64,params] var b = 100*ry/load64(params+24);
    [load64,params,a,w,b,h] var d = 33554432-(2*load64(params+48)*a/w+2*load64(params+56)*b/h)/100;
    [d] if (d<=0) { [] return 0; }
    [w,a,d] var u = (w-1)*32768+(a*65536+(a<0 ? -(d/2) : d/2))/d;
    [h,b,d] var v = (h-1)*32768+(b*65536+(b<0 ? -(d/2) : d/2))/d;
    [u,w,v,h] if (u<= -65536 || u>=w*65536 || v<= -65536 || v>=h*65536) { [] return 0; }
    [v,u] return (v+65536)*536870912+u+65536;
}

unverified proc matteProject(params,w,h,x,y) uses [matteProjectValid,load64,matteProjectTrig,affineSin] {
    [w,h,x,y,matteProjectValid,params] if (w<1 || w>7680 || h<1 || h>7680 || x<0 || x>=w || y<0 || y>=h ||
        !matteProjectValid(params)) { [] return 0; }
    [load64,params] var angle = load64(params+32);
    [matteProjectTrig,params,w,h,x,y,affineSin,angle] return matteProjectTrig(params,w,h,x,y,affineSin(angle+90),affineSin(angle));
}


// A transform samples the output below it. Filters and masks above it
// work in document space. The result is never written to the paint tile.
unverified proc mattePivot(list) uses [load64,matteRow,store64,affineSin] {
    [list] if (!list) { [] return 0; }
    // Lists are immutable once installed. Cache zero as one as well
    // so ordinary mask lists take a constant-time test on every pixel.
    [load64,list] var cached = load64(list+32);
    [cached] if (cached) { [cached] return cached-1; }
    [load64,list] var n = load64(list);
    [n] while (n) {
        [matteRow,list,n] var row = matteRow(list,n-1);
        [load64,row] if (load64(row+128)==2 && load64(row+8)) {
            [load64,row] var angle = load64(row+168);
            [store64,list,affineSin,angle] store64(list+40,affineSin(angle+90));
            [store64,list,affineSin,angle] store64(list+48,affineSin(angle));
            [store64,list,n] store64(list+32,n+1);
            [n] return n;
        }
        [n] n = n-1;
    }
    [store64,list] store64(list+32,1);
    [] return 0;
}
unverified proc matteTap(p,list,count,x,y) uses [docWidth,docHeight,tilePixel,matteRange,cloneLayerCount,cloneLayerKind,cloneLayerPixel] {
    [x,y,docWidth,docHeight] if (x<0 || y<0 || x>=docWidth() || y>=docHeight()) { [] return 0; }
    [y,docWidth,x] var i = y*docWidth()+x;
    [tilePixel,p,i,cloneLayerCount,cloneLayerKind,cloneLayerPixel] var color = cloneLayerCount() && cloneLayerKind(p) ? cloneLayerPixel(p,4*i) : tilePixel(p,4*i);
    [count,matteRange,color,list,i] return count ? matteRange(color,list,i,0,count) : color;
}
unverified proc matteProjected(p,index,pivot) uses [matteList,matteRow,docWidth,matteProject,docHeight,load64,affineBlend,matteTap,matteRange,matteProjectTrig] {
    [matteList,p] var list = matteList(p);
    [matteRow,list,pivot] var params = matteRow(list,pivot-1)+136;
    [docWidth] var w = docWidth();
    [matteProject,params,w,docHeight,index,load64,list,pivot,matteProjectTrig] var uv = load64(list+32)==pivot+1 ?
        matteProjectTrig(params,w,docHeight(),index%w,index/w,load64(list+40),load64(list+48)) :
        matteProject(params,w,docHeight(),index%w,index/w);
    [uv] if (!uv) { [] return 0; }
    [uv] var x = uv%536870912;
    [uv] var y = uv/536870912;
    [] var color = 0;
    [load64,params,x,y] if (load64(params+64) && (x%65536 || y%65536)) {
        [x] var left = x/65536-1;
        [y] var top = y/65536-1;
        [affineBlend,matteTap,p,list,pivot,left,top,x,y] color = affineBlend(matteTap(p,list,pivot-1,left,top),matteTap(p,list,pivot-1,left+1,top),
            matteTap(p,list,pivot-1,left,top+1),matteTap(p,list,pivot-1,left+1,top+1),x%65536,y%65536);
    } else {
        [matteTap,p,list,pivot,x,y] color = matteTap(p,list,pivot-1,(x+32768)/65536-1,(y+32768)/65536-1);
    }
    [matteRange,color,list,index,pivot,load64] return matteRange(color,list,index,pivot,load64(list));
}


unverified proc matteSpatial() uses [matteState,layerCount,mattePivot,matteList,orderSlot] {
    [matteState] if (!matteState[0]) { [] return 0; }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [mattePivot,matteList,orderSlot,i] if (mattePivot(matteList(orderSlot(i)))) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}


// Track two source bounds for a projected stroke. The first covers the
// current frame, the second its entire undo entry. Projected tiles belong
// to the composite and must not become extra owned paint tiles.
buffer matteInk[12];
buffer matteBox[4];
unverified proc matteInkReset() uses [matteInk] {
    [matteInk] matteInk[0] = 0;
    [matteInk] matteInk[1] = 0;
    [matteInk] matteInk[2] = 0;
    [matteInk] matteInk[7] = 0;
    [] return 1;
}
unverified proc matteGrow(at,x,y) uses [matteInk] {
    [matteInk,at] if (!matteInk[at]) {
        [matteInk,at] matteInk[at] = 1;
        [matteInk,at,x] matteInk[at+1] = x;
        [matteInk,at,y] matteInk[at+2] = y;
        [matteInk,at,x] matteInk[at+3] = x;
        [matteInk,at,y] matteInk[at+4] = y;
        [] return 1;
    }
    [x,matteInk,at] if (x<matteInk[at+1]) { [matteInk,at,x] matteInk[at+1] = x; }
    [y,matteInk,at] if (y<matteInk[at+2]) { [matteInk,at,y] matteInk[at+2] = y; }
    [x,matteInk,at] if (x>matteInk[at+3]) { [matteInk,at,x] matteInk[at+3] = x; }
    [y,matteInk,at] if (y>matteInk[at+4]) { [matteInk,at,y] matteInk[at+4] = y; }
    [] return 1;
}
unverified proc matteTouch(pos) uses [pen,matteSpatial,matteInk,editPlane,matteList,mattePivot,opacityState,matteState,load64,matteRow,docWidth,matteGrow,cloneLayerCount] {
    [pen] if (!pen[0]) { [matteSpatial] return matteSpatial(); }
    [matteInk] if (!matteInk[0]) {
        [matteInk,matteSpatial] matteInk[0] = 1+matteSpatial();
        [editPlane] var p = editPlane[0];
        [p,matteList] var list = p<0 ? 0 : matteList(p);
        [mattePivot,list] var pivot = mattePivot(list);
        [pivot,opacityState,matteState,p,load64,list] if (pivot && (!opacityState[1] || (matteState[1]==p && load64(list+8)+1<pivot))) {
            [matteInk,matteRow,list,pivot] matteInk[1] = matteRow(list,pivot-1)+136;
        }
    }
    [matteInk,cloneLayerCount] if (matteInk[1] || (matteInk[0]==2 && cloneLayerCount())) {
        [docWidth] var w = docWidth();
        [matteGrow,pos,w] matteGrow(2,pos/4%w,pos/4/w);
        [matteInk] if (matteInk[1]) { [matteGrow,pos,w] matteGrow(7,pos/4%w,pos/4/w); }
    }
    [matteInk] return matteInk[0]==2;
}

// The projective denominator is positive throughout the source. Extrema
// of each coordinate over a rectangle therefore occur at its corners.
// Expand the support by one tap, then pad for fractional pixels. Use all
// tiles if the extra margin extends too far towards the horizon.
unverified proc matteCorner(params,x,y,c,s) uses [docWidth,docHeight,load64,matteBox] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [x,w] var dx = 2*x+1-w;
    [y,h] var dy = 2*y+1-h;
    [load64,params,dx,w,dy,h] var d = 6553600+load64(params+48)*dx*65536/w+load64(params+56)*dy*65536/h;
    [d] if (d<655360) { [] return 0; }
    [dy,load64,params,d] var b = dy*load64(params+24)*2147483648/d;
    [dx,load64,params,d,b] var a = dx*load64(params+16)*2147483648/d+load64(params+40)*b/100;
    [w,a,c,b,s,load64,params] var u = ((w-1)*32768+(a*c-b*s)/16777216)/65536+load64(params);
    [h,a,s,b,c,load64,params] var v = ((h-1)*32768+(a*s+b*c)/16777216)/65536+load64(params+8);
    [u,matteBox] if (u-3<matteBox[0]) { [matteBox,u] matteBox[0] = u<3 ? 0 : u-3; }
    [v,matteBox] if (v-3<matteBox[1]) { [matteBox,v] matteBox[1] = v<3 ? 0 : v-3; }
    [u,matteBox] if (u+3>matteBox[2]) { [matteBox,u,w] matteBox[2] = u+3>=w ? w-1 : u+3; }
    [v,matteBox] if (v+3>matteBox[3]) { [matteBox,v,h] matteBox[3] = v+3>=h ? h-1 : v+3; }
    [] return 1;
}
// Project an inclusive dirty rectangle. A one-pixel margin covers the
// bilinear kernel. The result is clipped before the next displacement.
unverified proc matteProjectBox(q,left,top,right,bottom) uses [affineSin,load64,matteBox,docWidth,docHeight,matteCorner] {
    [left] var x = left-1;
    [top] var y = top-1;
    [right] var u = right+1;
    [bottom] var v = bottom+1;
    [affineSin,load64,q] var c = affineSin(load64(q+32)+90);
    [affineSin,load64,q] var s = affineSin(load64(q+32));
    [matteBox,docWidth] matteBox[0] = docWidth();
    [matteBox,docHeight] matteBox[1] = docHeight();
    [matteBox] matteBox[2] = -1;
    [matteBox] matteBox[3] = -1;
    [matteCorner,q,x,y,c,s,v,u] if (!matteCorner(q,x,y,c,s) || !matteCorner(q,x,v,c,s) ||
        !matteCorner(q,u,y,c,s) || !matteCorner(q,u,v,c,s)) {
        [matteBox] matteBox[0] = 0;
        [matteBox] matteBox[1] = 0;
        [matteBox,docWidth] matteBox[2] = docWidth()-1;
        [matteBox,docHeight] matteBox[3] = docHeight()-1;
    }
    [matteBox] return matteBox[0]<=matteBox[2] && matteBox[1]<=matteBox[3];
}

unverified proc mattePaintBox(commit) uses [matteBox,docColumns,editTiles,layerTile] {
    [matteBox] if (matteBox[0]>matteBox[2] || matteBox[1]>matteBox[3]) { [] return 1; }
    [matteBox] var row = matteBox[1]/64;
    [row,matteBox] while (row<=matteBox[3]/64) {
        [matteBox] var col = matteBox[0]/64;
        [col,matteBox] while (col<=matteBox[2]/64) {
            [row,docColumns,col] var t = row*docColumns()+col;
            [commit] if (commit) { [editTiles,t] editTiles[t] = 1; }
            else { [layerTile,t] layerTile(t); }
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

// A clone with its own transform may move paint outside the original
// layer's dirty rectangle. Inherit the master projection only on rendered
// links and only when editing pixels or a mask below that projection.
unverified proc matteCloneBox(p,d) uses [matteList,mattePivot,matteInk,matteProjectBox,matteBox,docWidth,docHeight,matteRow,mattePaintBox] {
    [matteList,p] var list = matteList(p);
    [mattePivot,list] var pivot = mattePivot(list);
    [d,matteInk] var master = d>=1073741824 ? matteInk[1] : 0;
    [master,pivot] if (!master && !pivot) { [] return 0; }
    [matteInk] var x = matteInk[3];
    [matteInk] var y = matteInk[4];
    [matteInk] var u = matteInk[5];
    [matteInk] var v = matteInk[6];
    [master] if (master) {
        [matteProjectBox,master,x,y,u,v] if (!matteProjectBox(master,x,y,u,v)) { [] return 0; }
        [matteBox] x = matteBox[0];
        [matteBox] y = matteBox[1];
        [matteBox] u = matteBox[2];
        [matteBox] v = matteBox[3];
    }
    [d] var dx = d%32768-16384;
    [d] var dy = d/32768%32768-16384;
    [x,dx] x = x+dx;
    [y,dy] y = y+dy;
    [u,dx] u = u+dx;
    [v,dy] v = v+dy;
    [u,v,x,docWidth,y,docHeight] if (u<0 || v<0 || x>=docWidth() || y>=docHeight()) { [] return 0; }
    [matteBox,x] matteBox[0] = x<0 ? 0 : x;
    [matteBox,y] matteBox[1] = y<0 ? 0 : y;
    [matteBox,u,docWidth] matteBox[2] = u>=docWidth() ? docWidth()-1 : u;
    [matteBox,v,docHeight] matteBox[3] = v>=docHeight() ? docHeight()-1 : v;
    [pivot,matteProjectBox,matteRow,list,matteBox] if (pivot && !matteProjectBox(matteRow(list,pivot-1)+136,matteBox[0],matteBox[1],matteBox[2],matteBox[3])) { [] return 0; }
    [mattePaintBox] return mattePaintBox(0);
}

unverified proc matteRepaint(commit) uses [matteInk,cloneLayerCount,editPlane,layerCount,orderSlot,cloneLayerForward,matteCloneBox,matteProjectBox,mattePaintBox] {
    [commit] var at = commit ? 7 : 2;
    [matteInk,at] if (!matteInk[at]) { [] return 0; }
    [matteInk,at] matteInk[at] = 0;
    [commit,cloneLayerCount,editPlane] if (!commit && cloneLayerCount() && editPlane[0]>=0) {
        [] var i = 0;
        [i,layerCount] while (i<layerCount()) {
            [orderSlot,i] var p = orderSlot(i);
            [cloneLayerForward,p,editPlane] var d = cloneLayerForward(p,editPlane[0]);
            [d] if (d) { [matteCloneBox,p,d] matteCloneBox(p,d); }
            [i] i = i+1;
        }
    }
    [matteInk] var q = matteInk[1];
    [q] if (!q) { [] return 0; }
    [matteProjectBox,q,matteInk,at] if (!matteProjectBox(q,matteInk[at+1],matteInk[at+2],matteInk[at+3],matteInk[at+4])) { [] return 1; }
    [mattePaintBox,commit] return mattePaintBox(commit);
}
