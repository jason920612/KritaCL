// Three samples repeat out of phase with tile edges and the 4096-pixel
// RGBA16 spans. Attach through the real pool so history owns each map.
unverified proc stencilWeight(i) uses [] {
    [i] return i%3==0 ? 0 : i%3==1 ? 128 : 255;
}
unverified proc attachRenderMap(index,value) uses [docBytes,memAlloc,maskByte,stencilWeight,opacityAdopt,layerSlot,memFree,setPaperTransparent,transparentPaper] {
    [docBytes] var n = docBytes()/4;
    [memAlloc,n] var map = memAlloc(n+4);
    [map] if (!map) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [maskByte,map,i,value,stencilWeight] maskByte(map,i,value<0 ? stencilWeight(i) : value);
        [i] i = i+1;
    }
    [opacityAdopt,layerSlot,index,map] if (!opacityAdopt(layerSlot(index),map,0)) { [memFree,map] memFree(map); [] return 0; }
    [setPaperTransparent,transparentPaper] return setPaperTransparent(transparentPaper());
}

unverified proc maskFlatRender() uses [createCanvas,bucket,layerAdd,stackInfo,layerSlot,attachRenderMap,load32,paper,layerPointer,layerToggle,opacityCommand,paintUndo,paintRedo,setPaperTransparent,paintLineDown,paintUp] {
    [createCanvas,bucket,layerAdd] if (createCanvas(66,1,1)!=1 || !bucket(0,0,255,100) ||
        !layerAdd() || !bucket(0,0,16711680,100)) { [] return 1710; }
    // Both tiles are opaque in the original plane. A coverage map
    // must disqualify them from the full-opacity copy shortcut.
    [stackInfo,layerSlot] stackInfo[3050+1152*layerSlot(1)] = 2;
    [stackInfo,layerSlot] stackInfo[3051+1152*layerSlot(1)] = 2;
    [attachRenderMap,load32,paper,layerPointer] if (!attachRenderMap(1,-1) || load32(paper[0],0)!=4278190335 ||
        load32(paper[0],4)!=4286578815 || load32(paper[0],256)!=4286578815 || load32(paper[0],260)!=4294901760 ||
        load32(layerPointer(1),4)!=4294901760) { [] return 1711; }
    [layerToggle,load32,paper] if (!layerToggle(1) || load32(paper[0],4)!=4278190335 ||
        !layerToggle(1) || load32(paper[0],4)!=4286578815) { [] return 1712; }
    [opacityCommand,load32,paper,paintUndo,paintRedo] if (!opacityCommand(4) || load32(paper[0],0)!=4294901760 ||
        !paintUndo() || load32(paper[0],0)!=4278190335 || !paintRedo() || load32(paper[0],4)!=4294901760 ||
        !opacityCommand(4) || load32(paper[0],4)!=4286578815) { [] return 1713; }
    [layerToggle,setPaperTransparent,load32,paper] if (!layerToggle(0) || load32(paper[0],0) ||
        load32(paper[0],4)!=128*16842752 || !setPaperTransparent(0) || load32(paper[0],0)!=4294967295 ||
        load32(paper[0],4)!=4294901760+127*257) { [] return 1714; }
    // Live colour edits still affect the complete raw plane.
    [paintLineDown,load32,layerPointer,paper,paintUp,setPaperTransparent] if (!paintLineDown(1,0,3,65280,100) ||
        load32(layerPointer(1),0)!=4278255360 || load32(paper[0],0)!=4294967295 || !paintUp() ||
        !setPaperTransparent(1) || load32(paper[0],4)!=128*16777472) { [] return 1715; }
    [] return 0;
}

