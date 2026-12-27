// Leaves appear in bottom-to-top order. Each nonempty folder spans a
// contiguous range and points to its parent by an independent ID.
unverified proc folderCount() uses [stackInfo] { [stackInfo] return stackInfo[7]; }
unverified proc folderExists(id) uses [layerCapacity,recordWord] {
    [id,layerCapacity,recordWord] return id>0 && id<=layerCapacity() && recordWord(224*(id-1)+114);
}
unverified proc folderParent(id) uses [folderExists,recordWord] {
    [folderExists,id,recordWord] return folderExists(id) ? recordWord(224*(id-1)+115) : 0;
}
unverified proc folderOpacity(id) uses [folderExists,recordWord] {
    [folderExists,id,recordWord] return folderExists(id) ? recordWord(224*(id-1)+116) : 0;
}
unverified proc folderVisible(id) uses [folderExists,recordWord] {
    [folderExists,id,recordWord] return folderExists(id) ? recordWord(224*(id-1)+117) : 0;
}
unverified proc folderMode(id) uses [folderExists,recordWord] {
    [folderExists,id,recordWord] return folderExists(id) ? recordWord(224*(id-1)+118) : 0;
}
unverified proc folderMask(id) uses [folderExists,layerCount,layerId,recordWord] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [id,recordWord] var source = recordWord(224*(id-1)+119);
    [] var i = 0;
    [i,layerCount,source] while (source && i<layerCount()) {
        [layerId,i,source] if (layerId(i)==source) { [i] return i+1; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc folderOf(i) uses [layerSlot,slotParent] {
    [layerSlot,i] var p = layerSlot(i);
    [p,slotParent] return p<0 ? 0 : slotParent(p);
}
unverified proc folderDepth(id) uses [folderExists,folderParent,layerCapacity] {
    [] var depth = 0;
    [folderExists,id,depth,layerCapacity] while (folderExists(id) && depth<layerCapacity()) {
        [folderParent,id] id = folderParent(id);
        [depth] depth = depth+1;
    }
    [depth] return depth;
}
unverified proc folderContains(id,i) uses [folderOf,folderParent,layerCount] {
    [i,layerCount] if (i<0 || i>=layerCount()) { [] return 0; }
    [folderOf,i] var cur = folderOf(i);
    [cur,id] while (cur && cur!=id) { [folderParent,cur] cur = folderParent(cur); }
    [cur,id] return cur==id;
}
unverified proc folderFirst(id) uses [layerCount,folderContains] {
    [] var i = 0;
    [layerCount,i] while (i<layerCount()) {
        [folderContains,id,i] if (folderContains(id,i)) { [i] return i; }
        [i] i = i+1;
    }
    [] return -1;
}
unverified proc folderLast(id) uses [layerCount,folderContains] {
    [layerCount] var i = layerCount()-1;
    [i] while (i>=0) {
        [folderContains,id,i] if (folderContains(id,i)) { [i] return i; }
        [i] i = i-1;
    }
    [] return -1;
}
unverified proc folderReset() uses [stackInfo,layerCapacity,putSlotParent,copyMem,stackBank,blankPlanes] {
    [stackInfo] stackInfo[7] = 0;
    [] var i = 0;
    [i,layerCapacity] while (i<layerCapacity()) {
        [putSlotParent,i] putSlotParent(i,0);
        [copyMem,stackBank,i,blankPlanes] copyMem(stackBank[1]+1792*i+912,blankPlanes[0],832);
        [i] i = i+1;
    }
    [] return 1;
}

// Used only for a fully validated import or inside a single edit.
unverified proc folderConnect(i,id) uses [layerSlot,folderExists,putSlotParent] {
    [layerSlot,i] var p = layerSlot(i);
    [p,id,folderExists] if (p<0 || (id && !folderExists(id))) { [] return 0; }
    [p,id,putSlotParent] putSlotParent(p,id);
    [] return 1;
}
unverified proc folderInit(id,parent,pct,mode,visible,mask) uses [stackInfo,layerCount,layerSlot,folderExists,layerCapacity,putRecordWord,matteWord] {
    [id,parent,folderExists,pct,mode,visible,mask,layerCount,layerCapacity] if (id<1 || id>layerCapacity() || folderExists(id) ||
        (parent && !folderExists(parent)) || pct<0 || pct>100 || mode<0 || mode>11 ||
        visible<0 || visible>1 || mask<0 || mask>layerCount()) { [] return 0; }
    [id] var base = 224*(id-1)+114;
    [base,putRecordWord] putRecordWord(base,1);
    [putRecordWord,matteWord,id] putRecordWord(matteWord(-id),0);
    [base,parent,putRecordWord] putRecordWord(base+1,parent);
    [base,pct,putRecordWord] putRecordWord(base+2,pct);
    [base,visible,putRecordWord] putRecordWord(base+3,visible);
    [base,mode,putRecordWord] putRecordWord(base+4,mode);
    [base,layerSlot,mask,putRecordWord] putRecordWord(base+5,layerSlot(mask-1)+1);
    [id,putRecordWord] putRecordWord(224*(id-1)+120,0);
    [stackInfo] stackInfo[7] = stackInfo[7]+1;
    [] return 1;
}
unverified proc folderPrune(id) uses [folderParent,folderFirst,stackInfo,putRecordWord,matteWord] {
    [id,folderFirst] while (id && folderFirst(id)<0) {
        [folderParent,id] var parent = folderParent(id);
        [id,putRecordWord] putRecordWord(224*(id-1)+114,0);
        [putRecordWord,matteWord,id] putRecordWord(matteWord(-id),0);
        [stackInfo] stackInfo[7] = stackInfo[7]-1;
        [parent] id = parent;
    }
    [] return 1;
}
unverified proc folderCreate() uses [layerActive,layerSlot,folderOf,folderExists,folderInit,folderConnect,editBegin,markStack,editCommit,layerReserve,folderDepth,finishStroke] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [layerActive] var i = layerActive();
    [layerSlot,i] if (layerSlot(i)<0) { [] return 0; }
    [] var id = 1;
    [folderExists,id] while (folderExists(id)) { [id] id = id+1; }
    [id,layerReserve,folderDepth,folderOf,i] if (folderDepth(folderOf(i))>=128 || !layerReserve(id)) { [] return 0; }
    [editBegin] editBegin(-1);
    [folderInit,id,folderOf,i] folderInit(id,folderOf(i),100,0,1,0);
    [folderConnect,i,id] folderConnect(i,id);
    [markStack] markStack();
    [editCommit,id] return editCommit(1) ? id : 0;
}
unverified proc folderDissolve(id) uses [folderParent,folderExists,paintUp,editBegin,editCommit,stackInfo,markStack,layerCapacity,slotParent,putSlotParent,recordWord,putRecordWord,matteWord] {
    [paintUp] paintUp();
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [folderParent,id] var parent = folderParent(id);
    [editBegin] editBegin(-1);
    [] var k = 0;
    [k,layerCapacity] while (k<layerCapacity()) {
        [k,id,slotParent] if (slotParent(k)==id) { [k,parent,putSlotParent] putSlotParent(k,parent); }
        [k,id,recordWord] if (recordWord(224*k+115)==id) { [k,parent,putRecordWord] putRecordWord(224*k+115,parent); }
        [k] k = k+1;
    }
    [id,putRecordWord] putRecordWord(224*(id-1)+114,0);
    [putRecordWord,matteWord,id] putRecordWord(matteWord(-id),0);
    [stackInfo] stackInfo[7] = stackInfo[7]-1;
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc folderToggle(id) uses [paintUp,folderExists,editBegin,markStack,editCommit,putRecordWord,recordWord] {
    [paintUp] paintUp();
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [editBegin] editBegin(-1);
    [id] var ref = 224*(id-1)+117;
    [ref,putRecordWord,recordWord] putRecordWord(ref,!recordWord(ref));
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc folderBindMask(id,index) uses [paintUp,folderExists,folderContains,layerSlot,editBegin,markStack,editCommit,slotFilter,recordWord,putRecordWord,cloneLayerKind] {
    [paintUp] paintUp();
    [layerSlot,index] var p = layerSlot(index);
    [folderExists,id,p,index,folderContains] if (!folderExists(id) || (index!= -1 && p<0) || folderContains(id,index)) { [] return 0; }
    [id] var ref = 224*(id-1)+119;
    [ref,p,slotFilter,recordWord,cloneLayerKind] if ((p>=0 && (cloneLayerKind(p) || slotFilter(p))) || recordWord(ref)==p+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [ref,p,putRecordWord] putRecordWord(ref,p+1);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// Exchange two adjacent spans [lo,mid) and [mid,hi). The selected paint
// slot stays active, even if it was inside a folder which moved as a unit.
unverified proc folderSwap(lo,mid,hi) uses [stackInfo,putRotationSlot,orderSlot,putOrderSlot,rotationSlot] {
    [lo] var i = lo;
    [i,hi] while (i<hi) {
        [i,mid,lo,hi] var dest = i<mid ? i+hi-mid : i-mid+lo;
        [dest,i,putRotationSlot,orderSlot] putRotationSlot(dest,orderSlot(i));
        [i] i = i+1;
    }
    [lo] i = lo;
    [i,hi] while (i<hi) {
        [i,putOrderSlot,rotationSlot] putOrderSlot(i,rotationSlot(i));
        [i] i = i+1;
    }
    [stackInfo] var active = stackInfo[1];
    [active,lo,hi] if (active>=lo && active<hi) {
        [stackInfo,active,mid,lo,hi] stackInfo[1] = active<mid ? active+hi-mid : active-mid+lo;
    }
    [] return 1;
}
// If a neighbor belongs to a child group, skip its complete subtree.
// id zero denotes the individual active leaf.
unverified proc folderShift(id,delta) uses [paintUp,layerActive,folderFirst,folderLast,folderOf,folderParent,layerCount,folderContains,editBegin,folderSwap,markStack,editCommit] {
    [paintUp] paintUp();
    [delta] if (delta!=1 && delta!= -1) { [] return 0; }
    [id,folderFirst,layerActive] var lo = id ? folderFirst(id) : layerActive();
    [id,folderLast,lo] var hi = id ? folderLast(id) : lo;
    [lo,hi] if (lo<0 || hi<lo) { [] return 0; }
    [id,folderParent,folderOf,lo] var parent = id ? folderParent(id) : folderOf(lo);
    [delta,hi,lo] var adj = delta>0 ? hi+1 : lo-1;
    [adj,layerCount,folderContains,parent] if (adj<0 || adj>=layerCount() || !folderContains(parent,adj)) { [] return 0; }
    [folderOf,adj] var neighbor = folderOf(adj);
    [neighbor,parent] if (neighbor!=parent) {
        [folderParent,neighbor,parent] while (folderParent(neighbor)!=parent) {
            [folderParent,neighbor] neighbor = folderParent(neighbor);
        }
        [delta,folderLast,folderFirst,neighbor] adj = delta>0 ? folderLast(neighbor) : folderFirst(neighbor);
    }
    [editBegin] editBegin(-1);
    [delta] if (delta>0) { [folderSwap,lo,hi,adj] folderSwap(lo,hi+1,adj+1); }
    else { [folderSwap,adj,lo,hi] folderSwap(adj,lo,hi+1); }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// Joining a different subtree puts the leaf at its closest boundary.
// Moving out past one or more ancestors places it above the old branch.
unverified proc folderJoin(id) uses [paintUp,layerActive,folderOf,folderExists,folderMask,folderParent,folderContains,folderLast,folderFirst,editBegin,folderSwap,folderConnect,folderPrune,markStack,editCommit] {
    [paintUp] paintUp();
    [layerActive] var from = layerActive();
    [folderOf,from] var prior = folderOf(from);
    [prior,id,folderExists] if (prior==id || (id && !folderExists(id))) { [] return 0; }
    [id] var cur = id;
    [cur] while (cur) {
        [folderMask,cur,from] if (folderMask(cur)==from+1) { [] return 0; }
        [folderParent,cur] cur = folderParent(cur);
    }
    [from] var dest = from;
    [folderContains,id,from] if (folderContains(id,from)) {
        [prior] cur = prior;
        [folderParent,cur,id] while (folderParent(cur)!=id) {
            [folderParent,cur] cur = folderParent(cur);
        }
        [folderLast,cur] dest = folderLast(cur);
    } else {
        [folderFirst,id] var first = folderFirst(id);
        [first] if (first<0) { [] return 0; }
        [from,first,folderLast,id] dest = from<first ? first-1 : folderLast(id)+1;
    }
    [editBegin] editBegin(-1);
    [dest,from] if (dest>from) { [folderSwap,from,dest] folderSwap(from,from+1,dest+1); }
    [dest,from] if (dest<from) { [folderSwap,dest,from] folderSwap(dest,from,from+1); }
    [folderConnect,dest,id] folderConnect(dest,id);
    [folderPrune,prior] folderPrune(prior);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc folderExit() uses [folderOf,layerActive,folderParent,folderJoin] {
    [folderOf,layerActive] var id = folderOf(layerActive());
    [id,folderParent,folderJoin] return id && folderJoin(folderParent(id));
}
