// Three independent blends: masked green over transparent black, that
// isolated group over opaque red, then the masked parent over the backdrop.
// Check every pixel against explicit composition with every blend mode.
unverified proc checkFolderSamples() uses [layerPointer,paper,docTiles,layerTile,load32,docBytes,folderPixel,brushTile,docWidth,layerOver,transparentPaper,transparentOver,layerMode,folderMode] {
    [] var i = 0;
    [i,docTiles] while (i<docTiles()) {
        [layerTile,i] layerTile(i);
        [i] i = i+1;
    }
    [layerPointer] var base = layerPointer(0);
    [layerPointer] var red = layerPointer(1);
    [layerPointer] var green = layerPointer(2);
    [layerPointer] var stencil = layerPointer(3);
    [] i = 0;
    [i,docBytes] while (i<docBytes()) {
        [load32,stencil,i] var mask = load32(stencil,i)/16777216;
        [load32,green,i,transparentOver,layerMode,mask] var above = transparentOver(0,load32(green,i),mask*78,layerMode(2));
        [load32,red,i,transparentOver,above,folderMode] var group = transparentOver(load32(red,i),above,255*61,folderMode(2));
        [transparentPaper,layerOver,load32,base,i] var back = layerOver(transparentPaper() ? 0 : 4294967295,load32(base,i),100,0,0,0);
        [layerOver,back,group,stencil,i,folderMode] var expected = layerOver(back,group,53,folderMode(1),stencil,i);
        [expected,load32,paper,i] if (expected!=load32(paper[0],i)) { [] return 1001; }
        [brushTile,i,docWidth] var tile = brushTile(i/4%docWidth(),i/4/docWidth());
        [expected,folderPixel,i,tile] if (expected!=folderPixel(i,tile)) { [] return 1002; }
        [i] i = i+4;
    }
    [] return 0;
}

unverified proc checkFolderStroke() uses [createCanvas,bucket,layerAdd,layerSetOpacity,layerSetMode,insertRaster,layerToggle,layerSelect,bindMask,store32,docBytes,msg,msg1,classOf,folderInit,folderConnect,folderReset,setPaperTransparent,checkFolderSamples,paintLineDown,paintMove,paintUp,paintUndo,paintRedo,copyMem,paper,abiCall,symbol] {
    [createCanvas,bucket,layerAdd,layerSetOpacity] if (createCanvas(67,69,1)!=1 ||
        !bucket(0,0,255,50) || !layerAdd() || !bucket(0,0,16711680,100) || !layerAdd() ||
        !bucket(0,0,65280,50) || !layerSetOpacity(78)) { [] return 1003; }
    [msg,msg1,classOf,docBytes] var tmp = msg(msg1(classOf("NSMutableData"),"dataWithLength:",docBytes()),"mutableBytes");
    [tmp] if (!tmp) { [] return 1004; }
    [] var i = 0;
    [i,docBytes] while (i<docBytes()) {
        [store32,tmp,i] store32(tmp,i,i/4%256*16777216);
        [i] i = i+4;
    }
    [insertRaster,tmp,layerToggle,layerSelect,bindMask] if (!insertRaster(tmp) ||
        !layerToggle(3) || !layerSelect(2) || !bindMask(3)) { [] return 1005; }
    [] i = 0;
    [i] while (i<24) {
        [folderReset] folderReset();
        [folderInit,folderConnect,i] if (!folderInit(1,0,53,i%12,1,4) ||
            !folderInit(2,1,61,(i+1)%12,1,0) || !folderConnect(1,1) || !folderConnect(2,2)) { [] return 1006; }
        [layerSetMode,i,setPaperTransparent] if (!layerSetMode((i+2)%12) || !setPaperTransparent(i/12)) { [] return 1007; }
        [checkFolderSamples] var status = checkFolderSamples();
        [status] if (status) { [status] return status; }
        [i] i = i+1;
    }
    // This line crosses both tile seams. Compare the live brush result
    // with a full repaint, and again after an undo/redo transaction.
    [paintLineDown,paintMove,paintUp] if (!paintLineDown(0,0,2,255,80) || !paintMove(66,68) || !paintUp()) { [] return 1008; }
    [copyMem,tmp,paper,docBytes] copyMem(tmp,paper[0],docBytes());
    [checkFolderSamples,abiCall,symbol,tmp,paper,docBytes] if (checkFolderSamples() ||
        abiCall(symbol("memcmp"),tmp,paper[0],docBytes(),0,0,0,0)) { [] return 1009; }
    [paintUndo,paintRedo,abiCall,symbol,tmp,paper,docBytes] if (!paintUndo() || !paintRedo() ||
        abiCall(symbol("memcmp"),tmp,paper[0],docBytes(),0,0,0,0)) { [] return 1010; }
    [] return 0;
}

