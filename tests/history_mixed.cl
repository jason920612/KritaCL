// Keep the reference independent of the application's history records.
// One original plus at most 100 steps. Copy whole byte planes, even the
// hidden ones, so a matching composite alone cannot hide a lost layer.
buffer mixedFrames[101];

unverified proc mixedFrame(i,record) uses [docWidth,docHeight,docXRes,docYRes,layerCount,layerActive,memAlloc,memFree,store64,load64,revision,selection,selectMap,tileReleaseViews,layerSlot,layerRead,paper,copyMem,mixedFrames,abiCall,symbol,slotMap,slotVisible,slotOpacity,slotMode,slotLock,slotDisabled] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [w,h] var n = w*h;
    [layerCount] var count = layerCount();
    [count] if (count<1 || count>3) { [] return 0; }
    // Header, composite, optional selection, then paint and mask per layer.
    [count,n] var length = 320+5*n*(count+1);
    [memAlloc,length] var frame = memAlloc(length);
    [frame] if (!frame) { [] return 0; }
    [store64,frame,length] store64(frame,length);
    [store64,frame,w] store64(frame+8,w);
    [store64,frame,h] store64(frame+16,h);
    [store64,frame,docXRes] store64(frame+24,docXRes());
    [store64,frame,docYRes] store64(frame+32,docYRes());
    [store64,frame,revision] store64(frame+40,revision[0]);
    [store64,frame,count] store64(frame+48,count);
    [store64,frame,layerActive] store64(frame+56,layerActive());
    [copyMem,frame,paper,n] copyMem(frame+320,paper[0],4*n);
    [] var j = 0;
    [selection] if (selection[0]) {
        [j] while (j<6) {
            [store64,frame,j,selection] store64(frame+64+8*j,selection[j]);
            [j] j = j+1;
        }
        [selection,selectMap] if (selection[5]!=2 || !selectMap[0]) { [memFree,frame] memFree(frame); [] return 0; }
        [copyMem,frame,n,selectMap] copyMem(frame+320+4*n,selectMap[0],n);
    } else {
        [selectMap] if (selectMap[0]) { [memFree,frame] memFree(frame); [] return 0; }
    }
    [tileReleaseViews] tileReleaseViews(-1);
    [] j = 0;
    [j,count] while (j<count) {
        [layerSlot,j] var p = layerSlot(j);
        [layerRead,j] var src = layerRead(j);
        [p,src] if (p<0 || !src) { [memFree,frame] memFree(frame); [] return 0; }
        [frame,j] var cell = frame+112+64*j;
        [frame,n,j] var pixels = frame+320+5*n*(j+1);
        [p,slotMap] var map = slotMap(p);
        [store64,cell,p] store64(cell,p);
        [store64,cell,p,slotVisible] store64(cell+8,slotVisible(p));
        [store64,cell,p,slotOpacity] store64(cell+16,slotOpacity(p));
        [store64,cell,p,slotMode] store64(cell+24,slotMode(p));
        [store64,cell,p,slotLock] store64(cell+32,slotLock(p));
        [store64,cell,map] store64(cell+40,map!=0);
        [store64,cell,p,slotDisabled] store64(cell+48,slotDisabled(p));
        [copyMem,pixels,src,n] copyMem(pixels,src,4*n);
        [map] if (map) { [copyMem,pixels,n,map] copyMem(pixels+4*n,map,n); }
        [j] j = j+1;
    }
    [tileReleaseViews] tileReleaseViews(-1);
    [i] var k = i%101;
    [mixedFrames,k] var saved = mixedFrames[k];
    [record] if (record) {
        [memFree,saved] memFree(saved);
        [mixedFrames,k,frame] mixedFrames[k] = frame;
        [] return 1;
    }
    [saved,load64,length,abiCall,symbol,frame] var ok = saved && load64(saved)==length &&
        !abiCall(symbol("memcmp"),saved,frame,length,0,0,0,0);
    [memFree,frame] memFree(frame);
    [ok] return ok;
}

unverified proc mixedStroke(ink) uses [docWidth,docHeight,paintLineDown,paintMove,paintUp] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [paintLineDown,w,h,ink,paintMove,paintUp] return paintLineDown(w/5,h/4,5,ink,85) &&
        paintMove(4*w/5,3*h/4) && paintUp();
}

