// A filter is a leaf in the same stack as paint. Its own raster is
// always empty. Parameters and the leaf count travel in stack snapshots.
// A selection becomes an independent byte mask at creation.
unverified proc adjustKind(index) uses [layerSlot,slotFilter] {
    [layerSlot,index] var p = layerSlot(index);
    [p,slotFilter] return p<0 ? 0 : slotFilter(p);
}
unverified proc adjustSet(p,kind,a,b,c) uses [putSlotFilter,putSlotFirst,putSlotSecond,putSlotThird] {
    [p,kind,putSlotFilter] putSlotFilter(p,kind);
    [p,a,putSlotFirst] putSlotFirst(p,a);
    [p,b,putSlotSecond] putSlotSecond(p,b);
    [p,c,putSlotThird] putSlotThird(p,c);
    [] return 1;
}

unverified proc adjustAdd(kind,a,b,c) uses [adjustAddMix] {
    [adjustAddMix,kind,a,b,c] return adjustAddMix(kind,a,b,c,100);
}
unverified proc adjustAddMix(kind,a,b,c,mix) uses [adjustValid,layerCount,paintUp,selection,opacityState,opacityBuild,layerInsert,memFree,adjustSet,stackInfo,opacityAdopt,markStack,editCommit,layerCapacity,putSlotOpacity] {
    [mix,adjustValid,kind,a,b,c,layerCount] if (mix<0 || mix>100 || !adjustValid(kind,a,b,c) || layerCount()<1) { [] return 0; }
    [paintUp] paintUp();
    [] var map = 0;
    [selection] if (selection[0]) {
        [opacityState,layerCapacity] if (opacityState[4]>=102*layerCapacity()) { [] return 0; }
        [opacityBuild] map = opacityBuild(2,0);
        [map] if (!map) { [] return 0; }
    }
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [memFree,map] memFree(map); [] return 0; }
    [adjustSet,p,kind,a,b,c] adjustSet(p,kind,a,b,c);
    [p,mix,putSlotOpacity] putSlotOpacity(p,mix);
    [stackInfo] stackInfo[8] = stackInfo[8]+1;
    [map] if (map) { [opacityAdopt,p,map] opacityAdopt(p,map,0); }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

unverified proc adjustUpdate(kind,a,b,c) uses [adjustUpdateMix,layerOpacity,layerActive] {
    [adjustUpdateMix,kind,a,b,c,layerOpacity,layerActive] return adjustUpdateMix(kind,a,b,c,layerOpacity(layerActive()));
}
unverified proc adjustUpdateMix(kind,a,b,c,mix) uses [adjustValid,layerSlot,layerActive,paintUp,editBegin,adjustSet,markStack,editCommit,slotFilter,slotFirst,slotSecond,slotThird,slotOpacity,putSlotOpacity] {
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,adjustValid,kind,a,b,c,mix,slotFilter,slotFirst,slotSecond,slotThird,slotOpacity] if (p<0 || mix<0 || mix>100 || !slotFilter(p) ||
        !adjustValid(kind,a,b,c) || (slotFilter(p)==kind && slotFirst(p)==a &&
        slotSecond(p)==b && slotThird(p)==c && slotOpacity(p)==mix)) { [] return 0; }
    [paintUp] paintUp();
    [editBegin] editBegin(-1);
    [p,mix,putSlotOpacity] putSlotOpacity(p,mix);
    [adjustSet,p,kind,a,b,c] adjustSet(p,kind,a,b,c);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
