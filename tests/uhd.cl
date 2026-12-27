// Large-canvas milestones in #3. Make all four corners different
// so padding, stride, orientation and edge selection errors are visible.
unverified proc uhdCorners(w,h) uses [docWidth,docHeight,load32,layerPointer] {
    [docWidth,docHeight,w,h] if (docWidth()!=w || docHeight()!=h) { [] return 0; }
    [] var i = 0;
    [i] while (i<4) {
        [i,w,h] var pixel = i%2*(w-1)+i/2*(h-1)*w;
        [load32,layerPointer,pixel,i] if (load32(layerPointer(0),pixel*4)!=4278190080+16711680+i*255) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc uhdExercise(ora,png,w,h) uses [createCanvas,paintLineDown,paintUp,paintUndo,paintRedo,load32,layerPointer,selectWand,selectionWeight,resetSelection,opacityCommand,opacityExit,layerSlot,uhdCorners,canvasTransform,docWidth,docHeight,selectBox,cropCanvas,canvasChange,saveORA,loadORA,exportImage,loadImageDocument,slotMap,docXRes,docYRes,createCanvasPreset,transparentPaper] {
    [w,createCanvasPreset,createCanvas,h] var made = w==3508 ? createCanvasPreset(3,1) : w==7680 ? createCanvasPreset(5,1) : createCanvas(w,h,1);
    [made,docWidth,w,docHeight,h,transparentPaper] if (made!=1 || docWidth()!=w || docHeight()!=h || !transparentPaper()) { [] return 3401; }
    [w] var ppi = w==3508 ? 300000 : 72000;
    [docXRes,ppi,docYRes] if (docXRes()!=ppi || docYRes()!=ppi) { [] return 3412; }
    [] var i = 0;
    [i] while (i<4) {
        [i,w] var x = i%2*(w-1);
        [i,h] var y = i/2*(h-1);
        [paintLineDown,x,y,i,paintUp,paintUndo,load32,layerPointer,paintRedo,w] if (!paintLineDown(x,y,16,16711680+i*255,100) ||
            !paintUp() || !paintUndo() || load32(layerPointer(0),4*(y*w+x)) || !paintRedo()) { [] return 3402; }
        [selectWand,x,y,selectionWeight,w,h] if (!selectWand(x,y,0,1,0) ||
            selectionWeight(x,y)!=255 || selectionWeight(w/2,h/2)) { [] return 3403; }
        [resetSelection] resetSelection();
        [i] i = i+1;
    }
    [uhdCorners,opacityCommand,w,h] if (!uhdCorners(w,h) || !opacityCommand(0)) { [] return 3404; }
    [] i = 0;
    [i] while (i<4) {
        [i,w] var col = i%2*(w-1);
        [i,h] var row = i/2*(h-1);
        [paintLineDown,col,row,paintUp,load32,layerSlot,paintUndo,paintRedo,slotMap,w] if (
            !paintLineDown(col,row,12,0,100) || !paintUp() || load32(slotMap(layerSlot(0)),row*w+col)%256 ||
            !paintUndo() || load32(slotMap(layerSlot(0)),row*w+col)%256!=255 || !paintRedo()) { [] return 3405; }
        [i] i = i+1;
    }
    [opacityExit] opacityExit();
    [canvasTransform,docWidth,docHeight,paintUndo,uhdCorners,h,w,load32,layerPointer] if (!canvasTransform(3) ||
        docWidth()!=h || docHeight()!=w ||
        load32(layerPointer(0),0)!=4294902270 || load32(layerPointer(0),4*(h-1))!=4294901760 ||
        load32(layerPointer(0),4*(w-1)*h)!=4294902525 || load32(layerPointer(0),4*(w*h-1))!=4294902015 ||
        !paintUndo() || !uhdCorners(w,h)) { [] return 3406; }
    [selectBox,cropCanvas,docWidth,docHeight,paintUndo,uhdCorners,w,h] if (!selectBox(123,47,w-343,h-89) ||
        !cropCanvas() || docWidth()!=w-465 || docHeight()!=h-135 || !paintUndo() || !uhdCorners(w,h)) { [] return 3407; }
    [resetSelection] resetSelection();
    [canvasChange,docWidth,docHeight,paintUndo,uhdCorners,w,h] if (!canvasChange(w/2,h/2,2,0) ||
        docWidth()!=w/2 || docHeight()!=h/2 || !paintUndo() || !uhdCorners(w,h)) { [] return 3408; }
    [saveORA,ora,createCanvas,loadORA,uhdCorners,w,h] if (!saveORA(ora) || createCanvas(3,5,0)!=1 ||
        !loadORA(ora) || !uhdCorners(w,h)) { [] return 3409; }
    [docXRes,docYRes,ppi] if (docXRes()!=ppi || docYRes()!=ppi) { [] return 3413; }
    [layerSlot,slotMap] var mask = slotMap(layerSlot(0));
    [mask,load32,w,h] if (!mask || load32(mask,0)%256 || load32(mask,(w-1))%256 ||
        load32(mask,(h-1)*w)%256 || load32(mask,(h-1)*w+(w-1))%256 || load32(mask,w/2-1)%256!=255) { [] return 3410; }
    [opacityCommand,exportImage,png,loadImageDocument,uhdCorners,w,h] if (!opacityCommand(4) ||
        !exportImage(png,0,100) || !loadImageDocument(png,0) || !uhdCorners(w,h)) { [] return 3411; }
    [] return 0;
}

unverified proc testLargeSize(w,h) uses [msg,msg1,msg2,classOf,ns,uhdExercise] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var id = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,id] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",id);
    [msg1,base,ns] var ora = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [msg1,base,ns] var png = msg1(base,"URLByAppendingPathExtension:",ns("png"));
    [uhdExercise,ora,png,w,h] var status = uhdExercise(ora,png,w,h);
    [msg2,manager,ora] msg2(manager,"removeItemAtURL:error:",ora,0);
    [msg2,manager,png] msg2(manager,"removeItemAtURL:error:",png,0);
    [msg,pool] msg(pool,"drain");
    [status] return status;
}


