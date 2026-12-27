// Validate both native saves against independently rebuilt paint and mask
// planes. The expected pixels never pass through a KRA encoder or decoder.
unverified proc interopA4Stroke(x,y,radius,ink) uses [paintLineDown,paintMove,paintUp] {
    [paintLineDown,x,y,radius,ink,paintMove,paintUp] return paintLineDown(x-128,y-128,radius,ink,100) &&
        paintMove(x,y) && paintUp();
}

unverified proc interopA4Seed(w,h) uses [createCanvas,setResolution,installLayerName,ns,layerSlot,editBegin,toolWrite,editCommit,layerAdd,interopA4Stroke,opacityCommand,opacityExit] {
    [createCanvas,w,h,setResolution,installLayerName,ns] if (createCanvas(w,h,1)!=1 ||
        !setResolution(300000,300000) || !installLayerName(0,ns("印刷底色"))) { [] return 0; }
    // Every pixel has a distinct opaque color, including the partial
    // right and bottom tiles. A swapped, repeated or dropped tile differs.
    [layerSlot] var p = layerSlot(0);
    [editBegin,p] editBegin(p);
    [] var i = 0;
    [i,w,h] while (i<w*h) {
        [toolWrite,p,i] toolWrite(p,i,4278190080+i);
        [i] i = i+1;
    }
    [editCommit,layerAdd,installLayerName,ns,interopA4Stroke,opacityCommand,opacityExit] return editCommit(1) &&
        layerAdd() && installLayerName(1,ns("雙色筆跡")) && interopA4Stroke(160,180,14,255) &&
        opacityCommand(0) && interopA4Stroke(160,180,4,0) && opacityExit();
}

unverified proc interopA4Size(w,h) uses [docWidth,docHeight,docTiles,docXRes,docYRes,layerCount,layerVisible,layerOpacity,layerMode,stackInfo,layerSlot] {
    [docWidth,w,docHeight,h,docTiles,docXRes,docYRes,layerCount,layerVisible,layerOpacity,layerMode,stackInfo,layerSlot] return
        docWidth()==w && docHeight()==h && docTiles()==2145 && docXRes()==300000 && docYRes()==300000 &&
        layerCount()==2 && layerVisible(0) && layerVisible(1) && layerOpacity(0)==100 && layerOpacity(1)==100 &&
        !layerMode(0) && !layerMode(1) && !stackInfo[2468+layerSlot(0)];
}

unverified proc interopA4Snapshot() uses [docBytes,stackInfo,layerSlot,msg,msg1,classOf,copyMem,layerPointer] {
    [docBytes] var bytes = docBytes();
    [stackInfo,layerSlot] var map = stackInfo[2468+layerSlot(1)];
    [msg,msg1,classOf,bytes] var ptr = msg(msg1(classOf("NSMutableData"),"dataWithLength:",2*bytes+bytes/4),"mutableBytes");
    [ptr,map] if (!ptr || !map) { [] return 0; }
    [copyMem,ptr,layerPointer,bytes] copyMem(ptr,layerPointer(0),bytes);
    [copyMem,ptr,bytes,layerPointer] copyMem(ptr+bytes,layerPointer(1),bytes);
    [copyMem,ptr,bytes,map] copyMem(ptr+2*bytes,map,bytes/4);
    [ptr] return ptr;
}

unverified proc interopA4Same(base,stroke,mask) uses [docBytes,stackInfo,layerSlot,abiCall,symbol,layerPointer] {
    [docBytes] var bytes = docBytes();
    [layerSlot] var p = layerSlot(1);
    [stackInfo,p] var map = stackInfo[2468+p];
    [base,stroke,mask,map,stackInfo,p,abiCall,symbol,layerPointer,bytes] return base && stroke && mask && map &&
        !stackInfo[2480+p] && !abiCall(symbol("memcmp"),base,layerPointer(0),bytes,0,0,0,0) &&
        !abiCall(symbol("memcmp"),stroke+bytes,layerPointer(1),bytes,0,0,0,0) &&
        !abiCall(symbol("memcmp"),mask+2*bytes,map,bytes/4,0,0,0,0);
}

