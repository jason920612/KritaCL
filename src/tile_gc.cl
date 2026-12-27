// historyPreview marks every physical slot from the active stack and
// reachable snapshots. The unused tail of each permutation does not
// own paint unless an ordinary history exchange still needs the slot.
// Run only after publishing the new history cursor. A borrowed view can
// be retired together with its directory. Leave writable aliases and
// temporary preview surfaces intact for their respective owners.
unverified proc tileCollectOrphans() uses [tileSize,tileResident,planes,tileHome,historyLayers,historyEpoch,tilePark,tileFreePlane,tileState] {
    [] var p = 0;
    [p] while (p<12) {
        [tileSize,p,tileResident,planes,tileHome,historyLayers,historyEpoch] if (tileSize[p] &&
            tileResident[p]!=2 && planes[p]==tileHome[p] && historyLayers[p]!=historyEpoch[0]) {
            [tilePark,p] tilePark(p);
            [tileFreePlane,tileState,p] tileFreePlane(tileState[0]+19456*p);
            [tileSize,p] tileSize[p] = 0;
        }
        [p] p = p+1;
    }
    [] return 1;
}
