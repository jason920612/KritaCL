// During a transform the toolbar and the image capture input together.
// Enter and Escape affect only the preview. Space pans without changing
// the tool. AppKit can still receive window, keyboard layout and menu events.
unverified proc warpRelease() uses [warp,warpJob] {
    [warp,warpJob] var held = warp[13] || warpJob[25];
    [warp] warp[13] = 0;
    [warpJob] warpJob[24] = 0;
    [warpJob] warpJob[25] = 0;
    [held] return held;
}

unverified proc warpCommand(id) uses [warpPanel,warp,warpBegin,warpRelease,warpApply,warpCancel,warpReset,msg1,host,statusTitle] {
    [warp] if (!warp[0]) {
        [id] if (id!=8) { [] return 0; }
        [warpBegin] if (!warpBegin()) {
            [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle(
                "KritaCL   ·   請選擇可見且未鎖定的繪圖層，或編輯透明度遮罩",
                "KritaCL   ·   Choose a visible, unlocked paint layer with content or edit a mask"));
        }
        [] return 1;
    }
    [warpRelease] warpRelease();
    [id] if (id==2 || id==8) {
        [warpApply] if (!warpApply()) {
            [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle(
                "KritaCL   ·   無法套用自由變形，請按 Esc 取消",
                "KritaCL   ·   Could not apply Free Transform. Press Esc to cancel."));
        }
        [] return 1;
    }
    [id] if (id==9) { [warpPanel] return warpPanel(); }
    [id] if (id==3) { [warpCancel] return warpCancel(); }
    [id] if (id==4) { [warpReset] warpReset(); }
    [id] if (id>=5 && id<=7) { [warp,id] warp[id+5] = 1-warp[id+5]; }
    [] return 2;
}

// A menu command that would leave the tool needs a decision, even when
// the underlying project is clean. Esc in this alert keeps the preview.
unverified proc warpResolve() uses [warp,warpRelease,warpIsIdentity,warpCancel,msg,classOf,msg1,ns,tr,warpApply] {
    [warp] if (!warp[0]) { [] return 1; }
    [warpRelease] warpRelease();
    [warpIsIdentity] if (warpIsIdentity()) { [warpCancel] return warpCancel(); }
    [msg,classOf] var alert = msg(classOf("NSAlert"),"new");
    [alert] if (!alert) { [] return 0; }
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("要套用自由變形嗎？","Apply Free Transform?")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
        "套用後，超出畫布的部分會裁切。選擇「繼續調整」可返回變形預覽。",
        "Applying clips anything outside the canvas. Choose Keep Editing to return to the preview.")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] var stay = msg1(alert,"addButtonWithTitle:",ns(tr("繼續調整","Keep Editing")));
    [msg1,stay,msg,ns] msg1(stay,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("捨棄變形","Discard Transform")));
    [msg,alert] var answer = msg(alert,"runModal");
    [msg,alert] msg(alert,"release");
    [answer,warpApply,warpCancel] return answer==1000 ? warpApply() : answer==1002 ? warpCancel() : 0;
}

unverified proc warpNudge(direction,step) uses [viewNudge,warp,uiClamp] {
    [warp,uiClamp,viewNudge,direction,step] warp[5] = uiClamp(warp[5]+2*viewNudge(direction,step,0),-32768,32768);
    [warp,uiClamp,viewNudge,direction,step] warp[6] = uiClamp(warp[6]+2*viewNudge(direction,step,1),-32768,32768);
    [] return 2;
}

unverified proc warpMenu(tag) uses [warpCommand,warpRelease,warpNudge,warpResolve] {
    [tag] if (tag==420) { [warpCommand] return warpCommand(8); }
    [warpRelease] warpRelease();
    [tag] if (tag==12) { [warpCommand] return warpCommand(3); }
    [tag] if (tag==83 || tag==84) { [warpCommand,tag] return warpCommand(tag-77); }
    [tag] if (tag>=87 && tag<=90) { [warpNudge,tag] return warpNudge(tag-87,1); }
    [tag] if (tag==195 || tag==188 || tag>=16 && tag<=19 || tag>=310 && tag<=313 ||
        tag>=331 && tag<=336 || tag==410 || tag==411) { [] return -1; }
    [warpResolve] return warpResolve() ? -1 : 1;
}

