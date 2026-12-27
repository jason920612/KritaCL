unverified proc specialTestPoint(x,y) uses [load32,layerPointer,layerActive,rasterOffset] {
    [load32,layerPointer,layerActive,rasterOffset,x,y] return load32(layerPointer(layerActive()),rasterOffset(x,y));
}
unverified proc checkSpecialStroke() uses [newCanvas,setSmoothLevel,setPenPressure,setBrushSpacing,setBrushSymmetry,dynReset,specialSet,paintDown,pen,layerPointer,store32,rasterOffset,cloneSample,layerAdd,paintUp,specialTestPoint,paintUndo,paintRedo,selectBox,paintMove,normalInk,deselect,setBrushStyle,special,clonePick] {
    [newCanvas] if (!newCanvas(160,96)) { [] return 3930; }
    [setSmoothLevel] setSmoothLevel(0);
    [setPenPressure] setPenPressure(256);
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [dynReset] dynReset(0,-1);
    [specialSet,paintDown,pen] if (!specialSet(1,100,0,45) || paintDown(30,40,10,0,100,0) || pen[0]) { [] return 3931; }
    [layerPointer] var source = layerPointer(0);
    [store32,source,rasterOffset] store32(source,rasterOffset(20,20),4294901760);
    [store32,source,rasterOffset] store32(source,rasterOffset(40,20),2147483776);
    [cloneSample,layerAdd] if (!cloneSample(0,20,20) || !layerAdd()) { [] return 3932; }
    [paintDown] paintDown(60,50,4,0,100,0);
    [paintUp,specialTestPoint] if (!paintUp() || specialTestPoint(60,50)!=4294901760) { [] return 3933; }
    [paintDown] paintDown(80,50,4,0,100,0);
    [paintUp,specialTestPoint,paintUndo,paintRedo] if (!paintUp() || specialTestPoint(80,50)!=2147483776 || !paintUndo() ||
        specialTestPoint(80,50) || specialTestPoint(60,50)!=4294901760 || !paintRedo()) { [] return 3934; }
    [specialSet,selectBox] if (!specialSet(5,100,0,0) || !selectBox(94,16,110,40)) { [] return 3935; }
    [paintDown] paintDown(94,22,10,0,100,0);
    [paintMove] paintMove(114,22);
    [paintUp,specialTestPoint,normalInk] if (!paintUp() || specialTestPoint(93,22) || specialTestPoint(111,22) ||
        specialTestPoint(94,22)!=normalInk(0,0,0) || specialTestPoint(108,22)!=normalInk(0,0,0)) { [] return 3936; }
    [paintUndo,specialTestPoint] if (!paintUndo() || specialTestPoint(94,22) || specialTestPoint(108,22)) { [] return 3937; }
    [deselect] deselect();
    [specialSet] if (!specialSet(4,100,0,0)) { [] return 3938; }
    [paintDown] paintDown(60,50,9,0,100,0);
    [paintUp,specialTestPoint,paintUndo] if (!paintUp() || !specialTestPoint(61,50) || specialTestPoint(60,50)==4294901760 ||
        !paintUndo() || specialTestPoint(61,50) || specialTestPoint(60,50)!=4294901760) { [] return 3939; }
    [specialSet] if (!specialSet(2,100,0,0)) { [] return 3940; }
    [paintDown] paintDown(60,50,8,0,100,0);
    [paintMove] paintMove(66,50);
    [paintUp,specialTestPoint,paintUndo] if (!paintUp() || !specialTestPoint(66,50) || !paintUndo() || specialTestPoint(66,50)) { [] return 3941; }
    [specialSet] if (!specialSet(3,100,0,0)) { [] return 3942; }
    [paintDown] paintDown(60,50,9,0,100,0);
    [paintUp,specialTestPoint,paintUndo] if (!paintUp() || !specialTestPoint(61,50) || !paintUndo() || specialTestPoint(61,50)) { [] return 3943; }
    [setBrushStyle,special,clonePick] if (!setBrushStyle(1) || special[0] || clonePick[0]) { [] return 3944; }
    [] return 0;
}


