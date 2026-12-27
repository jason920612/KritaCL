// A directory contains 2432 owned pointers. Null is transparent black.
// In the undo ring only, -1 records a changed tile whose old image was
// empty, and null means leave this tile alone. Payloads are 64×64 BGRA8,
// including zero padding at the bottom and right edges. Ownership moves
// between live, pending and undo directories. It is never shared.
//
// 0 live, 1 history, 2 after, 3 before (pinned raw writers), 4 task,
// 5 VM copy, 6 memcmp, 7 failure injection countdown, 8 staging scratch.
// 9 records the last rejected edit. No reachable history is pruned until
// all payloads for an edit have been acquired.
buffer tileState[10];
buffer tileSize[12];       // physical slot width*8192 + height
buffer tilePriorSize[100];  // may differ for an inactive slot after resize
buffer tileResident[12];   // 0 cold, 1 borrowed, 2 writable external alias
buffer tileHome[12];
buffer tileSaved[100];     // positive tile payloads per history entry

// Reserve stable virtual addresses for native row-major operations, not
// a dense before-image for every history slot. Private anonymous pages
// stay demand-zero until written. All window boundaries are page aligned.
unverified proc tileInit() uses [abiCall,symbol,load32,tileState,memAlloc,memFree] {
    [memAlloc] var dirs = memAlloc(15*19456);
    [dirs] if (!dirs) { [] return 0; }
    // Reserve 100 independent, page-aligned undo rows after the native windows.
    [abiCall,symbol] var base = abiCall(symbol("mmap"),0,16*37748736+100*65536,3,4098,-1,0,0);
    [base] if (base<=0) { [memFree,dirs] memFree(dirs); [] return 0; }
    [tileState,dirs] tileState[0] = dirs;
    [tileState,base] tileState[1] = base+16*37748736;
    [tileState,dirs] tileState[2] = dirs+12*19456;
    [tileState,dirs] tileState[3] = dirs+13*19456;
    [tileState,dirs] tileState[8] = dirs+14*19456;
    [tileState,load32,symbol] tileState[4] = load32(symbol("mach_task_self_"),0);
    [tileState,symbol] tileState[5] = symbol("mach_vm_copy");
    [tileState,symbol] tileState[6] = symbol("memcmp");
    [base] return base;
}

// Clone only between our own page-aligned, equally sized VM windows.
// On systems where copy-on-write is unavailable the fallback is exact.
unverified proc tileClone(dst,src) uses [tileState,abiCall,copyMem] {
    [abiCall,tileState,src,dst] if (abiCall(tileState[5],tileState[4],src,37748736,dst,0,0,0)) {
        [copyMem,dst,src] copyMem(dst,src,37748736);
    }
    [] return 1;
}

unverified proc tileFailAfter(n) uses [tileState] {
    [tileState,n] tileState[7] = n<0 ? 0 : n+1;
    [] return 1;
}
unverified proc tileAllocate() uses [tileState,memAlloc] {
    [tileState] if (tileState[7]) {
        [tileState] tileState[7] = tileState[7]-1;
        [tileState] if (!tileState[7]) { [] return 0; }
    }
    [memAlloc] return memAlloc(16384);
}

unverified proc tileFreePlane(dir) uses [load64,store64,swapRelease] {
    [] var i = 0;
    [i] while (i<19456) {
        [load64,dir,i] var ptr = load64(dir+i);
        [ptr] if (ptr>0) { [swapRelease,ptr] swapRelease(ptr); }
        [ptr] if (ptr) { [store64,dir,i] store64(dir+i,0); }
        [i] i = i+8;
    }
    [] return 1;
}
unverified proc tileTally(dir,n) uses [load64] {
    [] var total = 0;
    [n] while (n>0) {
        [n] n = n-1;
        [load64,dir,n] if (load64(dir+8*n)>0) { [total] total = total+1; }
    }
    [total] return total;
}
unverified proc tileCount() uses [tileTally,tileState] {
    [tileTally,tileState] return tileState[0] ? tileTally(tileState[0],29184) : 0;
}
unverified proc tileHistoryCount() uses [tileSaved] {
    [] var sum = 0;
    [] var i = 0;
    [i] while (i<100) {
        [sum,tileSaved,i] sum = sum+tileSaved[i];
        [i] i = i+1;
    }
    [sum] return sum;
}