unverified proc warpKey(key,mods,again,w,h) uses [warp,warpJob,warpCommand,warpNudge,warpResolve,keyEvent,toggleMirrorView] {
    [key] if (key==53) { [warpCommand] return warpCommand(3); }
    [key] if (key==36 || key==76) { [again,warpCommand] return again ? 0 : warpCommand(2); }
    [mods] var flags = mods/131072%16;
    [flags,key] if (flags==8 && (key==6 || key==17)) {
        [again,key,warpCommand] return again ? 0 : warpCommand(key==6 ? 3 : 2);
    }
    [flags] if (flags>=8) {
        [key,again] if (!again && (key==1 || key==31 || key==45 || key==12 || key==13)) {
            [warpResolve] if (!warpResolve()) { [] return 1; }
            [key] if (key==45) { [] return 9; }
            [key,flags] if (key==1 && flags==13) { [] return 41; }
            [keyEvent,key,mods,w,h] return keyEvent(key,mods,w,h);
        }
        [] return 0;
    }
    [warp,warpJob] if (warp[13] || warpJob[25]) { [] return 0; }
    [key] if (key==49) { [warpJob] warpJob[24] = 1; [] return 0; }
    [key] if (key>=123 && key<=126) { [warpNudge,key,flags] return warpNudge(key-123,flags%2 ? 10 : 1); }
    [key,flags] if (key==46 && flags==1) { [again,toggleMirrorView] return again ? 0 : toggleMirrorView(); }
    [key] if (key==24 || key==69 || key==27 || key==78 || key==29 || key==82 || key==18 ||
        key==21 || key==22 || key==23 || key==86 || key==87 || key==88 || key==48) {
        [keyEvent,key,mods,w,h] return keyEvent(key,mods,w,h);
    }
    [] return 0;
}

unverified proc warpPointer(kind,flags,x,y,w,h) uses [warp,warpJob,warpButton,warpCommand,warpDrag,state,timeline,stripTop,dockLeft,dockRight,positionCanvas] {
    [kind] if (kind==1) {
        [warp] warp[13] = 0;
        [warpJob] warpJob[25] = 0;
        [warpButton,x,y,w,h] var button = warpButton(x,y,w,h);
        [button] if (button) { [warpCommand,button] return warpCommand(button); }
        [state] var border = 1-state[14];
        [timeline,stripTop,w,h,border] var bottom = timeline[0] ? stripTop(w,h) : h-26*border;
        [x,y,border,dockLeft,dockRight,w,bottom] if (x<dockLeft()*border || x>=w-dockRight()*border ||
            y<56 || y>=bottom) { [] return 0; }
        [warpJob] if (warpJob[24]) {
            [warpJob] warpJob[25] = 1;
            [warpJob,x,state] warpJob[26] = x-state[5];
            [warpJob,y,state] warpJob[27] = y-state[6];
            [] return 0;
        }
    } else {
        [kind] if (kind!=6 && kind!=2) { [] return 0; }
        [warpJob] if (warpJob[25]) {
            [kind] if (kind==2) { [warpJob] warpJob[25] = 0; }
            [positionCanvas,w,h,x,y,warpJob] return positionCanvas(w,h,x-warpJob[26],y-warpJob[27]);
        }
        [warp] if (!warp[13]) { [] return 0; }
    }
    [warpDrag,kind,flags,x,y] var moved = warpDrag(kind,flags,x,y);
    [moved,kind] return moved || kind!=6 ? 2 : 0;
}

// AppKit can enqueue drags faster than a large feathered selection can
// be sampled. Only consecutive drags in this window are redundant. Leave
// mouse-up, modifier changes, other windows and menu actions in order.
unverified proc warpLatest(event) uses [rampEdit,rampDragging,fxState,warp,warpJob,msg,msg4,host] {
    [warp,warpJob,event,msg,host,fxState,rampEdit,rampDragging] if ((!rampEdit[1] && !rampDragging() && !fxState[7] && (!warp[0] || (!warp[13] && !warpJob[25]))) ||
        !event || msg(event,"type")!=6 || msg(event,"window")!=host[1]) { [event] return event; }
    [] var i = 0;
    [i] while (i<128) {
        [msg4,host] var peek = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,0,host[7],0);
        [peek,msg,host] if (!peek || msg(peek,"type")!=6 || msg(peek,"window")!=host[1]) { [event] return event; }
        [msg4,host] var next = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,0,host[7],1);
        [next] if (!next) { [event] return event; }
        [next] event = next;
        [i] i = i+1;
    }
    [event] return event;
}

// Store the center in half pixels. A point at the center of the first
// pixel is 0.5, not zero. Preserve that fraction across repeated edits.
unverified proc warpDistance(value) uses [capture,put,num,finish] {
    [capture] capture();
    [value] if (value<0) { [put] put("-"); [value] value = -value; }
    [num,value] num(value/2);
    [value] if (value%2) { [put] put(".5"); }
    [finish] return finish();
}

