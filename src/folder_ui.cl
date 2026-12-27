// The document stores leaf order bottom-up. The dock projects those leaves
// into up to 24 top-down rows. A negative row is a folder ID with its sign
// reversed. Folding changes only this projection and never document history.
buffer folderList[27]; // 0..23 rows, 24 count, 25 active row, 26 tracked row
buffer folderFolded[13];
buffer folderTrail[12];

unverified proc folderUIReset() uses [folderFolded,state] {
    [] var id = 1;
    [id] while (id<=12) {
        [folderFolded,id] folderFolded[id] = 0;
        [id] id = id+1;
    }
    [state] state[17] = 0;
    [] return 1;
}
unverified proc folderReveal(id) uses [folderFolded,folderParent,state] {
    [] var left = 12;
    [id,left] while (id>0 && id<=12 && left) {
        [folderFolded,id] folderFolded[id] = 0;
        [folderParent,id] id = folderParent(id);
        [left] left = left-1;
    }
    [state] state[17] = 0;
    [] return 1;
}

// First build the path to each leaf, then emit each newly entered folder
// once. If a collapsed ancestor hides the selection, highlight its header.
// Rebuilding from the live tree handles reorders, undo and redo equally.
unverified proc folderRows() uses [folderList,folderTrail,folderFolded,folderExists,layerActive,layerCount,folderOf,folderParent,folderLast,folderContains] {
    [] var id = 1;
    [id] while (id<=12) {
        [folderFolded,id,folderExists] if (folderFolded[id] && !folderExists(id)) { [folderFolded,id] folderFolded[id] = 0; }
        [id] id = id+1;
    }
    [layerActive] var active = layerActive();
    [layerCount] var i = layerCount();
    [] var rows = 0;
    [] var chosen = 0;
    [i] while (i>0) {
        [i] i = i-1;
        [folderOf,i] id = folderOf(i);
        [] var n = 0;
        [id,n] while (id>0 && id<=12 && n<12) {
            [folderTrail,n,id] folderTrail[n] = id;
            [folderParent,id] id = folderParent(id);
            [n] n = n+1;
        }
        [] var hidden = 0;
        [n,hidden] while (n && !hidden) {
            [n] n = n-1;
            [folderTrail,n] id = folderTrail[n];
            [folderFolded,id] hidden = folderFolded[id];
            [folderLast,id,i,rows] if (folderLast(id)==i && rows<24) {
                [folderList,rows,id] folderList[rows] = -id;
                [hidden,folderContains,id,active] if (hidden && folderContains(id,active)) { [rows] chosen = rows; }
                [rows] rows = rows+1;
            }
        }
        [hidden,rows] if (!hidden && rows<24) {
            [folderList,rows,i] folderList[rows] = i;
            [i,active] if (i==active) { [rows] chosen = rows; }
            [rows] rows = rows+1;
        }
    }
    [folderList,rows] folderList[24] = rows;
    [folderList,chosen] folderList[25] = chosen;
    [rows] return rows;
}

unverified proc folderDisclosure(id) uses [folderExists,folderFolded,folderRows,state,folderList] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [folderFolded,id] folderFolded[id] = !folderFolded[id];
    // Keep the clicked header under the pointer, even if the user was
    // inspecting a different part of the tree from the selected leaf.
    [folderRows] folderRows();
    [state,folderList] state[18] = folderList[24];
    [folderList] folderList[26] = folderList[25];
    [] return 1;
}

// Keep the eye and lock columns aligned at every depth. After four
// levels switch to a depth label, reserving space for long Unicode names.
unverified proc folderIndent(x,cy,depth) uses [rect,label,uiValue] {
    [depth] if (depth>4) {
        [label,x,cy,uiValue,depth] label(x+76,cy-7,10,10136252,uiValue(depth,""));
        [rect,x,cy] rect(x+90,cy-6,1,12,7715308);
        [] return 22;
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
    [folderFolded,id] if (folderFolded[id]) {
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
