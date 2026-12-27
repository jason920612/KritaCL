// Brush Dynamics edits the scratch slot only. A native action ends one
// turn of the modal loop, leaving the same panel visible and focused.
unverified proc dynOutputLabel(channel) uses [tr] {
    [channel,tr] return channel==0 ? tr("大小","Size") : channel==1 ? tr("筆尖角度","Tip angle") :
        channel==2 ? tr("流量","Flow") : tr("不透明度","Opacity");
}

unverified proc dynInputLabel(source) uses [tr] {
    [source,tr] return !source ? tr("關閉","Off") : source==1 ? tr("筆壓","Pressure") :
        source==2 ? tr("傾斜程度","Tilt amount") : source==3 ? tr("傾斜方向","Tilt direction") :
        source==4 ? tr("筆身旋轉","Barrel rotation") : source==5 ? tr("速度","Speed") : tr("筆畫方向","Stroke direction");
}

unverified proc dynHint(source) uses [tr] {
    [source,tr] return !source ? tr("保留曲線，選取輸入來源後生效。","Choose an input to activate this curve.") :
        source==1 ? tr("從輕觸到用力按壓。","From a light touch to firm pressure.") :
        source==2 ? tr("從垂直握筆到最大傾斜。","From an upright pen to maximum tilt.") :
        source==5 ? tr("100% 為每秒 2,000 個螢幕點。","100% is 2,000 screen points per second.") :
        tr("方向以畫面順時針計算，一圈為 360°。","Angles run clockwise on screen, up to 360°.");
}

unverified proc dynNodes(channel,sensor,a,b,c,d,e) uses [dynEditSet] {
    [dynEditSet,channel,sensor,a,b,c,d,e] return dynEditSet(channel,0,sensor) && dynEditSet(channel,1,a) &&
        dynEditSet(channel,2,b) && dynEditSet(channel,3,c) && dynEditSet(channel,4,d) && dynEditSet(channel,5,e);
}

// Examples replace all four staged responses, never the selected brush.
// Return the most informative output to show first.
unverified proc dynExample(index) uses [dynEditReset,dynNodes] {
    [index,dynEditReset] if (index<1 || index>4 || !dynEditReset(-1)) { [] return -1; }
    [index] if (index==1) {
        [dynNodes] return dynNodes(0,2,38,62,112,182,256) && dynNodes(1,3,0,64,128,192,256) &&
            dynNodes(2,1,36,88,148,204,256) ? 0 : -1;
    }
    [index] if (index==2) {
        [dynNodes] return dynNodes(1,6,0,64,128,192,256) && dynNodes(0,1,76,136,189,226,256) ? 1 : -1;
    }
    [index] if (index==3) {
        [dynNodes] return dynNodes(0,5,256,224,152,80,26) && dynNodes(3,1,56,96,148,210,256) ? 0 : -1;
    }
    [dynNodes] return dynNodes(2,1,0,24,82,170,256) && dynNodes(3,1,32,126,190,238,256) ? 2 : -1;
}

// Draw every input step at its actual interpolated value. The graph's
// plotting area is 320 by 176 points with its origin 46,34 at lower left.
unverified proc dynTrace(channel,fill,color) uses [cg,rgba,vec,qvec,dynEditCurve,abiCall,gfx,surface] {
    [fill] if (fill) {
        [cg,rgba,color] cg(5,rgba(color));
        [cg,vec] cg(10,vec(46,34,0,0));
    } else {
        [cg,rgba,color] cg(8,rgba(color));
        [cg,qvec] cg(9,qvec(640,0,0,0));
        [abiCall,gfx,surface] abiCall(gfx[28],surface[0],1,0,0,0,0,0);
    }
    [] var x = 0;
    [x] while (x<=256) {
        [cg,fill,x,qvec,dynEditCurve,channel] cg(fill || x ? 11 : 10,
            qvec(46*256+x*320,34*256+dynEditCurve(channel,x)*176,0,0));
        [x] x = x+1;
    }
    [fill] if (fill) {
        [cg,vec] cg(11,vec(366,34,0,0));
        [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0);
    }
    [abiCall,gfx,fill,surface] return abiCall(gfx[fill ? 27 : 12],surface[0],0,0,0,0,0,0);
}

