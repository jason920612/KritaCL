// The outer autorelease pool owns the 24 draft values. Switching tabs
// never changes the active brush.
unverified proc artHint(kind) uses [tr] {
    [kind,tr] return kind==1 ? tr("沿著輪廓拉出長筆畫，增加毛躁度可讓細線分散。","Follow a contour with a long stroke. Raise roughness to spread the strands.") :
        kind==2 ? tr("輕壓畫出平行線，加重筆壓可疊上垂直的交叉線。","Use light pressure for parallel lines. Press harder to add perpendicular hatching.") :
        kind==3 ? tr("讓筆畫繞回剛畫過的路徑，鄰近的點會連成細密的陰影。","Double back near your stroke to connect nearby points and build up shading.") :
        kind==4 ? tr("連續畫出弧線。增加歷史長度可讓曲線延伸到更早的筆跡。","Draw a series of arcs. Increase the history length to reach farther back along the stroke.") :
        kind==5 ? tr("試著快速轉彎，調整質量與阻力來改變筆尖跟隨游標的速度。","Make a quick turn. Adjust mass and drag to change how closely the tip follows the cursor.") :
        kind==6 ? tr("用大筆刷鋪出方格，再調整格寬與留白，讓色塊分開。","Lay down a grid with a broad brush. Adjust the cell width and gap to separate the tiles.") :
        kind==7 ? tr("沿著外緣畫一圈，抬筆後會自動閉合並依非零繞數規則填色。","Trace an outline. Lifting the pen closes the shape and fills it using the nonzero winding rule.") :
        tr("降低硬度可柔化邊緣。拉大間距，筆畫就會分成一連串圓點。","Lower hardness for soft edges. Increase spacing to break the stroke into separate dots.");
}

unverified proc artDraft() uses [msg,msg1,classOf,store64,artParam] {
    [msg,msg1,classOf] var values = msg(msg1(classOf("NSMutableData"),"dataWithLength:",192),"mutableBytes");
    [values] if (!values) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [store64,values,i,artParam] store64(values+8*i,artParam(1+i/3,i%3));
        [i] i = i+1;
    }
    [values] return values;
}

unverified proc artBuild(root,kind) uses [msg,msg1,msgV,classOf,ns,tr,vec,dynControl,dynCaption,dynButton] {
    [msg,msgV,classOf,vec] var modes = msg(msgV(msg(classOf("NSSegmentedControl"),"alloc"),"initWithFrame:",0,0,0,0,vec(18,312,738,32)),"autorelease");
    [msg1,modes] msg1(modes,"setSegmentCount:",8);
    [msg1,modes] msg1(modes,"setTrackingMode:",0);
    [msg1,modes,kind] msg1(modes,"setSelectedSegment:",kind>0 && kind<=8 ? kind-1 : 0);
    [] var i = 0;
    [i] while (i<8) {
        [msgV,modes,i,vec] msgV(modes,"setWidth:forSegment:",i,0,0,0,vec(90,0,0,0));
        [i] i = i+1;
    }
    [msg,msgV,classOf,vec] var picture = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(20,102,336,152)),"autorelease");
    [msg1,picture] msg1(picture,"setWantsLayer:",1);
    [msgV,msg,picture,vec] msgV(msg(picture,"layer"),"setCornerRadius:",0,0,0,0,vec(10,0,0,0));
    [msg1,msg,picture] msg1(msg(picture,"layer"),"setMasksToBounds:",1);
    [dynControl,root,modes,picture,ns,tr] if (!dynControl(root,modes,1,ns(tr("筆刷","Brush"))) ||
        !dynControl(root,picture,40,ns(tr("筆觸預覽","Stroke preview")))) { [] return 0; }
    [dynCaption,root] var heading = dynCaption(root,41,20,265,184,0,"");
    [msg1,heading,msg,classOf] msg1(heading,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [msg1,heading,msgV,classOf,vec] msg1(heading,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(16,0,0,0)));
    [dynCaption,root,tr] var subtitle = dynCaption(root,42,202,264,154,1,tr("筆觸預覽","Stroke preview"));
    [msg1,subtitle] msg1(subtitle,"setAlignment:",2);
    [dynCaption,root] dynCaption(root,43,20,65,734,0,"");
    [dynCaption,root] var warning = dynCaption(root,44,186,15,350,0,"");
    [msg1,warning,msg,classOf] msg1(warning,"setTextColor:",msg(classOf("NSColor"),"systemOrangeColor"));
    [dynCaption,root,tr] var error = dynCaption(root,45,20,165,336,0,tr("暫時無法顯示筆觸預覽","Stroke preview unavailable"));
    [msg1,error] msg1(error,"setAlignment:",1);
    [] i = 0;
    [i] while (i<3) {
        [i] var y = 264-67*i;
        [dynCaption,root,i,y] dynCaption(root,20+i,388,y,274,0,"");
        [dynCaption,root,i,y] var value = dynCaption(root,30+i,666,y,86,2,"");
        [msg1,value] msg1(value,"setAlignment:",2);
        [msg,msgV,classOf,vec,y] var slider = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(386,y-25,368,26)),"autorelease");
        [msgV,slider,vec] msgV(slider,"setAltIncrementValue:",0,0,0,0,vec(1,0,0,0));
        [msg1,slider] msg1(slider,"setContinuous:",0);
        [dynControl,root,slider,i] if (!dynControl(root,slider,10+i,0)) { [] return 0; }
        [i] i = i+1;
    }
    [dynButton,root,tr] return dynButton(root,4,14,164,tr("還原此筆刷範例","Restore Example")) &&
        dynButton(root,6,538,102,tr("取消","Cancel")) && dynButton(root,7,643,116,tr("套用","Apply"));
}

