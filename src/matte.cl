// Rows are stored bottom first. A physical layer and a folder sharing
// the same record have independent lists. The selection library belongs
// to record zero, even when that physical layer is no longer in use.
// Lists are immutable after publication. Each row holds a reference to
// a plane, so reordering or duplicating a mask never copies its pixels.
// List: count, current index, history epoch, next tracked list,
// then a lazily derived projection index and trigonometric coefficients.
// Row: 128 bytes of mask metadata, then 96 bytes of effect parameters.
// Plane owner: padded bytes, list references, history epoch, optional
// BGRA hints and generated base. Lists share immutable planes as a unit.
buffer matteState[5]; // pool head, owner being painted, pending edit, prior list, pool count

unverified proc matteWord(owner) uses [] {
    [owner] return owner== -1000000 ? 218 : owner<0 ? 224*(-owner-1)+217 : owner*224+15;
}
unverified proc matteList(owner) uses [stackBank,layerCapacity,recordWord,matteWord] {
    [stackBank,owner,layerCapacity] if (!stackBank[1] || (owner!= -1000000 && (owner< -layerCapacity() || owner>=layerCapacity()))) { [] return 0; }
    [recordWord,matteWord,owner] return recordWord(matteWord(owner));
}
unverified proc matteCount(owner) uses [matteList,load64,layerCapacity,slotMap] {
    [matteList,owner] var list = matteList(owner);
    [list] if (list) { [load64,list] return load64(list); }
    [owner,layerCapacity,slotMap] return owner>=0 && owner<layerCapacity() && slotMap(owner)!=0;
}
unverified proc matteActive(owner) uses [matteList,load64] {
    [matteList,owner] var list = matteList(owner);
    [list,load64] return list ? load64(list+8) : 0;
}
unverified proc matteRow(list,i) uses [] {
    [list,i] return list+64+i*224;
}
unverified proc matteAt(list,i) uses [load64,matteRow] {
    [load64,matteRow,list,i] return load64(load64(matteRow(list,i)));
}
unverified proc mattePixels(owner,i) uses [matteCount,matteList,matteAt,slotMap] {
    [i,matteCount,owner] if (i<0 || i>=matteCount(owner)) { [] return 0; }
    [matteList,owner] var list = matteList(owner);
    [list,matteAt,i,slotMap,owner] return list ? matteAt(list,i) : slotMap(owner);
}
unverified proc matteEnabled(owner,i) uses [matteCount,matteList,load64,matteRow,slotDisabled] {
    [i,matteCount,owner] if (i<0 || i>=matteCount(owner)) { [] return 0; }
    [matteList,owner] var list = matteList(owner);
    [list,load64,matteRow,i,slotDisabled,owner] return list ? load64(matteRow(list,i)+8) : !slotDisabled(owner);
}
// One byte of coverage per pixel and at least the original KCM1 header
// for each plane. Shared planes have separate entries when saved.
// Check this lower bound before edits. The writer still checks all data.
unverified proc matteCapacity(w,h,extra,tints) uses [matteCount,layerCount,orderSlot,layerCapacity,folderExists,projectFileLimit,matteTint,matteList] {
    [extra,matteCount] var n = extra+matteCount(-1000000);
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [matteTint,matteList,orderSlot,i] if (matteTint(matteList(orderSlot(i)))) { [tints] tints = tints+1; }
        [n,matteCount,orderSlot,i] n = n+matteCount(orderSlot(i));
        [i] i = i+1;
    }
    [] i = 1;
    [i,layerCapacity] while (i<=layerCapacity()) {
        [folderExists,i] if (folderExists(i)) { [n,matteCount,i] n = n+matteCount(-i); }
        [i] i = i+1;
    }
    [tints,w,h] var planes = tints*(8*w*h+40);
    [planes,projectFileLimit,n,tints,w,h] return planes<=projectFileLimit()-67108864 && n<=(projectFileLimit()-planes-116*tints)/(28+w*h);
}
unverified proc matteFits(w,h,extra) uses [matteCapacity] {
    [matteCapacity,w,h,extra] return matteCapacity(w,h,extra,0);
}
unverified proc matteTintFits(w,h,extra) uses [matteCapacity] {
    [matteCapacity,w,h,extra] return matteCapacity(w,h,extra,1);
}
unverified proc matteTint(list) uses [load64,matteRow] {
    [list,load64,matteRow] return list && load64(matteRow(list,0)+128)==3 ? matteRow(list,0) : 0;
}
unverified proc matteTintOn(list) uses [matteTint,load64] {
    [matteTint,list] var row = matteTint(list);
    [row,load64] return row && load64(row+8) ? row : 0;
}
unverified proc matteTintHints(row) uses [load64] {
    [load64,row] return load64(load64(row)+24);
}
unverified proc matteTintBase(row) uses [load64] {
    [load64,row] return load64(load64(row)+32);
}
unverified proc matteTintAdopt(row,hints,base) uses [load64,store64] {
    [row,hints,base] if (!row || !hints || !base || hints==base) { [] return 0; }
    [load64,row] var ref = load64(row);
    [ref,load64] if (!ref || load64(ref+8)!=1 || load64(ref+24) || load64(ref+32)) { [] return 0; }
    [store64,ref,hints] store64(ref+24,hints);
    [store64,ref,base] store64(ref+32,base);
    [] return 1;
}
unverified proc matteAdvanced() uses [matteList,layerCount,orderSlot,layerCapacity,folderExists] {
    [matteList] if (matteList(-1000000)) { [] return 1; }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [matteList,orderSlot,i] if (matteList(orderSlot(i))) { [] return 1; }
        [i] i = i+1;
    }
    [] i = 1;
    [i,layerCapacity] while (i<=layerCapacity()) {
        [folderExists,i,matteList] if (folderExists(i) && matteList(-i)) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc matteMake(n,active) uses [memAlloc,store64] {
    [n,active] if (n<1 || n>256 || active<0 || active>=n) { [] return 0; }
    [memAlloc,n] var list = memAlloc(64+224*n);
    [list] if (list) {
        [store64,list,n] store64(list,n);
        [store64,list,active] store64(list+8,active);
    }
    [list] return list;
}
unverified proc matteDropRef(ref) uses [load64,opacityState,memFree,store64] {
    [ref] if (!ref) { [] return 0; }
    [load64,ref] var n = load64(ref+8)-1;
    [n] if (n) {
        [store64,ref,n] store64(ref+8,n);
    } else {
        [load64,ref] var ptr = load64(ref);
        [opacityState,ptr] if (opacityState[3]==ptr) { [opacityState] opacityState[3] = 0; }
        [memFree,ptr] memFree(ptr);
        [load64,ref] if (load64(ref+24)) { [memFree,load64,ref] memFree(load64(ref+24)); [memFree,load64,ref] memFree(load64(ref+32)); }
        [memFree,ref] memFree(ref);
    }
    [] return 1;
}
unverified proc matteDiscard(list) uses [load64,matteDropRef,matteRow,memFree] {
    [list] if (!list) { [] return 0; }
    [load64,list] var i = load64(list);
    [i] while (i>0) {
        [i] i = i-1;
        [matteDropRef,load64,matteRow,list,i] matteDropRef(load64(matteRow(list,i)));
    }
    [memFree,list] memFree(list);
    [] return 1;
}
unverified proc matteBind(row,plane) uses [memAlloc,matteDropRef,load64,store64] {
    [memAlloc] var ref = memAlloc(40);
    [ref] if (!ref) { [] return 0; }
    [store64,ref,plane] store64(ref,plane);
    [store64,ref] store64(ref+8,1);
    [matteDropRef,load64,row] matteDropRef(load64(row));
    [store64,row,ref] store64(row,ref);
    [] return 1;
}
unverified proc matteShare(row,source) uses [copyMem,load64,store64] {
    [copyMem,row,source] copyMem(row,source,224);
    [load64,row] var ref = load64(row);
    [store64,ref,load64] store64(ref+8,load64(ref+8)+1);
    [] return 1;
}
unverified proc matteAttach(owner,list) uses [putRecordWord,matteWord,load64,putSlotMap,matteAt,putSlotDisabled,matteRow] {
    [putRecordWord,matteWord,owner,list] putRecordWord(matteWord(owner),list);
    [owner] if (owner>=0) {
        [list,load64] var i = list ? load64(list+8) : 0;
        [putSlotMap,owner,list,matteAt,i] putSlotMap(owner,list ? matteAt(list,i) : 0);
        [putSlotDisabled,owner,list,load64,matteRow,i] putSlotDisabled(owner,list ? !load64(matteRow(list,i)+8) : 0);
    }
    [] return 1;
}
unverified proc matteInstall(owner,list) uses [matteState,matteAttach,store64] {
    [list] if (list) {
        [store64,list,matteState] store64(list+24,matteState[0]);
        [matteState,list] matteState[0] = list;
        [matteState] matteState[4] = matteState[4]+1;
    }
    [matteAttach,owner,list] return matteAttach(owner,list);
}

// Epochs match historyWindow. Each distinct list and plane is charged
// only on first encounter, with the current document visited first.
unverified proc matteCost(list,size) uses [load64,historyEpoch,matteRow,store64] {
    [list,load64,historyEpoch] if (!list || load64(list+16)==historyEpoch[0]) { [] return 0; }
    [store64,list,historyEpoch] store64(list+16,historyEpoch[0]);
    [load64,list] var i = load64(list);
    [i] var cost = 64+i*224;
    [i] while (i) {
        [i] i = i-1;
        [load64,matteRow,list,i] var ref = load64(matteRow(list,i));
        [load64,ref,historyEpoch] if (load64(ref+16)!=historyEpoch[0]) {
            [cost,size] cost = cost+size+40;
            [load64,ref] if (load64(ref+24)) { [cost,size] cost = cost+size*8; }
            [store64,ref,historyEpoch] store64(ref+16,historyEpoch[0]);
        }
    }
    [cost] return cost;
}
unverified proc matteSweep(reset) uses [matteState,load64,historyEpoch,matteDiscard,store64] {
    [matteState] var list = matteState[0];
    [matteState] matteState[0] = 0;
    [] var n = 0;
    [list] while (list) {
        [load64,list] var link = load64(list+24);
        [reset,load64,list,historyEpoch] if (!reset && load64(list+16)==historyEpoch[0]) {
            [store64,list,matteState] store64(list+24,matteState[0]);
            [matteState,list] matteState[0] = list;
            [n] n = n+1;
        } else { [matteDiscard,list] matteDiscard(list); }
        [link] list = link;
    }
    [matteState,n] matteState[4] = n;
    [reset] if (reset) { [matteState] matteState[1] = 0; }
    [] return 1;
}

// A negative map is a stack of masks. A positive map keeps the original
// single-mask path and its full-speed tile renderer. On RGBA8, rounding
// after every mask matters even when the blend mode is normal.
unverified proc matteColor(pixel,list,index) uses [matteRange,load64] {
    [matteRange,pixel,list,index,load64] return matteRange(pixel,list,index,0,load64(list));
}
unverified proc matteRange(pixel,list,index,i,count) uses [load64,matteRow,load32,matteAt,adjustPixel,brushMix,colorizePreviewPixel,matteTintBase] {
    // The underpainting contributes even when the source tile is blank.
    [i,count,load64,matteRow,list] if (!i && count && load64(matteRow(list,0)+128)==3) {
        [matteRow,list] var row = matteRow(list,0);
        [load64,row] if (load64(row+8)) {
            [colorizePreviewPixel,pixel,load32,matteTintBase,row,index,load64] pixel = colorizePreviewPixel(pixel,load32(matteTintBase(row),4*index),load64(row+152));
        }
        [] i = 1;
    }
    [pixel,i,count] while (pixel && i<count) {
        [load64,matteRow,list,i] if (load64(matteRow(list,i)+8)) {
            [load32,matteAt,list,i,index] var weight = load32(matteAt(list,i),index)%256;
            [matteRow,list,i] var spec = matteRow(list,i)+128;
            [load64,spec] if (load64(spec)==1) {
                [adjustPixel,spec,pixel,weight,load64] pixel = adjustPixel(-spec,pixel,weight*load64(spec+80),25500);
            } else {
                [weight] if (weight<255) { [weight,brushMix,pixel] pixel = weight ? brushMix(0,pixel,weight) : 0; }
            }
        }
        [i] i = i+1;
    }
    [pixel] return pixel;
}
unverified proc matteScale(value,list,index) uses [load64,matteRow,load32,matteAt] {
    [] var i = 0;
    [load64,list] var count = load64(list);
    [value,i,count] while (value && i<count) {
        [load64,matteRow,list,i] if (load64(matteRow(list,i)+8)) {
            [value,load32,matteAt,list,i,index] value = (value*(load32(matteAt(list,i),index)%256)+127)/255;
        }
        [i] i = i+1;
    }
    [value] return value;
}

// A group mask can be edited while a hidden child is selected. Only
// the target's own path to the root determines whether ink is allowed.
unverified proc matteCanPaint(p) uses [opacityState,opacityEditing,folderContribution,folderVisible,folderOpacity,folderParent] {
    [opacityState,opacityEditing] if (opacityState[0]>=0 || !opacityEditing()) { [folderContribution,p] return folderContribution(p,-1); }
    [opacityState] var id = -opacityState[0];
    [id] while (id) {
        [folderVisible,id,folderOpacity] if (!folderVisible(id) || !folderOpacity(id)) { [] return 0; }
        [folderParent,id] id = folderParent(id);
    }
    [] return 1;
}
// Transform each distinct plane once, even if a stack has many copies.
// The destination may already own a reference (free transform preview).
unverified proc matteReused(src,dst,i) uses [load64,matteRow,matteDropRef,matteShare,copyMem] {
    [load64,matteRow,src,i] var ref = load64(matteRow(src,i));
    [] var j = 0;
    [j,i] while (j<i) {
        [load64,matteRow,src,j,ref] if (load64(matteRow(src,j))==ref) {
            [matteRow,dst,i] var row = matteRow(dst,i);
            [matteDropRef,load64,row] matteDropRef(load64(row));
            [matteShare,row,matteRow,dst,j] matteShare(row,matteRow(dst,j));
            [copyMem,row,matteRow,src,i] copyMem(row+8,matteRow(src,i)+8,216);
            [] return 1;
        }
        [j] j = j+1;
    }
    [] return 0;
}


unverified proc matteHasEffects(list) uses [load64,matteRow] {
    [list] if (!list) { [] return 0; }
    [load64,list] var i = load64(list);
    [i] while (i) {
        [i] i = i-1;
        [load64,matteRow,list,i] if (load64(matteRow(list,i)+128)) { [] return 1; }
    }
    [] return 0;
}

unverified proc matteSpatialValid(list) uses [load64,matteRow] {
    [] var n = 0;
    [load64,list] var i = load64(list);
    [i] while (i) {
        [i] i = i-1;
        [matteRow,list,i] var row = matteRow(list,i);
        [i,load64,row] if (i && load64(row+128)==3) { [] return 0; }
        [load64,row] if (load64(row+128)==2 && load64(row+8)) { [n] n = n+1; }
    }
    [n] return n<=1;
}


unverified proc matteEffectKind(owner,i) uses [matteList,load64,matteRow] {
    [matteList,owner] var list = matteList(owner);
    [list,i,load64,matteRow] return list && i>=0 && i<load64(list) ? load64(matteRow(list,i)+128) : 0;
}
