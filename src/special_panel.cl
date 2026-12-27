// The panel owns its working values. Only Apply or Turn Off may commit
// them. All previews draw examples, independent of the current document.

unverified proc specialTip(kind,row) uses [tr] {
    [kind] if (kind==1) {
        [row,tr] return !row ? tr("從快照仿製","Clone from a snapshot") :
            row==1 ? tr("在來源圖層按住 Option 並點擊畫布取樣。","Option-click the canvas on the source layer.") :
            row==2 ? tr("切換到目標圖層，再開始繪製。","Switch to the target layer and paint.") :
            tr("每一筆會沿用同一份快照與取樣偏移。","The snapshot and offset persist across strokes.");
    }
    [kind] if (kind==2) {
        [row,tr] return !row ? tr("沿著筆畫推動像素","Push pixels along a stroke") :
            row==1 ? tr("從想調整的輪廓開始拖曳。","Start dragging on the edge you want to move.") :
            row==2 ? tr("調低強度，以短筆畫微調形狀。","Use short strokes at low strength for fine edits.") :
            tr("加大筆刷可推動更廣的區域。","Increase the brush size to move a wider area.");
    }
    [kind] if (kind==3) {
        [row,tr] return !row ? tr("向外放大細節","Enlarge a detail") :
            row==1 ? tr("將筆尖中心對準想放大的位置。","Center the brush on the detail to enlarge.") :
            row==2 ? tr("影像會從中心向外擴展。","Pixels spread out from the center.") :
            tr("縮小筆刷，讓周圍的輪廓保留原貌。","Use a smaller brush to protect nearby edges.");
    }
    [kind] if (kind==4) {
        [row,tr] return !row ? tr("柔化局部邊緣","Soften local edges") :
            row==1 ? tr("沿著相鄰色塊的交界繪製。","Paint along the boundary between colors.") :
            row==2 ? tr("調低強度可保留更多筆觸。","Lower the strength to preserve brush texture.") :
            tr("如需更平滑的過渡，可再畫一筆。","Make another pass for a smoother transition.");
    }
    [row,tr] return !row ? tr("繪製切線空間法線","Paint tangent-space normals") :
        tr("方位從右方順時針計算，仰角 90° 為直立。","Azimuth runs clockwise from right. 90° elevation is upright.");
}

// The needle is the XY projection of the direction. It collapses to
// the center at a 90° elevation. The swatch shows the exact normal ink.
unverified proc specialCompass(angle,elevation) uses [normalInk,affineSin,dynRound,disk,line,uiRound,label,colorHex,tr] {
    [normalInk,angle,elevation] var rgb = normalInk(angle,elevation,0)%16777216;
    [affineSin,elevation] var reach = 54*affineSin(90-elevation)/16777216;
    [dynRound,reach,affineSin,angle] var x = 80+dynRound(reach*affineSin(angle+90));
    [dynRound,reach,affineSin,angle] var y = 92+dynRound(reach*affineSin(angle));
    [disk] disk(80,92,56,4810094);
    [disk] disk(80,92,55,1845822);
    [disk] disk(80,92,28,3227991);
    [disk] disk(80,92,27,1845822);
    [line] line(20,92,140,92,1,4810094);
    [line] line(80,32,80,152,1,4810094);
    [label] label(72,11,11,10794185,"+Y");
    [label] label(141,84,11,10794185,"+X");
    [line,x,y,rgb] line(80,92,x,y,3,rgb);
    [disk] disk(80,92,3,15726332);
    [disk,x,y] disk(x,y,7,15726332);
    [disk,x,y,rgb] disk(x,y,5,rgb);
    [uiRound,rgb] uiRound(165,52,62,56,rgb);
    [label,colorHex,rgb] label(166,117,12,15726332,colorHex(rgb));
    [label,tr] return label(165,30,11,10794185,tr("基準色","Base color"));
}

