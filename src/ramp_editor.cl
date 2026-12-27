unverified proc rampCheckpoint() uses [rampEdit,rampCopy,rampSteps] {
    [rampEdit] var cursor = rampEdit[22];
    [rampCopy] rampCopy(34,0);
    [] var i = 0;
    [i,rampSteps,cursor] while (i<47 && (i==1 || rampSteps[48*cursor+i]==rampSteps[1632+i])) { [i] i = i+1; }
    [i] if (i==47) { [] return 0; }
    [cursor] if (cursor==33) {
        [] i = 48;
        [i] while (i<1584) { [rampSteps,i] rampSteps[i] = rampSteps[i+48]; [i] i = i+1; }
    } else { [cursor] cursor = cursor+1; }
    [rampEdit,cursor] rampEdit[22] = cursor;
    [rampEdit,cursor] rampEdit[23] = cursor;
    [rampEdit] rampEdit[13] = 0;
    [rampEdit] rampEdit[12] = 1;
    [rampCopy,cursor] return rampCopy(cursor,0);
}

unverified proc rampHistory(redo) uses [rampEdit,rampCopy] {
    [rampEdit,redo] var step = rampEdit[22]+(redo ? 1 : -1);
    [rampEdit,step] if (!rampEdit[0] || rampEdit[1] || step<1 || step>rampEdit[23]) { [] return 0; }
    [rampEdit,step] rampEdit[22] = step;
    [rampCopy,step] rampCopy(step,1);
    [rampEdit] rampEdit[13] = 0;
    [rampEdit] rampEdit[12] = 1;
    [rampEdit] rampEdit[15] = 0;
    [rampEdit] rampEdit[24] = 0;
    [rampEdit] rampEdit[25] = 0;
    [] return 2;
}

unverified proc rampCurrent() uses [rampEdit,revision,selectMap,docWidth,docHeight,layerActive,layerSlot,timeline,opacityEditing] {
    [rampEdit,revision,selectMap,docWidth,docHeight,layerActive,layerSlot,timeline,opacityEditing]
        return rampEdit[0] && rampEdit[7]==layerSlot(layerActive()) && rampEdit[8]==revision[0] &&
            rampEdit[9]==selectMap[1] && rampEdit[10]==docWidth()*8192+docHeight() &&
            rampEdit[11]==timeline[0] && !opacityEditing();
}

unverified proc rampBegin(demo) uses [rampEdit,warp,fxState,state,editablePlane,pauseFrames,dismissPickers,cursorHide,rampSync,rampCopy,revision,selectMap,docWidth,docHeight,timeline,selection,ramp,rampChoose,rampBuffers] {
    [rampEdit,warp,fxState,state] if (rampEdit[0] || warp[0] || fxState[0] || state[19] || state[10] || state[13]) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p,rampBuffers] if (p<0 || !rampBuffers()) { [] return 0; }
    [pauseFrames] pauseFrames();
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [rampSync] rampSync();
    [rampCopy] rampCopy(0,0);
    [] var i = 0;
    [i] while (i<27) { [rampEdit,i] rampEdit[i] = 0; [i] i = i+1; }
    [rampEdit] rampEdit[0] = 1;
    [rampEdit,state] rampEdit[6] = state[2];
    [rampEdit,p] rampEdit[7] = p;
    [rampEdit,revision] rampEdit[8] = revision[0];
    [rampEdit,selectMap] rampEdit[9] = selectMap[1];
    [rampEdit,docWidth,docHeight] rampEdit[10] = docWidth()*8192+docHeight();
    [rampEdit,timeline] rampEdit[11] = timeline[0];
    [rampEdit] rampEdit[12] = 1;
    [rampEdit] rampEdit[22] = 1;
    [rampEdit] rampEdit[23] = 1;
    [selection] var left = selection[0] ? selection[1] : 0;
    [selection,docWidth] var right = selection[0] ? selection[3] : docWidth()-1;
    [selection] var top = selection[0] ? selection[2] : 0;
    [selection,docHeight] var bottom = selection[0] ? selection[4] : docHeight()-1;
    [rampEdit,left] rampEdit[2] = left;
    [rampEdit,right] rampEdit[4] = right;
    [rampEdit,top,bottom] rampEdit[3] = (top+bottom)/2;
    [rampEdit] rampEdit[5] = rampEdit[3];
    [left,right] if (left==right) {
        [rampEdit,top] rampEdit[3] = top;
        [rampEdit,bottom] rampEdit[5] = bottom;
        [top,bottom] if (top==bottom) {
            // Keep the selected pixel at the start even along the lower edge.
            [docWidth] if (docWidth()>1) {
                [rampEdit,left,docWidth] rampEdit[4] = left+(left+1<docWidth() ? 1 : -1);
            } else {
                [rampEdit,top,docHeight] rampEdit[5] = top+(top && top+1==docHeight() ? -1 : 1);
            }
        }
    }
    [demo] if (demo) {
        [rampChoose] rampChoose(2);
        [ramp] ramp[1] = 2;
        [ramp] ramp[2] = 0;
        [ramp] ramp[3] = 0;
        [ramp] ramp[4] = 0;
        [rampEdit] rampEdit[2] = 600;
        [rampEdit] rampEdit[3] = 80;
        [rampEdit] rampEdit[4] = 600;
        [rampEdit] rampEdit[5] = 575;
        [rampEdit] rampEdit[6] = 100;
    }
    [rampCopy] return rampCopy(1,0);
}