// Pick through a rotated, flipped view. The source and cursor must be
// in document pixels when a different layer becomes the destination.
unverified proc checkCloneGesture() uses [createCanvas,controlInit,paintInit,afterOpen,controlZoom,state,setViewAngle,specialSet,cursorInside,viewSample,store32,layerPointer,rasterOffset,workspacePointer,pen,clonePick,layerAdd,specialTestPoint,paintUndo,setBrushStyle,special,cloneSample,newCanvas] {
    [createCanvas] if (!createCanvas(64,32,1)) { [] return 3960; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [afterOpen] afterOpen(9,900,580);
    [controlZoom] controlZoom(900,580,100);
    [state] state[20] = 1;
    [setViewAngle] setViewAngle(90,900,580);
    [state] state[0] = 3;
    [specialSet,cursorInside] if (!specialSet(1,100,0,45) || !cursorInside(360,283,900,580)) { [] return 3961; }
    [viewSample] var x = viewSample(360,283,0);
    [viewSample] var y = viewSample(360,283,1);
    [store32,layerPointer,rasterOffset,x,y] store32(layerPointer(0),rasterOffset(x,y),4280461977);
    [workspacePointer,pen,state,clonePick,x,y] if (!workspacePointer(1,524288,360,283,900,580,256) || pen[0] || state[10] ||
        clonePick[3]!=x || clonePick[4]!=y || clonePick[5]) { [] return 3962; }
    [workspacePointer] workspacePointer(2,0,360,283,900,580,256);
    [layerAdd,specialSet,clonePick] if (!layerAdd() || !specialSet(1,100,80,20) || !clonePick[0]) { [] return 3963; }
    [viewSample] var col = viewSample(350,307,0);
    [viewSample] var row = viewSample(350,307,1);
    [workspacePointer] workspacePointer(1,0,350,307,900,580,256);
    [workspacePointer] workspacePointer(2,0,350,307,900,580,256);
    [specialTestPoint,col,row,clonePick,x,y,paintUndo] if (specialTestPoint(col,row)!=4280461977 || clonePick[6]!=x-col ||
        clonePick[7]!=y-row || !paintUndo() || specialTestPoint(col,row)) { [] return 3964; }
    [setBrushStyle,clonePick,special] if (!setBrushStyle(0) || clonePick[0] || special[0]) { [] return 3965; }
    [specialSet,cloneSample,x,y,newCanvas,clonePick] if (!specialSet(1,100,0,90) || !cloneSample(0,x,y) || !newCanvas(48,32) ||
        clonePick[0] || !specialSet(0,100,0,90)) { [] return 3966; }
    [] return 0;
}

// Every engine must leave the unselected half of the stroke untouched,
// including partial source alpha. One undo and redo recover exact bytes.
unverified proc checkSpecialFence() uses [newCanvas,specialSet,layerPointer,store32,rasterOffset,cloneSample,selectBox,msg2,classOf,docBytes,paintDown,paintMove,paintUp,specialTestPoint,msg1,paintUndo,paintRedo,deselect] {
    [] var mode = 1;
    [mode] while (mode<=5) {
        [newCanvas,specialSet,mode] if (newCanvas(64,64)!=1 || !specialSet(mode,100,0,45)) { [] return 3970; }
        [layerPointer] var img = layerPointer(0);
        [store32,img,rasterOffset] store32(img,rasterOffset(32,32),2147483776);
        [store32,img,rasterOffset] store32(img,rasterOffset(31,32),4294901760);
        [store32,img,rasterOffset] store32(img,rasterOffset(12,12),4278255360);
        [mode,cloneSample] if (mode==1 && !cloneSample(0,12,12)) { [] return 3971; }
        [selectBox] selectBox(32,20,60,48);
        [msg2,classOf,img,docBytes] var old = msg2(classOf("NSData"),"dataWithBytes:length:",img,docBytes());
        [paintDown] paintDown(32,32,10,0,100,0);
        [mode] if (mode==2) { [paintMove] paintMove(35,32); }
        [paintUp,specialTestPoint] if (!paintUp() || specialTestPoint(31,32)!=4294901760) { [mode] return 3972+mode; }
        [msg2,classOf,img,docBytes] var after = msg2(classOf("NSData"),"dataWithBytes:length:",img,docBytes());
        [msg1,old,after,paintUndo,msg2,classOf,layerPointer,docBytes,paintRedo] if (msg1(old,"isEqualToData:",after) || !paintUndo() ||
            !msg1(old,"isEqualToData:",msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes())) ||
            !paintRedo() || !msg1(after,"isEqualToData:",msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes()))) { [mode] return 3980+mode; }
        [deselect] deselect();
        [mode] mode = mode+1;
    }
    [specialSet] specialSet(0,100,0,45);
    [] return 0;
}
