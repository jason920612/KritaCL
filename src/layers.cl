// Stack metadata: count, active index, logical-to-physical slots [2..5],
// visibility [6..9], opacity [10..13], then 247 tile tags per physical slot.
// A tag of 0 means empty, 2 means fully opaque, 1 requires a pixel check.
// A stroke can conservatively leave tag 1 on a completely erased tile.
buffer stackInfo[1002];
buffer planes[4];
buffer blankPlanes[2]; // immutable transparent and opaque white templates

unverified proc layerCount() uses [stackInfo] { [stackInfo] return stackInfo[0]; }
unverified proc layerActive() uses [stackInfo] { [stackInfo] return stackInfo[1]; }
unverified proc layerSlot(i) uses [stackInfo] {
    [stackInfo,i] return i>=0 && i<stackInfo[0] ? stackInfo[2+i] : -1;
}
unverified proc layerId(i) uses [layerSlot] { [i,layerSlot] return layerSlot(i)+1; }
unverified proc layerVisible(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[6+p];
}
unverified proc layerOpacity(i) uses [layerSlot,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[10+p];
}
unverified proc layerPointer(i) uses [layerSlot,planes] {
    [layerSlot,i] var p = layerSlot(i);
    [p,planes] return p<0 ? 0 : planes[p];
}
unverified proc layerSelect(i) uses [paintUp,layerSlot,stackInfo] {
    [paintUp] paintUp();
    [layerSlot,i,stackInfo] if (layerSlot(i)<0 || stackInfo[1]==i) { [] return 0; }
    [stackInfo,i] stackInfo[1] = i;
    [] return 1;
}

unverified proc layerOver(bg,fg,pct) uses [compositeChannel] {
    [fg] var a = fg/16777216;
    [a,pct] if (!a || !pct) { [bg] return bg; }
    [a,pct] if (a==255 && pct==100) { [fg] return fg; }
    [bg,fg,a,pct,compositeChannel] var red = compositeChannel(bg/65536%256,fg/65536%256,a,pct);
    [bg,fg,a,pct,compositeChannel] var green = compositeChannel(bg/256%256,fg/256%256,a,pct);
    [bg,fg,a,pct,compositeChannel] var blue = compositeChannel(bg%256,fg%256,a,pct);
    [red,green,blue] return 4278190080+65536*red+256*green+blue;
}

// Called only for pixels actually touched by the brush.
unverified proc layerPixel(pos,tile) uses [stackInfo,planes,layerOver,load32,store32,paper] {
    [] var rgb = 4294967295;
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [i,stackInfo] var p = stackInfo[2+i];
        [stackInfo,p,tile] if (stackInfo[6+p] && stackInfo[10+p] && stackInfo[14+p*247+tile]) {
            [layerOver,rgb,load32,planes,p,pos,stackInfo] rgb = layerOver(rgb,load32(planes[p],pos),stackInfo[10+p]);
        }
        [i] i = i+1;
    }
    [store32,paper,pos,rgb] return store32(paper[0],pos,rgb);
}

// History and layer operations redraw only marked tiles. First copy the
// highest fully opaque source (or white), then blend nonempty planes above.
unverified proc layerTile(tile) uses [stackInfo,planes,paper,blankPlanes,copyMem,load32,store32,layerOver,tileEnd] {
    [tile] var left = tile%19*64;
    [tile] var top = tile/19*64;
    [tileEnd,left] var right = tileEnd(left,1200);
    [tileEnd,top] var bottom = tileEnd(top,800);
    [blankPlanes] var base = blankPlanes[1];
    [stackInfo] var i = stackInfo[0];
    [] var floor = 0;
    [i,floor] while (i && !floor) {
        [stackInfo,i] var slotId = stackInfo[1+i];
        [stackInfo,slotId,tile] if (stackInfo[6+slotId] && stackInfo[10+slotId]==100 &&
            stackInfo[14+247*slotId+tile]==2) {
            [planes,slotId] base = planes[slotId];
            [i] floor = i;
        }
        [i] i = i-1;
    }
    [paper] var dst = paper[0];
    [top] var y = top;
    [y,bottom] while (y<bottom) {
        [y,left] var row = (y*1200+left)*4;
        [copyMem,dst,row,base,right,left] copyMem(dst+row,base+row,(right-left)*4);
        [y] y = y+1;
    }
    [floor] i = floor;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i] var p = stackInfo[2+i];
        [stackInfo,p] var pct = stackInfo[10+p];
        [stackInfo,p,pct,tile] if (stackInfo[6+p] && pct && stackInfo[14+247*p+tile]) {
            [planes,p] var src = planes[p];
            [top] y = top;
            [y,bottom] while (y<bottom) {
                [y,left] var offset = (y*1200+left)*4;
                [y,right] var end = (y*1200+right)*4;
                [offset,end] while (offset<end) {
                    [load32,src,offset] var fg = load32(src,offset);
                    [fg] if (fg) {
                        [store32,dst,offset,layerOver,load32,fg,pct]
                            store32(dst,offset,layerOver(load32(dst,offset),fg,pct));
                    }
                    [offset] offset = offset+4;
                }
                [y] y = y+1;
            }
        }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc markLayer(p) uses [editTiles,stackInfo] {
    [] var t = 0;
    [t] while (t<247) {
        [editTiles,t,stackInfo,p] editTiles[t] = stackInfo[14+p*247+t];
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerToggle(i) uses [paintUp,layerSlot,editBegin,markLayer,stackInfo,editCommit] {
    [paintUp] paintUp();
    [layerSlot,i] var p = layerSlot(i);
    [p] if (p<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p] stackInfo[6+p] = !stackInfo[6+p];
    [editCommit] return editCommit(1);
}

unverified proc layerSetOpacity(percent) uses [paintUp,layerSlot,layerActive,editBegin,markLayer,stackInfo,editCommit] {
    [paintUp] paintUp();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,percent,stackInfo] if (p<0 || percent<0 || percent>100 || percent==stackInfo[10+p]) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,p,percent] stackInfo[10+p] = percent;
    [editCommit] return editCommit(1);
}

