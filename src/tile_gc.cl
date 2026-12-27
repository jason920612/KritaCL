// historyPreview marks every physical slot from the active stack and
// reachable snapshots. The unused tail of each permutation does not
// own paint unless an ordinary history exchange still needs the slot.
// Run only after publishing the new history cursor. A borrowed view can
// be retired together with its directory. Leave writable aliases and
// temporary preview surfaces intact for their respective owners.
unverified proc tileCollectOrphans() uses [historyEpoch,tilePark,tileFreePlane,tileState,layerCapacity,planeExtent,planeState,planeAt,planeHome,planeEpoch,putPlaneExtent,tileDirBytes] {
    [] var p = 0;
    [p,layerCapacity] while (p<layerCapacity()) {
        [p,historyEpoch,planeExtent,planeState,planeAt,planeHome,planeEpoch] if (planeExtent(p) &&
            planeState(p)!=2 && planeAt(p)==planeHome(p) && planeEpoch(p)!=historyEpoch[0]) {
            [tilePark,p] tilePark(p);
            [tileFreePlane,tileState,p,tileDirBytes] tileFreePlane(tileState[0]+tileDirBytes()*p);
            [p,putPlaneExtent] putPlaneExtent(p,0);
        }
        [p] p = p+1;
    }
    [] return 1;
}
