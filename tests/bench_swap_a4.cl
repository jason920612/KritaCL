// Three full A4 studies at 300 ppi. Compare the A4CRC rows from three
// fresh processes. CRCs cover every source byte and the composited paper
// without retaining a second set of A4 images in memory or on disk.
buffer swapA4Fns[3];     // clock, crc32, memset_pattern4
buffer swapA4Crc[84];    // four checksums at each depth from 0 to 20
buffer swapA4Peak[4];    // footprint, RAM tiles, disk tiles, history bytes
buffer swapA4Us[20];
buffer swapA4Times[6];   // edit, undo and redo p50/p95

// Opaque gradients, a moving sun and strips of reflected light. Reuse
// one decoder-sized plane. Each import differs even at the partial edges.
unverified proc swapA4Sunset(dst,version) uses [swapA4Fns,abiCall,store32,memAlloc,memFree] {
    [memAlloc] var color = memAlloc(4);
    [color] if (!color) { [] return 0; }
    [swapA4Fns] var fill = swapA4Fns[2];
    [version] var cx = 650+version*61;
    [version] var cy = 1240+version*27;
    [version] var tint = version%3;
    [] var y = 0;
    [y] while (y<3508) {
        [y] var sea = y>=2140;
        [sea,y] var t = sea ? 3507-y : y;
        [sea,t,version,tint] var r = 19+version+(sea ? t/21 : t/12)+17*tint;
        [t,sea,version] var g = 45+t/18+version+(sea ? 12 : 0);
        [t,version,tint] var b = 95+t/34+version+13*tint;
        [store32,color,r,g,b] store32(color,0,4278190080+r*65536+g*256+b);
        [abiCall,fill,dst,color] abiCall(fill,dst,color,9920,0,0,0,0);
        [y,cy] var dy = y-cy;
        [] var half = 0;
        [dy] if (dy>= -320 && dy<=320) {
            [] half = 320;
            [half,dy] while (half*half+dy*dy>102400) { [half] half = half-1; }
        }
        [sea,y] if (sea && y%37<9) { [y] half = 195-(y-2140)/9; }
        [half] if (half) {
            [store32,color,sea,tint] store32(color,0,(sea ? 4293433487 : 4294964158)-tint*15);
            [abiCall,fill,dst,cx,half,color] abiCall(fill,dst+4*(cx-half),color,8*half,0,0,0,0);
        }
        [dst] dst = dst+9920;
        [y] y = y+1;
    }
    [memFree,color] memFree(color);
    [] return 1;
}

unverified proc swapA4Name(i) uses [ns] {
    [ns,i] return ns(i==0 ? "霧藍海面" : i==1 ? "暖橙落日" : "紫暮倒影");
}

unverified proc swapA4Seed(src) uses [layerAdd,swapA4Sunset,layerImport,installLayerName,swapA4Name,paintSaved,markProjectSaved] {
    [] var i = 0;
    [i] while (i<3) {
        [i,layerAdd,swapA4Sunset,src,layerImport,installLayerName,swapA4Name] if ((i && !layerAdd()) ||
            !swapA4Sunset(src,i) || !layerImport(src) || !installLayerName(i,swapA4Name(i))) { [] return 0; }
        [i] i = i+1;
    }
    [paintSaved,markProjectSaved] return paintSaved() && markProjectSaved();
}

unverified proc swapA4Sample() uses [tileProcessBytes,swapRamTiles,swapDiskTiles,historyBytes,swapA4Peak,swapRamMiB,swapDiskMiB] {
    [tileProcessBytes] var footprint = tileProcessBytes(1);
    [swapRamTiles] var ram = swapRamTiles();
    [swapDiskTiles] var scratch = swapDiskTiles();
    [historyBytes] var history = historyBytes();
    [footprint,swapA4Peak] if (footprint>swapA4Peak[0]) { [swapA4Peak,footprint] swapA4Peak[0] = footprint; }
    [ram,swapA4Peak] if (ram>swapA4Peak[1]) { [swapA4Peak,ram] swapA4Peak[1] = ram; }
    [scratch,swapA4Peak] if (scratch>swapA4Peak[2]) { [swapA4Peak,scratch] swapA4Peak[2] = scratch; }
    [history,swapA4Peak] if (history>swapA4Peak[3]) { [swapA4Peak,history] swapA4Peak[3] = history; }
    [footprint,ram,scratch,swapRamMiB,swapDiskMiB] return footprint>0 && ram>=0 &&
        ram<=64*swapRamMiB() && scratch>=0 && scratch<=64*swapDiskMiB();
}