// Every numbered action must commit exactly one document revision.
unverified proc mixedAction(i) uses [mixedStroke,opacityCommand,opacityExit,layerDuplicate,layerShift,layerSetOpacity,layerSetMode,layerToggle,layerAdd,layerToggleLock,warpBegin,warp,warpApply,changePrintDensity,canvasTransform,canvasChange,layerDelete,layerMergeDown,layerFlatten] {
    [i] if (i==2 || i==42) { [opacityCommand,i] return opacityCommand(i==42); }
    [i] if (i==3 || i==43) { [mixedStroke,i,opacityExit] return mixedStroke(i==3 ? 0 : 16777215) && opacityExit(); }
    [i] if (i==4 || i==22 || i==33) { [layerDuplicate] return layerDuplicate(); }
    [i] if (i==5) { [opacityCommand] return opacityCommand(5); }
    [i] if (i==6 || i==29) { [layerShift] return layerShift(-1); }
    [i] if (i==7 || i==24) { [layerSetOpacity,i] return layerSetOpacity(i==7 ? 71 : 62); }
    [i] if (i==8 || i==46) { [layerSetMode] return layerSetMode(4); }
    [i] if (i==9 || i==10) { [layerToggle] return layerToggle(1); }
    [i] if (i==11 || i==37 || i==40) { [layerAdd] return layerAdd(); }
    [i] if (i==13 || i==30) { [layerShift] return layerShift(1); }
    [i] if (i==14 || i==15) { [layerToggleLock] return layerToggleLock(2); }
    // First move selected paint with its feathered selection. The later
    // move carries the entire top layer and its attached transparency mask.
    [i] if (i==16 || i==48) {
        [warpBegin] if (!warpBegin()) { [] return 0; }
        [warp] warp[5] = warp[5]+8;
        [warp] warp[6] = warp[6]-4;
        [warpApply] return warpApply();
    }
    [i] if (i==18) { [changePrintDensity] return changePrintDensity(312000,180000); }
    [i] if (i==19) { [canvasTransform] return canvasTransform(3); }
    [i] if (i==20) { [canvasChange] return canvasChange(139,81,1,0); }
    [i] if (i==21 || i==31) { [layerDelete] return layerDelete(); }
    [i] if (i==23) { [opacityCommand] return opacityCommand(7); }
    [i] if (i==26 || i==27) { [layerToggle] return layerToggle(0); }
    [i] if (i==28) { [canvasTransform] return canvasTransform(6); }
    [i] if (i==32) { [opacityCommand] return opacityCommand(8); }
    [i] if (i==35 || i==39) { [layerMergeDown] return layerMergeDown(); }
    [i] if (i==36) { [canvasTransform] return canvasTransform(4); }
    [i] if (i==44 || i==45) { [opacityCommand] return opacityCommand(4); }
    [i] if (i==47) { [canvasChange] return canvasChange(131,73,2,0); }
    [i] if (i==49) { [layerFlatten] return layerFlatten(); }
    [mixedStroke,i] return mixedStroke(i*248911);
}

// Repeat with fresh masks and canvas rows on both sides of ring wrap.
unverified proc mixedWrap(i) uses [layerAdd,mixedStroke,opacityCommand,opacityExit,canvasTransform,layerDuplicate,layerShift,layerDelete] {
    [i] var kind = i%10;
    [kind] if (kind==1) { [layerAdd] return layerAdd(); }
    [kind] if (kind==2) { [mixedStroke,i] return mixedStroke(262145+977*i); }
    [kind] if (kind==3) { [opacityCommand] return opacityCommand(0); }
    [kind] if (kind==4) { [mixedStroke,opacityExit] return mixedStroke(0) && opacityExit(); }
    [kind] if (kind==5) { [canvasTransform] return canvasTransform(3); }
    [kind] if (kind==6) { [opacityCommand] return opacityCommand(5); }
    [kind] if (kind==7) { [layerDuplicate] return layerDuplicate(); }
    [kind] if (kind==8) { [layerShift] return layerShift(-1); }
    [layerDelete] return layerDelete();
}

unverified proc mixedMatch(i,first,top,saved,base) uses [historyCursor,revision,projectDirty,mixedFrame] {
    [historyCursor,i,first,top,revision,base,saved,projectDirty,mixedFrame] return
        historyCursor[1]==i-first && historyCursor[2]==top-i &&
        revision[0]==base+i && revision[1]==base+saved && revision[2]==base+top &&
        projectDirty()==(i!=saved) && mixedFrame(i,0);
}