// Gather one tile. Read only the valid part of each scanline, even on
// the final pixel of an unaligned image. A zero payload needs no block.
// Return -1 only on allocation failure.
unverified proc tileGather(src,w,h,t) uses [blankPlanes,tileState,abiCall,tileAllocate,copyMem] {
    [w] var cols = (w+63)/64;
    [t,cols] var x = t%cols*64;
    [t,cols] var y = t/cols*64;
    [h,y] if (y>=h) { [] return 0; }
    [w,x] var span = w-x<64 ? 4*(w-x) : 256;
    [h,y] var rows = h-y<64 ? h-y : 64;
    [src,y,w,x] src = src+4*(y*w+x);
    [] var j = 0;
    [j,rows,abiCall,tileState,src,w,blankPlanes,span] while (j<rows && !abiCall(tileState[6],src+4*w*j,blankPlanes[0],span,0,0,0,0)) {
        [j] j = j+1;
    }
    [j,rows] if (j==rows) { [] return 0; }
    [tileAllocate] var ptr = tileAllocate();
    [ptr] if (!ptr) { [] return -1; }
    [j,rows] while (j<rows) {
        [copyMem,ptr,j,src,w,span] copyMem(ptr+256*j,src+4*w*j,span);
        [j] j = j+1;
    }
    [ptr] return ptr;
}

unverified proc tileScatter(dst,ptr,w,h,t) uses [blankPlanes,copyMem] {
    [w] var cols = (w+63)/64;
    [t,cols] var x = t%cols*64;
    [t,cols] var y = t/cols*64;
    [w,x] var span = w-x<64 ? 4*(w-x) : 256;
    [h,y] var rows = h-y<64 ? h-y : 64;
    [dst,y,w,x] dst = dst+4*(y*w+x);
    [ptr] if (!ptr) { [blankPlanes] ptr = blankPlanes[0]; }
    [] var j = 0;
    [j,rows] while (j<rows) {
        [copyMem,dst,j,w,ptr,span] copyMem(dst+4*w*j,ptr+256*j,span);
        [j] j = j+1;
    }
    [] return 1;
}

// Only use an empty destination. The caller owns partially staged data
// as well as successful results and can drop either with tileFreePlane.
unverified proc tilePackPlane(dir,src,w,h) uses [validExtent,tileGather,store64] {
    [dir,src,w,h,validExtent] if (!dir || !src || !validExtent(w,h)) { [] return 0; }
    [w,h] var n = ((w+63)/64)*((h+63)/64);
    [] var t = 0;
    [t,n] while (t<n) {
        [tileGather,src,w,h,t] var ptr = tileGather(src,w,h,t);
        [ptr] if (ptr<0) { [] return 0; }
        [store64,dir,t,ptr] store64(dir+8*t,ptr);
        [t] t = t+1;
    }
    [] return 1;
}

unverified proc tileUnpack(p) uses [tileSize,tileHome,tileState,load64,tileScatter,tileClone,blankPlanes] {
    [tileHome,p] var dst = tileHome[p];
    [tileClone,dst,blankPlanes] tileClone(dst,blankPlanes[0]);
    [tileSize,p] var w = tileSize[p]/8192;
    [tileSize,p] var h = tileSize[p]%8192;
    [w,h] var n = ((w+63)/64)*((h+63)/64);
    [tileState,p] var cells = tileState[0]+19456*p;
    [] var t = 0;
    [t,n] while (t<n) {
        [load64,cells,t] var ptr = load64(cells+t*8);
        [ptr] if (ptr) { [tileScatter,dst,ptr,w,h,t] tileScatter(dst,ptr,w,h,t); }
        [t] t = t+1;
    }
    [dst] return dst;
}

unverified proc tileView(p) uses [planes,tileHome,tileResident,tileUnpack] {
    [p] if (p<0 || p>=12) { [] return 0; }
    [tileResident,p,planes,tileHome] if (!tileResident[p] && planes[p]==tileHome[p]) {
        [tileUnpack,p] tileUnpack(p);
        [tileResident,p] tileResident[p] = 1;
    }
    [planes,p] return planes[p];
}
// layerPointer exposes a long-lived, mutable pointer to legacy clients.
// A pinned view cannot be evicted until its document is replaced.
unverified proc tilePin(p) uses [tileView,tileResident,planes,tileHome] {
    [tileView,p] var ptr = tileView(p);
    [ptr,planes,p,tileHome] if (ptr && planes[p]==tileHome[p]) { [tileResident,p] tileResident[p] = 2; }
    [ptr] return ptr;
}
unverified proc tilePark(p) uses [tileResident,tileClone,tileHome,blankPlanes] {
    [tileResident,p] if (tileResident[p]!=1) { [] return 0; }
    [tileClone,tileHome,p,blankPlanes] tileClone(tileHome[p],blankPlanes[0]);
    [tileResident,p] tileResident[p] = 0;
    [] return 1;
}

