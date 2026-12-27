// The dock shows a top-down projection of the bottom-up document. Rows
// contain a zero-based layer index or a negated one-based group ID.
// Disclosure and scroll state are private to the view, outside history.
buffer folderList[4]; // visible count, selected row, tracked row, viewport height in rows
buffer folderProjection[5]; // slots, folded flags, rows, path, per-group visitation

// One allocation, with room for one header per group and one row per
// layer. Copy only disclosure state when the document gains more slots.
// An allocation failure suppresses stale rows until the next refresh.
unverified proc folderReserve(cap) uses [folderProjection,memAlloc,memFree,copyMem] {
    [cap] if (cap<1) { [] return 0; }
    [folderProjection,cap] if (folderProjection[0]>=cap) { [] return 1; }
    [memAlloc,cap] var p = memAlloc(40*cap);
    [p] if (!p) { [] return 0; }
    [folderProjection] if (folderProjection[1]) {
        [copyMem,p,folderProjection] copyMem(p,folderProjection[1],8*folderProjection[0]);
        [memFree,folderProjection] memFree(folderProjection[1]);
    }
    [folderProjection,cap] folderProjection[0] = cap;
    [folderProjection,p] folderProjection[1] = p;
    [folderProjection,p,cap] folderProjection[2] = p+8*cap;
    [folderProjection,p,cap] folderProjection[3] = p+24*cap;
    [folderProjection,p,cap] folderProjection[4] = p+32*cap;
    [] return 1;
}
unverified proc folderUIReset() uses [folderProjection,folderList,memFree,state] {
    [folderProjection] if (folderProjection[1]) { [folderProjection,memFree] memFree(folderProjection[1]); }
    [] var i = 0;
    [i] while (i<5) {
        [folderProjection,i] folderProjection[i] = 0;
        [i] if (i<4) { [folderList,i] folderList[i] = 0; }
        [i] i = i+1;
    }
    [state] state[17] = 0;
    [] return 1;
}
unverified proc folderFolded(id) uses [folderProjection,load64] {
    [id,folderProjection,load64] return id>0 && id<=folderProjection[0] && load64(folderProjection[1]+8*(id-1));
}
unverified proc folderFold(id,fold) uses [folderProjection,store64] {
    [id,folderProjection] if (id<1 || id>folderProjection[0]) { [] return 0; }
    [store64,folderProjection,id,fold] store64(folderProjection[1]+8*(id-1),fold);
    [] return 1;
}
unverified proc folderRowAt(row) uses [folderList,folderProjection,load64] {
    [row,folderList,load64,folderProjection] return row>=0 && row<folderList[0] ? load64(folderProjection[2]+8*row) : 0;
}
unverified proc folderReveal(id) uses [layerCapacity,folderFold,folderParent,state] {
    [layerCapacity] var left = layerCapacity();
    [id,left] while (id>0 && left) {
        [folderFold,id] folderFold(id,0);
        [folderParent,id] id = folderParent(id);
        [left] left = left-1;
    }
    [state] state[17] = 0;
    [] return 1;
}

// Ascend only to the first already visited parent, then emit new headers
// from the outside in. Each group is visited once even in a deeply nested
// tree. A positive mark gives the folded ancestor's row plus one, and -1
// marks an expanded branch. Hidden selections highlight that ancestor.
unverified proc folderRows() uses [folderList,folderProjection,folderReserve,layerCapacity,folderExists,folderFolded,folderFold,layerActive,layerCount,folderOf,folderParent,load64,store64] {
    [folderList] folderList[0] = 0;
    [folderList] folderList[1] = 0;
    [layerCapacity] var cap = layerCapacity();
    [layerCount] var i = layerCount();
    [i,cap,folderReserve] if (i<1 || i>cap || !folderReserve(cap)) { [] return 0; }
    [folderProjection] var output = folderProjection[2];
    [folderProjection] var path = folderProjection[3];
    [folderProjection] var seen = folderProjection[4];
    [] var id = 1;
    [id,cap] while (id<=cap) {
        [store64,seen,id] store64(seen+8*(id-1),0);
        [folderFolded,id,folderExists] if (folderFolded(id) && !folderExists(id)) { [folderFold,id] folderFold(id,0); }
        [id] id = id+1;
    }
    [layerActive] var active = layerActive();
    [] var rows = 0;
    [] var chosen = 0;
    [i] while (i>0) {
        [i] i = i-1;
        [folderOf,i] id = folderOf(i);
        [] var n = 0;
        [] var mark = -1;
        [id] while (id) {
            [id,cap] if (id<1 || id>cap) { [] return 0; }
            [load64,seen,id] mark = load64(seen+8*(id-1));
            [mark] if (mark) { [] id = 0; }
            else {
                [n,cap] if (n>=cap) { [] return 0; }
                [store64,path,n,id] store64(path+8*n,id);
                [folderParent,id] id = folderParent(id);
                [n] n = n+1;
                [] mark = -1;
            }
        }
        [n] while (n) {
            [n] n = n-1;
            [load64,path,n] id = load64(path+8*n);
            [mark] if (mark<0) {
                [store64,output,rows,id] store64(output+8*rows,-id);
                [rows] rows = rows+1;
                [folderFolded,id] if (folderFolded(id)) { [rows] mark = rows; }
            }
            [store64,seen,id,mark] store64(seen+8*(id-1),mark);
        }
        [i,active] if (i==active) { [mark,rows] chosen = mark>0 ? mark-1 : rows; }
        [mark] if (mark<0) {
            [store64,output,rows,i] store64(output+8*rows,i);
            [rows] rows = rows+1;
        }
    }
    [folderList,rows] folderList[0] = rows;
    [folderList,chosen] folderList[1] = chosen;
    [rows] return rows;
}

