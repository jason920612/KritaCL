// Create a forward rendered link and a raw chain. Rotate a masked file
// and a gradient to exercise independent clone translations and the
// original raster grids used for subsequent source edits.
unverified proc oraSourceFixture(url) uses [createCanvas,bucket,oraPNG,snapshot,layerRead,msg2,cloneLayerAdd,opacityCommand,matteAction,layerSlot,ns,fillNew,fillAxis,sourceFill,memFree,cloneLayerSet,sourceReplace,layerToggle,layerSelect,folderCreate,canvasTransform] {
    [createCanvas,bucket] if (!createCanvas(18,13,1) || !bucket(0,0,16711680,100)) { [] return 10; }
    [oraPNG,snapshot,layerRead] var png = oraPNG(snapshot(layerRead(0),18,13));
    [msg2,png,url] if (!msg2(png,"writeToURL:atomically:",url,1)) { [] return 11; }
    [cloneLayerAdd,opacityCommand,matteAction,layerSlot,ns] if (!cloneLayerAdd(0,3,1,0) || !opacityCommand(1) ||
        !cloneLayerAdd(1,-2,2,0) || !matteAction(layerSlot(2),-1,0,ns("副本遮罩"))) { [] return 12; }
    [fillNew] var spec = fillNew(2,255,65535);
    [spec,fillAxis,sourceFill] var ok = spec && fillAxis(spec,-2,3,15,11) && sourceFill(-1,spec);
    [memFree,spec] memFree(spec);
    [ok,matteAction,layerSlot,ns,cloneLayerSet] if (!ok || !matteAction(layerSlot(3),-1,0,ns("漸層遮罩")) ||
        !cloneLayerSet(1,3,3,1,1) || cloneLayerSet(1,2,3,1,0)) { [] return 13; }
    [sourceReplace,url,opacityCommand,layerToggle,layerSelect,folderCreate,canvasTransform] if (sourceReplace(-1,url)!=1 || !opacityCommand(0) ||
        !layerToggle(3) || !layerToggle(4) || !layerSelect(2) || !folderCreate() || !canvasTransform(3)) { [] return 14; }
    [] return 0;
}
unverified proc oraSourceCheck(proof) uses [docWidth,docHeight,layerCount,folderOf,layerVisible,sourcePool,cloneLayerCount,cloneLayerSource,cloneLayerOffset,layerSlot,cloneLayerPack,sourceSpec,oraIs,linkedPath,linkedTrusted,linkedExists,linkedPixels,fillValid,load32,sourceOriginalWidth,sourceOriginalHeight,sourceGeoBytes,sourceNodeAt,slotMap,matteTitle,tilePixel,cloneLayerPixel,layerRead,paper,abiCall,symbol] {
    [docWidth,docHeight,layerCount,folderOf,layerVisible,sourcePool,cloneLayerCount,cloneLayerSource,cloneLayerOffset,layerSlot,cloneLayerPack] if (docWidth()!=13 || docHeight()!=18 || layerCount()!=5 || !folderOf(2) || layerVisible(3) || layerVisible(4) ||
        sourcePool[1]<2 || cloneLayerCount()!=2 || cloneLayerSource(1)!=3 || cloneLayerSource(2)!=1 ||
        cloneLayerOffset(layerSlot(1))!=cloneLayerPack(-1,3,1) ||
        cloneLayerOffset(layerSlot(2))!=cloneLayerPack(-2,-2,0)) { [] return 0; }
    [sourceSpec,layerSlot] var ref = sourceSpec(layerSlot(4),2);
    [sourceSpec,layerSlot] var spec = sourceSpec(layerSlot(3),3);
    [ref,oraIs,linkedPath,linkedTrusted,linkedExists,linkedPixels,fillValid,spec,load32,sourceOriginalWidth,layerSlot,sourceOriginalHeight,sourceGeoBytes,sourceNodeAt] if (!ref || !oraIs(linkedPath(ref),"舊 圖.png") || linkedTrusted(ref) ||
        linkedExists(ref)!= -1 || linkedPixels(ref) || !fillValid(spec,208) ||
        load32(spec,24)!=16382 || load32(spec,36)!=16395 ||
        sourceOriginalWidth(layerSlot(4))!=18 || sourceOriginalHeight(layerSlot(3))!=13 ||
        sourceGeoBytes(sourceNodeAt(layerSlot(3)))!=24 || sourceGeoBytes(sourceNodeAt(layerSlot(4)))!=24) { [] return 0; }
    [slotMap,layerSlot,oraIs,matteTitle,tilePixel,cloneLayerPixel] if (!slotMap(layerSlot(1)) || !slotMap(layerSlot(4)) ||
        !oraIs(matteTitle(layerSlot(2),0),"副本遮罩") || !oraIs(matteTitle(layerSlot(3),0),"漸層遮罩") ||
        tilePixel(layerSlot(1),4*69) || !cloneLayerPixel(layerSlot(1),4*69)) { [] return 0; }
    [] var i = 0;
    [i] while (i<=5) {
        [i,layerRead,paper] var pixels = i<5 ? layerRead(i) : paper[0];
        [pixels,abiCall,symbol,proof,i] if (!pixels || abiCall(symbol("memcmp"),pixels,proof+i*936,936,0,0,0,0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// Reseal damaged records to cover semantic checks beyond the ZIP CRC.
unverified proc oraSourceFault(files,mode) uses [msg1,classOf,ns,oraSourcePath,msg,store32,cloneLayerPack,oraSourceTag,load32,oraSelectionCRC,msg2,oraPath,loadOraMembers] {
    [msg1,classOf,files] var bad = msg1(classOf("NSMutableDictionary"),"dictionaryWithDictionary:",files);
    [ns,oraSourcePath,mode] var key = ns(oraSourcePath(mode<10 ? 1 : mode<15 ? 3 : mode<18 ? 4 : 2));
    [msg1,classOf,files,key] var data = msg1(classOf("NSMutableData"),"dataWithData:",msg1(files,"objectForKey:",key));
    [msg,data] var size = msg(data,"length")-4;
    [msg,data] var p = msg(data,"mutableBytes");
    [p,size] if (!p || size<32) { [] return 0; }
    [mode] if (mode==0) { [store32,p] store32(p,24,2); }
    [mode] if (mode==1 || mode==2) { [store32,p] store32(p,24,3); }
    [mode] if (mode==1) { [store32,p,cloneLayerPack] store32(p,28,cloneLayerPack(0,0,0)); }
    [mode] if (mode==3) { [store32,p] store32(p,24,6); }
    [mode] if (mode==4) { [store32,p] store32(p,28,0); }
    [mode] if (mode==5) { [store32,p] store32(p,28,4294967295); }
    [mode] if (mode==6) { [store32,p,oraSourceTag] store32(p,0,oraSourceTag(3)); }
    [mode] if (mode==7) { [store32,p] store32(p,12,2); }
    [mode] if (mode==8) { [store32,p,load32] store32(p,16,load32(p,16)+1); }
    [mode] if (mode==9) { [store32,p,load32] store32(p,20,load32(p,20)+1); }
    [mode] if (mode==10) { [store32,p] store32(p,24,4294967295); }
    [mode] if (mode==11) { [store32,p] store32(p,44,8); }
    [mode] if (mode==12) { [store32,p] store32(p,36,14); }
    [mode] if (mode==13) { [store32,p] store32(p,52,2); }
    [mode] if (mode==14) { [store32,p] store32(p,104,13); }
    [mode] if (mode>=15 && mode<18) {
        [size] if (size<105) { [] return 0; }
        [mode] if (mode==15) { [store32,p] store32(p,76,1); }
        [mode] if (mode==16) { [store32,p] store32(p,96,791555631); }
        [mode] if (mode==17) { [store32,p] store32(p,92,1024); }
        [store32,p,size,oraSelectionCRC] store32(p,size-4,oraSelectionCRC(p+52,size-56));
    }
    [store32,p,size,oraSelectionCRC,mode] store32(p,size,oraSelectionCRC(p,size)+(mode==18));
    [mode] if (mode==19) { [msg1,data] msg1(data,"setLength:",35); }
    [msg2,bad,data,key] msg2(bad,"setObject:forKey:",data,key);
    [mode] if (mode==20) { [msg1,bad,key] msg1(bad,"removeObjectForKey:",key); }
    [mode] if (mode==21) { [msg2,bad,data,ns,oraSourcePath] msg2(bad,"setObject:forKey:",data,ns(oraSourcePath(0))); }
    [mode] if (mode==22) {
        [msg2,bad,msg1,files,ns,oraPath] msg2(bad,"setObject:forKey:",msg1(files,"objectForKey:",ns(oraPath(4))),ns(oraPath(1)));
    }
    [loadOraMembers,bad] return !loadOraMembers(bad);
}
unverified proc oraSourceRollback(files) uses [createCanvas,oraUnpack,oraArchive,ns,oraSourcePath,oraMembersUnder,msg2,msg1,loadOraMembers,fillNew,sourceFill,cloneLayerAdd,memFree,selectBox,revision,sourceSpec,layerSlot,oraSourceFault,docWidth,docHeight,layerCount,sourcePool,cloneLayerSource,selection,load32,layerRead,tileFailAfter,paintUndo,paintRedo] {
    [createCanvas] if (!createCanvas(9,7,1)) { [] return 28; }
    [oraUnpack,oraArchive] var bare = oraUnpack(oraArchive());
    [ns,oraSourcePath] var key = ns(oraSourcePath(1));
    [bare,oraMembersUnder,ns] if (!bare || oraMembersUnder(bare,ns("KritaCL/generated/"))) { [] return 29; }
    [msg2,bare,msg1,files,key] msg2(bare,"setObject:forKey:",msg1(files,"objectForKey:",key),key);
    [loadOraMembers,bare] if (loadOraMembers(bare)) { [] return 29; }
    [fillNew] var spec = fillNew(1,65280,0);
    [sourceFill,spec,cloneLayerAdd] var ok = sourceFill(-1,spec) && cloneLayerAdd(1,0,0,0);
    [memFree,spec] memFree(spec);
    [ok,selectBox] if (!ok || !selectBox(1,1,6,5)) { [] return 30; }
    [revision] var stamp = revision[0];
    [sourceSpec,layerSlot] var old = sourceSpec(layerSlot(1),3);
    [] var mode = 0;
    [mode] while (mode<23) {
        [oraSourceFault,files,mode,docWidth,docHeight,revision,stamp,layerCount,sourcePool,cloneLayerSource,sourceSpec,layerSlot,old,selection,load32,layerRead] if (!oraSourceFault(files,mode) || docWidth()!=9 || docHeight()!=7 ||
            revision[0]!=stamp || layerCount()!=3 || sourcePool[1]!=1 || cloneLayerSource(2)!=1 ||
            sourceSpec(layerSlot(1),3)!=old || !selection[0] || load32(layerRead(2),0)!=4278255360) { [mode] return 31+mode; }
        [mode] mode = mode+1;
    }
    // All source descriptors have been allocated by the time tiles fail.
    [tileFailAfter] tileFailAfter(0);
    [loadOraMembers,files] var accepted = loadOraMembers(files);
    [tileFailAfter] tileFailAfter(-1);
    [accepted,revision,stamp,sourcePool,paintUndo,layerCount,paintRedo,cloneLayerSource] return !accepted && revision[0]==stamp && sourcePool[1]==1 &&
        paintUndo() && layerCount()==2 && paintRedo() && cloneLayerSource(2)==1 ? 0 : 54;
}

unverified proc oraSourceRoundtrip(dir,manager) uses [msg1,ns,oraSourceFixture,msg,classOf,copyMem,layerRead,paper,saveORA,msg2,readProjectFile,layerSlot,recordWord,putRecordWord,oraUnpack,oraMembersUnder,oraDecodePNG,oraPath,memAlloc,oraDrawLayer,abiCall,symbol,releaseImage,memFree,createCanvas,loadORA,projectDirty,sourcePool,oraSourceCheck,layerSelect,sourceReload,sourceReplace,linkedTrusted,sourceSpec,paintUndo,fillNew,sourceFill,load32,matteAction,draftTickAt,recovery,draftRelease,restoreDraft,draftEnd,layerDelete,layerAdd,cloneLayerSource,cloneLayerCount,cloneLayerSet,oraSourceRollback] {
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("舊 圖.png"));
    [msg1,dir,ns] var project = msg1(dir,"URLByAppendingPathComponent:",ns("test.ora"));
    [oraSourceFixture,url] var result = oraSourceFixture(url);
    [result] if (result) { [result] return result; }
    [msg,msg1,classOf] var proof = msg(msg1(classOf("NSMutableData"),"dataWithLength:",5616),"mutableBytes");
    [] var i = 0;
    [i] while (i<5) {
        [copyMem,proof,i,layerRead] copyMem(proof+936*i,layerRead(i),936);
        [i] i = i+1;
    }
    [copyMem,proof,paper] copyMem(proof+4680,paper[0],936);
    [msg1,classOf,url] var inputPNG = msg1(classOf("NSData"),"dataWithContentsOfURL:",url);
    [inputPNG,saveORA,project,msg2,manager,url] if (!inputPNG || !saveORA(project) || !msg2(manager,"removeItemAtURL:error:",url,0)) { [] return 15; }
    // Invalid live translations must not replace a previously saved file.
    [readProjectFile,project] var saved = readProjectFile(project);
    [layerSlot] var word = 224*layerSlot(1)+223;
    [recordWord,word] var before = recordWord(word);
    [putRecordWord,word] putRecordWord(word,0);
    [saveORA,project] var wrote = saveORA(project);
    [putRecordWord,word,before] putRecordWord(word,before);
    [wrote,msg1,saved,readProjectFile,project] if (wrote || !msg1(saved,"isEqualToData:",readProjectFile(project))) { [] return 16; }
    [oraUnpack,saved] var files = oraUnpack(saved);
    [files,oraMembersUnder,ns] if (!files || oraMembersUnder(files,ns("KritaCL/generated/"))!=4) { [] return 16; }
    // Even a black local opacity mask must not erase the clone device.
    [oraDecodePNG,msg1,files,ns,oraPath] var image = oraDecodePNG(msg1(files,"objectForKey:",ns(oraPath(1))));
    [memAlloc] var pixels = memAlloc(936);
    [image,pixels,oraDrawLayer,abiCall,symbol,proof] var visible = image && pixels && oraDrawLayer(image,pixels,0,0) &&
        !abiCall(symbol("memcmp"),pixels,proof+936,936,0,0,0,0);
    [image] if (image) { [releaseImage,image] releaseImage(image); }
    [memFree,pixels] memFree(pixels);
    [visible,createCanvas,loadORA,project,projectDirty] if (!visible || !createCanvas(2,2,0) || !loadORA(project) || projectDirty()) { [] return 17; }
    [sourcePool,oraSourceCheck,proof,layerSelect,sourceReload] if (sourcePool[1]!=2 || !oraSourceCheck(proof) || !layerSelect(4) || sourceReload(4)!= -7 || !oraSourceCheck(proof)) { [] return 18; }
    // Recreating the source at its original path never restores trust.
    // Explicit relinking restores it for this session. Undo detaches it.
    [msg2,inputPNG,url,sourceReload,sourceReplace,linkedTrusted,sourceSpec,layerSlot,manager,paintUndo,oraSourceCheck,proof,layerSelect] if (!msg2(inputPNG,"writeToURL:atomically:",url,1) || sourceReload(4)!= -7 ||
        sourceReplace(4,url)!=1 || !linkedTrusted(sourceSpec(layerSlot(4),2)) ||
        !msg2(manager,"removeItemAtURL:error:",url,0) || sourceReload(4)!= -2 ||
        !paintUndo() || !oraSourceCheck(proof) || !layerSelect(3)) { [] return 19; }
    [fillNew] var green = fillNew(1,65280,0);
    [sourceFill,green] var edited = sourceFill(3,green);
    [memFree,green] memFree(green);
    [edited,load32,layerRead,paintUndo,oraSourceCheck,proof] if (!edited || load32(layerRead(2),4*69)!=4278255360 || !paintUndo() || !oraSourceCheck(proof)) { [] return 20; }
    [matteAction,layerSlot,ns,draftTickAt,dir] if (!matteAction(layerSlot(2),0,3,ns("暫存")) || !matteAction(layerSlot(2),0,3,ns("副本遮罩")) ||
        draftTickAt(1,dir) || draftTickAt(60000000001,dir)!=1) { [] return 21; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [createCanvas,restoreDraft,draft,sourcePool,projectDirty,oraSourceCheck,proof] var restored = createCanvas(1,1,0) && restoreDraft(draft) && sourcePool[1]==2 && projectDirty() && oraSourceCheck(proof);
    [draftEnd] draftEnd();
    [restored] if (!restored) { [] return 22; }
    // Deleting a source and reusing its slot must not reconnect either
    // end of a dangling chain during load. Manual relinking still works.
    [layerSelect] layerSelect(3);
    [layerDelete,layerAdd,cloneLayerSource,saveORA,project,loadORA,cloneLayerCount,load32,layerRead,cloneLayerSet] if (!layerDelete() || !layerAdd() || cloneLayerSource(1)!= -1 ||
        !saveORA(project) || !loadORA(project) || cloneLayerSource(1)!= -1 ||
        cloneLayerSource(2)!=1 || cloneLayerCount()!=2 || load32(layerRead(2),4*69) ||
        !cloneLayerSet(1,0,0,0,0) || !load32(layerRead(2),4*69)) { [] return 23; }
    [oraSourceRollback,files] return oraSourceRollback(files);
}
unverified proc testOraSources() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,msg2,msg4,oraSourceRoundtrip,put] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,msg,manager,classOf] var dir = msg2(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:isDirectory:",msg(msg(classOf("NSUUID"),"UUID"),"UUIDString"),1);
    [msg4,manager,dir] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 3; }
    [oraSourceRoundtrip,dir,manager] var result = oraSourceRoundtrip(dir,manager);
    [msg2,manager,dir] if (!msg2(manager,"removeItemAtURL:error:",dir,0)) { [] return 4; }
    [msg,pool] msg(pool,"drain");
    [result] if (!result) { [put] put("ORA editable clones, fills, detached files, geometry, recovery and malformed source rollback OK\n"); }
    [result] return result;
}