// 4623 samples span one complete export run and a partial tail. The
// source changes by a single 16-bit step, invisible in most preview pixels.
unverified proc checkFolderDepth16() uses [createCanvas,bucket,layerAdd,layerToggle,docBytes,deepComposite,deepBind,load32,store32,msg,msg1,classOf,folderInit,folderConnect,folderBindMask] {
    [createCanvas,bucket,layerToggle,layerAdd] if (createCanvas(67,69,1)!=1 || !bucket(0,0,16777215,100) ||
        !layerToggle(0) || !layerAdd()) { [] return 1011; }
    [docBytes] var bytes = docBytes()*2;
    [msg1,classOf,bytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",bytes);
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf,bytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",bytes),"mutableBytes");
    [raw,out] if (!raw || !out) { [] return 1012; }
    [] var i = 0;
    [i,bytes] while (i<bytes) {
        [store32,raw,i] store32(raw,i,12345+i/8+18243*65536);
        [store32,raw,i] store32(raw,i+4,22567+32771*65536);
        [i] i = i+8;
    }
    [folderInit,folderConnect,deepBind,data] if (!folderInit(1,0,100,0,1,0) || !folderInit(2,1,100,0,1,0) ||
        !folderConnect(1,2) || !deepBind(data,1,100,100,100)) { [] return 1013; }
    [deepComposite,out] if (!deepComposite(out,0)) { [] return 1014; }
    [] i = 0;
    [i,bytes] while (i<bytes) {
        [load32,out,i,raw] if (load32(out,i)!=load32(raw,i) || load32(out,i+4)!=load32(raw,i+4)) { [] return 1015; }
        [i] i = i+8;
    }
    // Hide the source and use its raw alpha on the white nested group.
    [folderConnect,layerToggle,folderBindMask,deepComposite,out] if (!folderConnect(0,2) || !folderConnect(1,0) ||
        !layerToggle(1) || !layerToggle(0) || !folderBindMask(1,1) || !deepComposite(out,0)) { [] return 1016; }
    [] i = 0;
    [i,bytes] while (i<bytes) {
        [load32,out,i] if (load32(out,i)!=32771*65537 || load32(out,i+4)!=32771*65537) { [] return 1017; }
        [i] i = i+8;
    }
    [] return 0;
}

unverified proc checkFolderDepthLimit() uses [createCanvas,layerAdd,bucket,folderInit,folderConnect,folderPixel,folderToggle,layerTile,load32,paper] {
    [createCanvas] if (createCanvas(1,1,1)!=1) { [] return 1018; }
    [] var i = 0;
    [i] while (i<12) {
        [layerAdd,i,bucket,folderInit,folderConnect] if ((i && !layerAdd()) || !bucket(0,0,i,100) ||
            !folderInit(i+1,i,100,0,1,0) || !folderConnect(i,i+1)) { [] return 1019; }
        [i] i = i+1;
    }
    [layerTile] layerTile(0);
    [folderPixel,paper,load32] if (folderPixel(0,0)!=4278190091 || load32(paper[0],0)!=4278190091) { [] return 1020; }
    [folderToggle,folderPixel,paper,load32] if (!folderToggle(2) || folderPixel(0,0)!=4278190080 ||
        load32(paper[0],0)!=4278190080 || !folderToggle(1) || folderPixel(0,0) || load32(paper[0],0)) { [] return 1021; }
    [] return 0;
}

unverified proc checkFolderRender() uses [checkFolderStroke,checkFolderDepth16,checkFolderDepthLimit,deepReset] {
    [checkFolderStroke] var result = checkFolderStroke();
    [result] if (!result) { [checkFolderDepth16] result = checkFolderDepth16(); [deepReset] deepReset(); }
    [result] if (!result) { [checkFolderDepthLimit] result = checkFolderDepthLimit(); }
    [result] return result;
}
