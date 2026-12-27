// Exercise the real exporters and decoders. Probe asymmetric coordinates
// so a flipped vector transform cannot accidentally pass.
unverified proc sheet16(url,kind,visible) uses [exportImage,deepInput,readLocalFile,msg,load32] {
    [exportImage,url,kind] if (!exportImage(url,kind,100)) { [] return 0; }
    [msg,deepInput,readLocalFile,url] var ptr = msg(deepInput(readLocalFile(url)),"bytes");
    [ptr,load32] if (!ptr || load32(ptr,4) || load32(ptr,8*(30*64+45)+4)) { [] return 0; }
    [load32,ptr] var alpha = load32(ptr,8*(7*64+6)+4)/65536;
    [alpha] if (alpha<32000 || alpha>33500) { [] return 0; }
    [visible] var expected = visible ? 4294901760 : 0;
    [ptr,load32,expected] return load32(ptr,8*(9*64+45))==expected && load32(ptr,8*(9*64+45)+4)==expected;
}

unverified proc checkTransparency(url) uses [createCanvas,afterOpen,projectDirty,transparentPaper,state,load32,shapeDraw,layerAdd,togglePaper,paintUndo,paintRedo,saveORA,loadORA,saveKRA,loadKRA,rasterOffset,enterVectorEdit,vectorAdd,leaveVectorMode,sheet16,exportImage,loadImageDocument,docWidth,docHeight,layerPointer,checkSheetBounds,checkKraSheet] {
    [createCanvas] if (createCanvas(64,40,1)!=1) { [] return 180; }
    [afterOpen] afterOpen(9,900,580);
    [projectDirty,transparentPaper,state,load32] if (projectDirty() || !transparentPaper() || load32(state[9],0)) { [] return 181; }
    [shapeDraw,layerAdd] if (!shapeDraw(8,2,2,18,15,0,16711680,50) || !layerAdd() ||
        !shapeDraw(8,10,5,32,23,0,255,100)) { [] return 182; }
    [load32,state,rasterOffset] var red = load32(state[9],rasterOffset(6,7));
    [red,togglePaper,load32,state,paintUndo,paintRedo] if (red/16777216<126 || red/16777216>129 ||
        !togglePaper() || load32(state[9],0)!=4294967295 || !paintUndo() || load32(state[9],0) ||
        !paintRedo() || load32(state[9],0)!=4294967295 || !paintUndo()) { [] return 183; }
    [saveORA,url,createCanvas,transparentPaper,loadORA,state,load32,rasterOffset,red] if (!saveORA(url) ||
        !createCanvas(1,1,0) || transparentPaper() || !loadORA(url) || !transparentPaper() || load32(state[9],0) ||
        load32(state[9],rasterOffset(6,7))!=red) { [] return 184; }
    [saveKRA,url,createCanvas,transparentPaper,loadKRA,state,load32,rasterOffset,red] if (!saveKRA(url) ||
        !createCanvas(3,4,0) || !loadKRA(url) || !transparentPaper() || load32(state[9],0) ||
        load32(state[9],rasterOffset(6,7))!=red) { [] return 185; }
    [afterOpen] afterOpen(12,900,580);
    [enterVectorEdit] enterVectorEdit();
    [vectorAdd,load32,state,rasterOffset] if (!vectorAdd(8,40,4,55,17,0,65280,100) ||
        load32(state[9],rasterOffset(45,9))) { [] return 186; }
    [checkKraSheet,url] if (!checkKraSheet(url,1)) { [] return 205; }
    [sheet16,url] if (!sheet16(url,5,1)) { [] return 187; }
    [sheet16,url] if (!sheet16(url,2,1)) { [] return 188; }
    [leaveVectorMode] leaveVectorMode();
    [checkKraSheet,url] if (!checkKraSheet(url,0)) { [] return 206; }
    [sheet16,url] if (!sheet16(url,5,0)) { [] return 189; }
    [enterVectorEdit] enterVectorEdit();
    [exportImage,url,loadImageDocument,transparentPaper,docWidth,docHeight] if (!exportImage(url,0,200) ||
        !loadImageDocument(url,0) || !transparentPaper() || docWidth()!=128 || docHeight()!=80) { [] return 190; }
    [load32,layerPointer,rasterOffset] if (load32(layerPointer(0),0) ||
        load32(layerPointer(0),rasterOffset(90,18))!=4278255360 ||
        load32(layerPointer(0),rasterOffset(90,60))) { [] return 191; }
    [afterOpen] afterOpen(16,900,580);
    [exportImage,url,loadImageDocument,transparentPaper] if (!exportImage(url,1,100) ||
        !loadImageDocument(url,0) || transparentPaper()) { [] return 192; }
    [load32,layerPointer,rasterOffset] var white = load32(layerPointer(0),rasterOffset(105,70));
    [white] if (white%256<245 || white/256%256<245 || white/65536%256<245) { [] return 193; }
    [checkSheetBounds,url] return checkSheetBounds(url);
}