// Use a regular dot field so the direction and extent of each local
// change stay legible at a glance, including on a blank canvas.
unverified proc specialDiagram(kind,strength) uses [disk,line,brushMix,affineSin,dynRound,label,tr,uiValue] {
    [kind] var radius = kind==3 ? 25 : 40;
    [] var y = -4;
    [y] while (y<=4) {
        [] var x = -7;
        [x] while (x<=7) {
            [radius,x,y] var d = radius-x*x-y*y;
            [d,strength,radius] var f = d>0 ? d*d*strength/(radius*radius) : 0;
            [x,kind,f] var u = 124+x*15+(kind==2 ? 36*f/100 : kind==3 ? x*f/8 : 0);
            [y,kind,f] var v = 78+y*15+(kind==2 ? -22*f/100 : kind==3 ? y*f/8 : 0);
            [brushMix,f,kind] var ink = kind==1 ? 3227991 : brushMix(3227991,6279167,55+2*f);
            [kind,f] var r = kind==1 ? 1 : kind==3 ? 3+f/30 : 3;
            [kind,f] if (kind==4 && f>4) {
                [f] var rings = f/25+1;
                [rings] var i = rings;
                [i] while (i>=0) {
                    [disk,u,v,r,i,brushMix,ink,f,rings] disk(u,v,r+i,brushMix(1383720,ink,25500*(rings-i+1)/((100+f)*(rings+1))));
                    [i] i = i-1;
                }
            } else { [disk,u,v,r,ink] disk(u,v,r,ink); }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [kind] if (kind==1) {
        [line] line(94,78,153,78,1,10794185);
        [line] line(145,73,153,78,1,10794185);
        [line] line(145,83,153,78,1,10794185);
        [] var i = 0;
        [i] while (i<360) {
            [dynRound,affineSin,i] var dx = dynRound(20*affineSin(i));
            [dynRound,affineSin,i] var dy = dynRound(20*affineSin(i+90));
            [disk,dx,dy] disk(55+dx,78+dy,11,6279167);
            [disk,dx,dy,brushMix,strength] disk(193+dx,78+dy,11,brushMix(1383720,6279167,strength*255/100));
            [i] i = i+45;
        }
        [disk] disk(55,78,12,16366691);
        [disk,brushMix,strength] disk(193,78,12,brushMix(1383720,16366691,strength*255/100));
    }
    [label,tr] label(16,152,12,10794185,tr("效果示意","Illustration"));
    [label,uiValue,strength] return label(199,152,12,15726332,uiValue(strength,"%"));
}

unverified proc specialPicture(kind,strength,angle,elevation) uses [surface,beginUI,rect,specialCompass,specialDiagram,msg,msgV,classOf,abiCall,gfx,vec,releaseImage] {
    [surface] var saved = surface[0];
    [surface] var height = surface[1];
    [beginUI] if (!beginUI(248,184,2)) { [surface,saved] surface[0] = saved; [] return 0; }
    [rect] rect(0,0,248,184,1383720);
    [kind] if (kind==5) { [specialCompass,angle,elevation] specialCompass(angle,elevation); }
    else { [specialDiagram,kind,strength] specialDiagram(kind,strength); }
    [msg,classOf] msg(classOf("NSGraphicsContext"),"restoreGraphicsState");
    [abiCall,gfx,surface] var ref = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface,saved] surface[0] = saved;
    [surface,height] surface[1] = height;
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(248,184,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}

unverified proc specialSlider(root,i,value) uses [tr,dynCaption,dynControl,msg,msg1,msgV,classOf,vec,ns] {
    [tr,i] var name = !i ? tr("強度","Strength") : i==1 ? tr("方位","Azimuth") : tr("仰角","Elevation");
    [i] var y = 200-i*38;
    [dynCaption,root,i,y,name] dynCaption(root,20+i,292,y,76,0,name);
    [dynCaption,root,i,y] dynCaption(root,30+i,590,y,56,2,"");
    [msg,msgV,classOf,vec,y] var slider = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(367,y-1,218,26)),"autorelease");
    [msgV,slider,vec,i] msgV(slider,"setMinValue:",0,0,0,0,vec(!i,0,0,0));
    [msgV,slider,vec,i] msgV(slider,"setMaxValue:",0,0,0,0,vec(!i ? 100 : i==1 ? 359 : 90,0,0,0));
    [msgV,slider,vec] msgV(slider,"setAltIncrementValue:",0,0,0,0,vec(1,0,0,0));
    [msg1,slider,value] msg1(slider,"setIntegerValue:",value);
    [msg1,slider] msg1(slider,"setContinuous:",0);
    [dynControl,root,slider,i,ns,name] return dynControl(root,slider,10+i,ns(name));
}

