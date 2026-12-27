// The document header is shared by all slots. Physical keys remain stable
// while rows in the order column move. A mask links to a physical key + 1.
// Header: count, active row, deep source and three controls, paper,
// folder and filter counts, horizontal and vertical milli-ppi.
buffer stackInfo[11];
buffer editStack[11];

// [0] reserved slots, [1..2] records and tags, [3..4] edit snapshot,
// [5] preview records, [6] history extension, [7] allocation bytes,
// [8] injected reservation failure. Columns [9..22] are runtime only.
// Each 224-word record includes one order cell, layer attributes, a
// 97-word UTF-8 name (16), six group attributes (114), and group name
// (120). The group namespace is independent of the layer in that slot.
buffer stackBank[23];

unverified proc layerCapacity() uses [stackBank] { [stackBank] return stackBank[0]; }
unverified proc recordWord(i) uses [load64,stackBank] { [load64,stackBank,i] return load64(stackBank[1]+i*8); }
unverified proc putRecordWord(i,value) uses [store64,stackBank] { [store64,stackBank,i,value] return store64(stackBank[1]+i*8,value); }

// Zero is empty, one is mixed, two is opaque. Filling or erasing can
// conservatively leave a mixed tag on an empty tile.
unverified proc slotTag(p,tile) uses [load32,stackBank,tileCapacity] { [load32,stackBank,p,tile,tileCapacity] return load32(stackBank[2],(4*tileCapacity())*p+4*tile); }
unverified proc putSlotTag(p,tile,value) uses [store32,stackBank,tileCapacity] { [store32,stackBank,p,tile,value,tileCapacity] return store32(stackBank[2],(4*tileCapacity())*p+4*tile,value); }
unverified proc orderSlot(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p); }
unverified proc putOrderSlot(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p,value); }
unverified proc slotVisible(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+8); }
unverified proc putSlotVisible(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+8,value); }
unverified proc slotOpacity(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+16); }
unverified proc putSlotOpacity(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+16,value); }
unverified proc slotHold(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+24); }
unverified proc putSlotHold(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+24,value); }
unverified proc slotParent(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+32); }
unverified proc putSlotParent(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+32,value); }
unverified proc slotMap(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+40); }
unverified proc putSlotMap(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+40,value); }
unverified proc slotDisabled(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+48); }
unverified proc putSlotDisabled(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+48,value); }
unverified proc slotFilter(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+56); }
unverified proc putSlotFilter(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+56,value); }
unverified proc slotFirst(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+64); }
unverified proc putSlotFirst(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+64,value); }
unverified proc slotSecond(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+72); }
unverified proc putSlotSecond(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+72,value); }
unverified proc slotThird(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+80); }
unverified proc putSlotThird(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+80,value); }
unverified proc slotMode(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+88); }
unverified proc putSlotMode(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+88,value); }
unverified proc slotLock(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+96); }
unverified proc putSlotLock(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+96,value); }
unverified proc slotLink(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+104); }
unverified proc putSlotLink(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+104,value); }
unverified proc slotGroup(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[1]+1792*p+112); }
unverified proc putSlotGroup(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[1]+1792*p+112,value); }

// Per-slot native views, undo reachability and render scratch.
unverified proc planeAt(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[9]+8*p); }
unverified proc putPlaneAt(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[9]+8*p,value); }
unverified proc planeExtent(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[10]+8*p); }
unverified proc putPlaneExtent(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[10]+8*p,value); }
unverified proc planeHome(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[11]+8*p); }
unverified proc putPlaneHome(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[11]+8*p,value); }
unverified proc planeState(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[12]+8*p); }
unverified proc putPlaneState(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[12]+8*p,value); }
unverified proc planeEpoch(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[13]+8*p); }
unverified proc putPlaneEpoch(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[13]+8*p,value); }
unverified proc pooledMap(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[14]+8*p); }
unverified proc putPooledMap(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[14]+8*p,value); }
unverified proc maskKey(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[15]+8*p); }
unverified proc putMaskKey(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[15]+8*p,value); }
unverified proc maskEpoch(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[16]+8*p); }
unverified proc putMaskEpoch(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[16]+8*p,value); }
unverified proc rotationSlot(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[17]+8*p); }
unverified proc putRotationSlot(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[17]+8*p,value); }
unverified proc renderOp(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[18]+8*p); }
unverified proc putRenderOp(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[18]+8*p,value); }
unverified proc renderKeep(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[19]+8*p); }
unverified proc putRenderKeep(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[19]+8*p,value); }
unverified proc renderStop(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[20]+8*p); }
unverified proc putRenderStop(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[20]+8*p,value); }
unverified proc renderInk(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[21]+8*p); }
unverified proc putRenderInk(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[21]+8*p,value); }
unverified proc celStep(p) uses [load64,stackBank] { [load64,stackBank,p] return load64(stackBank[22]+8*p); }
unverified proc putCelStep(p,value) uses [store64,stackBank] { [store64,stackBank,p,value] return store64(stackBank[22]+8*p,value); }

