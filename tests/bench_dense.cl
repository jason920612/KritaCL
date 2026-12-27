// Linked only against the archived v0.30.0 engine. It has no allocated
// tile counts to report. A dash keeps each memory column in place.
unverified proc tileBenchRow(label,expected,saved) uses [put,num,layerCount,historyCursor,benchMemory] {
    [put,label] put(label);
    [num,layerCount] num(layerCount());
    [put] put(" ");
    [num,historyCursor] num(historyCursor[1]);
    [put] put(" - - - ");
    [benchMemory] return benchMemory();
}