// Reopen the rasterized copy, check its extra plane and merged preview,
// then restore the original two paint layers and editable vector sheet.
unverified proc checkKraSheet(url,shown) uses [saveKRA,layerCount,layerPointer,readProjectFile,unpackRasterZip,msg1,ns,oraDecodePNG,memAlloc,docBytes,memFree,oraDrawLayer,releaseImage,load32,rasterOffset,loadKRA,state,layerVisible,layerDelete,layerSelect] {
    [saveKRA,url,layerCount] if (!saveKRA(url) || layerCount()!=2) { [] return 0; }
    [unpackRasterZip,readProjectFile,url] var members = unpackRasterZip(readProjectFile(url),1);
    [oraDecodePNG,msg1,members,ns] var img = oraDecodePNG(msg1(members,"objectForKey:",ns("mergedimage.png")));
    [img] if (!img) { [] return 0; }
    [rasterOffset] var off = rasterOffset(45,9);
    [shown] var expected = shown ? 4278255360 : 0;
    [memAlloc,docBytes] var ptr = memAlloc(docBytes());
    [ptr,oraDrawLayer,img,load32,off,expected] var ok = ptr && oraDrawLayer(img,ptr,0,0) && load32(ptr,off)==expected;
    [releaseImage,img] releaseImage(img);
    [ptr] if (ptr) { [memFree,ptr] memFree(ptr); }
    [ok,loadKRA,url,layerCount,load32,state,off,expected,layerPointer,layerVisible,shown] if (!ok ||
        !loadKRA(url) || layerCount()!=3 || load32(state[9],off)!=expected ||
        load32(layerPointer(2),off)!=4278255360 || layerVisible(2)!=shown) { [] return 0; }
    [layerSelect] layerSelect(2);
    [layerDelete,layerCount] return layerDelete() && layerCount()==2;
}

unverified proc checkSheetBounds(url) uses [createCanvas,afterOpen,enterVectorEdit,vectorAdd,exportImage,loadImageDocument,docWidth,docHeight,transparentPaper,layerPointer,load32,rasterOffset] {
    [createCanvas] if (createCanvas(511,513,1)!=1) { [] return 202; }
    [afterOpen] afterOpen(9,900,580);
    [enterVectorEdit] enterVectorEdit();
    [vectorAdd,exportImage,url,loadImageDocument] if (!vectorAdd(8,0,0,510,512,0,16711680,100) ||
        !exportImage(url,0,50) || !loadImageDocument(url,0)) { [] return 203; }
    [docWidth,docHeight,transparentPaper,layerPointer,load32,rasterOffset] if (docWidth()!=256 || docHeight()!=257 ||
        transparentPaper() || load32(layerPointer(0),0)!=4294901760 ||
        load32(layerPointer(0),rasterOffset(255,256))!=4294901760) { [] return 204; }
    [] return 0;
}