unverified proc dynMeasure(value,degrees) uses [uiValue] {
    [uiValue,value,degrees] return uiValue((value*(degrees ? 360 : 100)+128)/256,degrees ? "°" : "%");
}

unverified proc dynPicture(channel,source) uses [surface,beginUI,rect,dynTrace,line,label,dynMeasure,dynEditCurve,disk,msg,msgV,classOf,abiCall,gfx,vec,releaseImage] {
    [surface] var saved = surface[0];
    [surface] var height = surface[1];
    [beginUI] if (!beginUI(388,228,2)) { [surface,saved] surface[0] = saved; [] return 0; }
    [source,channel] var ink = !source ? 10794185 : !channel ? 6733560 : channel==1 ? 16366691 : channel==2 ? 6215869 : 12360436;
    [source,channel] var tint = !source ? 2569287 : !channel ? 2637400 : channel==1 ? 4799282 : channel==2 ? 2048581 : 3618383;
    [source] var angles = source==3 || source==4 || source==6;
    [rect] rect(0,0,388,228,1383720);
    [dynTrace,channel,tint] dynTrace(channel,1,tint);
    [] var i = 0;
    [i] while (i<5) {
        [i] var x = 46+80*i;
        [i] var y = 194-44*i;
        [line,x] line(x,18,x,194,1,3227991);
        [line,y] line(46,y,366,y,1,3227991);
        [label,i,y,dynMeasure,channel] label(i ? 7 : 18,y-8,11,10794185,dynMeasure(i*64,channel==1));
        [label,x,i,dynMeasure,angles] label(x-(i ? 13 : 7),201,11,10794185,dynMeasure(i*64,angles));
        [i] i = i+1;
    }
    [dynTrace,channel,ink] dynTrace(channel,0,ink);
    [] i = 0;
    [i] while (i<5) {
        [i] var px = 46+i*80;
        [dynEditCurve,channel,i] var py = 194-(dynEditCurve(channel,i*64)*176+128)/256;
        [disk,px,py] disk(px,py,6,1383720);
        [disk,px,py,ink] disk(px,py,5,ink);
        [disk,px,py] disk(px,py,2,15726332);
        [i] i = i+1;
    }
    [msg,classOf] msg(classOf("NSGraphicsContext"),"restoreGraphicsState");
    [abiCall,gfx,surface] var ref = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface,saved] surface[0] = saved;
    [surface,height] surface[1] = height;
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(388,228,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}

// NSControl targets are weak. Keep invocation objects in the outer
// autorelease pool for the panel's lifetime, across all redraws.
unverified proc dynControl(root,control,code,title) uses [msg,msg1,msg2,sel,classOf,qvec] {
    [root,control] if (!root || !control) { [] return 0; }
    [msg1,control,code] msg1(control,"setTag:",code);
    [title] if (title) { [msg1,control,title] msg1(control,"setAccessibilityLabel:",title); }
    [code] if (code<=14) {
        [msg,classOf] var app = msg(classOf("NSApplication"),"sharedApplication");
        [sel] var stop = sel("stopModalWithCode:");
        [msg1,app,stop] var signature = msg1(app,"methodSignatureForSelector:",stop);
        [msg1,classOf,signature] var action = msg1(classOf("NSInvocation"),"invocationWithMethodSignature:",signature);
        [action] if (!action) { [] return 0; }
        [msg1,action,app] msg1(action,"setTarget:",app);
        [msg1,action,stop] msg1(action,"setSelector:",stop);
        [msg2,action,qvec,code] msg2(action,"setArgument:atIndex:",qvec(code,0,0,0),2);
        [msg,action] msg(action,"retainArguments");
        [msg1,control,action] msg1(control,"setTarget:",action);
        [msg1,control,sel] msg1(control,"setAction:",sel("invoke"));
    }
    [msg1,root,control] msg1(root,"addSubview:",control);
    [control] return control;
}