unverified proc layerShift(delta) uses [paintUp,layerActive,layerSlot,stackInfo,editBegin,markLayer,editCommit] {
    [paintUp] paintUp();
    [delta] if (delta!=1 && delta!= -1) { [] return 0; }
    [layerActive] var from = layerActive();
    [from,delta] var to = from+delta;
    [layerSlot,from] var p = layerSlot(from);
    [layerSlot,to,p] if (p<0 || layerSlot(to)<0) { [] return 0; }
    [editBegin] editBegin(-1);
    [markLayer,p] markLayer(p);
    [stackInfo,from,to] stackInfo[2+from] = stackInfo[2+to];
    [stackInfo,to,p] stackInfo[2+to] = p;
    [stackInfo,to] stackInfo[1] = to;
    [editCommit] return editCommit(1);
}

// A deleted slot is cleared in the same undoable operation. Consequently
// every unused slot is transparent, even on a divergent edit after undo.
unverified proc layerAdd() uses [paintUp,stackInfo,editBegin,editCommit] {
    [paintUp] paintUp();
    [stackInfo] var n = stackInfo[0];
    [n] if (n<1 || n>=4) { [] return 0; }
    [editBegin] editBegin(-1);
    [stackInfo,n] var p = stackInfo[2+n];
    [stackInfo] var at = stackInfo[1]+1;
    [n] var i = n;
    [i,at] while (i>at) {
        [stackInfo,i] stackInfo[2+i] = stackInfo[1+i];
        [i] i = i-1;
    }
    [stackInfo,p,at] stackInfo[2+at] = p;
    [stackInfo,n] stackInfo[0] = n+1;
    [stackInfo,at] stackInfo[1] = at;
    [stackInfo,p] stackInfo[6+p] = 1;
    [stackInfo,p] stackInfo[10+p] = 100;
    [editCommit] return editCommit(0);
}

unverified proc clearPlane(p) uses [markLayer,copyMem,planes,blankPlanes,stackInfo] {
    [markLayer,p] markLayer(p);
    [copyMem,p,planes,blankPlanes] copyMem(planes[p],blankPlanes[0],3840000);
    [] var t = 0;
    [t] while (t<247) {
        [stackInfo,p,t] stackInfo[14+p*247+t] = 0;
        [t] t = t+1;
    }
    [] return 0;
}

unverified proc layerDelete() uses [paintUp,stackInfo,layerActive,layerSlot,editBegin,clearPlane,editCommit] {
    [paintUp] paintUp();
    [stackInfo] var n = stackInfo[0];
    [n] if (n<=1) { [] return 0; }
    [layerActive] var i = layerActive();
    [layerSlot,i] var p = layerSlot(i);
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [i,n] while (i<n-1) {
        [stackInfo,i] stackInfo[2+i] = stackInfo[3+i];
        [i] i = i+1;
    }
    [stackInfo,n,p] stackInfo[1+n] = p;
    [stackInfo,n] stackInfo[0] = n-1;
    [stackInfo,n] if (stackInfo[1]>=n-1) { [stackInfo,n] stackInfo[1] = n-2; }
    [editCommit] return editCommit(1);
}

unverified proc paintClear() uses [paintUp,layerSlot,layerActive,planes,load32,editBegin,clearPlane,editCommit] {
    [paintUp] paintUp();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p] if (p<0) { [] return 0; }
    [planes,p] var dst = planes[p];
    [] var offset = 0;
    [offset,load32,dst] while (offset<3840000 && !load32(dst,offset)) { [offset] offset = offset+4; }
    [offset] if (offset==3840000) { [] return 0; }
    [editBegin,p] editBegin(p);
    [clearPlane,p] clearPlane(p);
    [editCommit] return editCommit(1);
}

// Import accepts a full 1200 x 800 opaque image from the raster decoder.
// Its pointer must refer to a separate live allocation for the entire call.
unverified proc layerImport(ptr) uses [paintUp,layerSlot,layerActive,planes,copyMem,editBegin,stackInfo,editTiles,editCommit] {
    [paintUp] paintUp();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,ptr,planes] if (p<0 || !ptr || ptr==planes[p]) { [] return 0; }
    [editBegin,p] editBegin(p);
    [copyMem,planes,p,ptr] copyMem(planes[p],ptr,3840000);
    [] var t = 0;
    [t] while (t<247) {
        [stackInfo,p,t] stackInfo[14+247*p+t] = 2;
        [editTiles,t] editTiles[t] = 1;
        [t] t = t+1;
    }
    [editCommit] return editCommit(1);
}