// Swap ownership at a canvas boundary. This cannot fail or allocate.
unverified proc tileSwapPlane(p,dir,w,h) uses [tileState,tileSize,tileResident,tilePark,tileUnpack,load64,store64] {
    [tileState,p] var live = tileState[0]+19456*p;
    [] var i = 0;
    [i] while (i<19456) {
        [load64,dir,i] var ptr = load64(dir+i);
        [store64,dir,i,load64,live] store64(dir+i,load64(live+i));
        [store64,live,i,ptr] store64(live+i,ptr);
        [i] i = i+8;
    }
    [tileSize,p,w,h] tileSize[p] = w*8192+h;
    [tileResident,p] if (tileResident[p]==2) { [tileUnpack,p] tileUnpack(p); }
    else { [tilePark,p] tilePark(p); }
    [] return 1;
}

unverified proc tileSyncPin(p) uses [tileResident,tileState,tilePackPlane,planes,docWidth,docHeight,tileFreePlane,copyMem,abiCall,symbol,tileSize,load64,store64,swapState,swapMapped,memFree] {
    [tileResident,p] if (tileResident[p]!=2) { [] return 1; }
    [tileState] var scratch = tileState[8];
    [tilePackPlane,scratch,planes,p,docWidth,docHeight] if (!tilePackPlane(scratch,planes[p],docWidth(),docHeight())) {
        [tileFreePlane,scratch] tileFreePlane(scratch);
        [] return 0;
    }
    [tileState,p] var live = tileState[0]+19456*p;
    // Preserve the disk backing of unchanged blocks when resampling a
    // pinned native view. A rejected canvas edit must not promote an
    // entire plane just because a client keeps a mutable alias to it.
    [swapState] if (swapState[0]) {
        [] var at = 0;
        [at] while (at<19456) {
            [load64,live,at] var prior = load64(live+at);
            [load64,scratch,at] var fresh = load64(scratch+at);
            [fresh,swapMapped,swapState,prior,abiCall,tileState] if (fresh && swapMapped(swapState[0],prior) &&
                !abiCall(tileState[6],prior,fresh,16384,0,0,0,0)) {
                [memFree,fresh] memFree(fresh);
                [store64,scratch,at,prior] store64(scratch+at,prior);
                [store64,live,at] store64(live+at,0);
            }
            [at] at = at+8;
        }
    }
    [tileFreePlane,live] tileFreePlane(live);
    [copyMem,live,scratch] copyMem(live,scratch,19456);
    [abiCall,symbol,scratch] abiCall(symbol("memset"),scratch,0,19456,0,0,0,0);
    [tileSize,p,docWidth,docHeight] tileSize[p] = docWidth()*8192+docHeight();
    [] return 1;
}

// Physical slots outlive a merge or flatten. Reuse must preserve their
// original extent until undo reaches the older stack, even across a crop.
buffer tileReset[1];
unverified proc tileBegin(p) uses [tileClone,original,tileView,tileSize,docWidth,docHeight,tileReset,tileState] {
    [tileReset] tileReset[0] = 0;
    [tileState] tileState[9] = 0;
    [p] if (p<0) { [] return 1; }
    [tileSize,p] if (!tileSize[p]) { [tileSize,p,docWidth,docHeight] tileSize[p] = docWidth()*8192+docHeight(); }
    [tileClone,original,tileView,p] return tileClone(original[0],tileView(p));
}