unverified proc dynCaption(root,code,x,y,w,style,text) uses [msg1,classOf,ns,msgV,vec,msg,dynControl] {
    [msg1,classOf,ns,text] var field = msg1(classOf("NSTextField"),"labelWithString:",ns(text));
    [msgV,field,vec,x,y,w] msgV(field,"setFrame:",0,0,0,0,vec(x,y,w,21));
    [style] if (style<2) {
        [msg1,field,msg,classOf] msg1(field,"setTextColor:",msg(classOf("NSColor"),"secondaryLabelColor"));
        [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(12,0,0,0)));
    }
    [style] if (style>0) { [msg1,field] msg1(field,"setAlignment:",1); }
    [style] if (style==2) {
        [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),"monospacedDigitSystemFontOfSize:weight:",0,0,0,0,vec(14,0,0,0)));
    }
    [dynControl,root,field,code] return dynControl(root,field,code,0);
}

unverified proc dynButton(root,code,x,w,title) uses [msg,msg1,msg3,msgV,classOf,ns,vec,dynControl] {
    [msg3,classOf,ns,title] var button = msg3(classOf("NSButton"),"buttonWithTitle:target:action:",ns(title),0,0);
    [msgV,button,vec,x,w] msgV(button,"setFrame:",0,0,0,0,vec(x,12,w,32));
    [code] if (code==6 || code==7) {
        [msg1,button,msg,ns,code] msg1(button,"setKeyEquivalent:",msg(ns(code==6 ? "%1B" : "%0D"),"stringByRemovingPercentEncoding"));
    }
    [dynControl,root,button,code,ns,title] return dynControl(root,button,code,ns(title));
}

unverified proc dynBuild(root) uses [msg,msg1,msg2,msgV,classOf,vec,ns,tr,dynOutputLabel,dynInputLabel,dynControl,dynCaption,dynButton] {
    [msg,msgV,classOf,vec] var outputs = msg(msgV(msg(classOf("NSSegmentedControl"),"alloc"),"initWithFrame:",0,0,0,0,vec(18,382,444,32)),"autorelease");
    [msg1,outputs] msg1(outputs,"setSegmentCount:",4);
    [msg1,outputs] msg1(outputs,"setTrackingMode:",0);
    [] var i = 0;
    [i] while (i<4) {
        [msg2,outputs,ns,dynOutputLabel,i] msg2(outputs,"setLabel:forSegment:",ns(dynOutputLabel(i)),i);
        [msgV,outputs,i,vec] msgV(outputs,"setWidth:forSegment:",i,0,0,0,vec(107,0,0,0));
        [i] i = i+1;
    }
    [msg1,outputs] msg1(outputs,"setSelectedSegment:",0);
    [msg,msgV,classOf,vec] var presets = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(472,382,222,32)),"autorelease");
    [msg1,presets,ns,tr] msg1(presets,"addItemWithTitle:",ns(tr("四通道範例…","Examples for all outputs…")));
    [msg1,presets,ns,tr] msg1(presets,"addItemWithTitle:",ns(tr("鉛筆 · 側鋒鋪色","Pencil · Side shading")));
    [msg1,presets,ns,tr] msg1(presets,"addItemWithTitle:",ns(tr("書法筆 · 沿筆畫轉向","Calligraphy · Follow stroke")));
    [msg1,presets,ns,tr] msg1(presets,"addItemWithTitle:",ns(tr("圓筆 · 快速收尖","Round · Speed taper")));
    [msg1,presets,ns,tr] msg1(presets,"addItemWithTitle:",ns(tr("噴槍 · 輕壓薄霧","Airbrush · Soft flow")));
    [msg,msgV,classOf,vec] var source = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(92,337,191,32)),"autorelease");
    [] i = 0;
    [i] while (i<7) {
        [msg1,source,ns,dynInputLabel,i] msg1(source,"addItemWithTitle:",ns(dynInputLabel(i)));
        [i] i = i+1;
    }
    [msg,msgV,classOf,vec] var graph = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(20,92,388,228)),"autorelease");
    [msg1,graph] msg1(graph,"setWantsLayer:",1);
    [msgV,msg,graph,vec] msgV(msg(graph,"layer"),"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
    [msg1,msg,graph] msg1(msg(graph,"layer"),"setMasksToBounds:",1);
    [dynControl,root,outputs,source,presets,graph,ns,tr] if (!dynControl(root,outputs,1,ns(tr("輸出通道","Output"))) ||
        !dynControl(root,source,2,ns(tr("輸入來源","Input source"))) ||
        !dynControl(root,presets,3,ns(tr("替換四個通道的範例","Replace all four outputs with an example"))) ||
        !dynControl(root,graph,40,ns(tr("輸入與輸出曲線","Input and output curve")))) { [] return 0; }
    [dynCaption,root,tr] dynCaption(root,41,20,340,70,0,tr("輸入來源","Input"));
    [dynCaption,root] dynCaption(root,42,292,340,400,1,"");
    [dynCaption,root] dynCaption(root,43,20,55,672,0,"");
    [dynCaption,root,tr] dynCaption(root,44,415,294,66,1,tr("輸入","Input"));
    [dynCaption,root] dynCaption(root,45,493,294,197,1,"");
    [] i = 0;
    [i] while (i<5) {
        [i] var y = 253-i*38;
        [dynCaption,root,i,y] dynCaption(root,20+i,415,y,66,1,"");
        [dynCaption,root,i,y] dynCaption(root,30+i,632,y,58,2,"");
        [msg,msgV,classOf,vec,y] var slider = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(491,y-1,140,26)),"autorelease");
        [msgV,slider,vec] msgV(slider,"setMinValue:",0,0,0,0,vec(0,0,0,0));
        [msgV,slider,vec] msgV(slider,"setMaxValue:",0,0,0,0,vec(256,0,0,0));
        [msgV,slider,vec] msgV(slider,"setAltIncrementValue:",0,0,0,0,vec(1,0,0,0));
        [msg1,slider] msg1(slider,"setContinuous:",0);
        [dynControl,root,slider,i] if (!dynControl(root,slider,10+i,0)) { [] return 0; }
        [i] i = i+1;
    }
    [dynButton,root,tr] return dynButton(root,4,14,150,tr("重設此通道","Reset Output")) &&
        dynButton(root,5,164,116,tr("全部重設","Reset All")) &&
        dynButton(root,6,479,104,tr("取消","Cancel")) && dynButton(root,7,586,112,tr("套用","Apply"));
}

