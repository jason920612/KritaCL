// Exercise every increase of the slot table with history from the
// previous capacity still live. The first transform predates all growth.
unverified proc scaleGrowth() uses [createCanvas,historyConfigure,bucket,canvasTransform,docWidth,layerPointer,load32,layerCapacity,historyCursor,stackBank,layerAdd,layerCount,layerSlot,layerActive,tileCount,historyBytes,paintUndo,paper,paintRedo,layerDuplicate] {
    [createCanvas,historyConfigure,bucket,canvasTransform,docWidth] if (createCanvas(67,65,1)!=1 || !historyConfigure(100,256) ||
        !bucket(0,0,16711680,100) || !canvasTransform(3) || docWidth()!=65) { [] return 1; }
    [layerPointer] var pinned = layerPointer(0);
    [pinned,load32] if (!pinned || load32(pinned,0)!=4294901760) { [] return 2; }
    [] var i = 1;
    [i] while (i<100) {
        [i,layerCapacity] if (i==layerCapacity()) {
            [historyCursor] var head = historyCursor[0];
            [stackBank] stackBank[8] = 1;
            [layerAdd,layerCount,i,historyCursor,head,layerPointer,pinned,load32] if (layerAdd() || layerCount()!=i || historyCursor[0]!=head ||
                layerPointer(0)!=pinned || load32(pinned,0)!=4294901760) { [] return 3; }
        }
        [layerAdd,layerCount,i,layerSlot,layerActive,layerPointer,pinned,load32] if (!layerAdd() || layerCount()!=i+1 || layerSlot(i)!=i || layerActive()!=i ||
            layerPointer(0)!=pinned || load32(pinned,0)!=4294901760) { [] return 4; }
        [i] i = i+1;
    }
    [historyCursor,tileCount,layerCount,historyBytes] if (historyCursor[1]!=100 || tileCount()!=4 || layerCount()!=100 || historyBytes()<=6553600) { [] return 5; }
    [i] while (i>1) {
        [i] i = i-1;
        [paintUndo,layerCount,i,layerActive,layerSlot,load32,paper] if (!paintUndo() || layerCount()!=i || layerActive()!=i-1 || layerSlot(i-1)!=i-1 ||
            load32(paper[0],0)!=4294901760) { [] return 6; }
    }
    [paintUndo,docWidth,layerPointer,pinned,paintRedo] if (!paintUndo() || paintUndo() || docWidth()!=67 || layerPointer(0)!=pinned ||
        !paintRedo() || docWidth()!=65) { [] return 7; }
    [i] while (i<100) {
        [paintRedo,layerCount,i,layerActive,layerSlot] if (!paintRedo() || layerCount()!=i+1 || layerActive()!=i || layerSlot(i)!=i) { [] return 8; }
        [i] i = i+1;
    }
    [paintRedo,paintUndo,layerDuplicate,layerCount] if (paintRedo() || !paintUndo() || !layerDuplicate() || paintRedo() ||
        layerCount()!=100 || !paintUndo() || !paintRedo()) { [] return 9; }
    [] return 0;
}

// A visible filter at index 31, distinct opaque pixels, one linked
// alpha source, one mask per paint layer, and a stack of nested groups.
unverified proc scaleTitle(i) uses [capture,put,num,ns,finish] {
    [capture] capture();
    [put] put("畫稿 ");
    [num,i] num(i+1);
    [ns,finish] return ns(finish());
}
unverified proc scaleBuild() uses [createCanvas,setResolution,historyConfigure,swapConfigure,adjustAddMix,layerAdd,bucket,installCelHold,opacityCommand,opacityExit,installLayerName,scaleTitle,folderCreate,folderSetTitle,bindMask,layerSetOpacity,layerToggle,folderBindMask,swapDiskTiles,swapVerifyLayers] {
    [createCanvas,setResolution,historyConfigure,swapConfigure] if (createCanvas(67,65,1)!=1 || !setResolution(300000,300000) ||
        !historyConfigure(50,256) || !swapConfigure(1,64,0)) { [] return 10; }
    [] var i = 0;
    [i] while (i<100) {
        [i] if (i==31) {
            [adjustAddMix] if (!adjustAddMix(2,0,0,0,55)) { [] return 11; }
        } else {
            [i,layerAdd] if (i && !layerAdd()) { [] return 12; }
            [bucket,i,installCelHold,opacityCommand] if (!bucket(0,0,(i+1)*65536+32768+i,100) ||
                !installCelHold(i,i+1) || !opacityCommand(0)) { [] return 13; }
            [opacityExit] opacityExit();
            [i,opacityCommand] if (i%9==3 && !opacityCommand(4)) { [] return 14; }
        }
        [installLayerName,i,scaleTitle] if (!installLayerName(i,scaleTitle(i))) { [] return 15; }
        [i] if (i==40) {
            [] var id = 1;
            [id] while (id<=13) {
                [folderCreate,id,folderSetTitle,scaleTitle] if (folderCreate()!=id || !folderSetTitle(id,scaleTitle(100+id))) { [] return 16; }
                [id] id = id+1;
            }
        }
        [i,bindMask] if (i==63 && !bindMask(12)) { [] return 17; }
        [i,layerSetOpacity] if (i==77 && !layerSetOpacity(61)) { [] return 18; }
        [i,layerToggle] if (i==88 && !layerToggle(i)) { [] return 19; }
        [i] i = i+1;
    }
    [folderBindMask,swapDiskTiles,swapVerifyLayers] if (!folderBindMask(13,12) || !swapDiskTiles() || !swapVerifyLayers()) { [] return 20; }
    [] return 0;
}