unverified proc specialBuild(root,kind,strength,angle,elevation) uses [msg,msg1,msg2,msgV,classOf,vec,ns,tr,specialName,dynControl,dynCaption,dynButton,specialSlider] {
    [msg,msgV,classOf,vec] var modes = msg(msgV(msg(classOf("NSSegmentedControl"),"alloc"),"initWithFrame:",0,0,0,0,vec(18,288,632,32)),"autorelease");
    [msg1,modes] msg1(modes,"setSegmentCount:",5);
    [msg1,modes] msg1(modes,"setTrackingMode:",0);
    [] var i = 0;
    [i] while (i<5) {
        [msg2,modes,ns,specialName,i] msg2(modes,"setLabel:forSegment:",ns(specialName(i+1)),i);
        [msgV,modes,i,vec] msgV(modes,"setWidth:forSegment:",i,0,0,0,vec(123,0,0,0));
        [i] i = i+1;
    }
    [msg1,modes,kind] msg1(modes,"setSelectedSegment:",kind>=1 && kind<=5 ? kind-1 : 0);
    [msg,msgV,classOf,vec] var picture = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(20,88,248,184)),"autorelease");
    [msg1,picture] msg1(picture,"setWantsLayer:",1);
    [msgV,msg,picture,vec] msgV(msg(picture,"layer"),"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
    [msg1,msg,picture] msg1(msg(picture,"layer"),"setMasksToBounds:",1);
    [dynControl,root,modes,picture,ns,tr] if (!dynControl(root,modes,1,ns(tr("筆刷模式","Brush mode"))) ||
        !dynControl(root,picture,40,ns(tr("效果示意","Illustration")))) { [] return 0; }
    [dynCaption,root] var heading = dynCaption(root,41,292,243,356,0,"");
    [msg1,heading,msg,classOf] msg1(heading,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [msg1,heading,msgV,classOf,vec] msg1(heading,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(16,0,0,0)));
    [dynCaption,root] dynCaption(root,42,292,163,356,0,"");
    [dynCaption,root] dynCaption(root,43,292,139,356,0,"");
    [dynCaption,root] dynCaption(root,44,292,115,356,0,"");
    [dynCaption,root] dynCaption(root,45,292,88,356,0,"");
    [dynCaption,root,tr] dynCaption(root,46,20,52,628,0,tr("所有模式共用圓筆的動態曲線。切換筆刷時會關閉專用模式。",
        "All modes use the Round brush’s dynamics curves. Switching brushes turns the mode off."));
    [specialSlider,root,strength,angle,elevation] if (!specialSlider(root,0,strength ? strength : 75) ||
        !specialSlider(root,1,angle) || !specialSlider(root,2,strength ? elevation : 45)) { [] return 0; }
    [dynButton,root,tr] return dynButton(root,4,14,148,tr("關閉模式","Turn Off Mode")) &&
        dynButton(root,6,433,104,tr("取消","Cancel")) && dynButton(root,7,540,112,tr("套用","Apply"));
}

unverified proc specialValue(root,code) uses [msg,msg1] {
    [msg1,root,code] var control = msg1(root,"viewWithTag:",code);
    [msg,control,code] return code==1 ? msg(control,"selectedSegment")+1 : msg(control,"integerValue");
}