unverified proc dynRefresh(root) uses [msg,msg1,ns,tr,dynEditGet,dynOutputLabel,dynHint,dynMeasure,dynPicture] {
    [msg,msg1,root] var channel = msg(msg1(root,"viewWithTag:",1),"selectedSegment");
    [channel] if (channel<0 || channel>3) { [] return 0; }
    [dynEditGet,channel] var source = dynEditGet(channel,0);
    [msg1,root,source] msg1(msg1(root,"viewWithTag:",2),"selectItemAtIndex:",source);
    [msg1,root,ns,dynHint,source] msg1(msg1(root,"viewWithTag:",42),"setStringValue:",ns(dynHint(source)));
    [msg1,root,ns,dynOutputLabel,channel] msg1(msg1(root,"viewWithTag:",45),"setStringValue:",ns(dynOutputLabel(channel)));
    [msg1,root,ns,channel,tr] msg1(msg1(root,"viewWithTag:",43),"setStringValue:",ns(channel==1 ?
        tr("角度沿畫面順時針旋轉。圓形筆尖看不出轉向，請試試書法筆。","Angles turn clockwise. Try Calligraphy to see rotation on a non-round tip.") :
        tr("範例會替換四條曲線，保留目前的筆刷。缺少感測器時沿用筆刷原設定。",
            "Examples replace all four curves for this brush. Missing sensors leave brush settings unchanged.")));
    [source] var angles = source==3 || source==4 || source==6;
    [] var i = 0;
    [i] while (i<5) {
        [dynEditGet,channel,i] var v = dynEditGet(channel,i+1);
        [msg1,root,i] var slider = msg1(root,"viewWithTag:",10+i);
        [ns,dynMeasure,v,channel] var value = ns(dynMeasure(v,channel==1));
        [ns,dynMeasure,i,angles] var input = ns(dynMeasure(i*64,angles));
        [msg1,root,i,input] msg1(msg1(root,"viewWithTag:",20+i),"setStringValue:",input);
        [msg1,root,i,value] msg1(msg1(root,"viewWithTag:",30+i),"setStringValue:",value);
        [msg1,slider,v] msg1(slider,"setIntegerValue:",v);
        [msg1,slider,ns,dynOutputLabel,channel,input] msg1(slider,"setAccessibilityLabel:",
            msg1(msg1(ns(dynOutputLabel(channel)),"stringByAppendingString:",ns(" · ")),"stringByAppendingString:",input));
        [msg1,slider,value] msg1(slider,"setAccessibilityValueDescription:",value);
        [i] i = i+1;
    }
    [dynPicture,channel,source] var image = dynPicture(channel,source);
    [msg1,root,image] msg1(msg1(root,"viewWithTag:",40),"setImage:",image);
    [image] return image!=0;
}

