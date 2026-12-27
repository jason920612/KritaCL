// Render a reproducible five-plane scene without AppKit. Timings include
// the real undo and visibility work, but exclude drawing the window.
buffer timerFn[1];
buffer benchTimes[512];
unverified proc nsNow() uses [abiCall,timerFn] {
    [abiCall,timerFn] return abiCall(timerFn[0],6,0,0,0,0,0,0);
}
unverified proc sampleTime(i,elapsedNS) uses [benchTimes] {
    [i,benchTimes,elapsedNS] while (i>0 && benchTimes[i-1]>elapsedNS) {
        [benchTimes,i] benchTimes[i] = benchTimes[i-1];
        [i] i = i-1;
    }
    [benchTimes,i,elapsedNS] benchTimes[i] = elapsedNS;
    [] return 1;
}
unverified proc showUs(i) uses [benchTimes,num,put] {
    [benchTimes,num,i] num((benchTimes[i]+500)/1000);
    [put] put(" ");
    [] return 0;
}
// Five allocated planes. Opaque imported base; two brush/shape planes
// occupying ~2/3 and ~1/2 of each block; hidden mask; translucent glaze.
unverified proc seedBenchPlanes(w,h) uses [stackInfo,store32,docTiles,setExtent,paintInit,layerPointer,putSlotVisible,putSlotOpacity,putSlotTag,planeAt] {
    [setExtent,w,h,paintInit] if (!setExtent(w,h) || !paintInit()) { [] return 0; }
    [stackInfo] stackInfo[0] = 5;
    [stackInfo] stackInfo[1] = 4;
    [] var p = 0;
    [p] while (p<5) {
        // These fixtures write through raw plane aliases. Keep them out
        // of the separate --tiles storage and stroke measurements.
        [layerPointer,p] layerPointer(p);
        [p,putSlotVisible] putSlotVisible(p,p!=3);
        [p,putSlotOpacity] putSlotOpacity(p,p==0 ? 100 : p==1 ? 85 : p==4 ? 72 : 100);
        [] var t = 0;
        [t,docTiles] while (t<docTiles()) {
            [p,t,putSlotTag] putSlotTag(p,t,p ? 1 : 2);
            [t] t = t+1;
        }
        [p] p = p+1;
    }
    [] var y = 0;
    [y,h] while (y<h) {
        [] var x = 0;
        [x,w] while (x<w) {
            [y,x,w] var pos = 4*(y*w+x);
            [x,y] var a = 96+(x+y)%128;
            [store32,pos,x,y,planeAt] store32(planeAt(0),pos,4278190080+(x%256)*65536+(y%256)*256+(x+y)%256);
            [store32,pos,x,y,a,planeAt] store32(planeAt(1),pos,(x+y/2)%96<64 ? a*16777216+5380160 : 0);
            [store32,pos,x,y,a,planeAt] store32(planeAt(2),pos,(x/2+y)%80<40 ? a*16777216+2044992 : 0);
            [store32,pos,x,planeAt] store32(planeAt(3),pos,(x%256)*16777216);
            [store32,pos,a,planeAt] store32(planeAt(4),pos,a*16777216+2703699);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}
unverified proc penBench(r) uses [paintDown,paintMove,paintUp,nsNow,docHeight,showUs,sampleTime] {
    [docHeight] var y = docHeight()/2;
    [] var i = 0;
    [] var down = 0;
    [] var up = 0;
    [i] while (i<8) {
        [nsNow] var t = nsNow();
        [paintDown,y,r,i] paintDown(290,y,r,i%2 ? 11273388 : 12607713,75,0);
        [i] if (i) { [down,nsNow,t] down = down+nsNow()-t; }
        [] var j = 1;
        [j] while (j<=64) {
            [nsNow] t = nsNow();
            [paintMove,j,y] paintMove(290+j*8,y+j*2);
            [sampleTime,i,j,nsNow,t] sampleTime(i*64+j-1,nsNow()-t);
            [j] j = j+1;
        }
        [nsNow] t = nsNow();
        [paintUp] if (!paintUp()) { [] return 1; }
        [i] if (i) { [up,nsNow,t] up = up+nsNow()-t; }
        [i] i = i+1;
    }
    [showUs] showUs(256);
    [showUs] showUs(486);
    [sampleTime,down] sampleTime(0,down/7);
    [showUs] showUs(0);
    [sampleTime,up] sampleTime(0,up/7);
    [showUs] showUs(0);
    [] return 0;
}
unverified proc toggleBench(index,reps) uses [layerToggle,nsNow,benchTimes,showUs] {
    [] var i = 0;
    [] var off = 0;
    [] var on = 0;
    [i,reps] while (i<reps) {
        [nsNow] var start = nsNow();
        [layerToggle,index] layerToggle(index);
        [nsNow] var mid = nsNow();
        [layerToggle,index] layerToggle(index);
        [on,nsNow,mid] on = on+nsNow()-mid;
        [off,mid,start] off = off+mid-start;
        [i] i = i+1;
    }
    [benchTimes,off,reps] benchTimes[0] = off/reps;
    [benchTimes,on,reps] benchTimes[1] = on/reps;
    [showUs] showUs(0);
    [showUs] showUs(1);
    [] return 1;
}

// Report the first change separately. The remaining pairs test repeated
// visibility comparisons without intervening edits to the document.
unverified proc profile(w,h) uses [seedBenchPlanes,setPaperTransparent,put,num,toggleBench,penBench] {
    [seedBenchPlanes,w,h,setPaperTransparent] if (!seedBenchPlanes(w,h) || !setPaperTransparent(0)) { [] return 1; }
    [num,w] num(w);
    [put] put("x");
    [num,h] num(h);
    [put] put("  first hide/show ");
    [toggleBench] toggleBench(4,1);
    [put] put("  repeated hide/show ");
    [toggleBench] toggleBench(4,10);
    [put] put("\n  pen radius 6    ");
    [penBench] if (penBench(6)) { [] return 1; }
    [put] put("\n  pen radius 24   ");
    [penBench] if (penBench(24)) { [] return 1; }
    [put] put("\n");
    [] return 0;
}
unverified proc runBench() uses [nativeInit,timerFn,symbol,put,profile,nargs,arg,tileBench] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [timerFn,symbol] timerFn[0] = symbol("clock_gettime_nsec_np");
    // Sample storage in a fresh process before seeding the visibility scenes.
    [nargs,arg] if (nargs()==2 && arg(1)=="--tiles") { [tileBench] return tileBench(); }
    [put] put("Microseconds. Brush columns are move p50, move p95, mean down and mean up.\n");
    [profile] return profile(1200,800) || profile(2048,2048);
}