unverified proc maskFolderRender() uses [createCanvas,bucket,attachRenderMap,layerToggle,layerAdd,bindMask,load32,paper,folderInit,folderConnect,setPaperTransparent,opacityCommand,paintLineDown,layerPointer,paintUp,opacityExit,paintUndo,paintRedo] {
    // The hidden source's own black map has no effect on the raw alpha
    // used by a different layer. 128 linked x 128 attached yields 64.
    [createCanvas,bucket,attachRenderMap,layerToggle,layerAdd,bindMask] if (createCanvas(3,1,1)!=1 ||
        !bucket(0,0,255,50) || !attachRenderMap(0,0) || !layerToggle(0) || !layerAdd() ||
        !bucket(0,0,16711680,100) || !attachRenderMap(1,-1) || !bindMask(0)) { [] return 1716; }
    [load32,paper] if (load32(paper[0],0) || load32(paper[0],4)!=64*16842752 ||
        load32(paper[0],8)!=128*16842752) { [] return 1717; }
    [folderInit,folderConnect,setPaperTransparent,load32,paper] if (!folderInit(1,0,50,0,1,0) ||
        !folderInit(2,1,100,0,1,0) || !folderConnect(1,2) || !setPaperTransparent(1) ||
        load32(paper[0],4)!=32*16842752) { [] return 1718; }
    // A live white stroke on the mask reveals the layer. The underlying
    // RGB bytes stay red and linked alpha and group opacity remain active.
    [opacityCommand,paintLineDown,load32,paper,layerPointer,paintUp] if (!opacityCommand(3) ||
        !paintLineDown(1,0,3,16777215,100) || load32(paper[0],4)!=64*16842752 ||
        load32(layerPointer(1),4)!=4294901760 || !paintUp()) { [] return 1719; }
    [opacityExit] opacityExit();
    [setPaperTransparent,paintUndo,paintRedo,load32,paper] if (!setPaperTransparent(1) ||
        load32(paper[0],4)!=64*16842752 || !paintUndo() || load32(paper[0],4)!=32*16842752 ||
        !paintRedo() || load32(paper[0],4)!=64*16842752) { [] return 1720; }
    [] return 0;
}

// Use a native source with values between 8-bit steps. In the second
// half it becomes a hidden, full-precision linked alpha supplier.
unverified proc maskDepthRender() uses [createCanvas,bucket,layerToggle,layerAdd,attachRenderMap,docBytes,msg,msg1,classOf,store32,load32,deepBind,layerSlot,deepComposite,stencilWeight,folderInit,folderConnect,layerSelect,bindMask,layerSetOpacity] {
    [createCanvas,bucket,layerToggle,layerAdd,attachRenderMap] if (createCanvas(67,69,1)!=1 ||
        !bucket(0,0,16777215,100) || !attachRenderMap(0,-1) || !layerToggle(0) ||
        !layerAdd() || !attachRenderMap(1,-1)) { [] return 1721; }
    [docBytes] var bytes = docBytes()*2;
    [msg1,classOf,bytes] var data = msg1(classOf("NSMutableData"),"dataWithLength:",bytes);
    [msg,data] var raw = msg(data,"mutableBytes");
    [msg,msg1,classOf,bytes] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",bytes),"mutableBytes");
    [raw,out] if (!raw || !out) { [] return 1722; }
    [] var i = 0;
    [i,bytes] while (i<bytes) {
        [store32,raw,i] store32(raw,i,12345+i/8+20111*65536);
        [store32,raw,i] store32(raw,i+4,5432+33001*65536);
        [i] i = i+8;
    }
    [deepBind,data,layerSlot,deepComposite,out] if (!deepBind(data,layerSlot(1),100,100,100) || !deepComposite(out,0)) { [] return 1723; }
    [] i = 0;
    [i,bytes] while (i<bytes) {
        [stencilWeight,i] var weight = stencilWeight(i/8);
        [i,weight] var red = ((12345+i/8)*weight+127)/255;
        [load32,out,i,red,weight] if (load32(out,i)!=red+((20111*weight+127)/255)*65536 ||
            load32(out,i+4)!=(5432*weight+127)/255+((33001*weight+127)/255)*65536) { [] return 1724; }
        [i] i = i+8;
    }
    [layerToggle,layerSelect,bindMask,layerSetOpacity,folderInit,folderConnect,deepComposite,out] if (
        !layerToggle(1) || !layerToggle(0) || !layerSelect(0) || !bindMask(1) || !layerSetOpacity(87) ||
        !folderInit(1,0,100,0,1,0) || !folderConnect(0,1) || !deepComposite(out,0)) { [] return 1725; }
    [] i = 0;
    [i,bytes] while (i<bytes) {
        [stencilWeight,i] var expected = ((33001*87*stencilWeight(i/8)+12750)/25500)*65537;
        [load32,out,i,expected] if (load32(out,i)!=expected || load32(out,i+4)!=expected) { [] return 1726; }
        [i] i = i+8;
    }
    [] return 0;
}

