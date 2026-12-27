// The 12 paint slots are leaves in bottom-to-top order. Each folder owns
// a nonempty, contiguous span of leaves. Parent links and masks use stable
// IDs, never row indices. Every field is in the ordinary undo snapshot.
// 1219 count, 1220..1231 parent by physical slot, 1232..1303 folder
// records (used, parent, opacity, visible, blend, mask source slot + 1).
// 1304..2467 contains a length and 96 UTF-8 bytes per folder.
unverified proc folderCount() uses [stackInfo] { [stackInfo] return stackInfo[1219]; }
unverified proc folderExists(id) uses [stackInfo] {
    [id,stackInfo] return id>0 && id<=12 && stackInfo[1232+6*(id-1)];
}
unverified proc folderParent(id) uses [stackInfo,folderExists] {
    [folderExists,id,stackInfo] return folderExists(id) ? stackInfo[1233+6*(id-1)] : 0;
}
unverified proc folderOpacity(id) uses [stackInfo,folderExists] {
    [folderExists,id,stackInfo] return folderExists(id) ? stackInfo[1234+6*(id-1)] : 0;
}
unverified proc folderVisible(id) uses [stackInfo,folderExists] {
    [folderExists,id,stackInfo] return folderExists(id) ? stackInfo[1235+6*(id-1)] : 0;
}
unverified proc folderMode(id) uses [stackInfo,folderExists] {
    [folderExists,id,stackInfo] return folderExists(id) ? stackInfo[1236+6*(id-1)] : 0;
}
unverified proc folderMask(id) uses [stackInfo,folderExists,layerCount,layerId] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [stackInfo,id] var source = stackInfo[1237+6*(id-1)];
    [] var i = 0;
    [i,layerCount,source] while (source && i<layerCount()) {
        [layerId,i,source] if (layerId(i)==source) { [i] return i+1; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc folderOf(i) uses [stackInfo,layerSlot] {
    [layerSlot,i] var p = layerSlot(i);
    [p,stackInfo] return p<0 ? 0 : stackInfo[1220+p];
}
unverified proc folderDepth(id) uses [folderExists,folderParent] {
    [] var depth = 0;
    [folderExists,id,depth] while (folderExists(id) && depth<12) {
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
unverified proc folderReset() uses [stackInfo] {
    [] var i = 1219;
    [i] while (i<2468) { [stackInfo,i] stackInfo[i] = 0; [i] i = i+1; }
    [] return 1;
}

// Used only for a fully validated import or inside a single edit.
unverified proc folderConnect(i,id) uses [layerSlot,folderExists,stackInfo] {
    [layerSlot,i] var p = layerSlot(i);
    [p,id,folderExists] if (p<0 || (id && !folderExists(id))) { [] return 0; }
    [stackInfo,p,id] stackInfo[1220+p] = id;
    [] return 1;
}
unverified proc folderInit(id,parent,pct,mode,visible,mask) uses [stackInfo,layerCount,layerSlot,folderExists] {
    [id,parent,folderExists,pct,mode,visible,mask,layerCount] if (id<1 || id>12 || folderExists(id) ||
        (parent && !folderExists(parent)) || pct<0 || pct>100 || mode<0 || mode>11 ||
        visible<0 || visible>1 || mask<0 || mask>layerCount()) { [] return 0; }
    [id] var base = 1232+6*(id-1);
    [stackInfo,base] stackInfo[base] = 1;
    [stackInfo,base,parent] stackInfo[base+1] = parent;
    [stackInfo,base,pct] stackInfo[base+2] = pct;
    [stackInfo,base,visible] stackInfo[base+3] = visible;
    [stackInfo,base,mode] stackInfo[base+4] = mode;
    [stackInfo,base,layerSlot,mask] stackInfo[base+5] = layerSlot(mask-1)+1;
    [stackInfo,id] stackInfo[1304+97*(id-1)] = 0;
    [stackInfo] stackInfo[1219] = stackInfo[1219]+1;
    [] return 1;
}
unverified proc folderPrune(id) uses [folderParent,folderFirst,stackInfo] {
    [id,folderFirst] while (id && folderFirst(id)<0) {
        [folderParent,id] var parent = folderParent(id);
        [stackInfo,id] stackInfo[1232+6*(id-1)] = 0;
        [stackInfo] stackInfo[1219] = stackInfo[1219]-1;
        [parent] id = parent;
    }
    [] return 1;
}
unverified proc folderCreate() uses [paintUp,layerActive,layerSlot,folderOf,folderExists,folderInit,folderConnect,editBegin,markStack,editCommit] {
    [paintUp] paintUp();
    [layerActive] var i = layerActive();
    [layerSlot,i] if (layerSlot(i)<0) { [] return 0; }
    [] var id = 1;
    [folderExists,id] while (folderExists(id)) { [id] id = id+1; }
    [id] if (id>12) { [] return 0; }
    [editBegin] editBegin(-1);
    [folderInit,id,folderOf,i] folderInit(id,folderOf(i),100,0,1,0);
    [folderConnect,i,id] folderConnect(i,id);
    [markStack] markStack();
    [editCommit,id] return editCommit(1) ? id : 0;
}
unverified proc folderDissolve(id) uses [folderParent,folderExists,paintUp,editBegin,editCommit,stackInfo,markStack] {
    [paintUp] paintUp();
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [folderParent,id] var parent = folderParent(id);
    [editBegin] editBegin(-1);
    [] var k = 0;
    [k] while (k<12) {
        [stackInfo,k,id] if (stackInfo[1220+k]==id) { [stackInfo,k,parent] stackInfo[1220+k] = parent; }
        [stackInfo,k,id] if (stackInfo[1233+6*k]==id) { [stackInfo,k,parent] stackInfo[1233+6*k] = parent; }
        [k] k = k+1;
    }
    [stackInfo,id] stackInfo[1232+6*(id-1)] = 0;
    [stackInfo] stackInfo[1219] = stackInfo[1219]-1;
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc folderToggle(id) uses [paintUp,folderExists,editBegin,stackInfo,markStack,editCommit] {
    [paintUp] paintUp();
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [editBegin] editBegin(-1);
    [id] var ref = 1235+6*(id-1);
    [stackInfo,ref] stackInfo[ref] = !stackInfo[ref];
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
unverified proc folderBindMask(id,index) uses [paintUp,folderExists,folderContains,layerSlot,stackInfo,editBegin,markStack,editCommit] {
    [paintUp] paintUp();
    [layerSlot,index] var p = layerSlot(index);
    [folderExists,id,p,index,folderContains] if (!folderExists(id) || (index!= -1 && p<0) || folderContains(id,index)) { [] return 0; }
    [id] var ref = 1237+6*(id-1);
    [stackInfo,ref,p] if ((p>=0 && stackInfo[2492+p]) || stackInfo[ref]==p+1) { [] return 0; }
    [editBegin] editBegin(-1);
    [stackInfo,ref,p] stackInfo[ref] = p+1;
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

// Exchange two adjacent spans [lo,mid) and [mid,hi). The selected paint
// slot stays active, even if it was inside a folder which moved as a unit.
buffer folderRot[12];
unverified proc folderSwap(lo,mid,hi) uses [stackInfo,folderRot] {
    [lo] var i = lo;
    [i,hi] while (i<hi) {
        [i,mid,lo,hi] var dest = i<mid ? i+hi-mid : i-mid+lo;
        [folderRot,dest,stackInfo,i] folderRot[dest] = stackInfo[2+i];
        [i] i = i+1;
    }
    [lo] i = lo;
    [i,hi] while (i<hi) {
        [stackInfo,folderRot,i] stackInfo[2+i] = folderRot[i];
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
