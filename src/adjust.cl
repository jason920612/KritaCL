// A filter is a leaf in the same stack as paint. Its own raster is
// always empty. Parameters and the leaf count travel in stack snapshots.
// A selection becomes an independent byte mask at creation.
unverified proc adjustKind(index) uses [layerSlot,stackInfo] {
    [layerSlot,index] var p = layerSlot(index);
    [p,stackInfo] return p<0 ? 0 : stackInfo[2492+p];
}
unverified proc adjustSet(p,kind,a,b,c) uses [stackInfo] {
    [stackInfo,p,kind] stackInfo[2492+p] = kind;
    [stackInfo,p,a] stackInfo[2504+p] = a;
    [stackInfo,p,b] stackInfo[2516+p] = b;
    [stackInfo,p,c] stackInfo[2528+p] = c;
    [] return 1;
}

unverified proc adjustAdd(kind,a,b,c) uses [adjustAddMix] {
    [adjustAddMix,kind,a,b,c] return adjustAddMix(kind,a,b,c,100);
}
unverified proc adjustAddMix(kind,a,b,c,mix) uses [adjustValid,layerCount,paintUp,selection,opacityState,opacityBuild,layerInsert,memFree,adjustSet,stackInfo,opacityAdopt,markStack,editCommit] {
    [mix,adjustValid,kind,a,b,c,layerCount] if (mix<0 || mix>100 || !adjustValid(kind,a,b,c) || layerCount()<1 || layerCount()>=12) { [] return 0; }
    [paintUp] paintUp();
    [] var map = 0;
    [selection] if (selection[0]) {
        [opacityState] if (opacityState[4]>=1224) { [] return 0; }
        [opacityBuild] map = opacityBuild(2,0);
        [map] if (!map) { [] return 0; }
    }
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [memFree,map] memFree(map); [] return 0; }
    [adjustSet,p,kind,a,b,c] adjustSet(p,kind,a,b,c);
    [stackInfo,p,mix] stackInfo[26+p] = mix;
    [stackInfo] stackInfo[2540] = stackInfo[2540]+1;
    [map] if (map) { [opacityAdopt,p,map] opacityAdopt(p,map,0); }
    [markStack] markStack();
    [editCommit] return editCommit(1);
}

unverified proc adjustUpdate(kind,a,b,c) uses [adjustUpdateMix,layerOpacity,layerActive] {
    [adjustUpdateMix,kind,a,b,c,layerOpacity,layerActive] return adjustUpdateMix(kind,a,b,c,layerOpacity(layerActive()));
}
unverified proc adjustUpdateMix(kind,a,b,c,mix) uses [adjustValid,layerSlot,layerActive,stackInfo,paintUp,editBegin,adjustSet,markStack,editCommit] {
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,stackInfo,adjustValid,kind,a,b,c,mix] if (p<0 || mix<0 || mix>100 || !stackInfo[2492+p] ||
        !adjustValid(kind,a,b,c) || (stackInfo[2492+p]==kind && stackInfo[2504+p]==a &&
        stackInfo[2516+p]==b && stackInfo[2528+p]==c && stackInfo[26+p]==mix)) { [] return 0; }
    [paintUp] paintUp();
    [editBegin] editBegin(-1);
    [stackInfo,p,mix] stackInfo[26+p] = mix;
    [adjustSet,p,kind,a,b,c] adjustSet(p,kind,a,b,c);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