unverified proc specialRefresh(root) uses [msg1,ns,specialValue,specialTip,specialPicture,uiValue,normalInk,colorHex,tr] {
    [specialValue,root] var kind = specialValue(root,1);
    [kind] if (kind<1 || kind>5) { [] return 0; }
    [kind] var normal = kind==5;
    [msg1,root,ns,specialTip,kind] msg1(msg1(root,"viewWithTag:",41),"setStringValue:",ns(specialTip(kind,0)));
    [] var i = 0;
    [i] while (i<3) {
        [msg1,root,i] var slider = msg1(root,"viewWithTag:",10+i);
        [i,normal] var hide = i>0 && !normal;
        [msg1,slider,hide] msg1(slider,"setHidden:",hide);
        [msg1,root,i,hide] msg1(msg1(root,"viewWithTag:",20+i),"setHidden:",hide);
        [msg1,root,i,hide] msg1(msg1(root,"viewWithTag:",30+i),"setHidden:",hide);
        [ns,uiValue,specialValue,root,i] var value = ns(uiValue(specialValue(root,10+i),i ? "°" : "%"));
        [msg1,root,i,value] msg1(msg1(root,"viewWithTag:",30+i),"setStringValue:",value);
        [msg1,slider,value] msg1(slider,"setAccessibilityValueDescription:",value);
        [msg1,root,i,ns,normal,specialTip,kind] msg1(msg1(root,"viewWithTag:",42+i),"setStringValue:",ns(normal ? "" : specialTip(kind,i+1)));
        [i] i = i+1;
    }
    [msg1,root,ns,normal,specialTip] msg1(msg1(root,"viewWithTag:",45),"setStringValue:",ns(normal ? specialTip(5,1) : ""));
    [specialValue,root] var angle = specialValue(root,11);
    [specialValue,root] var elevation = specialValue(root,12);
    [specialPicture,kind,specialValue,root,angle,elevation] var image = specialPicture(kind,specialValue(root,10),angle,elevation);
    [msg1,root] var picture = msg1(root,"viewWithTag:",40);
    [msg1,picture,image] msg1(picture,"setImage:",image);
    [msg1,picture,ns,normal,colorHex,normalInk,angle,elevation,tr] msg1(picture,"setAccessibilityLabel:",ns(normal ?
        colorHex(normalInk(angle,elevation,0)%16777216) : tr("效果示意","Illustration")));
    [image] return image!=0;
}

unverified proc specialRespond(root,code) uses [specialSet,specialValue,specialRefresh,msg1,ns,tr,leaveVectorMode,state] {
    [code] if (code==1 || (code>=10 && code<=12)) { [specialRefresh,root] return specialRefresh(root); }
    [code] if (code!=4 && code!=7) { [] return 0; }
    [specialSet,code,specialValue,root] if (specialSet(code==4 ? 0 : specialValue(root,1),
        specialValue(root,10),specialValue(root,11),specialValue(root,12))) {
        [code] if (code==7) {
            [leaveVectorMode] leaveVectorMode();
            [state] state[3] = 0;
            [state] state[10] = 0;
        }
        [] return 0;
    }
    [msg1,root,ns,tr] msg1(msg1(root,"viewWithTag:",46),"setStringValue:",ns(tr(
        "無法切換筆刷模式，請再試一次或取消。","Could not change the brush mode. Try again or cancel.")));
    [] return 1;
}

unverified proc specialWindow(kind,strength,angle,elevation) uses [msg,msg1,msgV,classOf,ns,tr,vec,specialBuild,specialRefresh] {
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),
        "initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,668,342));
    [window] if (!window) { [] return 0; }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,tr] msg1(window,"setTitle:",ns(tr("專用筆刷","Specialty Brushes")));
    [msg,window] var root = msg(window,"contentView");
    [specialBuild,root,kind,strength,angle,elevation,specialRefresh] if (!specialBuild(root,kind,strength,angle,elevation) ||
        !specialRefresh(root)) { [] return 0; }
    [msg1,window,root] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",1));
    [window] return window;
}

unverified proc specialPanel() uses [finishStroke,dismissPickers,state,cursorHide,specialWindow,special,msg,msg1,classOf,specialRespond,host] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [specialWindow,special] var window = specialWindow(special[0],special[1],special[2],special[3]);
    [window] if (window) {
        [msg,window] msg(window,"center");
        [msg,window] var root = msg(window,"contentView");
        [] var running = 1;
        [running] while (running) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
            [specialRespond,root,code] running = specialRespond(root,code);
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}