unverified proc folderDisclosure(id) uses [folderExists,folderFold,folderFolded,folderRows,folderReserve,layerCapacity,state,folderList] {
    [folderExists,id,folderReserve,layerCapacity] if (!folderExists(id) || !folderReserve(layerCapacity())) { [] return 0; }
    [folderFold,id,folderFolded] folderFold(id,!folderFolded(id));
    // Keep the clicked header under the pointer when possible, even
    // when the current selection is outside the visible rows.
    [folderRows] folderRows();
    [state,folderList] state[18] = folderList[0];
    [folderList] folderList[2] = folderList[1];
    [] return 1;
}

// Keep the eye and lock columns aligned at every depth. After four
// levels switch to a depth label, reserving space for long Unicode names.
unverified proc folderIndent(x,cy,depth) uses [rect,label,uiValue] {
    [depth] if (depth>4) {
        [depth] if (depth>999) {
            [label,x,cy] label(x+75,cy-7,10,10136252,"…");
        } else {
            [label,x,cy,uiValue,depth] label(x+75,cy-7,depth>=100 ? 9 : 10,10136252,uiValue(depth,""));
        }
        [rect,x,cy] rect(x+94,cy-6,1,12,7715308);
        [] return 24;
    }
    [] var j = 0;
    [j,depth] while (j<depth) {
        [rect,x,cy,j,depth] rect(x+75+5*j,cy-6,1,12,j+1==depth ? 7715308 : 5662833);
        [j] j = j+1;
    }
    [depth] return 5*depth;
}

unverified proc drawFolderRow(id,x,top,pitch,width,chosen) uses [uiRound,uiEye,folderVisible,folderFolded,line,rect,folderIndent,folderDepth,drawFolderName,folderMode,uiBlendName,folderOpacity,uiValue,label,folderMask,disk,english] {
    [top,pitch] var cy = top+(pitch-2)/2;
    [folderVisible,id] var visible = folderVisible(id);
    [visible] var ink = visible ? 16053750 : 8883867;
    [uiRound,x,top,pitch,width,chosen] uiRound(x+10,top,width,pitch-2,chosen ? 2773364 : 3225148);
    [uiEye,x,cy,visible] uiEye(x+29,cy,visible);
    [folderFolded,id] if (folderFolded(id)) {
        [line,x,cy,ink] line(x+52,cy-5,x+57,cy,2,ink);
        [line,x,cy,ink] line(x+57,cy,x+52,cy+5,2,ink);
    } else {
        [line,x,cy,ink] line(x+49,cy-2,x+54,cy+3,2,ink);
        [line,x,cy,ink] line(x+54,cy+3,x+59,cy-2,2,ink);
    }
    [folderDepth,id,folderIndent,x,cy] var dx = folderIndent(x,cy,folderDepth(id)-1);
    [x,dx] var fx = x+74+dx;
    [rect,fx,cy,visible] rect(fx,cy-6,7,3,visible ? 7715308 : 6448746);
    [rect,fx,cy,visible] rect(fx,cy-4,16,10,visible ? 5075136 : 5662833);
    [rect,fx,cy,visible] rect(fx,cy-2,16,8,visible ? 10539762 : 8883867);
    [drawFolderName,id,fx,cy,dx,ink] drawFolderName(id,fx+21,cy-9,58-dx,ink);
    [label,x,cy,uiBlendName,folderMode,id,english] label(x+156,cy-8,english() ? 10 : 12,12041670,uiBlendName(folderMode(id)));
    [folderMask,id] if (folderMask(id)) { [disk,x,cy] disk(x+185,cy,3,16700276); }
    [label,x,cy,uiValue,folderOpacity,id] label(x+191,cy-8,12,14935786,uiValue(folderOpacity(id),"%"));
    [] return 1;
}

unverified proc folderRowHit(id,sx) uses [folderToggle,folderDisclosure,folderPanel] {
    [sx] if (sx<44) { [folderToggle,id] folderToggle(id); }
    else {
        [sx] if (sx<69) { [folderDisclosure,id] folderDisclosure(id); }
        else { [folderPanel,id] folderPanel(id); }
    }
    [] return 1;
}
