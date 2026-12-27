// A sampled layer is frozen at the instant of picking. A copy-on-write
// window survives subsequent edits, reordering and the recycling of a
// physical slot. No borrowed plane or tile payload can escape the pick.
// snapshot, source width/height, anchor x/y, alignment, offset x/y,
// source row at pick time (display only).


unverified proc cloneSample(row,x,y) uses [pen,paper,docWidth,docHeight,layerSlot,slotFilter,planeState,swapCheckPlane,layerRead,abiCall,symbol,maxPlaneBytes,tileClone,cloneClear,clonePick] {
    [pen,paper,x,y,docWidth,docHeight] if (pen[0] || !paper[0] || x<0 || y<0 || x>=docWidth() || y>=docHeight()) { [] return 0; }
    [layerSlot,row] var p = layerSlot(row);
    [p,slotFilter,planeState,swapCheckPlane] if (p<0 || slotFilter(p) || (!planeState(p) && !swapCheckPlane(p,0))) { [] return 0; }
    [layerRead,row] var src = layerRead(row);
    [src] if (!src) { [] return 0; }
    [abiCall,symbol,maxPlaneBytes] var next = abiCall(symbol("mmap"),0,maxPlaneBytes(),3,4098,-1,0,0);
    [next] if (next<=0) { [] return 0; }
    [tileClone,next,src] tileClone(next,src);
    [cloneClear] cloneClear();
    [clonePick,next] clonePick[0] = next;
    [clonePick,docWidth] clonePick[1] = docWidth();
    [clonePick,docHeight] clonePick[2] = docHeight();
    [clonePick,x] clonePick[3] = x;
    [clonePick,y] clonePick[4] = y;
    [clonePick,row] clonePick[8] = row;
    [] return 1;
}

// Establish source minus destination once. Lifting the pen, or setting
// down elsewhere, must never reset this displacement.
unverified proc cloneAlign(x,y) uses [clonePick] {
    [clonePick] if (!clonePick[0]) { [] return 0; }
    [clonePick] if (!clonePick[5]) {
        [clonePick,x] clonePick[6] = clonePick[3]-x;
        [clonePick,y] clonePick[7] = clonePick[4]-y;
        [clonePick] clonePick[5] = 1;
    }
    [] return 1;
}

unverified proc clonePixel(x,y) uses [clonePick,load32] {
    [clonePick] if (!clonePick[5]) { [] return 0; }
    [x,clonePick] x = x+clonePick[6];
    [y,clonePick] y = y+clonePick[7];
    [x,y,clonePick] if (x<0 || y<0 || x>=clonePick[1] || y>=clonePick[2]) { [] return 0; }
    [load32,clonePick,y,x] return load32(clonePick[0],4*(y*clonePick[1]+x));
}
