// Tile bytes cover BGRA8 payload only. Process counters also include
// everything outside the tile store, and vary under memory pressure.
unverified proc tileBenchRow(label,expected,saved) uses [put,num,layerCount,historyCursor,benchMemory,tileCount,tileHistoryCount] {
    [tileCount] var live = tileCount();
    [tileHistoryCount] var history = tileHistoryCount();
    [put,label] put(label);
    [num,layerCount] num(layerCount());
    [put] put(" ");
    [num,historyCursor] num(historyCursor[1]);
    [put] put(" ");
    [num,live] num(live);
    [put] put(" ");
    [num,history] num(history);
    [put] put(" ");
    [num,live,history] num((live+history)*16384);
    [put] put(" ");
    [benchMemory,live,expected,history,saved] return benchMemory() && live==expected && history==saved;
}