unverified proc rampOpen() uses [rampBegin,msg1,host,statusTitle] {
    [rampBegin] if (!rampBegin(0)) {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle(
            "KritaCL   ·   請先選取可見的繪圖層，退出遮罩或向量模式",
            "KritaCL   ·   Select a visible paint layer and leave mask or vector mode"));
    }
    [] return 1;
}

// 0 discards the draft, 1 keeps the tool only, 2 fills the selected layer.
unverified proc rampFinish(action) uses [rampEdit,rampCopy,rampCurrent,rampValid,rampFill,state] {
    [rampEdit] if (!rampEdit[0]) { [] return 0; }
    [action] if (action) {
        [rampCurrent,rampValid,action,rampFill,rampEdit] if (!rampCurrent() || !rampValid() ||
            (action==2 && !rampFill(rampEdit[2],rampEdit[3],rampEdit[4],rampEdit[5],rampEdit[6]))) {
            [rampEdit] rampEdit[13] = 1;
            [] return 0;
        }
        [state] state[3] = 5;
        [state,rampEdit] state[2] = rampEdit[6];
    } else { [rampCopy] rampCopy(0,1); }
    [rampEdit] rampEdit[0] = 0;
    [rampEdit] rampEdit[1] = 0;
    [] return 1;
}

unverified proc rampRelease() uses [rampEdit,rampCheckpoint,rampCopy] {
    [rampEdit] if (!rampEdit[0] || !rampEdit[1]) { [] return 0; }
    [rampEdit] rampEdit[1] = 0;
    [rampEdit] if (rampEdit[2]==rampEdit[4] && rampEdit[3]==rampEdit[5]) {
        [rampCopy,rampEdit] rampCopy(rampEdit[22],1);
    }
    [rampEdit] rampEdit[12] = 1;
    [rampCheckpoint] rampCheckpoint();
    [] return 2;
}

unverified proc rampResolve() uses [rampEdit,rampRelease,msg,classOf,msg1,ns,tr,rampFinish] {
    [rampEdit] if (!rampEdit[0]) { [] return 1; }
    [rampRelease] rampRelease();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [alert] if (!alert) { [] return 0; }
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("套用漸層預覽？","Apply the gradient preview?")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] var keep = msg1(alert,"addButtonWithTitle:",ns(tr("繼續調整","Keep Editing")));
    [msg1,keep,msg,ns] msg1(keep,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("捨棄預覽","Discard Preview")));
    [msg,alert] var answer = msg(alert,"runModal");
    [answer,rampFinish] return answer==1000 ? rampFinish(2) : answer==1002 ? rampFinish(0) : 0;
}

unverified proc cancelRampDrag() uses [state,gesture] {
    [state,gesture] if (state[10]!=5 || gesture[4]!=5) { [] return 0; }
    [state] state[10] = 0;
    [] return 1;
}
