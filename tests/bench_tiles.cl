// Read both process-wide counters separately from allocated tile bytes.
unverified proc benchMemory() uses [tileProcessBytes,num,put] {
    [tileProcessBytes] var resident = tileProcessBytes(0);
    [tileProcessBytes] var footprint = tileProcessBytes(1);
    [num,resident] num(resident);
    [put] put(" ");
    [num,footprint] num(footprint);
    [put] put("\n");
    [resident,footprint] return resident && footprint;
}

// Use identical dimensions for blank, sparse and dense storage. The
// first stroke spans the last four tiles including both partial edges.
// Import an opaque source from the white template without allocating
// another plane or queue in the benchmark.
unverified proc tileBench() uses [setExtent,paintInit,docTiles,put,tileBenchRow,layerAdd,layerCount,paintLineDown,paintMove,paintUp,penBench,layerImport,blankPlanes,paintUndo,paintRedo,load32,paper,docBytes] {
    [setExtent,paintInit,docTiles] if (!setExtent(2480,3508) || !paintInit() || docTiles()!=2145) { [] return 1; }
    [put] put("A4 2480x3508. Layers, undo steps, live tiles, history tiles, tile bytes, resident bytes, footprint bytes\n");
    [tileBenchRow] if (!tileBenchRow("  initial  ",0,0)) { [] return 2; }
    [layerCount] while (layerCount()<6) {
        [layerAdd] if (!layerAdd()) { [] return 3; }
    }
    [tileBenchRow] if (!tileBenchRow("  blank    ",0,0)) { [] return 4; }
    [paintLineDown,paintMove,paintUp] if (!paintLineDown(2399,3427,6,255,100) ||
        !paintMove(2479,3507) || !paintUp()) { [] return 5; }
    [docBytes] var last = docBytes()-4;
    [paper,load32,last,tileBenchRow] if (load32(paper[0],last)!=4278190335 || !tileBenchRow("  corner   ",4,0)) { [] return 6; }
    [put] put("  Brush radius 6 in us. Move p50, move p95, mean down, mean up   ");
    [penBench] if (penBench(6)) { [] return 7; }
    [put] put("\n");
    // Eight passes over the same thirteen tiles leave seven prior
    // nonblank versions. Undo exchanges the fill and the sparse plane.
    [tileBenchRow] if (!tileBenchRow("  local    ",17,7*13)) { [] return 7; }
    [layerImport,blankPlanes,load32,paper,last,tileBenchRow] if (!layerImport(blankPlanes[1]) ||
        load32(paper[0],last)!=4294967295 || !tileBenchRow("  filled   ",2145,7*13+17)) { [] return 8; }
    [paintUndo,load32,paper,last,tileBenchRow] if (!paintUndo() ||
        load32(paper[0],last)!=4278190335 || !tileBenchRow("  undo     ",17,7*13+2145)) { [] return 9; }
    [paintRedo,load32,paper,last,tileBenchRow] if (!paintRedo() ||
        load32(paper[0],last)!=4294967295 || !tileBenchRow("  redo     ",2145,7*13+17)) { [] return 10; }
    [] return 0;
}
