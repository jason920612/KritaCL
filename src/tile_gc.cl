// Only the first count entries of the slot permutation belong to a
// stack. The tail contains reusable slots, including layers hidden by a
// merge or flatten. Undo and redo can still make those layers visible.
unverified proc tileSlotRetained(p) uses [stackInfo,historyCursor,historyPlane,historyStack] {
    [] var i = 0;
    [i,stackInfo] while (i<stackInfo[0]) {
        [stackInfo,i,p] if (stackInfo[2+i]==p) { [] return 1; }
        [i] i = i+1;
    }
    // The current stack plus one saved stack per reachable record
    // covers both sides of every transition, including whole-canvas
    // swaps. Each canvas directory owns its own payloads separately.
    [historyCursor] var j = 12-historyCursor[1];
    [j,historyCursor] while (j<12+historyCursor[2]) {
        [historyCursor,j] var slot = (historyCursor[0]+j)%12;
        [historyPlane,slot,p] if (historyPlane[slot]==p) { [] return 1; }
        [slot] var row = slot*32234;
        [] i = 0;
        [i,historyStack,row] while (i<historyStack[row]) {
            [historyStack,row,i,p] if (historyStack[row+2+i]==p) { [] return 1; }
            [i] i = i+1;
        }
        [j] j = j+1;
    }
    [] return 0;
}

// Run only after publishing the new history cursor. A borrowed view can
// be retired together with its directory. Leave writable aliases and
// temporary preview surfaces intact for their respective owners.
unverified proc tileCollectOrphans() uses [tileSize,tileResident,planes,tileHome,tileSlotRetained,tilePark,tileFreePlane,tileState] {
    [] var p = 0;
    [p] while (p<12) {
        [tileSize,p,tileResident,planes,tileHome,tileSlotRetained] if (tileSize[p] &&
            tileResident[p]!=2 && planes[p]==tileHome[p] && !tileSlotRetained(p)) {
            [tilePark,p] tilePark(p);
            [tileFreePlane,tileState,p] tileFreePlane(tileState[0]+19456*p);
            [tileSize,p] tileSize[p] = 0;
        }
        [p] p = p+1;
    }
    [] return 1;
}
