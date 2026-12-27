// Filter inspector. The two sampled previews never replace paper or the
// original pixels. Applying is one operation even when a selection supplies
// the mask. Closing, comparing and autosaving do not touch the undo ring.
// 0 new (1) / edit (2), 1 kind, 2..4 parameters, 5 strength, 6 split (‰),
// 7 capture (1..4 parameters, 5 split), 8 revision, 9 active index,
// 10 optional selection mask, 11..12 thumbnail size, 13..14 pixels,
// 15 dirty, 16 selection ID, 17 extent, 18 focused slider, 19 error, 20 hidden.
buffer fxState[21];
buffer fxBackup[11];
// Two sampled, alpha-weighted luminance distributions. Use the original
// straight colors for binning. The checker is purely a display aid.
buffer fxBins[257];
unverified proc fxBin(pixel,base) uses [fxBins] {
    [pixel] var alpha = pixel/16777216;
    [alpha] if (!alpha) { [] return 0; }
    [pixel] var luma = 77*(pixel/65536%256)+150*(pixel/256%256)+29*(pixel%256);
    [luma,alpha,base] var bin = base+luma*255/(512*alpha);
    [fxBins,bin,alpha] fxBins[bin] = fxBins[bin]+alpha;
    [fxBins,bin] if (fxBins[bin]>fxBins[256]) { [fxBins,bin] fxBins[256] = fxBins[bin]; }
    [] return 1;
}

unverified proc fxCancel() uses [fxState,memFree] {
    [memFree,fxState] memFree(fxState[10]);
    [memFree,fxState] memFree(fxState[13]);
    [memFree,fxState] memFree(fxState[14]);
    [] var i = 0;
    [i] while (i<21) { [fxState,i] fxState[i] = 0; [i] i = i+1; }
    [] return 1;
}

unverified proc fxChoose(kind) uses [fxState] {
    [kind] if (kind<1 || kind>8) { [] return 0; }
    [fxState,kind] fxState[1] = kind;
    [fxState,kind] fxState[2] = kind==1 ? 110 : kind==5 ? 124 : kind==6 ? 128 : kind==7 ? 5 : kind==8 ? 1907520 : 0;
    [fxState,kind] fxState[3] = kind==1 ? 120 : kind==5 ? 105 : kind==8 ? 16765815 : 0;
    [fxState,kind] fxState[4] = kind==1 ? 125 : kind==5 ? 83 : 0;
    [fxState] fxState[15] = 1;
    [fxState,kind] fxState[18] = kind==1 || kind>=5 && kind!=8 ? 1 : 4;
    [] return 2;
}

unverified proc fxCurrent() uses [fxState,revision,layerActive,selectMap,docWidth,docHeight] {
    [fxState,revision,layerActive,selectMap,docWidth,docHeight] return fxState[0] && fxState[8]==revision[0] &&
        fxState[9]==layerActive() && fxState[16]==selectMap[1] && fxState[17]==docWidth()*8192+docHeight();
}