// Check every point on the diagonal, crossing two tile boundaries on
// each axis. Hiding the red center must leave its source pixels intact.
unverified proc interopA4Corner(hidden) uses [layerPointer,stackInfo,layerSlot,docBytes,docWidth,load32,paper] {
    [layerPointer] var base = layerPointer(0);
    [layerPointer] var top = layerPointer(1);
    [stackInfo,layerSlot] var map = stackInfo[2468+layerSlot(1)];
    [map] if (!map) { [] return 0; }
    [] var i = 0;
    [i] while (i<=128) {
        [docBytes,i,docWidth] var at = docBytes()/4-1-i*(docWidth()+1);
        [load32,top,at,map,hidden,paper,base] if (load32(top,4*at)!=4294901760 ||
            load32(map,at)%256!=(hidden ? 0 : 255) ||
            load32(paper[0],4*at)!=(hidden ? load32(base,4*at) : 4294901760)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc interopA4Edit(before) uses [layerSelect,opacityExit,docWidth,docHeight,interopA4Stroke,interopA4Corner,opacityCommand,interopA4Snapshot,interopA4Same,paintUndo,paintRedo] {
    [layerSelect] layerSelect(1);
    [opacityExit] opacityExit();
    [docWidth] var x = docWidth()-1;
    [docHeight] var y = docHeight()-1;
    [interopA4Stroke,x,y,interopA4Corner] if (!interopA4Stroke(x,y,9,16711680) || !interopA4Corner(0)) { [] return 3211; }
    [opacityCommand,interopA4Stroke,x,y,opacityExit,interopA4Corner] if (!opacityCommand(3) ||
        !interopA4Stroke(x,y,3,0) || !opacityExit() || !interopA4Corner(1)) { [] return 3212; }
    [before] if (!before) { [] return 0; }
    [interopA4Snapshot] var after = interopA4Snapshot();
    [interopA4Same,before,after] if (!interopA4Same(before,after,after)) { [] return 3213; }
    [paintUndo,interopA4Same,before,after,interopA4Corner] if (!paintUndo() ||
        !interopA4Same(before,after,before) || !interopA4Corner(0)) { [] return 3214; }
    [paintUndo,interopA4Same,before] if (!paintUndo() || !interopA4Same(before,before,before)) { [] return 3215; }
    [paintRedo,interopA4Same,before,after,interopA4Corner] if (!paintRedo() ||
        !interopA4Same(before,after,before) || !interopA4Corner(0)) { [] return 3216; }
    [paintRedo,interopA4Same,before,after,interopA4Corner] if (!paintRedo() ||
        !interopA4Same(before,after,after) || !interopA4Corner(1)) { [] return 3217; }
    [] return 0;
}

// After the second native save, edit each layer independently and reveal
// the masked stroke. Undo each command back to the exact saved planes.
unverified proc interopA4Continue(before) uses [layerSelect,paintLineDown,paintUp,load32,layerPointer,paintUndo,interopA4Same,opacityCommand,interopA4Stroke,docWidth,docHeight,opacityExit,interopA4Corner] {
    [] var i = 0;
    [i] while (i<2) {
        [layerSelect,i] layerSelect(i);
        [paintLineDown,paintUp,load32,layerPointer,i,paintUndo,interopA4Same,before] if (
            !paintLineDown(0,0,4,65280,100) || !paintUp() || load32(layerPointer(i),0)!=4278255360 ||
            !paintUndo() || !interopA4Same(before,before,before)) { [] return 0; }
        [i] i = i+1;
    }
    [opacityCommand,interopA4Stroke,docWidth,docHeight,opacityExit,interopA4Corner,paintUndo,interopA4Same,before] return
        opacityCommand(3) && interopA4Stroke(docWidth()-1,docHeight()-1,5,16777215) && opacityExit() &&
        interopA4Corner(0) && paintUndo() && interopA4Same(before,before,before) && interopA4Corner(1);
}

// Optional unmodified A4 design template supplied with desktop Krita.
// Its lower plane has 2,145 white tiles and the upper plane starts empty.
unverified proc interopA4Template(url) uses [loadKRA,interopA4Size,layerActive,oraIs,layerName,stackInfo,layerSlot,abiCall,symbol,blankPlanes,layerPointer,docBytes,opacityCommand,opacityExit,interopA4Snapshot,interopA4Edit,put] {
    [loadKRA,url,interopA4Size,layerActive,oraIs,layerName,stackInfo,layerSlot] if (!loadKRA(url) ||
        !interopA4Size(2480,3508) || layerActive()!=1 || !oraIs(layerName(0),"Layer 1") ||
        !oraIs(layerName(1),"Layer 2") || stackInfo[2468+layerSlot(1)]) { [] return 3221; }
    [abiCall,symbol,blankPlanes,layerPointer,docBytes] if (
        abiCall(symbol("memcmp"),blankPlanes[1],layerPointer(0),docBytes(),0,0,0,0) ||
        abiCall(symbol("memcmp"),blankPlanes[0],layerPointer(1),docBytes(),0,0,0,0)) { [] return 3222; }
    [opacityCommand,opacityExit] if (!opacityCommand(0) || !opacityExit()) { [] return 3223; }
    [interopA4Snapshot] var before = interopA4Snapshot();
    [before] if (!before) { [] return 3224; }
    [interopA4Edit,before] var result = interopA4Edit(before);
    [result] if (!result) { [put] put("Krita A4 template opened, painted and masked at 300 ppi\n"); }
    [result] return result;
}

unverified proc interopA4() uses [arg,interopPath,interopA4Template,interopA4Seed,interopA4Size,saveKRA,interopA4Edit,interopA4Snapshot,loadKRA,oraIs,layerName,interopA4Same,interopA4Corner,interopA4Continue,put,num] {
    [interopPath] var url = interopPath(3);
    [arg] if (arg(1)=="a4-template") { [interopA4Template,url] return interopA4Template(url); }
    [arg] var wide = arg(1)=="a4-landscape";
    [wide] var w = wide ? 3508 : 2480;
    [wide] var h = wide ? 2480 : 3508;
    [interopA4Seed,w,h,interopA4Size] if (!interopA4Seed(w,h) || !interopA4Size(w,h)) { [] return 3201; }
    [arg] if (arg(2)=="write") { [saveKRA,url] return saveKRA(url) ? 0 : 3202; }
    [arg] var edited = arg(2)=="verify";
    [edited,interopA4Edit] if (edited && interopA4Edit(0)) { [] return 3203; }
    [interopA4Snapshot] var before = interopA4Snapshot();
    [before,loadKRA,edited,url,interopPath] if (!before || !loadKRA(edited ? url : interopPath(2))) { [] return 3204; }
    [interopA4Size,w,h,oraIs,layerName] if (!interopA4Size(w,h) || !oraIs(layerName(0),"印刷底色") ||
        !oraIs(layerName(1),"雙色筆跡")) { [] return 3205; }
    [interopA4Same,before] if (!interopA4Same(before,before,before)) { [] return 3206; }
    [edited] if (!edited) {
        [interopA4Edit,before] var result = interopA4Edit(before);
        [result] if (result) { [result] return result; }
        [interopA4Size,w,h,saveKRA,url] return interopA4Size(w,h) && saveKRA(url) ? 0 : 3207;
    }
    [interopA4Corner] if (!interopA4Corner(1)) { [] return 3208; }
    [interopA4Continue,before] if (!interopA4Continue(before)) { [] return 3209; }
    [num,w] num(w);
    [put] put("x");
    [num,h] num(h);
    [put] put(" at 300 ppi preserved both paint layers and editable mask across two native KRA saves\n");
    [] return 0;
}