// Only button 7 can publish. Cancel, Escape, closing the panel and any
// unexpected modal response discard all changes, including examples.
unverified proc dynRespond(root,code) uses [dynEditCancel,dynEditApply,dynEditReset,dynEditSet,dynExample,msg,msg1,ns,tr,dynRefresh] {
    [code] if (code==7) {
        [dynEditApply] if (dynEditApply()) { [] return 0; }
        [msg1,root,ns,tr] msg1(msg1(root,"viewWithTag:",43),"setStringValue:",ns(tr(
            "無法儲存筆刷動態。請再試一次或取消。","Could not save brush dynamics. Try again or cancel.")));
        [] return 1;
    }
    [code] if (code<1 || (code>5 && code<10) || code>14) { [dynEditCancel] dynEditCancel(); [] return 0; }
    [msg1,root] var output = msg1(root,"viewWithTag:",1);
    [msg,output] var channel = msg(output,"selectedSegment");
    [msg1,root] var presets = msg1(root,"viewWithTag:",3);
    [code] if (code==3) {
        [msg,presets] var index = msg(presets,"indexOfSelectedItem");
        [index] if (index) {
            [dynExample,index] var focus = dynExample(index);
            [focus] if (focus>=0) { [msg1,output,focus] msg1(output,"setSelectedSegment:",focus); }
        }
    } else {
        [code] if (code!=1) { [msg1,presets] msg1(presets,"selectItemAtIndex:",0); }
    }
    [code] if (code==2) { [dynEditSet,channel,msg,msg1,root] dynEditSet(channel,0,msg(msg1(root,"viewWithTag:",2),"indexOfSelectedItem")); }
    [code] if (code==4 || code==5) { [dynEditReset,code,channel] dynEditReset(code==4 ? channel : -1); }
    [code] if (code>=10) {
        [dynEditSet,channel,code,msg,msg1,root] dynEditSet(channel,code-9,msg(msg1(root,"viewWithTag:",code),"integerValue"));
    }
    [dynRefresh,root] if (!dynRefresh(root)) { [dynEditCancel] dynEditCancel(); [] return 0; }
    [] return 1;
}

unverified proc dynWindow() uses [msg,msg1,msgV,classOf,ns,tr,vec,uiBrushName,brushStyle,kpText,kpAt,kpLibrary,dynBuild,dynRefresh] {
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),
        "initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,712,436));
    [window] if (!window) { [] return 0; }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [brushStyle] var style = brushStyle();
    [style,kpText,kpAt,kpLibrary] var name = style==11 ? kpText(kpAt(kpLibrary[1]-1),"name") : 0;
    [name] if (!name) { [ns,uiBrushName,style] name = ns(uiBrushName(style)); }
    [msg1,window,ns,tr,name] msg1(window,"setTitle:",msg1(ns(tr("筆刷動態  ·  ","Brush Dynamics  ·  ")),"stringByAppendingString:",name));
    [msg,window] var root = msg(window,"contentView");
    [dynBuild,root,dynRefresh] if (!dynBuild(root) || !dynRefresh(root)) { [] return 0; }
    [msg1,window,root] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",1));
    [window] return window;
}

unverified proc dynPanel() uses [finishStroke,dismissPickers,state,cursorHide,dynEditBegin,dynEditCancel,dynWindow,msg,msg1,classOf,dynRespond,host] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [dynEditBegin] if (!dynEditBegin()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [dynWindow] var window = dynWindow();
    [window] if (window) {
        [msg,window] msg(window,"center");
        [msg,window] var root = msg(window,"contentView");
        [] var running = 1;
        [running] while (running) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
            [dynRespond,root,code] running = dynRespond(root,code);
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    } else { [dynEditCancel] dynEditCancel(); }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}
