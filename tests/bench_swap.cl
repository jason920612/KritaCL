// Run each budget in a fresh process. In a private build directory the
// reference writes one sequential trace, then both lower budgets read it.
// The reference reader needs only one plane. At 513 x 385 the last
// 64 x 64 tile contains a single valid pixel, and a full layer occupies
// 63 tiles, just under 1 MiB. Rotation preserves this maximum size.
buffer swapTrace[6]; // stream, compare mode, reference bytes, metadata, clock, frame count
buffer swapPeaks[3]; // sampled process footprint, resident tile count, disk tile count
buffer swapSamples[24];

unverified proc swapBenchBytes(ptr,n) uses [swapTrace,abiCall,symbol] {
    [ptr,n] if (!ptr || n<=0 || n>513*385*4) { [] return 0; }
    [swapTrace] if (!swapTrace[1]) {
        [abiCall,symbol,ptr,n,swapTrace] return abiCall(symbol("fwrite"),ptr,1,n,swapTrace[0],0,0,0)==n;
    }
    [abiCall,symbol,swapTrace,n,ptr] return abiCall(symbol("fread"),swapTrace[2],1,n,swapTrace[0],0,0,0)==n &&
        !abiCall(symbol("memcmp"),swapTrace[2],ptr,n,0,0,0,0);
}

// Compare the whole composited image, original pixels (including hidden
// layers), mask bytes and stack metadata. Replace mask addresses with
// presence flags so the trace is independent of the process address space.
unverified proc swapBenchFrame() uses [swapTrace,store64,docWidth,docHeight,revision,historyCursor,historyBytes,projectDirty,state,stackInfo,swapBenchBytes,paper,docBytes,layerCount,layerRead,layerSlot,tileReleaseViews,swapError,slotMap,layerCapacity,recordWord,stackSlotBytes] {
    [swapTrace] var meta = swapTrace[3];
    [store64,meta,docWidth] store64(meta,docWidth());
    [store64,meta,docHeight] store64(meta+8,docHeight());
    [store64,meta,historyBytes] store64(meta+16,historyBytes());
    [store64,meta,projectDirty] store64(meta+24,projectDirty());
    [] var i = 0;
    [i] while (i<3) {
        [store64,meta,i,revision] store64(meta+32+8*i,revision[i]);
        [store64,meta,i,historyCursor] store64(meta+56+8*i,historyCursor[i]);
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<5) {
        [store64,meta,i,state] store64(meta+80+8*i,state[4+i]);
        [i] i = i+1;
    }
    [] i = 0;
    [layerCapacity,stackSlotBytes] var words = 11+(stackSlotBytes()/8)*layerCapacity();
    [i,words] while (i<words) {
        [stackInfo,i,recordWord] var value = i<11 ? stackInfo[i] : recordWord(i-11);
        [i,layerCapacity] if (i>=11 && i<11+224*layerCapacity() && (i-11)%224==5) { [value] value = value!=0; }
        [store64,meta,i,value] store64(meta+120+8*i,value);
        [i] i = i+1;
    }
    [swapBenchBytes,meta,paper,docBytes,words] if (!swapBenchBytes(meta,120+8*words) ||
        !swapBenchBytes(paper[0],docBytes())) { [] return 0; }
    [tileReleaseViews] tileReleaseViews(-1);
    [] i = 0;
    [i,layerCount] while (i<layerCount()) {
        [layerSlot,i,slotMap] var map = slotMap(layerSlot(i));
        [swapBenchBytes,layerRead,i,docBytes,map] if (!swapBenchBytes(layerRead(i),docBytes()) ||
            (map && !swapBenchBytes(map,docBytes()/4))) { [] return 0; }
        [i] i = i+1;
    }
    [tileReleaseViews] tileReleaseViews(-1);
    [swapTrace] swapTrace[5] = swapTrace[5]+1;
    [swapError] return !swapError();
}