// Check every byte of every original layer, its mask, metadata, and
// the full composite. Physical slots can differ after a clean reload.
unverified proc scaleContents() uses [docWidth,docHeight,docXRes,docYRes,layerCount,folderCount,layerActive,folderMask,folderOf,transparentPaper,swapVerifyLayers,layerSlot,slotMap,msg1,layerName,scaleTitle,layerMask,layerVisible,adjustKind,layerOpacity,celHold,folderDepth,slotDisabled,layerRead,load32,paper,folderName,folderParent] {
    [docWidth,docHeight,docXRes,docYRes,layerCount,folderCount,layerActive,folderMask,folderOf,transparentPaper,swapVerifyLayers] if (docWidth()!=67 || docHeight()!=65 || docXRes()!=300000 || docYRes()!=300000 ||
        layerCount()!=100 || folderCount()!=13 || layerActive()!=99 || folderMask(folderOf(99))!=13 ||
        !transparentPaper() || !swapVerifyLayers()) { [] return 0; }
    [] var i = 0;
    [i] while (i<100) {
        [layerSlot,i] var p = layerSlot(i);
        [slotMap,p] var map = slotMap(p);
        [i] var effect = i==31;
        [effect,i] var expected = effect ? 0 : 4278190080+(i+1)*65536+32768+i;
        [msg1,layerName,i,scaleTitle,layerMask,layerVisible,adjustKind,effect,layerOpacity,celHold,folderDepth,folderOf,map,slotDisabled,p] if (!msg1(layerName(i),"isEqualToString:",scaleTitle(i)) ||
            layerMask(i)!=(i==63 ? 13 : 0) || layerVisible(i)!=(i!=88) ||
            adjustKind(i)!=(effect ? 2 : 0) || layerOpacity(i)!=(effect ? 55 : i==77 ? 61 : 100) ||
            celHold(i)!=(effect ? 1 : i+1) || folderDepth(folderOf(i))!=(i>=40 ? 13 : 0) ||
            (!map)!=effect || slotDisabled(p)!=(!effect && i%9==3)) { [] return 0; }
        [layerRead,i] var ptr = layerRead(i);
        [] var j = 0;
        [j] while (j<4355) {
            [load32,ptr,j,expected,map,i,paper] if (load32(ptr,4*j)!=expected || (map && load32(map,j)%256!=255) ||
                (i==99 && load32(paper[0],4*j)!=expected)) { [] return 0; }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [folderOf] var folder = folderOf(99);
    [] i = 13;
    [i] while (i) {
        [msg1,folderName,folder,scaleTitle,i] if (!msg1(folderName(folder),"isEqualToString:",scaleTitle(100+i))) { [] return 0; }
        [folderParent,folder] folder = folderParent(folder);
        [i] i = i-1;
    }
    [folder] return !folder;
}

unverified proc scaleEdits() uses [scaleContents,layerSelect,layerShift,layerMask,folderMask,folderOf,paintUndo,layerActive,paintRedo,layerDelete,layerCount,layerDuplicate,slotMap,layerSlot,opacityCommand,layerAdd,bucket,layerMergeDown,load32,layerRead,canvasTransform,docWidth,layerFlatten,folderCount,historyConfigure,historyCursor,historyBytes] {
    [scaleContents] if (!scaleContents()) { [] return 21; }
    [layerSelect,layerShift,layerMask,folderMask,folderOf,paintUndo,layerActive,paintRedo] if (!layerSelect(12) || !layerShift(1) || layerMask(63)!=14 ||
        folderMask(folderOf(99))!=14 || !paintUndo() || layerActive()!=12 ||
        layerMask(63)!=13 || !paintRedo() || !paintUndo()) { [] return 22; }
    [layerDelete,layerCount,layerMask,folderMask,folderOf,paintUndo] if (!layerDelete() || layerCount()!=99 || layerMask(62) || folderMask(folderOf(98)) ||
        !paintUndo() || layerMask(63)!=13 || folderMask(folderOf(99))!=13) { [] return 23; }
    [layerSelect,layerDuplicate,layerCount,layerMask,slotMap,layerSlot,opacityCommand,paintUndo] if (!layerSelect(63) || !layerDuplicate() || layerCount()!=101 || layerMask(64)!=13 ||
        slotMap(layerSlot(64))!=slotMap(layerSlot(63)) || !opacityCommand(5) ||
        slotMap(layerSlot(64))==slotMap(layerSlot(63)) || !paintUndo() || !paintUndo()) { [] return 24; }
    [layerSelect,layerAdd,bucket,layerMergeDown,layerCount,load32,layerRead,paintUndo,paintRedo,layerDelete,scaleContents] if (!layerSelect(99) || !layerAdd() || !bucket(0,0,255,100) ||
        !layerAdd() || !bucket(0,0,65280,100) || !layerMergeDown() ||
        layerCount()!=101 || load32(layerRead(100),0)!=4278255360 ||
        !paintUndo() || layerCount()!=102 || load32(layerRead(100),0)!=4278190335 ||
        !paintRedo() || !layerDelete() || !scaleContents()) { [] return 25; }
    [canvasTransform,docWidth,paintUndo,scaleContents,paintRedo] if (!canvasTransform(3) || docWidth()!=65 || !paintUndo() || !scaleContents() ||
        !paintRedo() || !paintUndo() || !scaleContents()) { [] return 26; }
    [layerFlatten,layerCount,folderCount,paintUndo,scaleContents,paintRedo] if (!layerFlatten() || layerCount()!=1 || folderCount() || !paintUndo() ||
        !scaleContents() || !paintRedo() || !paintUndo() || !scaleContents()) { [] return 27; }
    [historyConfigure,historyCursor,historyBytes,scaleContents] if (!historyConfigure(50,4) || !historyCursor[1] || historyBytes()>4194304 ||
        !scaleContents() || !historyConfigure(50,256)) { [] return 28; }
    [] return 0;
}

unverified proc scaleProject(dir) uses [msg1,ns,saveORA,draftWrite,draftMatches,recovery,msg,draftRelease,layerToggle,paintUndo,revision,tileFailAfter,loadORA,scaleContents,paintRedo,newCanvas,swapDiskTiles,historyCursor,restoreDraft,firstDraft,projectDirty,layerSelect,adjustUpdateMix,layerCapacity] {
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("一百層.ora"));
    [saveORA,url,draftWrite,dir,draftMatches,recovery] if (!saveORA(url) || !draftWrite(dir) || !draftMatches(recovery[0])) { [] return 31; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [layerToggle,paintUndo] if (!layerToggle(0) || !paintUndo()) { [] return 32; }
    [revision] var before = revision[0];
    [tileFailAfter] tileFailAfter(150);
    [loadORA,url] var loaded = loadORA(url);
    [tileFailAfter] tileFailAfter(-1);
    [loaded,revision,before,scaleContents,paintRedo,paintUndo] if (loaded || revision[0]!=before || !scaleContents() || !paintRedo() || !paintUndo()) { [] return 33; }
    [newCanvas,loadORA,url,scaleContents,swapDiskTiles,historyCursor,layerCapacity] if (newCanvas(32,16)!=1 || layerCapacity()!=12 || !loadORA(url) || !scaleContents() || !swapDiskTiles() ||
        historyCursor[1] || historyCursor[2]) { [] return 34; }
    [newCanvas,restoreDraft,firstDraft,dir,draftMatches,draft,projectDirty,scaleContents,swapDiskTiles] if (newCanvas(17,17)!=1 || !restoreDraft(firstDraft(dir)) || !draftMatches(draft) ||
        !projectDirty() || !scaleContents() || !swapDiskTiles()) { [] return 35; }
    [layerSelect,adjustUpdateMix,paintUndo,scaleContents] if (!layerSelect(31) || !adjustUpdateMix(3,0,0,0,88) || !paintUndo() ||
        !layerSelect(99) || !scaleContents()) { [] return 36; }
    [] return 0;
}

unverified proc testManyLayers() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,msg1,msg4,scaleGrowth,scaleBuild,scaleEdits,scaleProject,draftRelease,msg2,swapShutdown,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,name] var dir = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",name);
    [msg4,manager,dir] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 3; }
    [scaleGrowth] var result = scaleGrowth();
    [result] if (!result) { [scaleBuild] result = scaleBuild(); }
    [result] if (!result) { [scaleEdits] result = scaleEdits(); }
    [result] if (!result) { [scaleProject,dir] result = scaleProject(dir); }
    [draftRelease] draftRelease();
    [msg2,manager,dir] if (!msg2(manager,"removeItemAtURL:error:",dir,0)) { [] result = 37; }
    [swapShutdown] swapShutdown();
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("Layer stack failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("100 layers with masks, linked alpha, filters, folders, swap, ORA and autosave OK\n"); }
    [result] return result;
}