// The widest tile directory is not an exact 8K frame. Width and height
// both leave trailing pixels. The last tile lies beyond index 8191.
// Use the first extension page as well as large and small undo rows.
unverified proc checkTileEdge() uses [validExtent,createCanvas,docTiles,brushTile,tileCapacity,layerCount,layerAdd,paintLineDown,paintUp,slotTag,layerSlot,load32,paper,docBytes,paintUndo,paintRedo,selectBox,historyBytes,historyCursor,revision,tileFailAfter,cropCanvas,swapTakeError,canvasBook,docWidth,docHeight,selectionContains,layerActive,historySpan,pageCharge,layerSetOpacity,layerOpacity] {
    [validExtent,createCanvas,docTiles,brushTile,tileCapacity] if (validExtent(7681,1) || validExtent(1,7681) || validExtent(7680,4321) ||
        validExtent(4321,7680) || createCanvas(4353,7621,1)!=1 ||
        docTiles()!=8280 || brushTile(4352,7620)!=8279 || tileCapacity()<docTiles()) { [] return 3420; }
    [layerCount] while (layerCount()<13) {
        [layerAdd] if (!layerAdd()) { [] return 3421; }
    }
    [] var ink = 4278255360;
    [paintLineDown,paintUp,slotTag,layerSlot,load32,paper,docBytes,ink,paintUndo,paintRedo,selectBox] if (!paintLineDown(4352,7620,2,65280,100) || !paintUp() ||
        !slotTag(layerSlot(12),8279) || load32(paper[0],docBytes()-4)!=ink ||
        !paintUndo() || load32(paper[0],docBytes()-4) || !paintRedo() ||
        load32(paper[0],docBytes()-4)!=ink || !selectBox(4344,7614,4352,7620)) { [] return 3422; }
    [historyBytes] var before = historyBytes();
    [historyCursor] var head = historyCursor[0];
    [revision] var rev = revision[0];
    [tileFailAfter] tileFailAfter(0);
    [cropCanvas,swapTakeError,canvasBook,docWidth,docHeight,selectionContains,layerActive,revision,rev,historyBytes,before,historyCursor,head,load32,paper,docBytes,ink] if (cropCanvas() || swapTakeError()!=1 || canvasBook[100] || docWidth()!=4353 || docHeight()!=7621 ||
        !selectionContains(4352,7620) || layerActive()!=12 || revision[0]!=rev || historyBytes()!=before ||
        historyCursor[0]!=head || load32(paper[0],docBytes()-4)!=ink) { [] return 3423; }
    [cropCanvas,docWidth,docHeight,load32,paper,docBytes,ink,historySpan,head,pageCharge] if (!cropCanvas() || docWidth()!=9 || docHeight()!=7 || load32(paper[0],docBytes()-4)!=ink ||
        historySpan[head]!=8280 || pageCharge(head)!=65536) { [] return 3424; }
    [historyCursor] var small = historyCursor[0];
    [layerSetOpacity,historySpan,small,pageCharge,paintUndo,docWidth,docHeight,selectionContains,load32,paper,docBytes,ink,paintRedo,layerOpacity] if (!layerSetOpacity(49) || historySpan[small]!=1 || pageCharge(small)!=32768 ||
        !paintUndo() || !paintUndo() || docWidth()!=4353 || docHeight()!=7621 || !selectionContains(4352,7620) ||
        load32(paper[0],docBytes()-4)!=ink || !paintUndo() || load32(paper[0],docBytes()-4) ||
        !paintRedo() || !paintRedo() || !paintRedo() || docWidth()!=9 || layerOpacity(12)!=49 ||
        !load32(paper[0],docBytes()-4)) { [] return 3425; }
    [] return 0;
}

unverified proc testUHD() uses [testLargeSize,checkTileEdge] {
    [testLargeSize] var error = testLargeSize(3840,2160);
    [error] if (!error) { [testLargeSize] error = testLargeSize(3508,4961); }
    [error] if (!error) { [testLargeSize] error = testLargeSize(7680,4320); }
    [error] if (!error) { [checkTileEdge] error = checkTileEdge(); }
    [error] return error;
}
