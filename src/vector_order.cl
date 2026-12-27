// Move the geometry with its style and full cubic control polygon.
// The sheet owns every slot, so duplication needs no allocation or
// temporary use of the pen's in-progress pathWork.
unverified proc vectorTransfer(src,dst,swap) uses [vectorObjects,pathData,pathCount] {
    [pathCount,src] var a = pathCount(src);
    [swap,pathCount,dst] var b = swap ? pathCount(dst) : 0;
    [] var k = 0;
    [k] while (k<8) {
        [vectorObjects,dst,k] var field = vectorObjects[dst*8+k];
        [vectorObjects,dst,k,src] vectorObjects[dst*8+k] = vectorObjects[src*8+k];
        [swap] if (swap) { [vectorObjects,src,k,field] vectorObjects[src*8+k] = field; }
        [k] k = k+1;
    }
    [pathData,dst,a] pathData[dst*193] = a;
    [swap] if (swap) { [pathData,src,b] pathData[src*193] = b; }
    [] k = 1;
    [k,a,b] while (k<=3*a || k<=3*b) {
        [pathData,dst,k] var point = pathData[dst*193+k];
        [k,a] if (k<=3*a) { [pathData,dst,k,src] pathData[dst*193+k] = pathData[src*193+k]; }
        [k,b] if (k<=3*b) { [pathData,src,k,point] pathData[src*193+k] = point; }
        [k] k = k+1;
    }
    [] return 1;
}

// Rotate just the affected interval, keeping the relative order of
// every other object. One snapshot covers all adjacent exchanges.
unverified proc vectorArrange(to) uses [vectorSelected,vectorCount,vectorBegin,vectorTransfer,vectorState] {
    [vectorSelected] var i = vectorSelected();
    [i,to,vectorCount] if (i<0 || i>=vectorCount() || to<0 || to>=vectorCount() || i==to) { [] return 0; }
    [vectorBegin] vectorBegin();
    [i,to] var step = i<to ? 1 : -1;
    [i,to] while (i!=to) {
        [vectorTransfer,i,step] vectorTransfer(i,i+step,1);
        [i,step] i = i+step;
    }
    [vectorState,to] vectorState[1] = to+1;
    [] return 1;
}

// Shift from the top down, stopping with a copy immediately above
// the original. Both copies keep exactly the same coordinates.
unverified proc vectorDuplicate() uses [vectorSelected,vectorCount,vectorBegin,vectorTransfer,vectorState] {
    [vectorSelected] var i = vectorSelected();
    [vectorCount] var top = vectorCount();
    [i,top] if (i<0 || i>=top || top>=128) { [] return 0; }
    [vectorBegin] vectorBegin();
    [top,i] while (top>i) {
        [vectorTransfer,top] vectorTransfer(top-1,top,0);
        [top] top = top-1;
    }
    [vectorState] vectorState[0] = vectorState[0]+1;
    [vectorState,i] vectorState[1] = i+2;
    [] return 1;
}
