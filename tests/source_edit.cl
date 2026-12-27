unverified proc testSourceEdits() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,createCanvas,fillNew,sourceFill,sourcePool,layerCount,load32,layerRead,sourceSpec,layerSlot,cloneLayerAdd,layerSelect,cloneLayerPixel,paintUndo,paintRedo,layerDuplicate,cloneLayerUID,sourceBake,generatedKind,layerDelete,memFree,msg1,ns,arg,linkedPick,sourceFile,sourceReload,put,hasSourceLayers,layeredCopyLimit,psdCanExport,kraXML,kraEditRisks,sourceAvailable,controlAction] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [createCanvas] if (!createCanvas(96,72,1)) { [] return 3; }
    [fillNew] var red = fillNew(1,16711680,0);
    [fillNew] var green = fillNew(1,65280,0);
    [sourceFill,red,sourcePool,layerCount,load32,layerRead] if (!sourceFill(-1,red) || sourcePool[1]!=1 || layerCount()!=2 || load32(layerRead(1),0)!=4294901760) { [] return 4; }
    [hasSourceLayers,layeredCopyLimit,psdCanExport,kraXML,layerCount,kraEditRisks,sourceAvailable,controlAction] if (!hasSourceLayers() || layeredCopyLimit()!=6 || psdCanExport() || kraXML(layerCount(),0) ||
        !kraEditRisks() || !sourceAvailable(5) || sourceAvailable(6) || sourceAvailable(7) ||
        !sourceAvailable(8) || controlAction(17,1340,816)!=54) { [] return 18; }
    [sourceSpec,layerSlot] var old = sourceSpec(layerSlot(1),3);
    [old,red,cloneLayerAdd,layerSelect] if (!old || old==red || !cloneLayerAdd(1,6,2,0) || !layerSelect(1)) { [] return 5; }
    [sourceFill,green,sourcePool,load32,layerRead,cloneLayerPixel,layerSlot] if (!sourceFill(1,green) || sourcePool[1]!=2 || load32(layerRead(1),0)!=4278255360 ||
        cloneLayerPixel(layerSlot(2),4*(9+96*4))!=4278255360) { [] return 6; }
    [paintUndo,sourceSpec,layerSlot,old,load32,layerRead,cloneLayerPixel] if (!paintUndo() || sourceSpec(layerSlot(1),3)!=old || load32(layerRead(1),0)!=4294901760 ||
        cloneLayerPixel(layerSlot(2),4*(9+96*4))!=4294901760) { [] return 7; }
    [paintRedo,sourceSpec,layerSlot,old,sourcePool] if (!paintRedo() || sourceSpec(layerSlot(1),3)==old || sourcePool[1]!=2) { [] return 8; }
    [layerDuplicate,sourceSpec,layerSlot,cloneLayerUID] if (!layerDuplicate() || sourceSpec(layerSlot(2),3)!=sourceSpec(layerSlot(1),3) ||
        cloneLayerUID(layerSlot(1))==cloneLayerUID(layerSlot(2))) { [] return 9; }
    [sourceBake,generatedKind,layerSlot,paintUndo,sourceSpec] if (!sourceBake(2) || generatedKind(layerSlot(2)) || !paintUndo() || !sourceSpec(layerSlot(2),3)) { [] return 10; }
    [layerDelete,paintUndo,sourceSpec,layerSlot] if (!layerDelete() || !paintUndo() || !sourceSpec(layerSlot(2),3)) { [] return 11; }
    [memFree,red] memFree(red);
    [memFree,green] memFree(green);
    [createCanvas,sourcePool] if (!createCanvas(800,600,1) || sourcePool[1]) { [] return 12; }
    [msg1,classOf,ns,arg] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(arg(1)));
    [linkedPick,url] var ref = linkedPick(url);
    [ref] if (ref<=0) { [] return 13; }
    [sourceFile,ref,sourcePool,sourceSpec,layerSlot] if (sourceFile(-1,ref)!=1 || sourcePool[1]!=1 || sourceSpec(layerSlot(1),2)!=ref) { [] return 14; }
    [sourceReload,paintUndo,sourceSpec,layerSlot,ref,paintRedo] if (sourceReload(1)!=1 || !paintUndo() || sourceSpec(layerSlot(1),2)!=ref || !paintRedo()) { [] return 15; }
    [sourceBake,paintUndo,sourceSpec,layerSlot,sourceAvailable,hasSourceLayers] if (!sourceAvailable(6) || !sourceAvailable(7) || !sourceBake(1) || hasSourceLayers() ||
        sourceAvailable(5) || sourceAvailable(8) || !paintUndo() || !sourceSpec(layerSlot(1),2)) { [] return 16; }
    [createCanvas,sourcePool] if (!createCanvas(32,32,1) || sourcePool[1]) { [] return 17; }
    [msg,pool] msg(pool,"drain");
    [put] put("Fill, clone, file link, reload, history, duplicate, bake and release OK\n");
    [] return 0;
}
