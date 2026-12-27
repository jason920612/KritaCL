// Selection .ora tests own one temporary URL. The standalone archive
// fixtures have no active editor, so these use the real workspace model.
unverified proc oraSelectionShapes(url) uses [createCanvas,vectorReset,markProjectSaved,saveORA,oraUnpack,readProjectFile,oraXML,msg,msg1,ns,selectBox,loadORA,selection,selectMap,canSelectUndo,canSelectRedo,projectDirty,layerCount,selectEllipse,selectionLeft,selectionRight,selectionWeight] {
    [vectorReset] vectorReset();
    [createCanvas,markProjectSaved,saveORA,url] if (createCanvas(19,31,1)!=1 ||
        !markProjectSaved() || !saveORA(url)) { [] return 1370; }
    [oraUnpack,readProjectFile,url] var files = oraUnpack(readProjectFile(url));
    [oraXML,msg1,files,ns] var root = oraXML(msg1(files,"objectForKey:",ns("stack.xml")));
    [root,msg,files,msg1,ns] if (!root || msg(files,"count")!=6 ||
        msg1(root,"attributeForName:",ns("kritacl:selection")) ||
        msg1(files,"objectForKey:",ns("KritaCL/selection.bin"))) { [] return 1371; }
    [selectBox,loadORA,url,selection,canSelectUndo,canSelectRedo] if (!selectBox(1,1,1,1) ||
        !loadORA(url) || selection[0] || canSelectUndo() || canSelectRedo()) { [] return 1372; }
    [selectBox,projectDirty,saveORA,url,createCanvas,loadORA] if (!selectBox(18,30,0,7) ||
        projectDirty() || !saveORA(url) || projectDirty() || createCanvas(1,1,0)!=1 ||
        !loadORA(url)) { [] return 1373; }
    [layerCount,selection,selectMap,projectDirty,canSelectUndo,canSelectRedo] if (layerCount()!=1 ||
        !selection[0] || selection[5] || selection[1] || selection[2]!=7 || selection[3]!=18 ||
        selection[4]!=30 || selectMap[0] || projectDirty() || canSelectUndo() || canSelectRedo()) { [] return 1374; }
    // The empty first row of this thin ellipse is part of the marquee,
    // even though it would be lost if saved using a tight pixel mask.
    [selectEllipse,saveORA,url,selectBox,loadORA] if (!selectEllipse(9,0,10,30) ||
        !saveORA(url) || !selectBox(0,0,0,0) || !loadORA(url)) { [] return 1375; }
    [selection,selectMap,selectionLeft,selectionRight,selectionWeight,projectDirty,canSelectUndo] if (
        !selection[0] || selection[5]!=1 || selection[1]!=9 || selection[2] || selection[3]!=10 ||
        selection[4]!=30 || selectMap[0] || selectionLeft(0)<=selectionRight(0) ||
        selectionWeight(9,15)!=255 || projectDirty() || canSelectUndo()) { [] return 1376; }
    [] return 0;
}