unverified proc checkHolds(url) uses [createCanvas,afterOpen,changeCelHold,celHold,paintUndo,paintRedo,layerDuplicate,layerAdd,layerShift,saveORA,loadORA,layerSelect,timeline,timelineCommand,advanceFrame,displayedFrame,frameRate,gifTicks,layerActive,projectDirty] {
    [createCanvas] if (createCanvas(8,8,1)!=1) { [] return 194; }
    [afterOpen] afterOpen(9,900,580);
    [changeCelHold,projectDirty,paintUndo,paintRedo,celHold] if (changeCelHold(0) || changeCelHold(241) ||
        changeCelHold(1) || projectDirty() || !changeCelHold(2) || !projectDirty() || !paintUndo() ||
        celHold(0)!=1 || projectDirty() || !paintRedo() || celHold(0)!=2) { [] return 195; }
    [layerDuplicate,celHold,changeCelHold,layerAdd,layerShift] if (!layerDuplicate() || celHold(1)!=2 ||
        !changeCelHold(4) || !layerAdd() || celHold(2)!=1 || !changeCelHold(3) || !layerShift(-1)) { [] return 196; }
    [saveORA,url,loadORA,celHold,createCanvas] if (!saveORA(url) || !createCanvas(2,2,0) ||
        celHold(0)!=1 || !loadORA(url) || celHold(0)!=2 || celHold(1)!=3 || celHold(2)!=4) { [] return 197; }
    [gifTicks] if (gifTicks(0,12)!=17 || gifTicks(1,12)!=25 || gifTicks(2,12)!=33) { [] return 198; }
    [timeline] timeline[7] = 0;
    [timeline] timeline[8] = 0;
    [layerSelect] layerSelect(0);
    [timelineCommand] timelineCommand(1);
    [timeline] var next = timeline[4];
    [frameRate] var tick = 1000000000/frameRate();
    [advanceFrame,next,displayedFrame,timeline,tick] if (advanceFrame(next-1) || !advanceFrame(next) ||
        displayedFrame()!=1 || timeline[4]!=next+3*tick) { [] return 199; }
    [advanceFrame,next,tick,displayedFrame,timeline] if (!advanceFrame(next+9003*tick) ||
        displayedFrame()!=2 || timeline[4]!=next+9007*tick) { [] return 200; }
    [timelineCommand] timelineCommand(1);
    [timeline] timeline[8] = 1;
    [layerSelect] layerSelect(0);
    [timelineCommand] timelineCommand(1);
    [timeline] next = timeline[4];
    [next,tick,advanceFrame,timeline,displayedFrame,layerActive] if (!advanceFrame(next+3*tick) ||
        displayedFrame()!=2 || !timeline[1] || advanceFrame(next+7*tick-1) ||
        !advanceFrame(next+7*tick) || timeline[1] || layerActive()!=2) { [] return 201; }
    [timeline] timeline[8] = 0;
    [timelineCommand] timelineCommand(0);
    [] return 0;
}

// Exercise the same still/animation dispatch as Finder and the File menu.
// Restoring the timeline is view state. It must never restart playback.
unverified proc checkAnimationOpen(url) uses [createCanvas,afterOpen,layerAdd,changeCelHold,saveAPNG,openImageFile,timeline,frameRate,layerCount,celHold,projectDirty,saveORA,loadORA,saveGIF] {
    [createCanvas,layerAdd,changeCelHold,saveAPNG,url] if (createCanvas(14,8,1)!=1 ||
        !changeCelHold(2) || !layerAdd() || !saveAPNG(url,24)) { [] return 207; }
    [createCanvas,openImageFile,url] if (!createCanvas(2,2,0) || openImageFile(url,0)!=2) { [] return 208; }
    [afterOpen] afterOpen(40,900,580);
    [timeline,frameRate,layerCount,celHold,projectDirty] if (!timeline[0] || timeline[1] || frameRate()!=24 ||
        layerCount()!=2 || celHold(0)!=2 || celHold(1)!=1 || projectDirty()) { [] return 209; }
    [saveORA,url,createCanvas] if (!saveORA(url) || !createCanvas(4,4,0)) { [] return 210; }
    [afterOpen] afterOpen(9,900,580);
    [timeline,loadORA,url] if (timeline[0] || !loadORA(url)) { [] return 211; }
    [afterOpen] afterOpen(8,900,580);
    [timeline,frameRate,celHold,projectDirty] if (!timeline[0] || timeline[1] || frameRate()!=24 ||
        celHold(0)!=2 || celHold(1)!=1 || projectDirty()) { [] return 212; }
    [saveGIF,url,openImageFile] if (!saveGIF(url,24) || openImageFile(url,0)!=2) { [] return 213; }
    [afterOpen] afterOpen(40,900,580);
    [timeline,projectDirty,layerCount] if (!timeline[0] || timeline[1] || projectDirty() || layerCount()!=2) { [] return 214; }
    [] return 0;
}