unverified proc mixedRun(limit,top,saved) uses [historyConfigure,historySteps,historyMiB,createCanvas,selectBox,selectFeather,clearSelectionSteps,historyCursor,revision,projectDirty,mixedFrame,mixedAction,mixedWrap,paintSaved,markProjectSaved,historyBytes,paintUndo,paintRedo,mixedMatch,mixedStroke,tileFailAfter] {
    [historyConfigure,limit,historySteps,historyMiB,createCanvas] if (!historyConfigure(limit,480) ||
        historySteps()!=limit || historyMiB()!=480 || createCanvas(131,73,1)!=1) { [] return 6101; }
    [top,selectBox,selectFeather] if (top==50 && (!selectBox(3,5,124,67) || !selectFeather(2))) { [] return 6102; }
    [clearSelectionSteps] clearSelectionSteps();
    [revision] var base = revision[0];
    [top,limit] var first = top-limit;
    [mixedFrame,historyCursor,projectDirty] if (!mixedFrame(0,1) || historyCursor[1] ||
        historyCursor[2] || projectDirty()) { [] return 6103; }
    [] var i = 0;
    [i,top] while (i<top) {
        [i] i = i+1;
        [top,mixedAction,i,mixedWrap] if (!(top==50 ? mixedAction(i) : mixedWrap(i))) { [i] return 6200+i; }
        [i,saved] if (i==saved) { [paintSaved] paintSaved(); [markProjectSaved] markProjectSaved(); }
        [historyCursor,i,limit,base,revision,saved,projectDirty,mixedFrame] if (
            historyCursor[1]!=(i>limit ? limit : i) || historyCursor[2] || revision[0]!=base+i ||
            projectDirty()!=(i!=saved) || !mixedFrame(i,1)) { [i] return 6400+i; }
    }
    [historyBytes,paintRedo] if (!historyBytes() || historyBytes()>503316480 || paintRedo()) { [] return 6600; }
    // Swaps must visit every previous state even with tile allocation disabled.
    [tileFailAfter] tileFailAfter(0);
    [i,first] while (i>first) {
        [i] i = i-1;
        [paintUndo,mixedMatch,i,first,top,saved,base] if (!paintUndo() ||
            !mixedMatch(i,first,top,saved,base)) { [i] return 6700+i; }
    }
    [paintUndo] if (paintUndo()) { [] return 6900; }
    [i,top] while (i<top) {
        [i] i = i+1;
        [paintRedo,mixedMatch,i,first,top,saved,base] if (!paintRedo() ||
            !mixedMatch(i,first,top,saved,base)) { [i] return 7000+i; }
    }
    [paintRedo] if (paintRedo()) { [] return 7200; }
    [tileFailAfter] tileFailAfter(-1);
    // Replace the redo branch immediately before a selection move (step
    // 16) or a layer reorder (step 88). Undo must land on the saved image.
    [i,saved] while (i>saved) {
        [i] i = i-1;
        [paintUndo,mixedMatch,i,first,top,saved,base] if (!paintUndo() ||
            !mixedMatch(i,first,top,saved,base)) { [i] return 7300+i; }
    }
    // Refuse the second tile of a new stroke. Until every allocation
    // succeeds, the first redo and every later redo must still be usable.
    [historyBytes] var prior = historyBytes();
    [tileFailAfter] tileFailAfter(1);
    [mixedStroke,historyBytes,prior,mixedMatch,i,first,top,saved,base] if (
        mixedStroke(12486697) || historyBytes()!=prior ||
        !mixedMatch(i,first,top,saved,base)) { [] return 7498; }
    [tileFailAfter] tileFailAfter(-1);
    [paintRedo,mixedMatch,i,first,top,saved,base,paintUndo] if (!paintRedo() ||
        !mixedMatch(i+1,first,top,saved,base) || !paintUndo() ||
        !mixedMatch(i,first,top,saved,base)) { [] return 7499; }
    [mixedStroke,paintRedo,historyCursor,saved,first,revision,base,top,projectDirty] if (
        !mixedStroke(12486697) || paintRedo() || historyCursor[1]!=saved-first+1 ||
        historyCursor[2] || revision[0]!=base+top+1 || !projectDirty()) { [] return 7500; }
    [mixedFrame,saved,paintUndo,projectDirty,revision,base,historyCursor,first] if (!mixedFrame(saved+1,1) ||
        !paintUndo() || !mixedFrame(saved,0) || projectDirty() || revision[1]!=base+saved ||
        historyCursor[1]!=saved-first || historyCursor[2]!=1) { [] return 7501; }
    [paintRedo,projectDirty,mixedFrame,saved] if (!paintRedo() || !projectDirty() ||
        !mixedFrame(saved+1,0) || paintRedo()) { [] return 7502; }
    // Saving on a branch then replacing it at exactly the same depth
    // must not turn the new image clean just because a slot was reused.
    [paintSaved,markProjectSaved,projectDirty,paintUndo,mixedStroke,paintRedo,revision,base,top] if (
        !paintSaved() || !markProjectSaved() || projectDirty() || !paintUndo() || !projectDirty() ||
        !mixedStroke(2121097) || paintRedo() || !projectDirty() ||
        revision[1]!=base+top+1 || revision[0]!=base+top+2) { [] return 7503; }
    [] return 0;
}