// Rebuild valid ZIP checksums around invalid selection content. Keep all
// paint data identical except in the final case, where a late PNG error
// must release the temporary map without disturbing the live selection.
unverified proc oraSelectionFixture(url,files,mode) uses [msg,msg1,msg2,classOf,ns,oraXML,store32,oraSelectionCRC,zipEntry,zipFinish] {
    [oraXML,msg1,files,ns] var root = oraXML(msg1(files,"objectForKey:",ns("stack.xml")));
    [msg1,root,ns] var attr = msg1(root,"attributeForName:",ns("kritacl:selection"));
    [mode] if (mode==0) { [msg1,attr,ns] msg1(attr,"setStringValue:",ns("data/layer0.png")); }
    [mode] if (mode==1) { [msg1,root,ns] msg1(root,"removeAttributeForName:",ns("kritacl:selection")); }
    [msg1,msg,root] var xml = msg1(msg(root,"XMLString"),"dataUsingEncoding:",4);
    [msg1,classOf,files,ns] var data = msg1(classOf("NSMutableData"),"dataWithData:",
        msg1(files,"objectForKey:",ns("KritaCL/selection.bin")));
    [msg,data] var p = msg(data,"mutableBytes");
    [p,msg,data] if (!p || msg(data,"length")!=325) { [] return 0; }
    [mode] if (mode==3) { [msg1,data] msg1(data,"setLength:",324); }
    [mode] if (mode==4) { [store32,p] store32(p,48,0); }
    [mode] if (mode==5) { [store32,p] store32(p,0,0); }
    [mode] if (mode==6) { [store32,p] store32(p,4,16); }
    [mode] if (mode==7) { [store32,p] store32(p,12,3); }
    [mode] if (mode==8) { [store32,p] store32(p,28,17); }
    [mode] if (mode==9) { [store32,p] store32(p,16,1); }
    [mode] if (mode==10) { [msg2,data] msg2(data,"resetBytesInRange:",32,289); }
    [mode] if (mode>=5 && mode<=10) { [store32,p,oraSelectionCRC] store32(p,321,oraSelectionCRC(p,321)); }
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,files,ns] var mime = msg1(files,"objectForKey:",ns("mimetype"));
    [msg1,files,ns,mode] var layer = msg1(files,"objectForKey:",ns(mode==11 ? "mimetype" : "data/layer0.png"));
    [msg1,files,ns] var white = msg1(files,"objectForKey:",ns("data/paper.png"));
    [zipEntry,archive,dir,mime,xml,layer,white,mode,data,zipFinish,msg2,url] return
        zipEntry(archive,dir,"mimetype",mime) && zipEntry(archive,dir,"stack.xml",xml) &&
        zipEntry(archive,dir,"data/layer0.png",layer) && zipEntry(archive,dir,"data/paper.png",white) &&
        (mode==2 || zipEntry(archive,dir,"KritaCL/selection.bin",data)) &&
        zipFinish(archive,dir,mode==2 ? 4 : 5) && msg2(archive,"writeToURL:atomically:",url,1);
}

unverified proc oraSelectionRollback(url) uses [oraUnpack,readProjectFile,oraSelectionFixture,loadORA,createCanvas,bucket,selectBox,selectCombine,selectUndo,selectMap,canSelectUndo,canSelectRedo,docWidth,docHeight,selectionWeight,load32,layerPointer,paintUndo] {
    [oraUnpack,readProjectFile,url] var files = oraUnpack(readProjectFile(url));
    // First require the unchanged repacked fixture to load.
    [files,oraSelectionFixture,url,loadORA] if (!files || !oraSelectionFixture(url,files,-1) || !loadORA(url)) { [] return 1382; }
    [createCanvas,bucket,selectBox,selectCombine,selectUndo] if (createCanvas(11,5,1)!=1 ||
        !bucket(0,0,16711680,100) || !selectBox(0,0,8,4) || !selectCombine(2,1,4,4,0,2) ||
        !selectBox(1,1,1,1) || !selectUndo()) { [] return 1383; }
    [selectMap] var map = selectMap[0];
    [selectMap] var revisionBefore = selectMap[1];
    [] var mode = 0;
    [mode] while (mode<=11) {
        [oraSelectionFixture,url,files,mode,loadORA] if (!oraSelectionFixture(url,files,mode) ||
            loadORA(url)) { [mode] return 1384+mode; }
        [docWidth,docHeight,selectMap,map,revisionBefore,selectionWeight,canSelectUndo,canSelectRedo,load32,layerPointer] if (
            docWidth()!=11 || docHeight()!=5 || selectMap[0]!=map || selectMap[1]!=revisionBefore ||
            selectionWeight(3,2) || selectionWeight(8,4)!=255 || !canSelectUndo() || !canSelectRedo() ||
            load32(layerPointer(0),0)!=4294901760) { [] return 1396; }
        [mode] mode = mode+1;
    }
    [paintUndo] return paintUndo() ? 0 : 1396;
}

