// Vector transforms run while docWidth/docHeight still describe the source.
// Codelang division truncates toward zero. Use floor on both sides of the
// origin so a hidden pixel remains on the correct side after resampling.
unverified proc vectorFloor(n,d) uses [] {
    [n,d] return n<0 ? -((-n+d-1)/d) : n/d;
}

unverified proc vectorScaledPoint(a,b,first,kind,oldSize,newSize) uses [vectorFloor] {
    // A path endpoint is a pixel center. Rectangles and ellipses instead
    // span the outer edges of their two inclusive endpoint pixels.
    [kind] if (kind==7 || kind>=20) { [vectorFloor,a,newSize,oldSize] return vectorFloor((2*a+1)*newSize,2*oldSize); }
    [a,b] var lo = a<b ? a : b;
    [a,b] var hi = a>b ? a : b;
    [lo,oldSize,newSize,vectorFloor] var left = vectorFloor(2*lo*newSize+oldSize,2*oldSize);
    [hi,oldSize,newSize,vectorFloor] var right = vectorFloor(2*(hi+1)*newSize+oldSize,2*oldSize)-1;
    // Never turn a narrow shape inside out when both edges round together.
    [left,right] if (left>right) {
        [vectorFloor,lo,hi,newSize,oldSize] return vectorFloor((lo+hi+1)*newSize,2*oldSize);
    }
    [a,b,first,left,right] return a<b || (a==b && first) ? left : right;
}

// Translations, axis scaling and quarter turns map the two hull
// corners to extrema of the transformed control polygon. Preflight
// validates those extrema before any object or control point is written.
unverified proc canvasPathMap(i,nw,nh,op,param) uses [pathData,pathCount,pathX,pathY,pathPoint,vectorFloor,docWidth,docHeight] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [i] var at = i*193;
    [pathCount,i,at] var end = at+pathCount(i)*3;
    [at,end] while (at<end) {
        [at] at = at+1;
        [pathX,pathData,at] var x = pathX(pathData[at]);
        [pathY,pathData,at] var y = pathY(pathData[at]);
        [op] if (!op) {
            [x,param] x = x+param/16384-8192;
            [y,param] y = y+param%16384-8192;
        }
        [op] if (op==1 || op==2) {
            [x,vectorFloor,w,nw] x = vectorFloor((2*x+1)*nw,2*w);
            [y,vectorFloor,h,nh] y = vectorFloor((2*y+1)*nh,2*h);
        }
        [op] if (op==4 || op==5 || op==6) { [w,x] x = w-1-x; }
        [op] if (op==3 || op==5 || op==7) { [h,y] y = h-1-y; }
        [pathData,at,op,pathPoint,x,y] pathData[at] = op==3 || op==4 ? pathPoint(y,x) : pathPoint(x,y);
    }
    [] return 1;
}

