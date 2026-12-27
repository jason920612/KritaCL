// Frame cards and animation file records must be dense even though the
// paint cels are separated by filters. Holds stay with the paint layer.
unverified proc adjustCelTiming(url) uses [createCanvas,bucket,installCelHold,adjustAdd,layerAdd,layerToggle,celCount,celLayer,celOrdinal,displayedFrame,stripClick,stripX,stripTop,stripPitch,stripWidth,layerActive,changeCelHold,gifTicks,load32,animationFrame,timeline,timelineCommand,advanceFrame,layerSelect,framePixels,saveAPNG,saveGIF,readProjectFile,openAnimation,layerCount,celHold,layerPointer,frameRate] {
    [createCanvas,bucket,installCelHold,adjustAdd,layerAdd,layerToggle] if (createCanvas(17,9,1)!=1 ||
        !bucket(0,0,16711680,100) || !installCelHold(0,2) || !adjustAdd(2,0,0,0) ||
        !layerAdd() || !bucket(0,0,65280,100) || !installCelHold(2,3) || !layerToggle(2) ||
        !adjustAdd(5,100,0,100)) { [] return 1; }
    [celCount,celLayer,celOrdinal,displayedFrame,layerActive,changeCelHold,installCelHold,gifTicks] if (
        celCount()!=2 || celLayer(0)!=0 || celLayer(1)!=2 || celLayer(2)!= -1 ||
        celOrdinal(2)!=1 || celOrdinal(1)!= -1 || displayedFrame()!=2 || layerActive()!=3 ||
        changeCelHold(4) || installCelHold(1,4) || gifTicks(0,12)!=17 ||
        gifTicks(1,12)!=25 || gifTicks(2,12)) { [] return 2; }
    // First cel is inverted to cyan, then stripped of green. The second
    // cel is above the inverter. It becomes black despite its hidden eye.
    [animationFrame,load32] if (animationFrame(1) || load32(animationFrame(0),0)!=4278190335 ||
        load32(animationFrame(2),0)!=4278190080) { [] return 3; }
    [timeline] timeline[0] = 1;
    [timeline] timeline[1] = 0;
    [timeline] timeline[2] = 12;
    [timeline] timeline[6] = 0;
    [timeline] timeline[7] = 0;
    [timeline] timeline[8] = 1;
    // The second card targets logical layer 2 on both strip layouts.
    [] var w = 900;
    [w] while (w<=1440) {
        [stripWidth,w] var width = stripWidth(w);
        [stripX,w,width,stripPitch] var x = stripX(w)+(width<579 ? 44 : 151)+stripPitch(width)+1;
        [layerSelect,stripClick,x,stripTop,w,layerActive] if (!layerSelect(0) ||
            !stripClick(x,stripTop(w,620)+12,w,620) || layerActive()!=2) { [] return 20; }
        [w] w = w+540;
    }
    [framePixels,load32,timelineCommand,layerActive,layerSelect,displayedFrame,timeline] if (
        load32(framePixels(),0)!=4278190080 || !timelineCommand(10) || layerActive()!=0 ||
        !timelineCommand(11) || layerActive()!=2 || !timelineCommand(3) || layerActive()!=0 ||
        !timelineCommand(2) || layerActive()!=2 || !layerSelect(1) || displayedFrame()!=0 ||
        !timelineCommand(1) || !timeline[1]) { [] return 4; }
    [timeline] var first = timeline[4];
    [first,advanceFrame,displayedFrame,timeline,layerActive] if (!advanceFrame(first) ||
        displayedFrame()!=2 || timeline[4]!=first+3*(1000000000/12) ||
        !advanceFrame(timeline[4]) || timeline[1] || layerActive()!=2) { [] return 5; }
    [timeline] timeline[8] = 0;
    [timeline] timeline[7] = 1;
    [timeline,timelineCommand,advanceFrame,displayedFrame,layerActive] if (!timelineCommand(1) ||
        displayedFrame()!=2 || !advanceFrame(timeline[4]) || displayedFrame()!=0 ||
        !timelineCommand(1) || layerActive()!=0) { [] return 6; }
    [timeline] timeline[7] = 0;
    [saveAPNG,url] if (!saveAPNG(url,12)) { [] return 7; }
    [readProjectFile,url] var png = readProjectFile(url);
    [saveGIF,url] if (!saveGIF(url,12)) { [] return 8; }
    [readProjectFile,url] var gif = readProjectFile(url);
    [] var i = 0;
    [i] while (i<2) {
        [openAnimation,i,gif,png,layerCount,celCount,celHold,layerPointer,load32,frameRate] if (
            openAnimation(i ? gif : png)!=1 || layerCount()!=2 || celCount()!=2 || frameRate()!=12 ||
            celHold(0)!=2 || celHold(1)!=3 || load32(layerPointer(0),0)!=4278190335 ||
            load32(layerPointer(1),0)!=4278190080) { [i] return 9+i; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc adjustCelScope() uses [createCanvas,bucket,layerAdd,folderCreate,adjustAdd,folderExit,folderToggle,animationFrame,load32,layerToggle,layerSelect,celPlan,bindMask,opacityCommand,paintLineDown,paintUp,opacityExit] {
    // A filter in a sibling branch cannot affect a lower root-level cel.
    // An ancestor filter can affect a deeply nested cel and has live masks.
    [createCanvas,bucket,layerAdd,folderCreate,adjustAdd,folderExit] if (createCanvas(16,3,1)!=1 ||
        !bucket(0,0,16711680,100) || !layerAdd() || !bucket(0,0,255,100) || !folderCreate() ||
        !folderCreate() || !adjustAdd(2,0,0,0) || !folderExit()) { [] return 11; }
    [celPlan,animationFrame,load32,folderToggle] if (celPlan(0) || !celPlan(1) ||
        load32(animationFrame(0),0)!=4294901760 || load32(animationFrame(1),0)!=4294967040 ||
        !folderToggle(1) || load32(animationFrame(1),0)!=4278190335 || !folderToggle(1)) { [] return 12; }
    [layerSelect,paintLineDown,paintUp,layerToggle] if (!layerSelect(0) ||
        !paintLineDown(1,1,1,0,100) || !paintUp() || !layerToggle(0)) { [] return 13; }
    [layerSelect,bindMask,opacityCommand,paintLineDown,animationFrame,load32,paintUp,opacityExit] if (
        !layerSelect(2) || !bindMask(0) || !opacityCommand(0) || !paintLineDown(0,0,1,0,100) ||
        load32(animationFrame(1),0)!=4278190335 || load32(animationFrame(1),60)!=4294967040 ||
        !paintUp() || !opacityExit()) { [] return 14; }
    [] return 0;
}

unverified proc adjustCelGhosts(url) uses [createCanvas,paintLineDown,paintUp,adjustAdd,layerAdd,layerSelect,animationPixels,onionBackground,load32,bindMask,celLinked,layerDelete,celCount,displayedFrame,timeline,timelineCommand,framePixels,state,saveAPNG,saveGIF] {
    [createCanvas] if (createCanvas(32,5,1)!=1) { [] return 15; }
    [] var i = 0;
    [i] while (i<3) {
        [layerAdd,i,paintLineDown,paintUp,adjustAdd] if ((i && !layerAdd()) ||
            !paintLineDown(4+10*i,2,2,0,100) || !paintUp() || !adjustAdd(2,0,0,0)) { [] return 16; }
        [i] i = i+1;
    }
    [layerSelect] layerSelect(2);
    [animationPixels] var ptr = animationPixels(2,1);
    [load32,ptr] if (!ptr || !load32(ptr,4*68) || load32(ptr,4*78)!=4278190080 ||
        !load32(ptr,4*88)) { [] return 17; }
    [layerSelect,bindMask,celLinked,onionBackground,load32,paintLineDown,paintUp] if (!layerSelect(0) ||
        !bindMask(2) || !layerSelect(2) || !celLinked(2) || load32(onionBackground(2),4*68) ||
        !paintLineDown(4,2,2,0,100) || !load32(onionBackground(2),4*68) || !paintUp()) { [] return 18; }
    // A filter-only document has no exposures or animation export.
    [createCanvas,adjustAdd,layerSelect,layerDelete,celCount,displayedFrame,timelineCommand,timeline,framePixels,state,saveAPNG,saveGIF,url] if (
        createCanvas(1,1,0)!=1 || !adjustAdd(2,0,0,0) || !layerSelect(0) || !layerDelete() ||
        celCount() || displayedFrame()!= -1 || !timelineCommand(3) || !timelineCommand(1) ||
        timeline[1] || framePixels()!=state[9] || saveAPNG(url,12) || saveGIF(url,12)) { [] return 19; }
    [timeline] timeline[0] = 0;
    [] return 0;
}

unverified proc adjustCelTests() uses [msg,msg1,msg2,classOf,adjustCelTiming,adjustCelScope,adjustCelGhosts,put,num] {
    [msg,classOf] var files = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,files,name] var url = msg1(msg(files,"temporaryDirectory"),"URLByAppendingPathComponent:",name);
    [adjustCelTiming,url] var result = adjustCelTiming(url);
    [result] if (!result) { [adjustCelScope] result = adjustCelScope(); }
    [result] if (!result) { [adjustCelGhosts,url] result = adjustCelGhosts(url); }
    [msg2,files,url] msg2(files,"removeItemAtURL:error:",url,0);
    [result] if (result) {
        [put] put("Adjustment animation failure ");
        [num,result] num(result);
        [put] put("\n");
    }
    [result] return !result;
}