unverified proc oraSelectionWeights(url) uses [createCanvas,memAlloc,maskByte,applyMask,saveORA,loadORA,selectMap,selection,selectionWeight,canSelectUndo,canSelectRedo,projectDirty,load32,oraSelectionRollback] {
    [createCanvas] if (createCanvas(17,17,1)!=1) { [] return 1377; }
    [memAlloc] var weights = memAlloc(289+4);
    [weights] if (!weights) { [] return 1377; }
    [] var i = 0;
    [i] while (i<256) {
        [maskByte,weights,i] maskByte(weights,i,i);
        [i] i = i+1;
    }
    [maskByte,weights] maskByte(weights,288,1);
    [applyMask,weights,saveORA,url,createCanvas,loadORA] if (!applyMask(weights,0) || !saveORA(url) ||
        createCanvas(1,1,0)!=1 || !loadORA(url)) { [] return 1378; }
    [selection,selectMap,load32,canSelectUndo,canSelectRedo,projectDirty] if (selection[5]!=2 ||
        !selectMap[0] || load32(selectMap[0],288)!=1 || canSelectUndo() || canSelectRedo() ||
        projectDirty()) { [] return 1379; }
    [] i = 0;
    [i] while (i<256) {
        [selectionWeight,i] if (selectionWeight(i%17,i/17)!=i) { [] return 1380; }
        [i] i = i+1;
    }
    [oraSelectionRollback,url] return oraSelectionRollback(url);
}

// The 12 paint planes plus paper, preview, thumbnail, metadata, deep
// source, vectors and selection occupy exactly 20 ZIP entries.
unverified proc oraSelectionCapacity(url) uses [createCanvas,layerCount,layerAdd,folderCreate,folderCount,msg1,classOf,docBytes,deepBind,vectorAdd,selectBox,selectFeather,selectionWeight,msg2,selectMap,saveORA,oraZipLayout,readProjectFile,loadORA,vectorCount,deepSource,abiCall,symbol,msg,canSelectUndo,projectDirty,vectorReset,selectCombine,load32] {
    [createCanvas] if (createCanvas(23,15,1)!=1) { [] return 1381; }
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 1381; }
    }
    [msg1,classOf,docBytes] var deep = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [folderCreate,deepBind,deep,vectorAdd,selectBox,selectFeather] if (!folderCreate() || !folderCreate() ||
        !deepBind(deep,0,100,100,100) ||
        !vectorAdd(8,2,2,15,11,0,255,80) || !selectBox(4,4,17,10) || !selectFeather(2)) { [] return 1381; }
    [selectionWeight] var edge = selectionWeight(4,7);
    [msg2,classOf,selectMap] var before = msg2(classOf("NSData"),"dataWithBytes:length:",selectMap[0],345);
    [edge,before,saveORA,url,oraZipLayout,readProjectFile,createCanvas,loadORA] if (edge<=0 || edge>=255 ||
        !before || !saveORA(url) || oraZipLayout(readProjectFile(url),0)!=20 ||
        createCanvas(1,1,0)!=1 || !loadORA(url)) { [] return 1397; }
    [layerCount,folderCount,vectorCount,deepSource,selectMap,abiCall,symbol,msg,before,canSelectUndo,projectDirty] if (
        layerCount()!=12 || folderCount()!=2 || vectorCount()!=1 || !deepSource[0] || !selectMap[0] ||
        abiCall(symbol("memcmp"),selectMap[0],msg(before,"bytes"),345,0,0,0,0) ||
        canSelectUndo() || projectDirty()) { [] return 1398; }
    [vectorReset] vectorReset();
    // The full 4 MiB map ends on the last pixel, followed by zero padding.
    [createCanvas,selectBox,selectCombine,saveORA,url,loadORA,selectMap,load32,selectionWeight] if (
        createCanvas(4096,1024,1)!=1 || !selectBox(0,0,4095,1023) ||
        !selectCombine(0,1,4095,1022,0,2) || !saveORA(url) || createCanvas(1,1,0)!=1 ||
        !loadORA(url) || !selectMap[0] || load32(selectMap[0],4194303)!=255 ||
        selectionWeight(2048,512) || selectionWeight(0,0)!=255) { [] return 1399; }
    [] return 0;
}

