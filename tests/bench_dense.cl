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

unverified proc putSlotVisible(p,v) uses [stackInfo] { [stackInfo,p,v] stackInfo[14+p] = v; [] return 1; }
unverified proc putSlotOpacity(p,v) uses [stackInfo] { [stackInfo,p,v] stackInfo[26+p] = v; [] return 1; }
unverified proc putSlotTag(p,t,v) uses [stackInfo] { [stackInfo,p,t,v] stackInfo[3050+2432*p+t] = v; [] return 1; }
unverified proc planeAt(p) uses [planes] { [planes,p] return planes[p]; }
