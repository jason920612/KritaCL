// First large-canvas milestone in #3. Make all four corners different
// so padding, stride, orientation and edge selection errors are visible.
unverified proc uhdCorners() uses [docWidth,docHeight,load32,layerPointer] {
    [docWidth,docHeight] if (docWidth()!=3840 || docHeight()!=2160) { [] return 0; }
    [] var i = 0;
    [i] while (i<4) {
        [i] var pixel = i%2*3839+i/2*2159*3840;
        [load32,layerPointer,pixel,i] if (load32(layerPointer(0),pixel*4)!=4278190080+16711680+i*255) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc uhdExercise(ora,png) uses [createCanvas,paintLineDown,paintUp,paintUndo,paintRedo,load32,layerPointer,selectWand,selectionWeight,resetSelection,opacityCommand,opacityExit,stackInfo,layerSlot,uhdCorners,canvasTransform,docWidth,docHeight,selectBox,cropCanvas,canvasChange,saveORA,loadORA,exportImage,loadImageDocument] {
    [createCanvas] if (createCanvas(3840,2160,1)!=1) { [] return 3401; }
    [] var i = 0;
    [i] while (i<4) {
        [i] var x = i%2*3839;
        [i] var y = i/2*2159;
        [paintLineDown,x,y,i,paintUp,paintUndo,load32,layerPointer,paintRedo] if (!paintLineDown(x,y,16,16711680+i*255,100) ||
            !paintUp() || !paintUndo() || load32(layerPointer(0),4*(y*3840+x)) || !paintRedo()) { [] return 3402; }
        [selectWand,x,y,selectionWeight] if (!selectWand(x,y,0,1,0) ||
            selectionWeight(x,y)!=255 || selectionWeight(1920,1080)) { [] return 3403; }
        [resetSelection] resetSelection();
        [i] i = i+1;
    }
    [uhdCorners,opacityCommand] if (!uhdCorners() || !opacityCommand(0)) { [] return 3404; }
    [] i = 0;
    [i] while (i<4) {
        [i] var col = i%2*3839;
        [i] var row = i/2*2159;
        [paintLineDown,col,row,paintUp,load32,stackInfo,layerSlot,paintUndo,paintRedo] if (
            !paintLineDown(col,row,12,0,100) || !paintUp() || load32(stackInfo[2468+layerSlot(0)],row*3840+col)%256 ||
            !paintUndo() || load32(stackInfo[2468+layerSlot(0)],row*3840+col)%256!=255 || !paintRedo()) { [] return 3405; }
        [i] i = i+1;
    }
    [opacityExit] opacityExit();
    [canvasTransform,docWidth,docHeight,paintUndo,uhdCorners] if (!canvasTransform(3) ||
        docWidth()!=2160 || docHeight()!=3840 || !paintUndo() || !uhdCorners()) { [] return 3406; }
    [selectBox,cropCanvas,docWidth,docHeight,paintUndo,uhdCorners] if (!selectBox(123,47,3497,2071) ||
        !cropCanvas() || docWidth()!=3375 || docHeight()!=2025 || !paintUndo() || !uhdCorners()) { [] return 3407; }
    [resetSelection] resetSelection();
    [canvasChange,docWidth,docHeight,paintUndo,uhdCorners] if (!canvasChange(1920,1080,2,0) ||
        docWidth()!=1920 || docHeight()!=1080 || !paintUndo() || !uhdCorners()) { [] return 3408; }
    [saveORA,ora,createCanvas,loadORA,uhdCorners] if (!saveORA(ora) || createCanvas(3,5,0)!=1 ||
        !loadORA(ora) || !uhdCorners()) { [] return 3409; }
    [stackInfo,layerSlot] var mask = stackInfo[2468+layerSlot(0)];
    [mask,load32] if (!mask || load32(mask,0)%256 || load32(mask,3839)%256 ||
        load32(mask,2159*3840)%256 || load32(mask,2159*3840+3839)%256 || load32(mask,1919)%256!=255) { [] return 3410; }
    [opacityCommand,exportImage,png,loadImageDocument,uhdCorners] if (!opacityCommand(4) ||
        !exportImage(png,0,100) || !loadImageDocument(png,0) || !uhdCorners()) { [] return 3411; }
    [] return 0;
}

unverified proc testUHD() uses [msg,msg1,msg2,classOf,ns,uhdExercise] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var id = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,id] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",id);
    [msg1,base,ns] var ora = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [msg1,base,ns] var png = msg1(base,"URLByAppendingPathExtension:",ns("png"));
    [uhdExercise,ora,png] var status = uhdExercise(ora,png);
    [msg2,manager,ora] msg2(manager,"removeItemAtURL:error:",ora,0);
    [msg2,manager,png] msg2(manager,"removeItemAtURL:error:",png,0);
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