// A dot marks each unsaved tab. Only the selected brush is handed to
// artAccept. Warn when Apply would also discard edits in other tabs.
unverified proc artTabs(root,values,kind) uses [msg1,msg2,ns,tr,artName,artParam,load64] {
    [msg1,root] var tabs = msg1(root,"viewWithTag:",1);
    [] var other = 0;
    [] var k = 1;
    [k] while (k<=8) {
        [values,k] var row = values+(k-1)*24;
        [load64,row,artParam,k] var dirty = load64(row)!=artParam(k,0) || load64(row+8)!=artParam(k,1) || load64(row+16)!=artParam(k,2);
        [dirty,k,kind] if (dirty && k!=kind) { [] other = 1; }
        [ns,artName,k] var name = ns(artName(k));
        [dirty] if (dirty) { [msg1,name,ns] name = msg1(name,"stringByAppendingString:",ns(" •")); }
        [msg2,tabs,name,k] msg2(tabs,"setLabel:forSegment:",name,k-1);
        [k] k = k+1;
    }
    [msg1,root,ns,other,tr] msg1(msg1(root,"viewWithTag:",44),"setStringValue:",ns(other ?
        tr("只套用目前筆刷，其他暫存的調整將會捨棄。","Apply saves this brush and discards other edits.") : ""));
    [] return 1;
}