unverified proc fxBegin(edit) uses [fxState,warp,layerCount,layerActive,layerSlot,pauseFrames,cursorHide,dismissPickers,cancelTurn,cancelSizeGesture,cancelSelectionGesture,state,selection,opacityBuild,fxCancel,fxChoose,revision,selectMap,docWidth,docHeight,memAlloc,layerReserve,slotFilter,slotFirst,slotSecond,slotThird,slotOpacity,finishStroke] {
    [fxState,warp,edit,layerCount,layerReserve,finishStroke] if (fxState[0] || warp[0] || !finishStroke() || (!edit && !layerReserve(layerCount()+1))) { [] return 0; }
    [pauseFrames] pauseFrames();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,edit,slotFilter] if (p<0 || (edit && !slotFilter(p))) { [] return 0; }
    [cancelTurn] cancelTurn();
    [cancelSizeGesture] cancelSizeGesture();
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [state] state[10] = 0;
    [edit,selection] if (!edit && selection[0]) {
        [fxState,opacityBuild] fxState[10] = opacityBuild(2,0);
        [fxState] if (!fxState[10]) { [] return 0; }
    }
    [fxState,edit] fxState[0] = edit ? 2 : 1;
    [fxChoose,edit,p,slotFilter] fxChoose(edit ? slotFilter(p) : 1);
    [fxState] fxState[5] = 100;
    [edit] if (edit) {
        [fxState,p,slotFirst] fxState[2] = slotFirst(p);
        [fxState,p,slotSecond] fxState[3] = slotSecond(p);
        [fxState,p,slotThird] fxState[4] = slotThird(p);
        [fxState,p,slotOpacity] fxState[5] = slotOpacity(p);
    }
    [fxState] fxState[6] = 500;
    [fxState,revision] fxState[8] = revision[0];
    [fxState,layerActive] fxState[9] = layerActive();
    [fxState,selectMap] fxState[16] = selectMap[1];
    [fxState,docWidth,docHeight] fxState[17] = docWidth()*8192+docHeight();
    [fxState,memAlloc] fxState[13] = memAlloc(768*512*4);
    [fxState,memAlloc] fxState[14] = memAlloc(768*512*4);
    [fxState] if (!fxState[13] || !fxState[14]) { [fxCancel] fxCancel(); [] return 0; }
    [] return 1;
}

// Only metadata is substituted for this synchronous sample pass. No
// AppKit calls or callbacks until after restoring the entire prefix.
unverified proc fxSetup() uses [fxState,stackInfo,fxBackup,adjustSet,copyMem,stackBank,layerCapacity,orderSlot,slotParent,putOrderSlot,putSlotParent,putSlotVisible,putSlotMap,putSlotDisabled,putSlotLink,putSlotMode,putSlotOpacity,putRecordWord,matteWord] {
    [] var i = 0;
    [i] while (i<11) { [fxBackup,stackInfo,i] fxBackup[i] = stackInfo[i]; [i] i = i+1; }
    [copyMem,stackBank,layerCapacity] copyMem(stackBank[5],stackBank[1],1792*layerCapacity());
    [fxState,orderSlot] var p = orderSlot(fxState[9]);
    [fxState] if (fxState[0]==1) {
        [p,slotParent] var parent = slotParent(p);
        [stackInfo] i = stackInfo[0];
        [i,orderSlot] p = orderSlot(i);
        [i,fxState] while (i>fxState[9]+1) {
            [i,putOrderSlot,orderSlot] putOrderSlot(i,orderSlot(i-1));
            [i] i = i-1;
        }
        [i,p,putOrderSlot] putOrderSlot(i,p);
        [stackInfo] stackInfo[0] = stackInfo[0]+1;
        [stackInfo] stackInfo[8] = stackInfo[8]+1;
        [p,parent,putSlotParent] putSlotParent(p,parent);
        [p,putSlotVisible] putSlotVisible(p,1);
        [p,fxState,putSlotMap] putSlotMap(p,fxState[10]);
        [putRecordWord,matteWord,p] putRecordWord(matteWord(p),0);
        [p,putSlotDisabled] putSlotDisabled(p,0);
        [p,putSlotLink] putSlotLink(p,0);
        [p,putSlotMode] putSlotMode(p,0);
    }
    [p,fxState,putSlotOpacity] putSlotOpacity(p,fxState[5]);
    [adjustSet,p,fxState] return adjustSet(p,fxState[1],fxState[2],fxState[3],fxState[4]);
}

unverified proc fxPaper(pixel,x,y) uses [] {
    [pixel] if (pixel>=4278190080) { [pixel] return pixel; }
    [x,y] var shade = (x/9+y/9)%2 ? 193 : 226;
    [shade,pixel] return 4278190080+pixel%16777216+((shade*(255-pixel/16777216)+127)/255)*65793;
}