unverified proc swapBenchPeak() uses [swapPeaks,tileProcessBytes,swapRamTiles,swapDiskTiles,swapRamMiB,swapDiskMiB] {
    [tileProcessBytes] var footprint = tileProcessBytes(1);
    [swapRamTiles] var ram = swapRamTiles();
    [swapDiskTiles] var onDisk = swapDiskTiles();
    [footprint,swapPeaks] if (footprint>swapPeaks[0]) { [swapPeaks,footprint] swapPeaks[0] = footprint; }
    [ram,swapPeaks] if (ram>swapPeaks[1]) { [swapPeaks,ram] swapPeaks[1] = ram; }
    [onDisk,swapPeaks] if (onDisk>swapPeaks[2]) { [swapPeaks,onDisk] swapPeaks[2] = onDisk; }
    [footprint,ram,onDisk,swapRamMiB,swapDiskMiB] return footprint>0 && ram>=0 &&
        ram<=64*swapRamMiB() && onDisk>=0 && onDisk<=64*swapDiskMiB();
}

unverified proc swapBenchSeed(ram) uses [createCanvas,swapConfigure,historyConfigure,bucket,layerAdd,layerSetOpacity,selectBox,selectFeather,opacityCommand,opacityExit,deselect,paintSaved,markProjectSaved,controlResize] {
    [historyConfigure,createCanvas,swapConfigure,ram] if (!historyConfigure(24,480) ||
        createCanvas(513,385,1)!=1 || !swapConfigure(ram,ram==256 ? 0 : 512,0)) { [] return 0; }
    [bucket,layerAdd,layerSetOpacity] if (!bucket(0,0,14538659,100) || !layerAdd() ||
        !bucket(0,0,4869317,78) || !layerSetOpacity(63) || !layerAdd() ||
        !bucket(0,0,2631869,54)) { [] return 0; }
    [selectBox,selectFeather,opacityCommand,opacityExit,deselect,paintSaved,markProjectSaved,controlResize] return
        selectBox(24,17,466,360) && selectFeather(5) && opacityCommand(2) && opacityExit() &&
        deselect() && paintSaved() && markProjectSaved() && controlResize(900,580);
}

// Switching planes is part of the measured edit. The merge retires a
// nonempty slot that must survive a canvas resize and later slot reuse.
unverified proc swapBenchEdit(i) uses [layerToggle,canvasTransform,canvasChange,layerActive,layerSelect,layerMergeDown,layerAdd,layerCount,docWidth,docHeight,paintDown,paintMove,paintUp] {
    [i] if (i==6 || i==7) { [layerToggle] return layerToggle(1); }
    [i] if (i==8) { [canvasTransform] return canvasTransform(3); }
    [i] if (i==14) { [layerActive,layerSelect,layerMergeDown] return
        (layerActive()==1 || layerSelect(1)) && layerMergeDown(); }
    [i] if (i==17) { [canvasChange] return canvasChange(353,481,2,0); }
    [i] if (i==18) { [layerAdd] return layerAdd(); }
    [i,layerCount] var at = i%layerCount();
    [layerActive,at,layerSelect] if (layerActive()!=at && !layerSelect(at)) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [i,h] var y = (31*i)%h;
    [paintDown,y,i,paintMove,w,h,paintUp] return paintDown(0,y,8+i%7,654937*i,74,0) &&
        paintMove(w/2,h/2) && paintMove(w-1,h-1-y) && paintUp();
}

