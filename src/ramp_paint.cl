// The first two presets follow the active ink and background swatches.
// When the artist modifies a stop the palette becomes independent.
unverified proc rampChoose(id) uses [rampPreset,state,uiBackdrop] {
    [rampPreset,id,state,uiBackdrop] return rampPreset(id,state[1],16777215-uiBackdrop[0]);
}
unverified proc rampSync() uses [ramp,rampRGB,rampChoose,state,uiBackdrop] {
    [ramp] if (!ramp[0]) { [rampChoose] return rampChoose(0); }
    [ramp,rampRGB,state,uiBackdrop] if (ramp[5]<2 && (rampRGB[0]!=state[1] ||
        (!ramp[5] && rampRGB[1]!=16777215-uiBackdrop[0]))) {
        [ramp] var index = ramp[1];
        [rampChoose,ramp] rampChoose(ramp[5]);
        [ramp,index] ramp[1] = index;
    }
    [] return 1;
}

// Evaluate identical premultiplied pixels for the preview and commit.
// Straight stop alpha controls paint strength, never erasure. Apply
// selection coverage last, with the same rounding as selectedWrite.
unverified proc rampInk(base,x,y,opacity,locked) uses [rampPixel,toolColor,selection,selectionWeight,brushMix] {
    [rampPixel,x,y] var sample = rampPixel(x,y);
    [sample,opacity] var amount = (sample/16777216*opacity+50)/100;
    [amount] if (!amount) { [base] return base; }
    [toolColor,base,sample,amount,locked] var value = toolColor(base,4278190080+sample%16777216,amount,locked);
    [selection] if (selection[0]) {
        [selectionWeight,x,y] var weight = selectionWeight(x,y);
        [weight] if (weight<255) { [base,value,weight,brushMix] return brushMix(base,value,weight); }
    }
    [value] return value;
}

// Return 0 for a rejected operation, 1 for a valid no-op and 2 for a
// changed document. No-op fills preserve the redo branch.
unverified proc rampFill(x0,y0,x1,y1,opacity) uses [rampPrepare,editablePlane,stackInfo,tileView,docWidth,docHeight,selection,selectionLeft,selectionRight,editBegin,load32,rampInk,toolWrite,editCommit] {
    [editablePlane] var slot = editablePlane();
    [slot,opacity,rampPrepare,x0,y0,x1,y1] if (slot<0 || opacity<0 || opacity>100 ||
        !rampPrepare(x0,y0,x1,y1)) { [] return 0; }
    [opacity] if (!opacity) { [] return 1; }
    [tileView,slot] var src = tileView(slot);
    [stackInfo,slot] var lock = stackInfo[3014+slot];
    [docWidth] var w = docWidth();
    [selection] var y = selection[0] ? selection[2] : 0;
    [selection,docHeight] var last = selection[0] ? selection[4] : docHeight()-1;
    [] var changed = 0;
    [y,last] while (y<=last) {
        [selectionLeft,y] var x = selectionLeft(y);
        [selectionRight,y] var right = selectionRight(y);
        [x,right] while (x<=right) {
            [x,y,w] var idx = x+y*w;
            [load32,src,idx] var base = load32(src,idx*4);
            [rampInk,base,x,y,opacity,lock] var value = rampInk(base,x,y,opacity,lock);
            [value,base] if (value!=base) {
                [changed] if (!changed) { [editBegin,slot] editBegin(slot); [] changed = 1; }
                [toolWrite,slot,idx,value] toolWrite(slot,idx,value);
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [changed] if (!changed) { [] return 1; }
    [editCommit] return editCommit(1) ? 2 : 0;
}

unverified proc rampDragging() uses [state,gesture] {
    [state,gesture] return state[10]==5 && gesture[4]==5 && (gesture[0]!=gesture[2] || gesture[1]!=gesture[3]);
}
unverified proc rampEnds(which) uses [ramp,rampRGB] {
    [ramp,rampRGB,which] return rampRGB[which==ramp[4] ? 0 : ramp[0]-1];
}