unverified proc artRefresh(root,values) uses [msg,msg1,msgV,classOf,vec,ns,artName,artHint,artLabel,artMin,artMax,load64,artTabs,artPreview] {
    [msg,msg1,root] var kind = 1+msg(msg1(root,"viewWithTag:",1),"selectedSegment");
    [kind,values] if (!values || kind<1 || kind>8) { [] return 0; }
    [artTabs,root,values,kind] artTabs(root,values,kind);
    [msg1,root,ns,artName,kind] msg1(msg1(root,"viewWithTag:",41),"setStringValue:",ns(artName(kind)));
    [msg1,root,ns,artHint,kind] msg1(msg1(root,"viewWithTag:",43),"setStringValue:",ns(artHint(kind)));
    [values,kind] var row = values+(kind-1)*24;
    [] var i = 0;
    [i] while (i<3) {
        [msg1,root,i] var slider = msg1(root,"viewWithTag:",10+i);
        [ns,artLabel,kind,i] var title = ns(artLabel(kind,i));
        [load64,row,i] var value = load64(row+8*i);
        [msg,msg1,classOf,value] var digits = msg(msg1(classOf("NSNumber"),"numberWithInteger:",value),"stringValue");
        [msg1,root,i,title] msg1(msg1(root,"viewWithTag:",20+i),"setStringValue:",title);
        [msg1,root,i,digits] msg1(msg1(root,"viewWithTag:",30+i),"setStringValue:",digits);
        [msgV,slider,vec,artMin,kind,i] msgV(slider,"setMinValue:",0,0,0,0,vec(artMin(kind,i),0,0,0));
        [msgV,slider,vec,artMax,kind,i] msgV(slider,"setMaxValue:",0,0,0,0,vec(artMax(kind,i),0,0,0));
        [msg1,slider,value] msg1(slider,"setIntegerValue:",value);
        [msg1,slider,title] msg1(slider,"setAccessibilityLabel:",title);
        [msg1,slider,digits] msg1(slider,"setAccessibilityValueDescription:",digits);
        [i] i = i+1;
    }
    [artPreview,kind,load64,row] var proof = artPreview(kind,load64(row),load64(row+8),load64(row+16));
    [msg1,root,proof] msg1(msg1(root,"viewWithTag:",40),"setImage:",proof);
    [msg1,root,proof] msg1(msg1(root,"viewWithTag:",45),"setHidden:",proof!=0);
    [] return 1;
}

unverified proc artRespond(root,values,code) uses [msg,msg1,ns,tr,load64,store64,artDefault,artAccept,artRefresh,leaveVectorMode,state] {
    [code] if (code!=1 && code!=4 && code!=7 && (code<10 || code>12)) { [] return 0; }
    [msg,msg1,root] var kind = 1+msg(msg1(root,"viewWithTag:",1),"selectedSegment");
    [kind,values] if (!values || kind<1 || kind>8) { [] return 0; }
    [values,kind] var row = values+(kind-1)*24;
    [code] if (code==7) {
        [artAccept,kind,load64,row] if (artAccept(kind,load64(row),load64(row+8),load64(row+16))) {
            [leaveVectorMode] leaveVectorMode();
            [state] state[3] = 0;
            [state] state[10] = 0;
            [state] state[13] = 0;
            [] return 0;
        }
        [msg1,root,ns,tr] msg1(msg1(root,"viewWithTag:",44),"setStringValue:",ns(tr(
            "無法套用這支筆刷，請再試一次或取消。","Could not apply this brush. Try again or cancel.")));
        [] return 1;
    }
    [code] if (code==4) {
        [] var i = 0;
        [i] while (i<3) {
            [store64,row,i,artDefault,kind] store64(row+8*i,artDefault(kind,i));
            [i] i = i+1;
        }
    }
    [code] if (code>=10) {
        [store64,row,code,msg,msg1,root] store64(row+8*(code-10),msg(msg1(root,"viewWithTag:",code),"integerValue"));
    }
    [artRefresh,root,values] return artRefresh(root,values);
}

unverified proc artWindow(kind,values) uses [msg,msg1,msgV,classOf,ns,tr,vec,artBuild,artRefresh] {
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),
        "initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,774,366));
    [window] if (!window) { [] return 0; }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,tr] msg1(window,"setTitle:",ns(tr("自然與幾何筆刷","Natural and Geometric Brushes")));
    [msg,window] var root = msg(window,"contentView");
    [artBuild,root,kind,artRefresh,values] if (!artBuild(root,kind) || !artRefresh(root,values)) { [] return 0; }
    [msg1,window,root] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",1));
    [window] return window;
}

unverified proc artPanel() uses [finishStroke,dismissPickers,state,cursorHide,artWindow,artDraft,artActive,msg,msg1,classOf,artRespond,host] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [artDraft] var values = artDraft();
    [values,artWindow,artActive] var window = values ? artWindow(artActive(),values) : 0;
    [window] if (window) {
        [msg,window] msg(window,"center");
        [msg,window] var root = msg(window,"contentView");
        [] var running = 1;
        [running] while (running) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
            [artRespond,root,values,code] running = artRespond(root,values,code);
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}