unverified proc canvasVectorPass(nw,nh,op,param,write) uses [pathValid,canvasPathMap,vectorObjects,vectorCount,docWidth,docHeight,vectorScaledPoint,vectorBounded] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [vectorCount] var n = vectorCount()*8;
    [] var k = 0;
    [k,n] while (k<n) {
        [vectorObjects,k] var kind = vectorObjects[k];
        [vectorObjects,k] var x0 = vectorObjects[k+1];
        [vectorObjects,k] var y0 = vectorObjects[k+2];
        [vectorObjects,k] var x1 = vectorObjects[k+3];
        [vectorObjects,k] var y1 = vectorObjects[k+4];
        [vectorObjects,k] var radius = vectorObjects[k+5];
        [op] if (op==0) {
            [param] var dx = param/16384-8192;
            [param] var dy = param%16384-8192;
            [x0,dx] x0 = x0+dx;
            [x1,dx] x1 = x1+dx;
            [y0,dy] y0 = y0+dy;
            [y1,dy] y1 = y1+dy;
        }
        [op] if (op==1 || op==2) {
            [x0,x1,w,nw,kind,vectorScaledPoint] var sx = vectorScaledPoint(x0,x1,1,kind,w,nw);
            [y0,y1,h,nh,kind,vectorScaledPoint] var sy = vectorScaledPoint(y0,y1,1,kind,h,nh);
            [x1,x0,w,nw,kind,vectorScaledPoint] x1 = vectorScaledPoint(x1,x0,0,kind,w,nw);
            [y1,y0,h,nh,kind,vectorScaledPoint] y1 = vectorScaledPoint(y1,y0,0,kind,h,nh);
            [sx] x0 = sx;
            [sy] y0 = sy;
            // Strokes have one scalar radius. For unequal scales use the
            // arithmetic mean, preserving fills and minimum-width strokes.
            [radius] if (radius) {
                [radius,nw,nh,w,h] radius = (radius*(nw*h+nh*w)+w*h)/(2*w*h);
                [radius] if (!radius) { [] radius = 1; }
            }
        }
        // Mirror one or both source axes, then transpose for quarter turns.
        [op] if (op==4 || op==5 || op==6) {
            [x0,w] x0 = w-1-x0;
            [x1,w] x1 = w-1-x1;
        }
        [op] if (op==3 || op==5 || op==7) {
            [y0,h] y0 = h-1-y0;
            [y1,h] y1 = h-1-y1;
        }
        [op] if (op==3 || op==4) {
            [x0] var temp = x0;
            [y0] x0 = y0;
            [temp] y0 = temp;
            [x1] temp = x1;
            [y1] x1 = y1;
            [temp] y1 = temp;
        }
        [kind] if (kind>=20) {
            [x0,x1] if (x0>x1) {
                [x0] var swapX = x0;
                [x1] x0 = x1;
                [swapX] x1 = swapX;
            }
            [y0,y1] if (y0>y1) {
                [y0] var swapY = y0;
                [y1] y0 = y1;
                [swapY] y1 = swapY;
            }
            [pathValid,kind,x0,y0,x1,y1,radius,vectorObjects,k] if (!pathValid(kind,x0,y0,x1,y1,radius,
                vectorObjects[k+6],vectorObjects[k+7])) { [] return 0; }
            [write] if (write) { [canvasPathMap,k,nw,nh,op,param] canvasPathMap(k/8,nw,nh,op,param); }
        } else {
            [vectorBounded,kind,x0,y0,x1,y1,radius,vectorObjects,k] if (!vectorBounded(kind,x0,y0,x1,y1,radius,
                vectorObjects[k+6],vectorObjects[k+7])) { [] return 0; }
        }
        [write] if (write) {
            [vectorObjects,k,x0] vectorObjects[k+1] = x0;
            [vectorObjects,k,y0] vectorObjects[k+2] = y0;
            [vectorObjects,k,x1] vectorObjects[k+3] = x1;
            [vectorObjects,k,y1] vectorObjects[k+4] = y1;
            [vectorObjects,k,radius] vectorObjects[k+5] = radius;
        }
        [k] k = k+8;
    }
    [] return 1;
}

// Preflight the entire sheet before writing a single coordinate, even
// when called directly with apply=1. The caller owns history and extent.
unverified proc canvasVectors(nw,nh,op,param,apply) uses [validExtent,docWidth,docHeight,canvasVectorPass] {
    [nw,nh,validExtent,op,apply] if (!validExtent(nw,nh) || op<0 || op>7 || apply<0 || apply>1) { [] return 0; }
    [op,param] if (op==0 && (param<0 || param>=268435456)) { [] return 0; }
    [op,nw,nh,docWidth,docHeight] if ((op==3 || op==4) && (nw!=docHeight() || nh!=docWidth())) { [] return 0; }
    [op,nw,nh,docWidth,docHeight] if (op>=5 && (nw!=docWidth() || nh!=docHeight())) { [] return 0; }
    [canvasVectorPass,nw,nh,op,param] if (!canvasVectorPass(nw,nh,op,param,0)) { [] return 0; }
    [apply,canvasVectorPass,nw,nh,op,param] return !apply || canvasVectorPass(nw,nh,op,param,1);
}
