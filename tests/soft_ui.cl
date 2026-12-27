// Drive the native selection history actions rather than the paint history.
unverified proc clickSelectionHistory(item) uses [refreshSelectionMenu,selectionItems,msg,msg1,eventAction] {
    [refreshSelectionMenu] refreshSelectionMenu();
    [selectionItems,item] var entry = selectionItems[item];
    [msg,entry] var menu = msg(entry,"menu");
    [msg1,menu,entry] var index = msg1(menu,"indexOfItem:",entry);
    [index,entry,msg] if (index<0 || !msg(entry,"isEnabled")) { [] return 0; }
    [msg1,menu,index] msg1(menu,"performActionForItemAtIndex:",index);
    [eventAction] return eventAction(960,620);
}

// A horizontal ramp crosses the half-opacity threshold exactly at x=23.
// The fainter variant never reaches it, so the first outline is at x=25.
unverified proc makeUIRamp(faint) uses [memAlloc,docWidth,docHeight,maskByte,applyMask] {
    [docWidth] var stride = docWidth();
    [memAlloc,stride,docHeight] var map = memAlloc(stride*docHeight()+4);
    [map] if (!map) { [] return 0; }
    [] var y = 20;
    [y] while (y<=32) {
        [] var x = 20;
        [x] while (x<=36) {
            [x,faint] var weight = faint ? (x<25 ? 17 : 63) :
                x==20 ? 1 : x==21 ? 63 : x==22 ? 127 : x==23 ? 128 : x==24 ? 192 : 255;
            [maskByte,map,stride,y,x,weight] maskByte(map,y*stride+x,weight);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [applyMask,map] return applyMask(map,0);
}

// Read the actual CG output for the selection tint, shape clip and brush
// contour. Sampling one interior row avoids antialiasing at the corners.
unverified proc checkSoftPixels(mode) uses [state,beginUI,beginOverlayClip,selectionMaskUI,rect,drawToolOverlay,endOverlayClip,abiCall,symbol,surface,load32,selectionWeight,finishUI] {
    [state,mode] state[3] = mode>=2 ? 0 : 6;
    [beginUI] if (!beginUI(960,620,1)) { [] return 0; }
    [beginOverlayClip] beginOverlayClip(0,0,960,620);
    [mode] if (mode==1) {
        [selectionMaskUI] selectionMaskUI(620,1);
        [rect] rect(0,0,960,620,16777215);
    } else { [drawToolOverlay] drawToolOverlay(960,620); }
    [endOverlayClip] endOverlayClip();
    [abiCall,symbol,surface] var pixels = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [pixels] var ok = pixels!=0;
    [] var x = 76;
    [ok,x] while (ok && x<152) {
        [load32,pixels,x] var alpha = load32(pixels,4*(960*266+320+x))/16777216;
        [mode] if (mode>=2) {
            [mode,x,alpha] ok = alpha==((x==(mode==2 ? 92 : 100) || x==147) ? 255 : 0);
        } else {
            [selectionWeight,x] var weight = selectionWeight(x/4,26);
            [mode,weight] var expected = mode ? weight : (weight*82+128)/256;
            [alpha,expected] ok = alpha>=expected-1 && alpha<=expected+1;
        }
        [x] x = x+1;
    }
    [finishUI,ok] return finishUI() && ok;
}

// At a four-pixel feather the original outside pixel at (19,30) remains
// black on the left, but gains partial coverage on the staged right pane.
unverified proc checkProofPair() uses [memAlloc,memFree,selectAdjustedMap,selectionProofPixels,load32,docWidth] {
    [selectAdjustedMap] var map = selectAdjustedMap(0,4);
    [map] if (!map) { [] return 0; }
    [memAlloc] var pixels = memAlloc(640*304*4);
    [pixels] if (!pixels) { [memFree,map] memFree(map); [] return 0; }
    [] var offset = 640*152+54;
    [selectionProofPixels,pixels,map,load32,offset,docWidth] var ok = selectionProofPixels(pixels,map,4)==1 &&
        load32(pixels,4*offset)==4278190080 && load32(map,30*docWidth()+19)%256>0 &&
        load32(pixels,4*(offset+336))==4278190080+65793*(load32(map,30*docWidth()+19)%256);
    [memFree,pixels] memFree(pixels);
    [memFree,map] memFree(map);
    [ok] return ok;
}

unverified proc checkSoftUI() uses [refreshSelectionMenu,msg,msgV,classOf,vec,selectionItems,historyCursor,selectBox,selectAdjust,selection,clickSelectionHistory,canSelectRedo,canSelectUndo,selectMap,selectionProof,dimension,state,setCanvasZoom,makeUIRamp,checkSoftPixels,selectPeak,resetSelection,controlResize,checkProofPair] {
    [historyCursor] var edits = historyCursor[1];
    [refreshSelectionMenu] refreshSelectionMenu();
    [msg,selectionItems] if (msg(selectionItems[11],"isEnabled") || msg(selectionItems[15],"isEnabled") ||
        msg(selectionItems[16],"isEnabled")) { [] return 1401; }
    [selectBox,selectAdjust,selection] if (!selectBox(20,20,40,40) || !selectAdjust(0,3) || selection[5]!=2) { [] return 1402; }
    [clickSelectionHistory,canSelectRedo,selection] if (!clickSelectionHistory(15) || !canSelectRedo() || selection[5]) { [] return 1403; }
    [selectMap] var version = selectMap[1];
    [msg,msgV,classOf,vec] var preview = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,152)),"autorelease");
    [] var i = 0;
    [i] while (i<4) {
        [msg,selectionItems,i,selectionProof,preview] if (!msg(selectionItems[11+i],"isEnabled") ||
            selectionProof(preview,i,4)!=1) { [] return 1404; }
        [msg,preview] var image = msg(preview,"image");
        [image,dimension] if (!image || dimension(image,"size",0)!=320 || dimension(image,"size",1)!=152) { [] return 1405; }
        [i] i = i+1;
    }
    [checkProofPair,selectionProof,preview] if (!checkProofPair() || selectionProof(preview,2,12)!=2) { [] return 1413; }
    [selectMap,version,canSelectRedo,selection] if (selectMap[1]!=version || !canSelectRedo() || selection[5]) { [] return 1406; }
    [clickSelectionHistory,canSelectRedo,selection] if (!clickSelectionHistory(16) || canSelectRedo() || selection[5]!=2) { [] return 1407; }
    [setCanvasZoom] setCanvasZoom(400);
    [state] state[5] = 320;
    [state] state[6] = 160;
    [makeUIRamp,checkSoftPixels] if (!makeUIRamp(0) || !checkSoftPixels(0)) { [] return 1408; }
    [checkSoftPixels] if (!checkSoftPixels(1)) { [] return 1409; }
    [checkSoftPixels] if (!checkSoftPixels(2)) { [] return 1410; }
    [makeUIRamp,selectPeak,checkSoftPixels] if (!makeUIRamp(1) || selectPeak()!=63 || !checkSoftPixels(3)) { [] return 1411; }
    [resetSelection] resetSelection();
    [controlResize] controlResize(960,620);
    [historyCursor,edits,canSelectUndo,canSelectRedo] if (historyCursor[1]!=edits || canSelectUndo() || canSelectRedo()) { [] return 1412; }
    [] return 0;
}