// Each slot needs a 1792-byte record and 4 bytes per tile tag.
// The edit snapshot includes both. The preview saves only the record.
unverified proc stackSlotBytes() uses [tileCapacity] { [tileCapacity] return 1792+4*tileCapacity(); }
unverified proc undoRowBytes() uses [] { [] return 131072; }
unverified proc undoPageBytes() uses [] { [] return 65536; }
// Each slot has virtual room for the largest stride. For <= 2432 tiles
// touch just the original 64 KiB row and 32 KiB extension. A row retains
// the greater of the two tile counts across a resize or dormant slot reuse.
buffer historyStartTiles[1];
buffer historySpan[100];
unverified proc tileClass(n) uses [tileCapacity] { [n,tileCapacity] return n<=2432 ? 2432 : tileCapacity(); }
unverified proc undoHeader(slot) uses [tileClass,historySpan] { [tileClass,historySpan,slot] return 8*tileClass(historySpan[slot]); }
unverified proc undoTagOffset(slot) uses [undoHeader] { [undoHeader,slot] return undoHeader(slot)+128+12*1792; }
unverified proc pageCharge(slot) uses [historySpan,undoPageBytes] { [historySpan,slot,undoPageBytes] return historySpan[slot]<=2432 ? 32768 : undoPageBytes(); }
unverified proc editSpan(p) uses [planeExtent,docTiles] {
    [p,planeExtent] var size = p<0 ? 0 : planeExtent(p);
    [size] var tiles = ((size/8192+63)/64)*((size%8192+63)/64);
    [tiles,docTiles] return tiles>docTiles() ? tiles : docTiles();
}

// Reserve before an edit begins. A new bank and the additional native
// windows must both exist before the current bank is changed. Anonymous
// mappings reserve address space only. Existing window addresses never
// move, including raw aliases held across an insertion. Pages grow in
// multiples of twelve slots so existing history rows never need repacking.
unverified proc layerReserve(needed) uses [stackBank,layerResize] {
    [needed,stackBank] if (needed<=stackBank[0]) { [needed] return needed>0; }
    [stackBank] if (stackBank[8]) { [stackBank] stackBank[8] = 0; [] return 0; }
    // Leave the multiplication for native windows within signed i64.
    [needed] if (needed>68719476736) { [] return 0; }
    [] var n = 12;
    [n,needed] while (n<needed) { [n] n = n*2; }
    [n] if (n>68719476736) { [] return 0; }
    [layerResize,n] return layerResize(n);
}

// After a successful document replacement all undo and alias ownership
// has ended. Shrinking is optional. If reserving the smaller bank fails,
// the existing table remains usable with the newly installed tiles.
unverified proc layerCompact(needed) uses [stackBank,layerResize] {
    [stackBank] var n = stackBank[0];
    [n,needed] while (n>12 && n/2>=needed) { [n] n = n/2; }
    [n,stackBank,layerResize] return n==stackBank[0] || layerResize(n);
}