unverified proc fxSample(w,h) uses [folderContribution,vectorMode,vectorCount,kraSheetPixels,clipOver,fxBins,fxBin,fxCurrent,fxState,docWidth,docHeight,fxSetup,folderPlan,paper,load32,store32,fxPaper,folderSample,stackInfo,fxBackup,orderSlot,copyMem,stackBank,layerCapacity] {
    [fxCurrent,w,h] if (!fxCurrent() || w<1 || h<1 || w>768 || h>512) { [] return 0; }
    [fxState,w,h] if (!fxState[15] && fxState[11]==w && fxState[12]==h) { [] return 1; }
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [] var slot = 0;
    [slot] while (slot<=256) { [fxBins,slot] fxBins[slot] = 0; [slot] slot = slot+1; }
    // A visible vector sheet sits above the entire filter stack.
    [vectorMode,vectorCount] var show = vectorMode() && vectorCount();
    [show,kraSheetPixels] var sheet = show ? kraSheetPixels() : 0;
    [show,sheet] if (show && !sheet) { [] return 0; }
    [fxSetup] fxSetup();
    [fxState,folderContribution,orderSlot] fxState[20] = !folderContribution(orderSlot(fxState[9]+(fxState[0]==1)),-1);
    [folderPlan] var end = folderPlan(-1);
    [] var y = 0;
    [y,h] while (y<h) {
        [y,height,h,width] var row = (2*y+1)*height/(2*h)*width;
        [] var x = 0;
        [x,w] while (x<w) {
            [row,x,width,w] var pos = (row+(2*x+1)*width/(2*w))*4;
            [x,w,y] var offset = (x+w*y)*4;
            [load32,paper,pos] var before = load32(paper[0],pos);
            [folderSample,pos,end] var after = folderSample(pos,end);
            [sheet] if (sheet) {
                [sheet,load32,pos] var overlay = load32(sheet,pos);
                [before,clipOver,overlay] before = clipOver(before,overlay);
                [after,clipOver,overlay] after = clipOver(after,overlay);
            }
            [fxBin,before] fxBin(before,0);
            [fxBin,after] fxBin(after,128);
            [fxState,store32,offset,fxPaper,before,x,y] store32(fxState[13],offset,fxPaper(before,x,y));
            [fxState,store32,offset,fxPaper,after,x,y] store32(fxState[14],offset,fxPaper(after,x,y));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] var i = 0;
    [i] while (i<11) { [stackInfo,fxBackup,i] stackInfo[i] = fxBackup[i]; [i] i = i+1; }
    [copyMem,stackBank,layerCapacity] copyMem(stackBank[1],stackBank[5],1792*layerCapacity());
    [fxState,w] fxState[11] = w;
    [fxState,h] fxState[12] = h;
    [fxState] fxState[15] = 0;
    [] return 1;
}

unverified proc fxApply() uses [fxCurrent,fxState,adjustValid,adjustAddMix,adjustUpdateMix,fxCancel,layerSlot,layerActive,opacityExit,folderReveal,folderOf,timeline,slotFilter,slotFirst,slotSecond,slotThird,slotOpacity] {
    [fxCurrent,adjustValid,fxState] if (!fxCurrent() || !adjustValid(fxState[1],fxState[2],fxState[3],fxState[4]) || fxState[5]<0 || fxState[5]>100) { [] return 0; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [fxState,p,slotFilter,slotFirst,slotSecond,slotThird,slotOpacity] if (fxState[0]==2 && slotFilter(p)==fxState[1] && slotFirst(p)==fxState[2] &&
        slotSecond(p)==fxState[3] && slotThird(p)==fxState[4] && slotOpacity(p)==fxState[5]) { [fxCancel] return fxCancel(); }
    [fxState,adjustAddMix,adjustUpdateMix] var ok = fxState[0]==1 ? adjustAddMix(fxState[1],fxState[2],fxState[3],fxState[4],fxState[5]) :
        adjustUpdateMix(fxState[1],fxState[2],fxState[3],fxState[4],fxState[5]);
    [ok] if (!ok) { [fxState] fxState[19] = 1; [] return 0; }
    [opacityExit] opacityExit();
    [timeline] timeline[0] = 0;
    [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive()));
    [fxCancel] return fxCancel();
}
