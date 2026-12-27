// The binary replay runs only inside a private build directory. Record
// every byte in logical order, including paint hidden under a mask.
buffer replayBytes[3]; // NSMutableData, checkpoint count, pinned access

unverified proc tileReference(w,h,active,base,upper,alpha,pick,merged) uses [docWidth,docHeight,layerActive,layerCount,layerSlot,stackInfo,selection,selectMap,msg2,replayBytes,layerPointer,layerRead,paper,tileReleaseViews] {
    [w,h,docWidth,docHeight,active,layerActive,upper,layerCount] if (w!=docWidth() || h!=docHeight() ||
        layerActive()!=active || layerCount()!=1+(upper>=0)) { [] return 0; }
    [stackInfo,layerSlot,active] var map = stackInfo[2468+layerSlot(active)];
    [selection,selectMap] var weights = selection[0] ? selectMap[0] : 0;
    [map,alpha,weights,pick] if ((map!=0)!=(alpha>=0) || (weights!=0)!=(pick>=0)) { [] return 0; }
    [w,h] var n = w*h;
    [replayBytes] var log = replayBytes[0];
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [replayBytes,layerPointer,i,layerRead] var ptr = replayBytes[2] ? layerPointer(i) : layerRead(i);
        [ptr] if (!ptr) { [] return 0; }
        [msg2,log,ptr,n] msg2(log,"appendBytes:length:",ptr,n*4);
        [i] i = i+1;
    }
    [map] if (map) { [msg2,log,map,n] msg2(log,"appendBytes:length:",map,n); }
    [weights] if (weights) { [msg2,log,weights,n] msg2(log,"appendBytes:length:",weights,n); }
    [msg2,log,paper,n] msg2(log,"appendBytes:length:",paper[0],n*4);
    [replayBytes] replayBytes[1] = replayBytes[1]+1;
    [tileReleaseViews] tileReleaseViews(-1);
    [] return 1;
}

unverified proc replayTiles() uses [nargs,arg,cocoaInit,msg,host,classOf,graphicsInit,paintInit,controlInit,replayBytes,testTileCompare,msg2,ns,num,put] {
    [nargs,cocoaInit] if (nargs()!=2 || !cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [replayBytes,msg,classOf] replayBytes[0] = msg(classOf("NSMutableData"),"data");
    [replayBytes,arg] replayBytes[2] = arg(1)=="pinned";
    [testTileCompare] var error = testTileCompare();
    [error,replayBytes,msg,msg2,ns] if (!error && (replayBytes[1]!=27 || msg(replayBytes[0],"length")!=7542207 ||
        !msg2(replayBytes[0],"writeToFile:atomically:",ns(replayBytes[2] ? "pinned.bin" : "pixels.bin"),1))) { [] error = 3; }
    [msg,pool] msg(pool,"drain");
    [error] if (error) {
        [put] put("Tile replay failed at ");
        [num,error] num(error);
        [put] put("\n");
    }
    [error] return error ? 1 : 0;
}