// Prepare an entire transaction before the first ownership change.
// An ordinary stroke visits only its dirty tiles. The longer lifetime
// of a mutable alias requires collecting its actual pre-edit bytes.
unverified proc tilePrepare(p) uses [docWidth,docHeight,tileState,tileSize,editTiles,tileReset,tileResident,tileGather,planes,original,load64,store64,tileFreePlane,swapBeforeEdit] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [tileSize,p] var old = tileSize[p];
    [tileState,p] var live = tileState[0]+19456*p;
    [tileState] var incoming = tileState[2];
    [tileState] var prior = tileState[3];
    [tileResident,p] var pinned = tileResident[p]==2;
    [] var t = 0;
    [t] while (t<2432) {
        [t] var at = 8*t;
        [editTiles,t,tileReset,pinned,load64,live,at] if (editTiles[t] || (tileReset[0] && (pinned || load64(live+at)))) {
            [tileGather,planes,p,w,h,t] var after = tileGather(planes[p],w,h,t);
            [pinned,tileGather,original,old,t] var before = pinned ? tileGather(original[0],old/8192,old%8192,t) : 0;
            [store64,incoming,at,after] store64(incoming+at,after ? after : -1);
            [store64,prior,at,before] store64(prior+at,before);
            [after,before] if (after<0 || before<0) {
                [tileFreePlane,incoming] tileFreePlane(incoming);
                [tileFreePlane,prior] tileFreePlane(prior);
                [] return 0;
            }
        }
        [t] t = t+1;
    }
    [swapBeforeEdit,p] if (!swapBeforeEdit(p,0)) {
        [tileFreePlane,incoming] tileFreePlane(incoming);
        [tileFreePlane,prior] tileFreePlane(prior);
        [] return 0;
    }
    [] return 1;
}

unverified proc tileCommit(p,slot) uses [tileSaved,tileState,tileResident,tilePriorSize,tileSize,docWidth,docHeight,swapRelease,store64,load64] {
    [tileState,p] var live = tileState[0]+19456*p;
    [tileState,slot] var history = tileState[1]+65536*slot;
    [tileSaved,slot] tileSaved[slot] = 0;
    [tileState] var incoming = tileState[2];
    [tileState] var prior = tileState[3];
    [tilePriorSize,slot,tileSize,p] tilePriorSize[slot] = tileSize[p];
    [tileSize,p,docWidth,docHeight] tileSize[p] = docWidth()*8192+docHeight();
    [] var at = 0;
    [at] while (at<19456) {
        [load64,incoming,at] var after = load64(incoming+at);
        [after] if (after) {
            [load64,live,at] var before = load64(live+at);
            [tileResident,p] if (tileResident[p]==2) {
                [swapRelease,before] swapRelease(before);
                [load64,prior,at] before = load64(prior+at);
                [store64,prior,at] store64(prior+at,0);
            }
            [before] if (before) { [tileSaved,slot] tileSaved[slot] = tileSaved[slot]+1; }
            [store64,history,at,before] store64(history+at,before ? before : -1);
            [store64,live,at,after] store64(live+at,after>0 ? after : 0);
            [store64,incoming,at] store64(incoming+at,0);
        }
        [at] at = at+8;
    }
    [] return 1;
}

// Exchange saved blocks in-place. Hot views only need dirty rows.
// Disk validation and any promotion finish before this exchange.
unverified proc tileExchange(p,slot) uses [tileSaved,tileState,tileSize,tilePriorSize,tileResident,tileHome,tileScatter,tileUnpack,store64,load64] {
    [tileState,p] var live = tileState[0]+19456*p;
    [tileState,slot] var history = tileState[1]+65536*slot;
    [tileSaved,slot] tileSaved[slot] = 0;
    [tileSize,p] var old = tileSize[p];
    [tilePriorSize,slot] var size = tilePriorSize[slot];
    [tileSize,p,size] tileSize[p] = size;
    [tilePriorSize,slot,old] tilePriorSize[slot] = old;
    [] var at = 0;
    [at] while (at<19456) {
        [load64,history,at] var ptr = load64(history+at);
        [ptr] if (ptr) {
            [load64,live,at] var current = load64(live+at);
            [current] if (current) { [tileSaved,slot] tileSaved[slot] = tileSaved[slot]+1; }
            [store64,history,at,current] store64(history+at,current ? current : -1);
            [ptr] if (ptr<0) { [] ptr = 0; }
            [store64,live,at,ptr] store64(live+at,ptr);
            [tileResident,p,old,size] if (tileResident[p] && old==size) {
                [tileScatter,tileHome,p,ptr,size,at] tileScatter(tileHome[p],ptr,size/8192,size%8192,at/8);
            }
        }
        [at] at = at+8;
    }
    [tileResident,p,old,size] if (tileResident[p] && old!=size) { [tileUnpack,p] tileUnpack(p); }
    [] return 1;
}

// Retire owned blocks and replace the entire row with demand-zero pages.
// The fallback still clears the directory if VM copy is unavailable.
unverified proc tileEvictHistory(slot) uses [tileState,tileSaved,tileFreePlane,blankPlanes,abiCall,copyMem] {
    [tileState,slot] var row = tileState[1]+65536*slot;
    [tileSaved,slot] if (tileSaved[slot]) { [tileFreePlane,row] tileFreePlane(row); }
    [tileSaved,slot] tileSaved[slot] = 0;
    [abiCall,tileState,blankPlanes,row] if (abiCall(tileState[5],tileState[4],blankPlanes[0],65536,row,0,0,0)) {
        [copyMem,row,blankPlanes] copyMem(row,blankPlanes[0],65536);
    }
    [] return 1;
}