// The active layer can change between revisions. Compare its index in
// the cross-budget trace, and compare pixels and visibility by depth.
unverified proc swapA4Frame(phase,depth) uses [docWidth,docHeight,docXRes,docYRes,layerCount,tileCount,layerVisible,layerActive,historyCursor,swapA4Sample,put,num,tileReleaseViews,layerName,msg1,swapA4Name,paper,layerRead,abiCall,swapA4Fns,docBytes,swapA4Crc,swapError] {
    [docWidth,docHeight,docXRes,docYRes,layerCount,tileCount,layerVisible,depth,swapA4Sample] if (
        docWidth()!=2480 || docHeight()!=3508 || docXRes()!=300000 || docYRes()!=300000 ||
        layerCount()!=3 || tileCount()!=3*2145 || !layerVisible(0) || !layerVisible(1) ||
        layerVisible(2)!=(depth<6 || depth>=9) || !swapA4Sample()) { [] return 0; }
    [put] put("A4CRC ");
    [num,phase] num(phase);
    [put] put(" ");
    [num,depth] num(depth);
    [put] put(" ");
    [num,layerActive] num(layerActive());
    [put] put(" ");
    [num,historyCursor] num(historyCursor[1]);
    [put] put(" ");
    [num,historyCursor] num(historyCursor[2]);
    [tileReleaseViews] tileReleaseViews(-1);
    [] var i = 0;
    [i] while (i<4) {
        [i,msg1,layerName,swapA4Name] if (i<3 && !msg1(layerName(i),"isEqualToString:",swapA4Name(i))) { [] return 0; }
        [i,paper,layerRead] var ptr = i==3 ? paper[0] : layerRead(i);
        [ptr] if (!ptr) { [] return 0; }
        [abiCall,swapA4Fns,ptr,docBytes] var sum = abiCall(swapA4Fns[1],0,ptr,docBytes(),0,0,0,0);
        [put] put(" ");
        [num,sum] num(sum);
        [phase] if (!phase) { [swapA4Crc,depth,i,sum] swapA4Crc[4*depth+i] = sum; }
        else { [swapA4Crc,depth,i,sum] if (swapA4Crc[4*depth+i]!=sum) { [] return 0; } }
        [i] i = i+1;
    }
    [put] put("\n");
    [tileReleaseViews] tileReleaseViews(-1);
    [swapError] return !swapError();
}

unverified proc swapA4Edit(i,src,full) uses [layerToggle,layerActive,layerSelect,layerImport,paintLineDown,paintMove,paintUp] {
    [i] if (i==6 || i==9) { [layerToggle] return layerToggle(2); }
    [i] var at = (i-1)%3;
    [layerActive,at,layerSelect] if (layerActive()!=at && !layerSelect(at)) { [] return 0; }
    [full] if (full) { [layerImport,src] return layerImport(src); }
    [paintLineDown,i,paintMove,paintUp] return paintLineDown(1967,3379,6,i*713559,82) &&
        paintMove(2223,3386) && paintMove(2479,3507) && paintUp();
}

// Time each operation including plane selection but excluding procedural
// input generation, save markers, footprint sampling and trace comparison.
unverified proc swapA4Phase(phase,src,base) uses [swapA4Sunset,abiCall,swapA4Fns,paintHistory,swapA4Edit,swapA4Us,paintSaved,markProjectSaved,revision,projectDirty,historyCursor,swapA4Frame,swapA4Times] {
    [] var i = 0;
    [i] while (i<20) {
        [i] i = i+1;
        [i] var full = i==2 || i==4 || i==8 || i==12 || i==15;
        [phase,full,swapA4Sunset,src,i] if (!phase && full && !swapA4Sunset(src,i+3)) { [] return 0; }
        [abiCall,swapA4Fns] var start = abiCall(swapA4Fns[0],6,0,0,0,0,0,0);
        [phase,paintHistory,swapA4Edit,i,src,full] var ok = phase ? paintHistory(phase) : swapA4Edit(i,src,full);
        [abiCall,swapA4Fns,start] var duration = (abiCall(swapA4Fns[0],6,0,0,0,0,0,0)-start+500)/1000;
        [ok] if (!ok) { [] return 0; }
        [i] var rank = i-1;
        [rank,swapA4Us,duration] while (rank && swapA4Us[rank-1]>duration) {
            [swapA4Us,rank] swapA4Us[rank] = swapA4Us[rank-1];
            [rank] rank = rank-1;
        }
        [swapA4Us,rank,duration] swapA4Us[rank] = duration;
        [phase,i] var depth = phase==1 ? 20-i : i;
        [phase,i,paintSaved,markProjectSaved] if (!phase && i==10 && (!paintSaved() || !markProjectSaved())) { [] return 0; }
        [revision,base,depth,projectDirty,phase,historyCursor,swapA4Frame] if (revision[0]!=base+depth ||
            projectDirty()!=(depth!=10) || (phase && (historyCursor[1]!=depth || historyCursor[2]!=20-depth)) ||
            !swapA4Frame(phase,depth)) { [] return 0; }
    }
    [swapA4Times,phase,swapA4Us] swapA4Times[phase*2] = swapA4Us[9];
    [swapA4Times,phase,swapA4Us] swapA4Times[phase*2+1] = swapA4Us[18];
    [] return 1;
}

