// A cubic path occupies a normal vector slot. Its bounding box includes
// all the handles, even the two inactive handles of an open path. Each
// node stores its anchor, incoming handle and outgoing handle in that
// order. Coordinates are absolute pixel centers in the vector workspace.
// The count and the 192 packed positions all fit in unsigned 32 bits.
buffer pathData[24704]; // 128 objects x (1 + 64 x 3)
buffer pathHistory[592896]; // 24 alternate sheets, indexed like vectorHistory
buffer pathWork[193]; // isolated draft, never part of undo or an export

unverified proc pathPoint(x,y) uses [] {
    [x,y] if (x< -16384 || x>=16384 || y< -16384 || y>=16384) { [] return -1; }
    [x,y] return (x+16384)*32768+y+16384;
}
unverified proc pathX(point) uses [] { [point] return point/32768-16384; }
unverified proc pathY(point) uses [] { [point] return point%32768-16384; }
unverified proc pathCount(i) uses [vectorGet,pathData] {
    [vectorGet,i] var kind = vectorGet(i,0);
    [kind,pathData,i] return kind==20 || kind==21 ? pathData[i*193] : 0;
}
unverified proc pathGet(i,j,which) uses [pathCount,pathData] {
    [i,j,which,pathCount] if (j<0 || j>=pathCount(i) || which<0 || which>2) { [] return -1; }
    [pathData,i,j,which] return pathData[i*193+1+j*3+which];
}
unverified proc pathValid(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [vectorBounded] {
    [kind,x0,y0,x1,y1,radius,rgb,opacity,vectorBounded] return (kind==21 || kind==20 && radius>0) &&
        x0<=x1 && y0<=y1 && vectorBounded(8,x0,y0,x1,y1,radius,rgb,opacity);
}
unverified proc pathRead(i) uses [pathCount,pathData,pathWork] {
    [pathCount,i] var n = pathCount(i);
    [n] if (n<2 || n>64) { [] return 0; }
    [] var p = 0;
    [p,n] while (p<=n*3) {
        [pathWork,p,pathData,i] pathWork[p] = pathData[i*193+p];
        [p] p = p+1;
    }
    [] return 1;
}

// Validate every coordinate and detect unchanged drafts before reserving
// the single undo step. A new path must not replace the selected object.
unverified proc pathCommit(i,kind,radius,rgb,opacity) uses [pathWork,pathData,pathCount,pathX,pathY,pathValid,vectorState,vectorSelected,vectorGet,vectorBegin,vectorWrite] {
    [pathWork] var n = pathWork[0];
    [n,i,vectorState,vectorSelected,pathCount] if (n<2 || n>64 ||
        (i== -1 ? vectorState[0]>=128 : i<0 || i!=vectorSelected() || !pathCount(i))) { [] return 0; }
    [i,pathCount,n,vectorGet,kind,radius,rgb,opacity] var same = i>=0 && pathCount(i)==n &&
        vectorGet(i,0)==kind && vectorGet(i,5)==radius && vectorGet(i,6)==rgb && vectorGet(i,7)==opacity;
    [] var left = 16384;
    [] var top = 16384;
    [] var right = -16385;
    [] var bottom = -16385;
    [] var p = 1;
    [p,n] while (p<=3*n) {
        [pathWork,p] var pt = pathWork[p];
        [pt] if (pt<0 || pt>=1073741824) { [] return 0; }
        [same,pt,pathData,i,p] if (same && pt!=pathData[i*193+p]) { [] same = 0; }
        [pathX,pt] var x = pathX(pt);
        [pathY,pt] var y = pathY(pt);
        [x,left] if (x<left) { [x] left = x; }
        [x,right] if (x>right) { [x] right = x; }
        [y,top] if (y<top) { [y] top = y; }
        [y,bottom] if (y>bottom) { [y] bottom = y; }
        [p] p = p+1;
    }
    [same,pathValid,kind,left,top,right,bottom,radius,rgb,opacity] if (same ||
        !pathValid(kind,left,top,right,bottom,radius,rgb,opacity)) { [] return 0; }
    [vectorBegin] vectorBegin();
    [i] if (i<0) {
        [vectorState] i = vectorState[0];
        [vectorState,i] vectorState[0] = i+1;
        [vectorState,i] vectorState[1] = i+1;
    }
    [] p = 0;
    [p,n] while (p<=3*n) {
        [pathData,i,p,pathWork] pathData[i*193+p] = pathWork[p];
        [p] p = p+1;
    }
    [vectorWrite,kind,left,top,right,bottom,radius,rgb,opacity] return vectorWrite(kind,left,top,right,bottom,radius,rgb,opacity);
}

// vectorMove has already limited the displacement against the full hull.
unverified proc pathTranslate(i,dx,dy) uses [pathCount,pathData,vectorBegin,vectorObjects] {
    [pathCount,i] var n = pathCount(i);
    [n,dx,dy] if (!n || (!dx && !dy)) { [] return 0; }
    [vectorBegin] vectorBegin();
    [dx,dy] var offset = dx*32768+dy;
    [i] var p = i*193;
    [p,i,n] while (p<i*193+n*3) {
        [p] p = p+1;
        [pathData,p,offset] pathData[p] = pathData[p]+offset;
    }
    [i] var k = i*8;
    [vectorObjects,k,dx] vectorObjects[k+1] = vectorObjects[k+1]+dx;
    [vectorObjects,k,dy] vectorObjects[k+2] = vectorObjects[k+2]+dy;
    [vectorObjects,k,dx] vectorObjects[k+3] = vectorObjects[k+3]+dx;
    [vectorObjects,k,dy] vectorObjects[k+4] = vectorObjects[k+4]+dy;
    [] return 1;
}

// The vector records identify the valid path slots on each side. Swap
// their data before swapping those records, including objects removed by
// a delete or clear. Non-path slots have no coordinates to preserve.
unverified proc pathSnapshot(slot,restore) uses [pathCount,pathData,pathHistory,vectorState,vectorHistory] {
    [vectorState] var n = vectorState[0];
    [slot] var base = slot*1027;
    [restore,vectorHistory,base] var old = restore ? vectorHistory[base] : 0;
    [] var i = 0;
    [i,n,old] while (i<n || i<old) {
        [pathCount,i] var count = pathCount(i);
        [i] var at = i*193;
        [slot,at] var target = slot*24704+at;
        [old,i,vectorHistory,base,pathHistory,target,count] if (i<old &&
            vectorHistory[base+3+i*8]>=20 && pathHistory[target]>count) {
            [pathHistory,target] count = pathHistory[target];
        }
        [count] if (count) {
            [] var p = 0;
            [p,count] while (p<=count*3) {
                [pathHistory,target,p] var value = pathHistory[target+p];
                [pathHistory,target,p,pathData,at] pathHistory[target+p] = pathData[at+p];
                [restore] if (restore) { [pathData,at,p,value] pathData[at+p] = value; }
                [p] p = p+1;
            }
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc pathRemove(i) uses [vectorState,pathCount,pathData] {
    [i,vectorState] while (i+1<vectorState[0]) {
        [pathCount,i] var n = pathCount(i+1);
        [i] var start = i*193;
        [] var p = 0;
        [p,n] while (n && p<=3*n) {
            [pathData,start,p] pathData[start+p] = pathData[start+193+p];
            [p] p = p+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}