// Exercise the controller's centered zoom. Check the new display extent
// and inverse pixel mapping, even immediately after a canvas resize.
unverified proc swapBenchZoom(depth) uses [state,controlZoom,docWidth,docHeight,viewContains,viewSample,layerCount] {
    [depth] var w = depth<8 ? 513 : depth<17 ? 385 : 353;
    [depth] var h = depth<8 ? 385 : depth<17 ? 513 : 481;
    [docWidth,w,docHeight,h,layerCount,depth] if (docWidth()!=w || docHeight()!=h ||
        layerCount()!=(depth>=14 && depth<18 ? 2 : 3)) { [] return 0; }
    [state] var zoom = state[4]==75 ? 125 : 75;
    [controlZoom,zoom] if (!controlZoom(900,580,zoom)) { [] return 0; }
    [state] var x = state[5]+150;
    [state] var y = state[6]+75;
    [state,zoom,w,h,viewContains,x,y,viewSample] return state[4]==zoom &&
        state[7]==(w*zoom+99)/100 && state[8]==(h*zoom+99)/100 &&
        viewContains(x,y) && viewSample(x,y,0)==15000/zoom && viewSample(x,y,1)==7500/zoom;
}

// Timings exclude the zoom assertions, trace I/O, statistics and save
// marker. Each series contains 24 actions. Use nearest-rank percentiles.
unverified proc swapBenchPhase(direction,base) uses [swapTrace,swapSamples,abiCall,swapBenchEdit,paintHistory,paintSaved,markProjectSaved,swapBenchZoom,revision,projectDirty,historyCursor,swapBenchPeak,swapBenchFrame,put,num] {
    [] var i = 0;
    [i] while (i<24) {
        [abiCall,swapTrace] var start = abiCall(swapTrace[4],6,0,0,0,0,0,0);
        [direction,paintHistory,swapBenchEdit,i] var ok = direction ? paintHistory(direction) : swapBenchEdit(i+1);
        [abiCall,swapTrace,start] var elapsed = abiCall(swapTrace[4],6,0,0,0,0,0,0)-start;
        [ok] if (!ok) { [i] return 100+i; }
        [i] var rank = i;
        [rank,swapSamples,elapsed] while (rank>0 && swapSamples[rank-1]>elapsed) {
            [swapSamples,rank] swapSamples[rank] = swapSamples[rank-1];
            [rank] rank = rank-1;
        }
        [swapSamples,rank,elapsed] swapSamples[rank] = elapsed;
        [i] i = i+1;
        [direction,i] var depth = direction==1 ? 24-i : i;
        [direction,i] if (!direction && i==12) {
            [paintSaved,markProjectSaved] if (!paintSaved() || !markProjectSaved()) { [] return 200; }
        }
        [revision,base,depth,projectDirty,historyCursor,direction] if (revision[0]!=base+depth ||
            projectDirty()!=(depth!=12) || (direction && (historyCursor[1]!=depth ||
            historyCursor[2]!=24-depth))) { [i] return 300+i; }
        [swapBenchZoom,depth] if (!swapBenchZoom(depth)) { [i] return 400+i; }
        [swapBenchPeak] if (!swapBenchPeak()) { [i] return 500+i; }
        [swapBenchFrame] if (!swapBenchFrame()) { [i] return 600+i; }
    }
    [put,direction] put(!direction ? "  edit " : direction==1 ? "  undo " : "  redo ");
    [num,swapSamples] num((swapSamples[11]+500)/1000);
    [put] put("/");
    [num,swapSamples] num((swapSamples[22]+500)/1000);
    [] return 0;
}

