// Standalone archive fixtures expose two or twelve raster layers only.
// The folder integration suite exercises the full compositor and model.
unverified proc folderCount() uses [] { [] return 0; }
unverified proc folderExists(id) uses [] { [] return 0; }
unverified proc folderOf(i) uses [] { [] return 0; }
unverified proc folderParent(id) uses [] { [] return 0; }
unverified proc folderVisible(id) uses [] { [] return 1; }
unverified proc folderMode(id) uses [] { [] return 0; }
unverified proc folderOpacity(id) uses [] { [] return 100; }
unverified proc folderMask(id) uses [] { [] return 0; }
unverified proc folderName(id) uses [ns] { [ns] return ns("群組"); }
unverified proc folderInstall(id,parent,pct,mode,visible,mask,name) uses [] { [] return 1; }
unverified proc folderConnect(i,id) uses [] { [] return 1; }

// The isolated archive tests have no workspace selection. Full ORA
// selection round trips run with the production model and its history.
buffer selection[6];
buffer selectMap[3];
unverified proc applyMask(ptr,op) uses [memFree] { [memFree,ptr] memFree(ptr); [] return 0; }
unverified proc selectMarquee(x0,y0,x1,y1,ellipse) uses [] { [] return 0; }
unverified proc clearSelectionSteps() uses [] { [] return 0; }

// The lightweight codec fixtures have no attached transparency masks.
buffer stackInfo[11];
unverified proc slotFilter(p) uses [] { [] return 0; }
unverified proc slotFirst(p) uses [] { [] return 0; }
unverified proc slotSecond(p) uses [] { [] return 0; }
unverified proc slotThird(p) uses [] { [] return 0; }
unverified proc slotMap(p) uses [] { [] return 0; }
unverified proc slotDisabled(p) uses [] { [] return 0; }
unverified proc layerSlot(i) uses [] { [i] return i; }
unverified proc opacityAdopt(p,ptr,disabled) uses [memFree] { [memFree,ptr] memFree(ptr); [] return 1; }
unverified proc putSlotFilter(p,value) uses [] { [] return 0; }
unverified proc putSlotFirst(p,value) uses [] { [] return 0; }
unverified proc putSlotSecond(p,value) uses [] { [] return 0; }
unverified proc putSlotThird(p,value) uses [] { [] return 0; }
unverified proc putSlotTag(p,t,value) uses [] { [] return 0; }

// The standalone format tests deliberately inspect uncompressed bytes.
// Preserve one uncompressed plane per directory until the test pool drains.
unverified proc layerCapacity() uses [] { [] return 12; }
unverified proc layerReserve(n) uses [] { [n] return n>=1 && n<=12; }
unverified proc folderDepth(id) uses [] { [] return 0; }
unverified proc tilePackPlane(dir,src,w,h) uses [msg,msg1,classOf,store64,copyMem] {
    [msg,msg1,classOf,w,h] var p = msg(msg1(classOf("NSMutableData"),"dataWithLength:",w*h*4),"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store64,dir,p] store64(dir,p);
    [copyMem,p,src,w,h] return copyMem(p,src,w*h*4);
}
buffer pen[1];
buffer tileState[1];
unverified proc planeState(p) uses [] { [] return 2; }
unverified proc planeHome(p) uses [] { [] return 0; }
unverified proc tileTally(dir,n) uses [] { [n] return n; }
unverified proc tileFreePlane(dir) uses [] { [] return 1; }
unverified proc fixtureLayerData(pixels,index) uses [load64,docBytes,tileDirBytes] {
    [pixels,index,load64,docBytes,tileDirBytes] return pixels<0 ? load64(-pixels+index*tileDirBytes()) : pixels+index*docBytes();
}

// Multi-mask documents use the live model in the mask integration suite.
unverified proc matteList(owner) uses [] { [] return 0; }
unverified proc matteAdvanced() uses [] { [] return 0; }
unverified proc matteHasEffects(list) uses [] { [] return 0; }
unverified proc matteRow(list,i) uses [] { [] return 0; }
unverified proc matteEffectValid(effect) uses [] { [] return 0; }
unverified proc matteSpatialValid(list) uses [] { [] return 0; }
unverified proc matteTint(list) uses [] { [] return 0; }
unverified proc matteTintOn(list) uses [] { [] return 0; }
unverified proc matteTintHints(row) uses [] { [] return 0; }
unverified proc matteTintBase(row) uses [] { [] return 0; }
unverified proc matteTintAdopt(row,hints,base) uses [] { [] return 0; }
unverified proc matteCount(owner) uses [] { [] return 0; }
unverified proc matteActive(owner) uses [] { [] return 0; }
unverified proc mattePixels(owner,i) uses [] { [] return 0; }
unverified proc matteTitle(owner,i) uses [] { [] return 0; }
unverified proc matteEnabled(owner,i) uses [] { [] return 0; }
unverified proc matteMake(n,active) uses [] { [] return 0; }
unverified proc matteFill(list,i,name,enabled,plane) uses [] { [] return 0; }
unverified proc matteDiscard(list) uses [] { [] return 0; }
unverified proc matteInstall(owner,list) uses [] { [] return 0; }

unverified proc fitLayerName(value) uses [] { [value] return value; }
unverified proc cleanLayerName(value) uses [] { [value] return value; }

// Only the integrated suite has editable generated layers.
unverified proc generatedKind(p) uses [] { [] return 0; }
unverified proc recordWord(i) uses [] { [] return 0; }
unverified proc putRecordWord(i,value) uses [] { [] return 0; }
unverified proc cloneLayerAssign(p,src,params) uses [] { [] return 0; }
unverified proc cloneLayerCount() uses [] { [] return 0; }
unverified proc cloneLayerPack(dx,dy,effects) uses [] { [] return 0; }
unverified proc cloneLayerOffset(p) uses [] { [] return 0; }
unverified proc cloneLayerTarget(p) uses [] { [] return -1; }
unverified proc cloneLayerIssue(p) uses [] { [] return 0; }
unverified proc sourceRegister(node) uses [] { [] return 0; }
unverified proc sourceSpec(p,kind) uses [] { [] return 0; }
unverified proc sourceDrop(node) uses [] { [] return 0; }
unverified proc sourceNew(kind,spec) uses [] { [] return 0; }
unverified proc sourceGeoData(node) uses [] { [] return 0; }
unverified proc sourceGeoBytes(node) uses [] { [] return 0; }
unverified proc sourceGeoSet(node,data,bytes,w,h) uses [] { [] return 0; }
unverified proc sourceGeoValid(data,bytes,w,h) uses [] { [] return 0; }
unverified proc linkedHeaderValid(rank,xml,device) uses [] { [] return 0; }
unverified proc linkedHeader(p,tag,rank,xml,device) uses [] { [] return 0; }
unverified proc linkedCheck(p,n,tag,rank,xml,device) uses [] { [] return 0; }
unverified proc linkedRecord(ref,rank,xml,device,full) uses [] { [] return 0; }
unverified proc linkedRestoreMeta(data,rank,xml,device) uses [] { [] return 0; }
unverified proc linkedDrop(ref) uses [] { [] return 0; }
unverified proc fillValid(s,bytes) uses [] { [] return 0; }
unverified proc fillRead(data,bytes) uses [] { [] return 0; }
