// No window or fixture aliases. Reuse the sparse benchmark's exact
// 13-tile path for all 100 strokes. Save halfway and visit that version
// in both directions. Sample process footprint outside the timed loops.
unverified proc historyBenchRow(label) uses [put,num,historyCursor,tileHistoryCount,historyBytes,tileProcessBytes] {
    [put,label] put(label);
    [num,historyCursor] num(historyCursor[1]);
    [put] put(" ");
    [num,historyCursor] num(historyCursor[2]);
    [put] put(" ");
    [num,tileHistoryCount] num(tileHistoryCount());
    [put] put(" ");
    [num,historyBytes] num(historyBytes());
    [put] put(" ");
    [num,tileProcessBytes] num(tileProcessBytes(1));
    [put] put("\n");
    [] return 1;
}

unverified proc historyBenchReplay(direction) uses [nsNow,paintHistory,paintDirty,sampleTime,showUs,put,historyBenchRow] {
    [] var i = 0;
    [i] while (i<100) {
        [nsNow] var start = nsNow();
        [paintHistory,direction] if (!paintHistory(direction)) { [] return 0; }
        [sampleTime,i,nsNow,start] sampleTime(i,nsNow()-start);
        [i] i = i+1;
        [paintDirty,i] if (paintDirty()!=(i!=50)) { [] return 0; }
        [direction,i] if (direction==1 && i==50) { [historyBenchRow] historyBenchRow("  halfway     "); }
    }
    [put,direction] put(direction==1 ? "  Undo p50/p95 us   " : "  Redo p50/p95 us   ");
    [showUs] showUs(49);
    [showUs] showUs(94);
    [put] put("\n");
    [paintHistory,direction] return !paintHistory(direction);
}

unverified proc runHistoryBench() uses [nativeInit,timerFn,symbol,setExtent,paintInit,historyConfigure,paintDown,paintMove,paintUp,paintSaved,put,historyBenchRow,historyCursor,tileHistoryCount,historyBytes,historyBenchReplay,historyPreview,paintDirty,paintUndo] {
    [nativeInit] if (!nativeInit()) { [] return 1; }
    [timerFn,symbol] timerFn[0] = symbol("clock_gettime_nsec_np");
    [setExtent,paintInit,historyConfigure] if (!setExtent(2480,3508) || !paintInit() ||
        !historyConfigure(100,480)) { [] return 2; }
    [put] put("A4 100 strokes. Undo steps, redo steps, saved tiles, history bytes, process footprint bytes\n");
    [] var i = 0;
    [i] while (i<100) {
        [paintDown,i] if (!paintDown(290,1754,6,i%2 ? 11273388 : 12607713,75,0)) { [] return 3; }
        [] var j = 1;
        [j] while (j<=64) {
            [paintMove,j] paintMove(290+j*8,1754+j*2);
            [j] j = j+1;
        }
        [paintUp] if (!paintUp()) { [] return 4; }
        [i] i = i+1;
        [i] if (i==50) { [paintSaved] paintSaved(); [historyBenchRow] historyBenchRow("  saved       "); }
    }
    [historyBenchRow] historyBenchRow("  painted     ");
    [historyCursor,tileHistoryCount,historyBytes] if (historyCursor[1]!=100 || tileHistoryCount()!=99*13 ||
        historyBytes()!=100*65536+99*13*16384) { [] return 5; }
    [historyBenchReplay] if (!historyBenchReplay(1)) { [] return 6; }
    [historyBenchRow] historyBenchRow("  undone      ");
    [historyCursor,tileHistoryCount,historyBenchReplay] if (historyCursor[2]!=100 || tileHistoryCount()!=1300 ||
        !historyBenchReplay(2)) { [] return 7; }
    [historyBenchRow] historyBenchRow("  redone      ");
    [historyPreview,historyConfigure,historyCursor,paintDirty,historyBytes] if (historyPreview(100,8)!=30000 ||
        !historyConfigure(100,8) || historyCursor[1]!=30 || !paintDirty() ||
        historyBytes()!=30*(65536+13*16384)) { [] return 8; }
    [historyBenchRow] historyBenchRow("  8 MiB       ");
    [] i = 0;
    [i] while (i<30) {
        [paintUndo] if (!paintUndo()) { [] return 9; }
        [i] i = i+1;
    }
    [paintUndo,historyCursor,paintDirty] return paintUndo() || historyCursor[2]!=30 || !paintDirty();
}