// Twelve independent, one-pixel apertures make both stale and prematurely
// released mask pointers observable. The canvas flip mirrors all twelve.
unverified proc mixedMasksMatch(mirror) uses [layerCount,layerActive,layerSlot,load32,paper,slotMap] {
    [layerCount,layerActive] if (layerCount()!=12 || layerActive()!=11) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [layerSlot,i,slotMap] var ptr = slotMap(layerSlot(i));
        [ptr] if (!ptr) { [] return 0; }
        [mirror,i] var x = mirror ? 29-i : 1+i;
        [] var j = 0;
        [j] while (j<93) {
            [load32,ptr,j,x] if (load32(ptr,j)%256!=(j==31+x ? 255 : 0)) { [] return 0; }
            [j] j = j+1;
        }
        [load32,paper,x,i] if (load32(paper[0],4*(31+x))!=4278190335+65536*i) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc mixedMaskPressure() uses [historyConfigure,createCanvas,layerAdd,bucket,selectBox,opacityCommand,opacityExit,deselect,mixedMasksMatch,canvasTransform,historyCursor,opacityState,paintUndo,paintRedo,historyBytes,paintSaved,projectDirty] {
    [historyConfigure,createCanvas] if (!historyConfigure(100,480) || createCanvas(31,3,1)!=1) { [] return 7600; }
    [] var i = 0;
    [i] while (i<12) {
        [i,layerAdd,bucket,selectBox,opacityCommand,opacityExit,deselect] if ((i && !layerAdd()) ||
            !bucket(0,0,255+65536*i,100) || !selectBox(i+1,1,i+1,1) || !opacityCommand(2) ||
            !opacityExit() || !deselect()) { [] return 7601; }
        [i] i = i+1;
    }
    [mixedMasksMatch] if (!mixedMasksMatch(0)) { [] return 7602; }
    [] i = 0;
    // Two more transforms at capacity exercise the pre-commit allocation
    // of twelve additional maps before the oldest row can be retired.
    [i] while (i<102) {
        [i] i = i+1;
        [canvasTransform,mixedMasksMatch,i] if (!canvasTransform(6) || !mixedMasksMatch(i%2)) { [] return 7603; }
    }
    [historyCursor,opacityState] if (historyCursor[1]!=100 || historyCursor[2] ||
        opacityState[4]!=1212) { [] return 7604; }
    [] i = 0;
    [i] while (i<100) {
        [i] i = i+1;
        [paintUndo,mixedMasksMatch,i] if (!paintUndo() || !mixedMasksMatch(i%2)) { [] return 7605; }
    }
    [paintUndo] if (paintUndo()) { [] return 7606; }
    [i] while (i>0) {
        [i] i = i-1;
        [paintRedo,mixedMasksMatch,i] if (!paintRedo() || !mixedMasksMatch(i%2)) { [] return 7607; }
    }
    // All 100 entries have the same extent, layer count and tile count.
    // Resizing the budget should keep as many complete entries as fit.
    [historyBytes] var unit = historyBytes()/100;
    [paintSaved] paintSaved();
    [paintRedo,historyBytes,historyConfigure,unit] if (paintRedo() || historyBytes()<=4194304 || historyBytes()!=100*unit ||
        !historyConfigure(100,4)) { [] return 7608; }
    [historyCursor] var keep = historyCursor[1];
    [keep,unit,projectDirty,mixedMasksMatch,historyBytes,opacityState] if (keep<1 || keep!=4194304/unit || projectDirty() ||
        !mixedMasksMatch(0) || historyBytes()!=keep*unit || opacityState[4]!=(keep+1)*12) { [] return 7609; }
    [i,keep] while (i<keep) {
        [i] i = i+1;
        [paintUndo,mixedMasksMatch,i] if (!paintUndo() || !mixedMasksMatch(i%2)) { [] return 7610; }
    }
    [paintUndo,opacityCommand,paintRedo,opacityState] if (paintUndo() || !opacityCommand(8) ||
        paintRedo() || opacityState[4]!=12) { [] return 7611; }
    [createCanvas,opacityState,historyBytes] if (createCanvas(1,1,1)!=1 || opacityState[4] || historyBytes()) { [] return 7612; }
    [] return 0;
}

unverified proc testHistoryMixed() uses [historySteps,historyMiB,mixedRun,mixedMaskPressure,tileFailAfter,mixedFrames,memFree,historyConfigure] {
    [historySteps] var steps = historySteps();
    [historyMiB] var budget = historyMiB();
    [mixedRun] var error = mixedRun(50,50,15);
    [error] if (!error) { [mixedRun] error = mixedRun(100,128,87); }
    [tileFailAfter] tileFailAfter(-1);
    [] var i = 0;
    [i] while (i<101) {
        [mixedFrames,memFree,i] memFree(mixedFrames[i]);
        [mixedFrames,i] mixedFrames[i] = 0;
        [i] i = i+1;
    }
    [error] if (!error) { [mixedMaskPressure] error = mixedMaskPressure(); }
    [historyConfigure,steps,budget] if (!historyConfigure(steps,budget)) { [] return 7613; }
    [error] return error;
}