// Invalid values cannot alias a valid 40960px dimension. Accept only
// exact integers for size and angle, and 0.5px increments for position.
unverified proc warpNumber(text,half) uses [msg,msg1] {
    [msg,text] var n = msg(text,"length");
    [n] if (!n || n>8) { [] return 100000; }
    [msg1,text] var negative = msg1(text,"characterAtIndex:",0)==45;
    [negative] var i = negative;
    [] var extra = 0;
    [half,n,msg1,text] if (half && n>=3 && msg1(text,"characterAtIndex:",n-2)==46) {
        [msg1,text,n] var tail = msg1(text,"characterAtIndex:",n-1);
        [tail] if (tail!=48 && tail!=53) { [] return 100000; }
        [tail] extra = tail==53;
        [n] n = n-2;
    }
    [n,i] if (n<=i || n-i>5) { [] return 100000; }
    [] var amount = 0;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c] if (c<48 || c>57) { [] return 100000; }
        [amount,c] amount = amount*10+c-48;
        [i] i = i+1;
    }
    [half] if (half) { [amount,extra] amount = amount*2+extra; }
    [negative,amount] return negative ? -amount : amount;
}

unverified proc warpParameters(width,height,angle,x,y) uses [warp,warpSetPose,wrappedAngle] {
    [warp,width,height,angle,x,y] if (!warp[0] || width<1 || height<1 || width>10*warp[3] ||
        height>10*warp[4] || angle< -360 || angle>360 || x< -32768 || x>32768 || y< -32768 || y>32768) { [] return 0; }
    [warpSetPose,x,y,width,height,wrappedAngle,angle] warpSetPose(x,y,width,height,wrappedAngle(angle));
    [] return 1;
}

unverified proc warpField(panel,y,title,value) uses [transformField,msg1,ns] {
    [transformField,panel,y,title,value] var field = transformField(panel,y,title,value);
    [msg1,field,ns,title] msg1(field,"setAccessibilityLabel:",ns(title));
    [field] return field;
}

unverified proc warpPanel() uses [msg,msgV,vec,msg1,ns,classOf,tr,warpField,warp,viewAngleField,warpDistance,warpNumber,warpParameters,host] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("自由變形","Free Transform")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
        "寬高最多為原始尺寸的 10 倍。中心座標從畫布左上角計算，可輸入半像素。按「預覽」回到畫布繼續調整。",
        "Resize up to 10× the original dimensions. Measure the center from the top left of the canvas in half-pixel steps. Preview returns to the canvas for further editing.")));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,170)),"autorelease");
    [warpField,panel,tr,viewAngleField,warp] var width = warpField(panel,138,tr("寬度（像素）","Width (px)"),viewAngleField(warp[7]));
    [warpField,panel,tr,viewAngleField,warp] var height = warpField(panel,105,tr("高度（像素）","Height (px)"),viewAngleField(warp[8]));
    [warpField,panel,tr,viewAngleField,warp] var angle = warpField(panel,72,tr("順時針角度（°）","Clockwise rotation (°)"),viewAngleField(warp[9]));
    [warpField,panel,tr,warpDistance,warp] var x = warpField(panel,39,tr("中心 X（像素）","Center X (px)"),warpDistance(warp[5]));
    [warpField,panel,tr,warpDistance,warp] var y = warpField(panel,6,tr("中心 Y（像素）","Center Y (px)"),warpDistance(warp[6]));
    [alert,panel,width,height,angle,x,y] if (!alert || !panel || !width || !height || !angle || !x || !y) { [] return 0; }
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("預覽","Preview")));
    [msg1,alert,ns,tr] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [] var valid = 0;
    [valid,msg,alert] while (!valid && msg(alert,"runModal")==1000) {
        [warpParameters,warpNumber,msg,width,height,angle,x,y] valid = warpParameters(
            warpNumber(msg(width,"stringValue"),0),warpNumber(msg(height,"stringValue"),0),
            warpNumber(msg(angle,"stringValue"),0),warpNumber(msg(x,"stringValue"),1),warpNumber(msg(y,"stringValue"),1));
        [valid] if (!valid) {
            [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
                "寬高須為 1 到原始尺寸 10 倍之間的整數，角度為 −360 到 360 的整數，中心為 −16384 到 16384，可含 .5。",
                "Use whole pixels from 1 to 10× the original size, whole degrees from −360 to 360, and center coordinates from −16384 to 16384 in steps of 0.5.")));
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
