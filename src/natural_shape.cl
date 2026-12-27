// Retain a freehand contour until lift. Points are in document pixels.
// Collinear travel needs only its two endpoints. Very long contours
// decimate their stored interior evenly and always retain both ends.
buffer artContour[16384];
buffer artShapeState[6]; // point count, filtered u/v, raw x/y, radius
buffer artEdges[8192];

unverified proc artVertex(x,y) uses [artShapeState,artContour] {
    [artShapeState] var n = artShapeState[0];
    [n,artContour,x,y] if (n && artContour[2*n-2]==x && artContour[2*n-1]==y) { [] return 0; }
    [n] if (n>=2) {
        [artContour,n] var u = artContour[2*n-2]-artContour[2*n-4];
        [artContour,n] var v = artContour[2*n-1]-artContour[2*n-3];
        [x,artContour,n] var a = x-artContour[2*n-2];
        [y,artContour,n] var b = y-artContour[2*n-1];
        [u,b,v,a] if (u*b==v*a && u*a+v*b>0) { [n] n = n-1; }
    }
    [n] if (n==8192) {
        [] var i = 1;
        [i] while (i<4096) {
            [artContour,i] artContour[2*i] = artContour[4*i];
            [artContour,i] artContour[2*i+1] = artContour[4*i+1];
            [i] i = i+1;
        }
        [artContour] artContour[8192] = artContour[16382];
        [artContour] artContour[8193] = artContour[16383];
        [] n = 4097;
    }
    [artContour,n,x] artContour[2*n] = x;
    [artContour,n,y] artContour[2*n+1] = y;
    [artShapeState,n] artShapeState[0] = n+1;
    [] return 1;
}
unverified proc artShapePoint(x,y,r,first) uses [artShapeState,artParam,artVertex,artDot,artContour,artLine] {
    [artShapeState,x] artShapeState[3] = x;
    [artShapeState,y] artShapeState[4] = y;
    [artShapeState,r] artShapeState[5] = r;
    [artParam] var w = artParam(7,0);
    [first] if (first) {
        [artShapeState] artShapeState[0] = 0;
        [artShapeState,x] artShapeState[1] = x*256;
        [artShapeState,y] artShapeState[2] = y*256;
        [artVertex,x,y] artVertex(x,y);
        [w,artDot,x,y] return w && artDot(x,y,w,255);
    }
    [artShapeState] var at = 2*artShapeState[0]-2;
    [artContour,at] var ax = artContour[at];
    [artContour,at] var ay = artContour[at+1];
    [artParam] var retain = artParam(7,2);
    [artShapeState,retain,x] artShapeState[1] = (artShapeState[1]*retain+x*256*(100-retain))/100;
    [artShapeState,retain,y] artShapeState[2] = (artShapeState[2]*retain+y*256*(100-retain))/100;
    [artShapeState] var bx = artShapeState[1];
    [artShapeState] var by = artShapeState[2];
    [bx] x = (bx+(bx<0 ? -128 : 128))/256;
    [by] y = (by+(by<0 ? -128 : 128))/256;
    [artVertex,x,y,w,artLine,ax,ay] return artVertex(x,y) && w && artLine(ax,ay,x,y,w,255);
}

// Horizontal edges are excluded. Half-open vertical spans count one
// crossing at a shared vertex. Encode the winding sign in the low bit.
unverified proc artScan(y,n,alpha) uses [artContour,artEdges,art,artPlot] {
    [artContour,n] var a = artContour[2*n-2];
    [artContour,n] var b = artContour[2*n-1];
    [] var i = 0;
    [] var count = 0;
    [i,n] while (i<n) {
        [artContour,i] var c = artContour[2*i];
        [artContour,i] var d = artContour[2*i+1];
        [b,y,d] if ((b<=y && y<d) || (d<=y && y<b)) {
            [a,c,y,b,d] var x = 256*(a+16384)+128*(c-a)*(2*(y-b)+1)/(d-b);
            [x,d,b] var edge = x*2+(d>b);
            [count] var pos = count;
            [pos,artEdges,edge] while (pos>0 && artEdges[pos-1]>edge) {
                [artEdges,pos] artEdges[pos] = artEdges[pos-1];
                [pos] pos = pos-1;
            }
            [artEdges,pos,edge] artEdges[pos] = edge;
            [count] count = count+1;
        }
        [c] a = c;
        [d] b = d;
        [i] i = i+1;
    }
    [] i = 0;
    [] var winding = 0;
    [] var start = 0;
    [] var changed = 0;
    [i,count] while (i<count) {
        [artEdges,i] var stop = (artEdges[i]/2+127)/256-16384;
        [winding] if (winding) {
            [start] var col = start<0 ? 0 : start;
            [col,stop,art] while (col<stop && col<art[4]) {
                [artPlot,col,y,alpha] if (artPlot(col,y,alpha)) { [] changed = 1; }
                [col] col = col+1;
            }
        }
        [stop] start = stop;
        [winding,artEdges,i] winding = winding+(artEdges[i]%2 ? 1 : -1);
        [i] i = i+1;
    }
    [changed] return changed;
}
unverified proc artShapeClose() uses [artShapeState,artParam,artContour,artDot,artLine,artVertex,art,artScan] {
    [artShapeState] var n = artShapeState[0];
    [n] if (!n) { [] return 0; }
    [artShapeState] var x = artShapeState[3];
    [artShapeState] var y = artShapeState[4];
    [artParam] var w = artParam(7,0);
    [artParam] var fill = (255*artParam(7,1)+50)/100;
    [n,artContour,x,y] if (n==1 && artContour[0]==x && artContour[1]==y) {
        [artDot,x,y,w,fill] return artDot(x,y,w ? w : 1,w ? 255 : fill);
    }
    [w,artLine,artContour,n,x,y] var changed = w && artLine(artContour[2*n-2],artContour[2*n-1],x,y,w,255);
    [artVertex,x,y] artVertex(x,y);
    [artShapeState] n = artShapeState[0];
    [w,artLine,x,y,artContour] if (w && artLine(x,y,artContour[0],artContour[1],w,255)) { [] changed = 1; }
    [n] if (n<3) { [changed,artLine,x,y,artContour,fill] return changed || artLine(x,y,artContour[0],artContour[1],1,fill); }
    [art] var top = art[5];
    [] var bottom = -1;
    [] var i = 1;
    [i,n] while (i<n*2) {
        [artContour,i] var row = artContour[i];
        [row,top] if (row<top) { [row] top = row; }
        [row,bottom] if (row>bottom) { [row] bottom = row; }
        [i] i = i+2;
    }
    [top] if (top<0) { [] top = 0; }
    [top,bottom,art] while (top<bottom && top<art[5]) {
        [artScan,top,n,fill] if (artScan(top,n,fill)) { [] changed = 1; }
        [top] top = top+1;
    }
    [changed] return changed;
}