unverified proc swapA4Run(src,ram) uses [historyConfigure,createA4,swapConfigure,swapA4Seed,swapA4Frame,revision,swapA4Phase,historyBytes,historyCursor,paintUndo,paintRedo,swapA4Peak,swapWritten,swapRead] {
    [historyConfigure,createA4,swapConfigure,ram,swapA4Seed,src,swapA4Frame] if (!historyConfigure(20,480) ||
        createA4(0,1)!=1 || !swapConfigure(ram,ram==512 ? 0 : 512,0) || !swapA4Seed(src) ||
        !swapA4Frame(0,0)) { [] return 10; }
    [revision] var base = revision[0];
    [swapA4Phase,src,base,historyBytes] if (!swapA4Phase(0,src,base) || historyBytes()<160*1048576) { [] return 11; }
    [swapA4Phase,src,base,paintUndo] if (!swapA4Phase(1,src,base) || paintUndo()) { [] return 12; }
    [swapA4Phase,src,base,paintRedo] if (!swapA4Phase(2,src,base) || paintRedo()) { [] return 13; }
    // Five localized strokes fit. The preceding whole-layer edit does not.
    [historyConfigure,historyBytes,historyCursor,swapA4Frame] if (!historyConfigure(20,8) ||
        historyBytes()>8388608 || historyCursor[1]!=5 || !swapA4Frame(3,20)) { [] return 14; }
    [] var depth = 20;
    [depth] while (depth>15) {
        [depth] depth = depth-1;
        [paintUndo,swapA4Frame,depth] if (!paintUndo() || !swapA4Frame(3,depth)) { [] return 15; }
    }
    [paintUndo] if (paintUndo()) { [] return 16; }
    [depth] while (depth<20) {
        [depth] depth = depth+1;
        [paintRedo,swapA4Frame,depth] if (!paintRedo() || !swapA4Frame(4,depth)) { [] return 17; }
    }
    [ram] if (ram==512) { [swapA4Peak,swapWritten,swapRead] return swapA4Peak[2] || swapWritten() || swapRead() ? 18 : 0; }
    [swapA4Peak,swapWritten,swapRead] return swapA4Peak[2] && swapWritten() && swapRead() ? 0 : 19;
}

unverified proc swapA4Report(ram) uses [put,num,swapA4Times,swapA4Peak,swapWritten,swapRead] {
    [put] put("A4 at 300 ppi, tile RAM target MiB ");
    [num,ram] num(ram);
    [put] put("  p50/p95 us");
    [] var phase = 0;
    [phase] while (phase<3) {
        [put,phase] put(!phase ? "  edit " : phase==1 ? "  undo " : "  redo ");
        [num,swapA4Times,phase] num(swapA4Times[2*phase]);
        [put] put("/");
        [num,swapA4Times,phase] num(swapA4Times[2*phase+1]);
        [phase] phase = phase+1;
    }
    [put] put("\n  Sampled peaks (bytes)   process ");
    [num,swapA4Peak] num(swapA4Peak[0]);
    [put] put("   RAM tiles ");
    [num,swapA4Peak] num(swapA4Peak[1]*16384);
    [put] put("   disk tiles ");
    [num,swapA4Peak] num(swapA4Peak[2]*16384);
    [put] put("   history ");
    [num,swapA4Peak] num(swapA4Peak[3]);
    [put] put("\n  16 KiB tiles written/read ");
    [num,swapWritten] num(swapWritten());
    [put] put("/");
    [num,swapRead] num(swapRead());
    [put] put("\n");
    [] return 1;
}

unverified proc runSwapA4() uses [nargs,arg,cocoaInit,library,msg,classOf,host,graphicsInit,paintInit,controlInit,swapA4Fns,symbol,memAlloc,swapA4Run,swapA4Report,memFree,swapShutdown,put,num,swapError] {
    [nargs,cocoaInit,library] if (nargs()!=2 || !cocoaInit() || !library("/usr/lib/libz.1.dylib")) { [] return 1; }
    [arg] var ram = arg(1)=="--reference" ? 512 : arg(1)=="--medium" ? 128 : arg(1)=="--low" ? 32 : 0;
    [ram] if (!ram) { [] return 2; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 3; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [swapA4Fns,symbol] swapA4Fns[0] = symbol("clock_gettime_nsec_np");
    [swapA4Fns,symbol] swapA4Fns[1] = symbol("crc32");
    [swapA4Fns,symbol] swapA4Fns[2] = symbol("memset_pattern4");
    [memAlloc] var src = memAlloc(2480*3508*4);
    [src,swapA4Run,ram] var error = src ? swapA4Run(src,ram) : 4;
    [error] if (error) {
        [put] put("\nA4 swap failure ");
        [num,error] num(error);
        [put] put(", swap error ");
        [num,swapError] num(swapError());
        [put] put("\n");
    } else { [swapA4Report,ram] swapA4Report(ram); }
    [memFree,src] memFree(src);
    [swapShutdown] swapShutdown();
    [msg,pool] msg(pool,"drain");
    [error] return error ? 1 : 0;
}