// Decode the actual files, including the different transparent and white
// mattes used by APNG and GIF. A deliberate raw-layer PNG stays unmasked.
unverified proc maskOutputCheck(kind) uses [msg,msg1,msg2,classOf,ns,saveAPNG,saveGIF,exportImage,readProjectFile,abiCall,symbol,decodeIncoming,load32,memAlloc,memFree] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns,kind] var url = msg1(base,"URLByAppendingPathExtension:",ns(kind==1 ? "gif" : kind==3 ? "tiff" : "png"));
    [kind,saveAPNG,saveGIF,exportImage,url] var saved = kind==0 ? saveAPNG(url,12) :
        kind==1 ? saveGIF(url,12) : exportImage(url,kind==2 ? 0 : kind==3 ? 2 : kind==4 ? 3 : 5,100);
    [saved,readProjectFile,url] var data = saved ? readProjectFile(url) : 0;
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [data] if (!data) { [] return 0; }
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [memAlloc] var dst = memAlloc(12);
    [dst,abiCall,symbol,source,kind,decodeIncoming] var ok = dst &&
        abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==(kind<2 ? 2 : 1) &&
        decodeIncoming(source,0,dst,3,1);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [ok] if (ok) {
        [kind] var first = kind==1 ? 4294967295 : kind==4 ? 4294901760 : 0;
        [kind] var middle = kind==1 ? 4294901760+127*257 : kind==4 ? 4294901760 : 128*16842752;
        [load32,dst,first,middle] ok = load32(dst,0)==first && load32(dst,4)==middle && load32(dst,8)==4294901760;
    }
    [memFree,dst] memFree(dst);
    [ok] return ok;
}

unverified proc maskCelRender() uses [createCanvas,bucket,attachRenderMap,layerAdd,layerSelect,animationFrame,animationPixels,load32,opacityCommand,maskOutputCheck,bindMask,paintLineDown,paintUp,paintUndo] {
    [createCanvas,bucket,attachRenderMap,layerAdd,layerSelect] if (createCanvas(3,1,1)!=1 ||
        !bucket(0,0,16711680,100) || !attachRenderMap(0,-1) || !layerAdd() || !layerSelect(0)) { [] return 1727; }
    [animationFrame] var frame = animationFrame(0);
    [frame,load32] if (!frame || load32(frame,0) || load32(frame,4)!=128*16842752 ||
        load32(frame,8)!=4294901760) { [] return 1728; }
    [] var kind = 0;
    [kind] while (kind<6) {
        [kind,maskOutputCheck] if (!maskOutputCheck(kind)) { [kind] return 1729+kind; }
        [kind] kind = kind+1;
    }
    [animationPixels] var ghost = animationPixels(1,1);
    [ghost,load32] if (!ghost || load32(ghost,0) || load32(ghost,4)/16777216<43 ||
        load32(ghost,4)/16777216>46 || load32(ghost,8)/16777216<88) { [] return 1735; }
    [opacityCommand,load32,animationPixels] if (!opacityCommand(4) || !load32(animationPixels(1,1),0) ||
        !opacityCommand(4) || load32(animationPixels(1,1),0)) { [] return 1736; }
    // Editing a linked mask source must invalidate its neighboring
    // ghost even before this stroke commits a new document revision.
    [bindMask,layerSelect,animationPixels,load32] if (!bindMask(1) || !layerSelect(1) ||
        load32(animationPixels(1,1),8)) { [] return 1737; }
    [paintLineDown,animationPixels,animationFrame,load32,paintUp,paintUndo] if (!paintLineDown(2,0,3,0,50) ||
        load32(animationPixels(1,1),8)/16777216<=128 || load32(animationFrame(0),4)!=64*16842752 ||
        load32(animationFrame(0),8)!=128*16842752 || !paintUp() || !paintUndo()) { [] return 1738; }
    [] return 0;
}

unverified proc testMaskRender() uses [maskFlatRender,maskFolderRender,maskDepthRender,maskCelRender,createCanvas] {
    [maskFlatRender] var error = maskFlatRender();
    [error] if (!error) { [maskFolderRender] error = maskFolderRender(); }
    [error] if (!error) { [maskDepthRender] error = maskDepthRender(); }
    [error] if (!error) { [maskCelRender] error = maskCelRender(); }
    [error,createCanvas] return error ? error : createCanvas(16,16,1)==1 ? 0 : 1739;
}