unverified proc tileRollback(p) uses [tileClone,planes,original,tileState,editStack,stackInfo,docTiles,editTiles,layerTile,opacityCollect] {
    [tileClone,planes,p,original] tileClone(planes[p],original[0]);
    [] var i = 0;
    [i] while (i<32234) { [stackInfo,editStack,i] stackInfo[i] = editStack[i]; [i] i = i+1; }
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [editTiles,i] if (editTiles[i]) { [layerTile,i] layerTile(i); }
        [i] i = i+1;
    }
    [opacityCollect] opacityCollect(0);
    [tileState] tileState[9] = 1;
    [] return 0;
}

// Stage all incoming directories before dropping any old document data.
// The decoder owns pixels. A zero source is reserved for New Canvas.
unverified proc tileDocument(count,pixels) uses [memAlloc,memFree,tilePackPlane,docWidth,docHeight,docBytes,tileState,tileSize,tileResident,tilePark,tileFreePlane,copyMem,blankPlanes,original,tileClone,swapStageDocument] {
    [memAlloc] var dirs = memAlloc(12*19456);
    [dirs] if (!dirs) { [] return 0; }
    [] var p = 0;
    [p,count,pixels,blankPlanes] while (p<count && pixels!=blankPlanes[0]) {
        [tilePackPlane,dirs,p,pixels,docBytes,docWidth,docHeight] if (!tilePackPlane(dirs+19456*p,pixels+p*docBytes(),docWidth(),docHeight())) {
            [p] while (p>=0) { [tileFreePlane,dirs,p] tileFreePlane(dirs+19456*p); [p] p = p-1; }
            [memFree,dirs] memFree(dirs);
            [] return 0;
        }
        [p] p = p+1;
    }
    [swapStageDocument,dirs] if (!swapStageDocument(dirs)) {
        [p] while (p>0) { [p] p = p-1; [tileFreePlane,dirs,p] tileFreePlane(dirs+19456*p); }
        [memFree,dirs] memFree(dirs);
        [] return 0;
    }
    [] p = 0;
    [p] while (p<12) {
        [tileFreePlane,tileState,p] tileFreePlane(tileState[0]+19456*p);
        [tileResident,p] tileResident[p] = 1;
        [tilePark,p] tilePark(p);
        [tileSize,p,count,docWidth,docHeight] tileSize[p] = p<count ? docWidth()*8192+docHeight() : 0;
        [p] p = p+1;
    }
    [copyMem,tileState,dirs] copyMem(tileState[0],dirs,12*19456);
    [memFree,dirs] memFree(dirs);
    [tileClone,original,blankPlanes] tileClone(original[0],blankPlanes[0]);
    [] return 1;
}

// Resolve a packed pixel without reconstructing a native plane. During
// an edit the drawing window has precedence, as do preview overrides.
unverified proc tilePixel(p,pos) uses [tileResident,planes,tileHome,load32,docWidth,docColumns,tileState,load64] {
    [tileResident,p,planes,tileHome] if (tileResident[p] || planes[p]!=tileHome[p]) {
        [load32,planes,p,pos] return load32(planes[p],pos);
    }
    [docWidth] var w = docWidth();
    [pos,w] var x = pos/4%w;
    [pos,w] var y = pos/4/w;
    [load64,tileState,p,x,y,docColumns] var block = load64(tileState[0]+19456*p+8*(y/64*docColumns()+x/64));
    [block,load32,x,y] return block ? load32(block,(y%64)*256+(x%64)*4) : 0;
}

unverified proc tileCoverage(link,map,pos) uses [tilePixel,load32] {
    [link,tilePixel,pos] var alpha = link ? tilePixel(link-1,pos)/16777216 : 255;
    [map,alpha,load32,pos] return map ? (alpha*(load32(map,pos/4)%256)+127)/255 : alpha;
}

// Native windows are cheap to keep until an edit, frame or load
// completes. The brush can reuse a single warm image across strokes.
unverified proc tileReleaseViews(keep) uses [tilePark] {
    [] var p = 0;
    [p] while (p<12) {
        [p,keep] if (p!=keep) { [tilePark,p] tilePark(p); }
        [p] p = p+1;
    }
    [] return 1;
}