unverified proc checkOraSelection() uses [msg,msg1,msg2,classOf,ns,oraSelectionShapes,oraSelectionWeights,oraSelectionCapacity,oraLongEdge] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [oraSelectionShapes,url] var status = oraSelectionShapes(url);
    [status] if (!status) { [oraSelectionWeights,url] status = oraSelectionWeights(url); }
    [status] if (!status) { [oraSelectionCapacity,url] status = oraSelectionCapacity(url); }
    [status] if (!status) { [oraLongEdge,url] status = oraLongEdge(url,7680,65); }
    [status] if (!status) { [oraLongEdge,url] status = oraLongEdge(url,65,7680); }
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [msg,pool] msg(pool,"drain");
    [status] return status;
}

// Exercise both maximum axes with an unaligned tile at the far edge.
// The packed image has 240 tiles, too many for 1 MiB each of RAM and
// scratch. A rejected open must leave the current selection and undo
// history usable, and a failed save must preserve the original archive.
unverified proc oraLongEdge(url,w,h) uses [createCanvas,msg1,classOf,docBytes,msg,abiCall,symbol,store32,deepBind,selectBox,selectCombine,saveORA,readProjectFile,bucket,revision,layerSlot,putSlotMode,swapConfigure,loadORA,swapError,docWidth,docHeight,selectionWeight,paintUndo,selectMap,load32,deepSource,projectDirty] {
    [createCanvas,w,h] if (createCanvas(w,h,1)!=1) { [] return 1401; }
    [msg1,classOf,docBytes] var raw = msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()*2);
    [msg,raw] var ptr = msg(raw,"mutableBytes");
    [ptr] if (!ptr) { [] return 1402; }
    [abiCall,symbol,ptr,docBytes] abiCall(symbol("memset"),ptr,255,docBytes()*2,0,0,0,0);
    [store32,ptr,docBytes] store32(ptr,docBytes()*2-8,54321*65536+12345);
    [deepBind,raw,selectBox,w,h,selectCombine,saveORA,url] if (!deepBind(raw,0,100,100,100) ||
        !selectBox(0,0,w-1,h-1) || !selectCombine(1,1,w-2,h-2,0,2) || !saveORA(url)) { [] return 1403; }
    [readProjectFile,url] var before = readProjectFile(url);
    [before,createCanvas,bucket,selectBox,swapConfigure] if (!before || createCanvas(13,9,1)!=1 ||
        !bucket(0,0,255,100) || !selectBox(1,1,4,3) || !swapConfigure(1,1,0)) { [] return 1404; }
    [revision] var stamp = revision[0];
    [loadORA,url,swapError] var rejected = !loadORA(url) && swapError()==3;
    [swapConfigure,rejected,revision,stamp,docWidth,docHeight,selectionWeight] if (!swapConfigure(256,0,0) ||
        !rejected || revision[0]!=stamp || docWidth()!=13 || docHeight()!=9 ||
        selectionWeight(2,2)!=255 || selectionWeight(0,0)) { [] return 1405; }
    // Simulate an unencodable blend mode without altering the undo ring.
    [putSlotMode,layerSlot] putSlotMode(layerSlot(0),12);
    [saveORA,url] var saved = saveORA(url);
    [putSlotMode,layerSlot] putSlotMode(layerSlot(0),0);
    [saved,msg1,before,readProjectFile,url,revision,stamp,paintUndo] if (saved ||
        !msg1(before,"isEqualToData:",readProjectFile(url)) || revision[0]!=stamp || !paintUndo()) { [] return 1406; }
    [loadORA,url,docWidth,w,docHeight,h,projectDirty,selectMap,load32,selectionWeight,deepSource,msg,docBytes] return
        loadORA(url) && docWidth()==w && docHeight()==h && !projectDirty() && selectMap[0] &&
        load32(selectMap[0],w*h-1)==255 && !selectionWeight(w/2,h/2) && selectionWeight(0,0)==255 &&
        deepSource[0] && load32(msg(deepSource[0],"bytes"),docBytes()*2-8)==54321*65536+12345 ? 0 : 1407;
}