unverified proc swapBenchRun(ram) uses [swapBenchSeed,swapBenchPeak,swapBenchFrame,projectDirty,revision,swapBenchPhase,swapTrace,swapPeaks,swapWritten,swapRead,put,num] {
    [swapBenchSeed,ram,swapBenchPeak,projectDirty,swapBenchFrame] if (!swapBenchSeed(ram) ||
        projectDirty() || !swapBenchPeak() || !swapBenchFrame()) { [] return 10; }
    [put] put("Tile RAM target MiB ");
    [num,ram] num(ram);
    [put] put("  p50/p95 us");
    [revision] var base = revision[0];
    [] var phase = 0;
    [phase] while (phase<3) {
        [swapBenchPhase,phase,base] var error = swapBenchPhase(phase,base);
        [error] if (error) { [phase,error] return 1000*phase+error; }
        [phase] phase = phase+1;
    }
    [put] put("\n  Sampled peaks (bytes)   process ");
    [num,swapPeaks] num(swapPeaks[0]);
    [put] put("   RAM tiles ");
    [num,swapPeaks] num(swapPeaks[1]*16384);
    [put] put("   disk tiles ");
    [num,swapPeaks] num(swapPeaks[2]*16384);
    [put] put("\n  16 KiB tiles written/read ");
    [num,swapWritten] num(swapWritten());
    [put] put("/");
    [num,swapRead] num(swapRead());
    [put] put("\n");
    [swapTrace,swapPeaks] if (swapTrace[5]!=73 || !swapPeaks[1]) { [] return 20; }
    [ram] if (ram==256) { [swapPeaks,swapWritten,swapRead] return
        swapPeaks[2] || swapWritten() || swapRead() ? 21 : 0; }
    [swapPeaks,swapWritten,swapRead] return swapPeaks[2] && swapWritten() && swapRead() ? 0 : 22;
}

unverified proc runSwapBench() uses [nargs,arg,cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,swapTrace,abiCall,symbol,utf,memAlloc,swapBenchRun,swapShutdown,memFree,swapError,put,num,layerCapacity,stackSlotBytes] {
    [nargs,cocoaInit] if (nargs()!=2 || !cocoaInit()) { [] return 1; }
    [arg] var ram = arg(1)=="--reference" ? 256 : arg(1)=="--medium" ? 4 : arg(1)=="--low" ? 1 : 0;
    [ram] if (!ram) { [] return 2; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 3; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [swapTrace,ram] swapTrace[1] = ram!=256;
    [swapTrace,abiCall,symbol,utf,ram] swapTrace[0] = abiCall(symbol("fopen"),utf("trace.bin"),
        utf(ram==256 ? "wbx" : "rb"),0,0,0,0,0);
    [swapTrace,memAlloc] swapTrace[2] = memAlloc(513*385*4);
    [swapTrace,memAlloc,layerCapacity,stackSlotBytes] swapTrace[3] = memAlloc(120+8*(11+(stackSlotBytes()/8)*layerCapacity()));
    [swapTrace,symbol] swapTrace[4] = symbol("clock_gettime_nsec_np");
    // Touch the comparison buffer in the writer too. Otherwise only
    // the readbacks would include it in their process footprint.
    [swapTrace] if (swapTrace[2]) {
        [abiCall,symbol,swapTrace] abiCall(symbol("memset"),swapTrace[2],165,513*385*4,0,0,0,0);
    }
    [swapTrace,swapBenchRun,ram] var error = swapTrace[0] && swapTrace[2] && swapTrace[3] ?
        swapBenchRun(ram) : 4;
    [error,swapTrace,abiCall,symbol] if (!error && swapTrace[1] && (
        abiCall(symbol("fread"),swapTrace[2],1,1,swapTrace[0],0,0,0) ||
        !abiCall(symbol("feof"),swapTrace[0],0,0,0,0,0,0) ||
        abiCall(symbol("ferror"),swapTrace[0],0,0,0,0,0,0))) { [] error = 5; }
    [swapTrace,abiCall,symbol] if (swapTrace[0] && abiCall(symbol("fclose"),swapTrace[0],0,0,0,0,0,0)) { [] error = 6; }
    [error] if (error) {
        [put] put("\nSwap replay failed, step code ");
        [num,error] num(error);
        [put] put(", swap error ");
        [num,swapError] num(swapError());
        [put] put("\n");
    } else {
        [put,ram] put(ram==256 ? "  Recorded 73 frames\n" : "  All 73 frames match byte for byte\n");
    }
    [swapShutdown] swapShutdown();
    [memFree,swapTrace] memFree(swapTrace[2]);
    [memFree,swapTrace] memFree(swapTrace[3]);
    [msg,pool] msg(pool,"drain");
    [error] return error ? 1 : 0;
}
