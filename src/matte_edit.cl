// Names are UTF-8 in document snapshots. Validate the full NSString
// before copying, including an embedded NUL in an imported name.
unverified proc matteRename(row,name) uses [msg1,classOf,msg,abiCall,symbol,store64,copyMem] {
    [name,msg1,classOf] if (!name || !msg1(name,"isKindOfClass:",classOf("NSString"))) { [] return 0; }
    [msg1,name] var n = msg1(name,"lengthOfBytesUsingEncoding:",4);
    [n] if (n<1 || n>96) { [] return 0; }
    [msg,name] var s = msg(name,"UTF8String");
    [s,abiCall,symbol,n] if (!s || abiCall(symbol("strlen"),s,0,0,0,0,0,0)!=n) { [] return 0; }
    [store64,row,n] store64(row+16,n);
    [copyMem,row,s,n] copyMem(row+24,s,n+1);
    [] return 1;
}
unverified proc matteTitle(owner,i) uses [matteCount,matteList,ns,tr,msg1,classOf,matteRow] {
    [i,matteCount,owner] if (i<0 || i>=matteCount(owner)) { [] return 0; }
    [matteList,owner] var list = matteList(owner);
    [list] if (!list) { [ns,tr] return ns(tr("透明度遮罩","Transparency Mask")); }
    [msg1,classOf,matteRow,list,i] return msg1(classOf("NSString"),"stringWithUTF8String:",matteRow(list,i)+24);
}
unverified proc matteFill(list,i,name,enabled,plane) uses [load64,matteRow,matteRename,matteBind,store64] {
    [list,i,load64,plane,enabled] if (!list || i<0 || i>=load64(list) || !plane || enabled<0 || enabled>1) { [] return 0; }
    [matteRow,list,i] var row = matteRow(list,i);
    [load64,row,matteRename,name,matteBind,plane] if (load64(row) || !matteRename(row,name) || !matteBind(row,plane)) { [] return 0; }
    [store64,row,enabled] store64(row+8,enabled);
    [] return 1;
}
unverified proc matteValid(owner) uses [layerCount,folderExists,orderSlot] {
    [owner] if (owner== -1000000) { [layerCount] return layerCount()>0; }
    [owner] if (owner<0) { [folderExists,owner] return folderExists(-owner); }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [orderSlot,i,owner] if (orderSlot(i)==owner) { [] return 1; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc matteCopy(ptr) uses [docBytes,memAlloc,copyMem] {
    [ptr] if (!ptr) { [] return 0; }
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var copy = memAlloc(n+4);
    [copy] if (copy) { [copyMem,copy,ptr,n] copyMem(copy,ptr,n); }
    [copy] return copy;
}
unverified proc matteInherit(list,i,owner,j) uses [matteList,matteShare,matteRow,matteCopy,slotMap,matteFill,matteTitle,slotDisabled,memFree] {
    [matteList,owner] var old = matteList(owner);
    [old] if (old) { [matteShare,matteRow,list,i,old,j] return matteShare(matteRow(list,i),matteRow(old,j)); }
    // A legacy single map is owned by the original history pool. Give
    // it an independent reference on first promotion to a named list.
    [matteCopy,slotMap,owner] var copy = matteCopy(slotMap(owner));
    [copy] if (!copy) { [] return 0; }
    [matteFill,list,i,matteTitle,owner,j,slotDisabled,copy] if (matteFill(list,i,matteTitle(owner,j),!slotDisabled(owner),copy)) { [] return 1; }
    [memFree,copy] memFree(copy);
    [] return 0;
}
unverified proc matteSelect(owner,i) uses [matteCopy,mattePixels,applyMask] {
    [matteCopy,mattePixels,owner,i] var ptr = matteCopy(mattePixels(owner,i));
    [ptr] if (!ptr) { [] return 0; }
    [applyMask,ptr] return applyMask(ptr,0);
}
// Insertion goes above the selected row. Other rows keep their references.
unverified proc matteRevise(owner,i,op,name) uses [matteCount,matteMake,opacityBuild,ns,tr,matteFill,memFree,matteInherit,matteRow,matteRename,store64,load64,matteDiscard,matteShare,matteSpatialValid] {
    [matteCount,owner] var n = matteCount(owner);
    [op,i] if (op<=2 && i<0) { [n] i = n-1; }
    [op,i,n] var active = op<=2 || op==5 || op==6 ? i+1 : op==7 ? i-1 : op==8 && i==n-1 ? i-1 : i;
    [n,op] var size = n+(op<=2 || op==5 ? 1 : op==8 ? -1 : 0);
    [matteMake,size,active] var list = matteMake(size,active);
    [list] if (!list) { [] return 0; }
    [] var j = 0;
    [] var ok = 1;
    [ok,j,size] while (ok && j<size) {
        [op,j,active] if (op<=2 && j==active) {
            [opacityBuild,op] var ptr = opacityBuild(op,0);
            [name] if (!name) { [ns,owner,tr] name = ns(owner== -1000000 ? tr("選區","Selection") : tr("透明度遮罩","Transparency Mask")); }
            [matteFill,list,j,name,ptr] ok = matteFill(list,j,name,1,ptr);
            [ok,ptr] if (!ok && ptr) { [memFree,ptr] memFree(ptr); }
        } else {
            [j] var src = j;
            [op,j,active] if ((op<=2 || op==5) && j>=active) { [j] src = j-1; }
            [op,j,i] if (op==8 && j>=i) { [j] src = j+1; }
            [op] if (op==6 || op==7) { [j,active,i] src = j==active ? i : j==i ? active : j; }
            [j,op,active] if (op==5 && j==active) { [matteShare,matteRow,list,j,i] ok = matteShare(matteRow(list,j),matteRow(list,i)); }
            else { [matteInherit,list,j,owner,src] ok = matteInherit(list,j,owner,src); }
        }
        [j] j = j+1;
    }
    [matteRow,list,active] var row = matteRow(list,active);
    [ok,op,name] if (ok && (op==3 || (op==5 && name))) { [matteRename,row,name] ok = matteRename(row,name); }
    [ok,op] if (ok && op==4) { [store64,row,load64] store64(row+8,!load64(row+8)); }
    [ok,matteSpatialValid,list] if (!ok || !matteSpatialValid(list)) { [matteDiscard,list] matteDiscard(list); [] return 0; }
    [list] return list;
}

unverified proc matteEditOwner() uses [opacityEditing,opacityState] {
    [opacityEditing] if (!opacityEditing()) { [] return -1000001; }
    [opacityState] return opacityState[0]<0 ? opacityState[0] : opacityState[0]-1;
}
unverified proc matteAction(owner,i,op,name) uses [finishStroke,matteValid,matteCount,selection,matteSelect,matteEnabled,layerSlot,layerActive,folderContains,msg1,matteTitle,matteActive,matteRevise,opacityExit,editBegin,matteInstall,markStack,editCommit,opacityState,matteFits,docWidth,docHeight,matteEffectKind] {
    [finishStroke,matteValid,owner,op] if (!finishStroke() || !matteValid(owner) || op<0 || op>11) { [] return 0; }
    [matteCount,owner] var n = matteCount(owner);
    [i,n,op] if (i>=n || i< -1 || (op>2 && i<0)) { [] return 0; }
    [owner,op] if (owner== -1000000 && (op<2 || op==4 || op==10)) { [] return 0; }
    [op,selection,i,n] if ((op==2 && !selection[0]) || (op==6 && i+1>=n) || (op==7 && !i)) { [] return 0; }
    [op,matteFits,docWidth,docHeight] if ((op<=2 || op==5) && !matteFits(docWidth(),docHeight(),1)) { [] return 0; }
    [op,matteEffectKind,owner,i] if ((op==9 || op==10) && matteEffectKind(owner,i)>=2) { [] return 0; }
    [op] if (op==9) { [matteSelect,owner,i] return matteSelect(owner,i); }
    [op,matteEnabled,owner,i,layerSlot,layerActive,folderContains] if (op==10 && (!matteEnabled(owner,i) ||
        (owner>=0 ? layerSlot(layerActive())!=owner : !folderContains(-owner,layerActive())))) { [] return 0; }
    [op,name,msg1,matteTitle,owner,i] if (op==3 && name && msg1(matteTitle(owner,i),"isEqualToString:",name)) { [] return 1; }
    [op,i,matteActive,owner] if (op<10 || i!=matteActive(owner)) {
        [op,n] var remove = op==8 && n==1;
        [remove,matteRevise,owner,i,op,name] var list = remove ? 0 : matteRevise(owner,i,op,name);
        [remove,list] if (!remove && !list) { [] return 0; }
        [opacityExit] opacityExit();
        [editBegin] editBegin(-1);
        [matteInstall,owner,list] matteInstall(owner,list);
        [owner,op] var redraw = owner!= -1000000 && op!=3 && op<10;
        [redraw] if (redraw) { [markStack] markStack(); }
        [editCommit,redraw] editCommit(redraw);
    } else { [opacityExit] opacityExit(); }
    [op] if (op==10) { [opacityState,owner] opacityState[0] = owner<0 ? owner : owner+1; }
    [] return 1;
}

// Replace one plane. A failed edit leaves the caller's bytes untouched.
unverified proc matteWithPlane(owner,ptr) uses [matteActive,matteRevise,matteBind,matteRow,matteDiscard] {
    [matteActive,owner] var active = matteActive(owner);
    [matteRevise,owner,active] var list = matteRevise(owner,active,11,0);
    [list] if (!list) { [] return 0; }
    [matteBind,matteRow,list,active,ptr] if (!matteBind(matteRow(list,active),ptr)) {
        [matteDiscard,list] matteDiscard(list);
        [] return 0;
    }
    [list] return list;
}
unverified proc matteDown(p,owner) uses [opacityExpand,matteCopy,mattePixels,matteActive,matteWithPlane,memFree,editBegin,editPlane,copyMem,original,opacityState,docBytes,matteState,matteList,matteAttach] {
    [opacityExpand,p] if (!opacityExpand(p)) { [] return 0; }
    [matteCopy,mattePixels,owner,matteActive] var ptr = matteCopy(mattePixels(owner,matteActive(owner)));
    [ptr] if (!ptr) { [] return 0; }
    [matteWithPlane,owner,ptr] var list = matteWithPlane(owner,ptr);
    [list] if (!list) { [memFree,ptr] memFree(ptr); [] return 0; }
    [editBegin] editBegin(-1);
    [editPlane,p] editPlane[0] = p;
    [copyMem,original,opacityState,docBytes] copyMem(original[0],opacityState[2],docBytes());
    [matteState,owner] matteState[1] = owner;
    [matteState,list] matteState[2] = list;
    [matteState,matteList,owner] matteState[3] = matteList(owner);
    [opacityState,ptr] opacityState[1] = ptr;
    [opacityState,ptr] opacityState[3] = ptr;
    [matteAttach,owner,list] return matteAttach(owner,list);
}
unverified proc matteUp(changed) uses [matteState,matteAt,load64,opacityState,editPlane,abiCall,symbol,docBytes,matteAttach,matteDiscard,matteInstall,editCommit,mattePivot,markStack,matteRepaint] {
    [matteState] var owner = matteState[1];
    [matteState] var list = matteState[2];
    [matteState] var prior = matteState[3];
    [matteAt,prior,load64] var old = matteAt(prior,load64(prior+8));
    [opacityState] var ptr = opacityState[1];
    [matteState] matteState[1] = 0;
    [matteState] matteState[2] = 0;
    [matteState] matteState[3] = 0;
    [editPlane] editPlane[0] = -1;
    [opacityState] opacityState[1] = 0;
    [changed,abiCall,symbol,old,ptr,docBytes] if (!changed || !abiCall(symbol("memcmp"),old,ptr,docBytes()/4,0,0,0,0)) {
        [matteAttach,owner,prior] matteAttach(owner,prior);
        [matteDiscard,list] matteDiscard(list);
        [opacityState,old] opacityState[3] = old;
        [] return 0;
    }
    [matteInstall,owner,list] matteInstall(owner,list);
    // A mask below a transform can affect distant tiles. Rebuild their
    // composites after the stroke and include them in undo and redo.
    [mattePivot,list,load64] if (mattePivot(list)>load64(list+8)+1) {
        [matteRepaint] if (!matteRepaint(1)) { [markStack] markStack(); }
        [editCommit] return editCommit(1);
    }
    [editCommit] return editCommit(0);
}
unverified proc matteCommand(owner,id) uses [selection,matteActive,opacityEditing,opacityExit,matteAction,matteSelect,matteCount,opacityBake,opacityExpand,layerSlot,layerActive,opacityState,matteEnabled,mattePixels,opacityBuild,abiCall,symbol,docBytes,memFree,matteWithPlane,editBegin,matteInstall,markStack,editCommit,matteHasEffects,matteList,matteEffectKind] {
    [id,selection] if (id<3 || (id==9 && !selection[0])) { [] return 0; }
    [matteActive,owner] var i = matteActive(owner);
    [matteEffectKind,owner,i,id] if (matteEffectKind(owner,i)>=2 && id!=4 && id!=8) { [] return 0; }
    [id] if (id==3) {
        [opacityEditing] if (opacityEditing()) { [opacityExit] return opacityExit(); }
        [matteAction,owner,i] return matteAction(owner,i,10,0);
    }
    [id] if (id==4 || id==8) { [matteAction,owner,i,id] return matteAction(owner,i,id,0); }
    [id] if (id==6) { [matteSelect,owner,i] return matteSelect(owner,i); }
    [id] if (id==7) { [owner,matteCount,opacityBake,matteHasEffects,matteList] return owner>=0 && matteCount(owner)==1 && !matteHasEffects(matteList(owner)) && opacityBake(owner); }
    [id] if (id==12) {
        [opacityEditing,opacityExpand,layerSlot,layerActive] if (!opacityEditing() || !opacityExpand(layerSlot(layerActive()))) { [] return 0; }
        [opacityState] opacityState[5] = !opacityState[5];
        [] return 1;
    }
    [id,matteEnabled,owner,i] if (id>=10 && !matteEnabled(owner,i)) { [] return 0; }
    [mattePixels,owner,i] var old = mattePixels(owner,i);
    [opacityBuild,id,old] var ptr = opacityBuild(id,old);
    [ptr] if (!ptr) { [] return 0; }
    [abiCall,symbol,old,ptr,docBytes] if (!abiCall(symbol("memcmp"),old,ptr,docBytes()/4,0,0,0,0)) { [memFree,ptr] memFree(ptr); [] return 0; }
    [matteWithPlane,owner,ptr] var list = matteWithPlane(owner,ptr);
    [list] if (!list) { [memFree,ptr] memFree(ptr); [] return 0; }
    [editBegin] editBegin(-1);
    [matteInstall,owner,list] matteInstall(owner,list);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}


// A filter spec stores its kind, three parameters, four reserved words,
// blend mode, strength and trailing zero. Owner must be a paint layer.
unverified proc matteEffectValid(spec) uses [load64,adjustValid,matteProjectValid] {
    [spec,load64] if (!spec || load64(spec+88)) { [] return 0; }
    [load64,spec] if (load64(spec)==3) {
        [] var k = 32;
        [k] while (k<96) {
            [load64,spec,k] if (load64(spec+k)) { [] return 0; }
            [k] k = k+8;
        }
        [load64,spec] return load64(spec+8)>=1 && load64(spec+8)<=255 && load64(spec+16)>=0 &&
            load64(spec+16)<=32 && (load64(spec+24)==0 || load64(spec+24)==1);
    }
    [load64,spec] if (load64(spec)==2) {
        [matteProjectValid,spec,load64] return matteProjectValid(spec+8) && (load64(spec+72)==0 || load64(spec+72)==1) && !load64(spec+80);
    }
    [load64,spec] if (load64(spec)==1) {
        [adjustValid,load64,spec] return adjustValid(load64(spec+8),load64(spec+16),load64(spec+24),load64(spec+32)) &&
            !load64(spec+40) && !load64(spec+48) && !load64(spec+56) && !load64(spec+64) &&
            load64(spec+72)>=0 && load64(spec+72)<=11 && load64(spec+80)>=0 && load64(spec+80)<=100;
    }
    [] return 0;
}

unverified proc matteEffectCommit(owner,i,spec,name,create) uses [finishStroke,matteValid,slotFilter,matteEffectValid,matteList,matteCount,load64,matteRow,matteFits,docWidth,docHeight,matteRevise,selection,copyMem,opacityExit,editBegin,matteInstall,markStack,editCommit,matteSpatialValid,matteDiscard,abiCall,symbol] {
    [finishStroke,matteValid,owner,slotFilter,matteEffectValid,spec,load64] if (!finishStroke() || !matteValid(owner) || owner<0 || slotFilter(owner) ||
        !matteEffectValid(spec) || load64(spec)==3) { [] return 0; }
    [matteList,owner] var old = matteList(owner);
    [matteCount,owner] var n = matteCount(owner);
    [i,n,create,old,load64,matteRow,spec] if (i< -1 || i>=n || (!create && (i<0 || !old || load64(matteRow(old,i)+128)!=load64(spec)))) { [] return 0; }
    [create,n,matteFits,docWidth,docHeight] if (create && (n==256 || !matteFits(docWidth(),docHeight(),1))) { [] return 0; }
    [create,abiCall,symbol,matteRow,old,i,spec] if (!create && !abiCall(symbol("memcmp"),matteRow(old,i)+128,spec,96,0,0,0,0)) { [] return 1; }
    [matteRevise,owner,i,create,selection,load64,spec,name] var list = matteRevise(owner,i,create ? (selection[0] && load64(spec)==1 ? 2 : 0) : 11,name);
    [list] if (!list) { [] return 0; }
    [copyMem,matteRow,list,load64,spec] copyMem(matteRow(list,load64(list+8))+128,spec,96);
    [matteSpatialValid,list] if (!matteSpatialValid(list)) { [matteDiscard,list] matteDiscard(list); [] return 0; }
    [opacityExit] opacityExit();
    [editBegin] editBegin(-1);
    [matteInstall,owner,list] matteInstall(owner,list);
    [markStack] markStack();
    [editCommit] editCommit(1);
    [] return 1;
}