unverified proc layerResize(n) uses [stackBank,abiCall,symbol,copyMem,tileState,historyPresent,historyPages,planeHome,putPlaneAt,putPlaneHome,planeAt,putOrderSlot,undoPageBytes,stackSlotBytes,tileDirBytes,maxPlaneBytes,tileCapacity,pageCharge] {
    [stackBank] var old = stackBank[0];
    [n,undoPageBytes] var history = (n/12-1)*(100*undoPageBytes());
    [n,stackSlotBytes,tileDirBytes] var stride = (((2*stackSlotBytes()+1792)+5128+tileDirBytes())*n+16383)/16384*16384;
    [stride,history] var bytes = stride+history;
    [abiCall,symbol,bytes] var base = abiCall(symbol("mmap"),0,bytes,3,4098,-1,0,0);
    [base] if (base<=0) { [] return 0; }
    [abiCall,symbol,n,old,maxPlaneBytes] var windows = n<=old ? 0 : abiCall(symbol("mmap"),0,(n-old)*maxPlaneBytes(),3,4098,-1,0,0);
    [windows,n,old] if (n>old && windows<=0) {
        [abiCall,symbol,base,bytes] abiCall(symbol("munmap"),base,bytes,0,0,0,0,0);
        [] return 0;
    }
    [base,n,stackSlotBytes] var work = base+(2*stackSlotBytes()+1792)*n;
    [work,n] var dirs = work+5128*n;
    [base,stride] var extra = base+stride;
    [old] if (old) {
        [n,old] var kept = n<old ? n : old;
        [copyMem,dirs,tileState,kept,tileDirBytes] copyMem(dirs,tileState[0],tileDirBytes()*kept);
        // Only the five persistent columns travel with the windows.
        // Rendering scratch and mask accounting will be rebuilt.
        [] var i = 0;
        [i] while (i<5) {
            [copyMem,work,n,i,stackBank,kept] copyMem(work+8*n*i,stackBank[9+i],8*kept);
            [i] i = i+1;
        }
        [n,old] if (n>old) {
            [copyMem,base,stackBank,old] copyMem(base,stackBank[1],1792*old);
            [copyMem,base,n,stackBank,old,tileCapacity] copyMem(base+1792*n,stackBank[2],(4*tileCapacity())*old);
            [copyMem,work,n,stackBank,old] copyMem(work+40*n,stackBank[14],816*old);
            // Untouched pages in the new mapping stay demand-zero.
            [] i = 0;
            [i] while (i<100) {
                [] var page = 1;
                [historyPresent,i,page,historyPages] while (historyPresent[i] && page<historyPages[i]) {
                    [page,i,undoPageBytes] var offset = ((page-1)*100+i)*undoPageBytes();
                    [copyMem,extra,offset,stackBank,pageCharge,i] copyMem(extra+offset,stackBank[6]+offset,pageCharge(i));
                    [page] page = page+1;
                }
                [i] i = i+1;
            }
        } else {
            [n] i = n;
            [i,old] while (i<old) {
                [abiCall,symbol,planeHome,i,maxPlaneBytes] abiCall(symbol("munmap"),planeHome(i),maxPlaneBytes(),0,0,0,0,0);
                [i] i = i+1;
            }
        }
        [abiCall,symbol,stackBank] abiCall(symbol("munmap"),stackBank[1],stackBank[7],0,0,0,0,0);
    }
    [stackBank,n] stackBank[0] = n;
    [stackBank,base] stackBank[1] = base;
    [stackBank,base,n] stackBank[2] = base+1792*n;
    [stackBank,base,n,stackSlotBytes] stackBank[3] = base+stackSlotBytes()*n;
    [stackBank,base,n,stackSlotBytes] stackBank[4] = base+(stackSlotBytes()+1792)*n;
    [stackBank,base,n,stackSlotBytes] stackBank[5] = base+(2*stackSlotBytes())*n;
    [stackBank,extra] stackBank[6] = extra;
    [stackBank,bytes] stackBank[7] = bytes;
    [stackBank,work] stackBank[9] = work; // planeAt
    [stackBank,work,n] stackBank[10] = work+8*n; // planeExtent
    [stackBank,work,n] stackBank[11] = work+16*n; // planeHome
    [stackBank,work,n] stackBank[12] = work+24*n; // planeState
    [stackBank,work,n] stackBank[13] = work+32*n; // planeEpoch
    [stackBank,work,n] stackBank[14] = work+40*n; // pooledMap
    [stackBank,work,n] stackBank[15] = work+856*n; // maskKey
    [stackBank,work,n] stackBank[16] = work+2904*n; // maskEpoch
    [stackBank,work,n] stackBank[17] = work+4952*n; // rotationSlot
    [stackBank,work,n] stackBank[18] = work+4960*n; // renderOp
    [stackBank,work,n] stackBank[19] = work+5056*n; // renderKeep
    [stackBank,work,n] stackBank[20] = work+5064*n; // renderStop
    [stackBank,work,n] stackBank[21] = work+5080*n; // renderInk
    [stackBank,work,n] stackBank[22] = work+5096*n; // celStep
    [tileState,dirs] tileState[0] = dirs;
    [old] var p = old;
    [p,n] while (p<n) {
        [putPlaneAt,p,windows,old,maxPlaneBytes] putPlaneAt(p,windows+maxPlaneBytes()*(p-old));
        [putPlaneHome,p,planeAt] putPlaneHome(p,planeAt(p));
        [putOrderSlot,p] putOrderSlot(p,p);
        [p] p = p+1;
    }
    [] return 1;
}

unverified proc snapshotStack(restore) uses [stackInfo,editStack,copyMem,stackBank,stackSlotBytes] {
    [] var i = 0;
    [i] while (i<11) {
        [restore] if (restore) { [stackInfo,i,editStack] stackInfo[i] = editStack[i]; }
        else { [editStack,i,stackInfo] editStack[i] = stackInfo[i]; }
        [i] i = i+1;
    }
    [restore] if (restore) { [copyMem,stackBank,stackSlotBytes] copyMem(stackBank[1],stackBank[3],stackSlotBytes()*stackBank[0]); }
    else { [copyMem,stackBank,stackSlotBytes] copyMem(stackBank[3],stackBank[1],stackSlotBytes()*stackBank[0]); }
    [] return 1;
}
