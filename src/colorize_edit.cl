// A colorize mask belongs to its paint layer and always comes before
// every subsequent filter, transform or transparency operation.
unverified proc tintEditable(owner) uses [layerSlot,layerActive,slotFilter,matteTint,matteList,matteCount,matteTintFits,docWidth,docHeight,generatedKind] {
    [owner,layerSlot,layerActive,slotFilter,generatedKind] if (owner<0 || generatedKind(owner) || owner!=layerSlot(layerActive()) || slotFilter(owner)) { [] return 0; }
    [matteTint,matteList,owner,matteCount,matteTintFits,docWidth,docHeight] return matteTint(matteList(owner)) || (matteCount(owner)<256 && matteTintFits(docWidth(),docHeight(),1));
}
unverified proc tintBeginEdit(owner) uses [finishStroke,swapVerifyLayers,tintEditable,matteTint,matteList,layerRead,layerActive,tintOpen,docWidth,docHeight,matteTintHints,load64,revision,tintSetWhite] {
    [finishStroke,swapVerifyLayers,tintEditable,owner] if (!finishStroke() || !swapVerifyLayers() || !tintEditable(owner)) { [] return 0; }
    [matteTint,matteList,owner] var row = matteTint(matteList(owner));
    [layerRead,layerActive] var src = layerRead(layerActive());
    [tintOpen,src,docWidth,docHeight,row,matteTintHints,load64,revision] var draft = tintOpen(src,docWidth(),docHeight(),row ? matteTintHints(row) : 0,
        row ? load64(row+136) : 96,row ? load64(row+144) : 2,revision[0]);
    [draft,row] if (draft && row) { [tintSetWhite,draft,load64,row] tintSetWhite(draft,load64(row+152)); }
    [draft] return draft;
}
// Assemble the remaining masks before taking ownership of any draft data.
// Existing layers can still carry a legacy single transparency plane.
unverified proc tintPrepare(owner,draft) uses [matteTint,matteList,matteCount,matteMake,matteInherit,matteDiscard,matteTitle,ns,tr,opacityBuild,matteFill,load64,memFree,matteRow,store64,tintWhite] {
    [matteTint,matteList,owner] var old = matteTint(matteList(owner));
    [matteCount,owner,old] var n = matteCount(owner)+(old ? 0 : 1);
    [matteMake,n] var list = matteMake(n,0);
    [list] if (!list) { [] return 0; }
    [] var i = 1;
    [i,n] while (i<n) {
        [matteInherit,list,i,owner,old] if (!matteInherit(list,i,owner,old ? i : i-1)) {
            [matteDiscard,list] matteDiscard(list);
            [] return 0;
        }
        [i] i = i+1;
    }
    [old,matteTitle,owner,ns,tr] var name = old ? matteTitle(owner,0) : ns(tr("上色遮罩","Colorize Mask"));
    [opacityBuild] var map = opacityBuild(0,0);
    [matteFill,list,name,old,load64,map] if (!matteFill(list,0,name,old ? load64(old+8) : 1,map)) {
        [map] if (map) { [memFree,map] memFree(map); }
        [matteDiscard,list] matteDiscard(list);
        [] return 0;
    }
    [matteRow,list] var row = matteRow(list,0);
    [store64,row] store64(row+128,3);
    [store64,row,load64,draft] store64(row+136,load64(draft+24));
    [store64,row,load64,draft] store64(row+144,load64(draft+32));
    [store64,row,tintWhite,draft] store64(row+152,tintWhite(draft));
    [list] return list;
}
unverified proc tintCommit(owner,draft) uses [load64,finishStroke,revision,tintEditable,docWidth,docHeight,tileView,matteTint,matteList,tintWhite,abiCall,symbol,matteTintHints,docBytes,matteTintBase,tintDrop,tintPrepare,matteTintAdopt,matteRow,matteDiscard,store64,opacityExit,editBegin,matteInstall,markStack,editCommit] {
    [draft,load64,finishStroke,revision,tintEditable,owner,docWidth,docHeight,tileView] if (!draft || load64(draft+72) || !load64(draft+56) || !finishStroke() ||
        revision[0]!=load64(draft+88) || !tintEditable(owner) || docWidth()!=load64(draft+8) ||
        docHeight()!=load64(draft+16) || tileView(owner)!=load64(draft)) { [] return 0; }
    [matteTint,matteList,owner] var old = matteTint(matteList(owner));
    [load64,draft] var hints = load64(draft+40);
    [load64,draft] var base = load64(draft+48);
    [old,load64,draft,tintWhite,abiCall,symbol,hints,matteTintHints,docBytes,base,matteTintBase] if (old && load64(old+136)==load64(draft+24) && load64(old+144)==load64(draft+32) &&
        load64(old+152)==tintWhite(draft) &&
        !abiCall(symbol("memcmp"),hints,matteTintHints(old),docBytes(),0,0,0,0) &&
        !abiCall(symbol("memcmp"),base,matteTintBase(old),docBytes(),0,0,0,0)) {
        [tintDrop,draft] return tintDrop(draft);
    }
    [tintPrepare,owner,draft] var list = tintPrepare(owner,draft);
    [list] if (!list) { [] return 0; }
    [matteTintAdopt,matteRow,list,hints,base] if (!matteTintAdopt(matteRow(list,0),hints,base)) { [matteDiscard,list] matteDiscard(list); [] return 0; }
    [store64,draft] store64(draft+40,0);
    [store64,draft] store64(draft+48,0);
    [tintDrop,draft] tintDrop(draft);
    [opacityExit] opacityExit();
    [editBegin] editBegin(-1);
    [matteInstall,owner,list] matteInstall(owner,list);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
// Recompute against edited ink without resampling any saved output.
unverified proc tintRebuild(owner) uses [matteTint,matteList,tintBeginEdit,tintUpdate,revision,floodQueue,tintCommit,tintDrop] {
    [matteTint,matteList,owner] if (!matteTint(matteList(owner))) { [] return 0; }
    [tintBeginEdit,owner] var draft = tintBeginEdit(owner);
    [draft] if (!draft) { [] return 0; }
    [tintUpdate,draft,revision,floodQueue,tintCommit,owner] if (tintUpdate(draft,revision[0],floodQueue[0]) && tintCommit(owner,draft)) { [] return 1; }
    [tintDrop,draft] tintDrop(draft);
    [] return 0;
}
// Keep an editable disabled copy of the hints on the original layer.
// The color plane sits under transparent ink. White-paper line art needs
// a Multiply layer on top. Both changes form one undoable transaction.
unverified proc tintConvert(owner) uses [finishStroke,swapVerifyLayers,tintEditable,matteTint,matteList,load64,matteRevise,opacityExit,layerActive,layerInsert,matteDiscard,matteInstall,planeAt,copyMem,matteTintBase,docBytes,docTiles,putSlotTag,flattenedTag,putSlotMode,putOrderSlot,stackInfo,installLayerName,ns,tr,markStack,editCommit] {
    [finishStroke,swapVerifyLayers,tintEditable,owner] if (!finishStroke() || !swapVerifyLayers() || !tintEditable(owner)) { [] return 0; }
    [matteTint,matteList,owner] var row = matteTint(matteList(owner));
    [row] if (!row) { [] return 0; }
    [load64,row] var changed = load64(row+8);
    [changed,matteRevise,owner] var list = changed ? matteRevise(owner,0,4,0) : 0;
    [changed,list] if (changed && !list) { [] return 0; }
    [opacityExit] opacityExit();
    [layerActive] var index = layerActive();
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [matteDiscard,list] matteDiscard(list); [] return 0; }
    [list] if (list) { [matteInstall,owner,list] matteInstall(owner,list); }
    [planeAt,p] var dst = planeAt(p);
    [copyMem,dst,matteTintBase,row,docBytes] copyMem(dst,matteTintBase(row),docBytes());
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [putSlotTag,p,t,flattenedTag,dst] putSlotTag(p,t,flattenedTag(dst,t));
    }
    [load64,row] if (load64(row+152)) { [putSlotMode,p] putSlotMode(p,1); }
    else {
        [putOrderSlot,index,p] putOrderSlot(index,p);
        [putOrderSlot,index,owner] putOrderSlot(index+1,owner);
        [stackInfo,index] stackInfo[1] = index;
    }
    [installLayerName,layerActive,ns,tr] installLayerName(layerActive(),ns(tr("底色","Base colors")));
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
