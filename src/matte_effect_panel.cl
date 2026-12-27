// Editable copy of a mask stack. Its planes are shared with the source
// except for a newly created mask. Only Apply publishes a transaction.
// List, paint slot, source row, creating, revision, selection serial, extent.
buffer matteDraft[7];

unverified proc matteDraftClose() uses [matteDiscard,matteDraft] {
    [matteDiscard,matteDraft] matteDiscard(matteDraft[0]);
    [matteDraft] matteDraft[0] = 0;
    [] return 0;
}
unverified proc matteDraftSpec() uses [matteDraft,matteRow,load64] {
    [matteDraft] var list = matteDraft[0];
    [list,matteRow,load64] return list ? matteRow(list,load64(list+8))+128 : 0;
}
unverified proc matteDraftIsCurrent() uses [matteDraft,layerSlot,layerActive,revision,selectMap,docWidth,docHeight] {
    [matteDraft,layerSlot,layerActive,revision,selectMap,docWidth,docHeight] return matteDraft[0] && matteDraft[1]==layerSlot(layerActive()) &&
        matteDraft[4]==revision[0] && matteDraft[5]==selectMap[1] &&
        matteDraft[6]==docWidth()*8192+docHeight();
}
unverified proc matteDraftSet(spec,kind,filter) uses [abiCall,symbol,store64,fxPreset,matteEffectValid] {
    [abiCall,symbol,spec] abiCall(symbol("memset"),spec,0,96,0,0,0,0);
    [store64,spec,kind] store64(spec,kind);
    [kind] if (kind==2) {
        [store64,spec] store64(spec+24,100);
        [store64,spec] store64(spec+32,100);
        [store64,spec] store64(spec+72,1);
    } else {
        [store64,spec,filter] store64(spec+8,filter);
        [store64,spec,filter,fxPreset] store64(spec+16,filter==1 ? 110 : filter==5 ? 124 : filter==6 ? 128 : filter==7 ? 5 : filter==8 ? fxPreset(0,0) : 0);
        [store64,spec,filter,fxPreset] store64(spec+24,filter==1 ? 120 : filter==5 ? 105 : filter==8 ? fxPreset(0,1) : 0);
        [store64,spec,filter] store64(spec+32,filter==1 ? 125 : filter==5 ? 83 : 0);
        [store64,spec] store64(spec+80,100);
    }
    [matteEffectValid,spec] return matteEffectValid(spec);
}

// For a disabled transform, show how the layer would look with this
// transform alone. Other effects retain their actual order and state.
unverified proc matteIsolatePivot(list,i) uses [mattePivot,store64,matteRow] {
    [mattePivot,list] var pivot = mattePivot(list);
    [pivot,i] if (pivot && pivot!=i+1) { [store64,matteRow,list,pivot] store64(matteRow(list,pivot-1)+8,0); }
    [] return 1;
}
unverified proc matteDraftBegin(p,i,create) uses [matteDraft,layerSlot,layerActive,slotFilter,matteCount,matteEffectKind,matteFits,docWidth,docHeight,mattePivot,matteList,matteRevise,selection,revision,selectMap,matteDraftSpec,matteDraftSet,matteEffectValid,matteDraftClose,load64,matteIsolatePivot] {
    [matteDraft,p,layerSlot,layerActive,slotFilter,create] if (matteDraft[0] || p<0 || p!=layerSlot(layerActive()) || slotFilter(p) || create<0 || create>2) { [] return 0; }
    [matteCount,p] var n = matteCount(p);
    [i,n,create,matteEffectKind,p,matteFits,docWidth,docHeight,mattePivot,matteList] if (i< -1 || i>=n || (!create && (!matteEffectKind(p,i) || matteEffectKind(p,i)>2)) ||
        (create && (n>=256 || !matteFits(docWidth(),docHeight(),1))) ||
        (create==2 && mattePivot(matteList(p)))) { [] return 0; }
    [matteRevise,p,i,create,selection] var list = matteRevise(p,i,create ? (create==1 && selection[0] ? 2 : 0) : 11,0);
    [list] if (!list) { [] return 0; }
    [matteDraft,list] matteDraft[0] = list;
    [matteDraft,p] matteDraft[1] = p;
    [matteDraft,i] matteDraft[2] = i;
    [matteDraft,create] matteDraft[3] = create;
    [matteDraft,revision] matteDraft[4] = revision[0];
    [matteDraft,selectMap] matteDraft[5] = selectMap[1];
    [matteDraft,docWidth,docHeight] matteDraft[6] = docWidth()*8192+docHeight();
    [matteDraftSpec] var spec = matteDraftSpec();
    [create] if (create) { [matteDraftSet,spec,create] matteDraftSet(spec,create,1); }
    [matteEffectValid,spec] if (!matteEffectValid(spec)) { [matteDraftClose] return matteDraftClose(); }
    [load64,spec] if (load64(spec)==2) { [matteIsolatePivot,list,load64] matteIsolatePivot(list,load64(list+8)); }
    [] return 1;
}

// Use the document's own inverse mapping, premultiplied sampling and
// filter math. Only the selected paint layer is shown, with checkerboard
// transparency. No AppKit calls or event processing during substitution.
unverified proc matteEffectImage(p,list,width,height) uses [docWidth,docHeight,memAlloc,store64,mattePivot,load64,matteList,putRecordWord,matteWord,matteProjected,matteTap,store32,fxPaper,snapshot,memFree,msgV,msg,classOf,vec,releaseImage] {
    [p,list,width,height] if (p<0 || !list || width<1 || height<1 || width>640 || height>400) { [] return 0; }
    [docWidth] var cols = docWidth();
    [docHeight] var rows = docHeight();
    [width] var w = width;
    [height] var h = height;
    [cols,h,rows,w] if (cols*h>rows*w) { [w,rows,cols] h = (w*rows+cols/2)/cols; }
    else { [h,cols,rows] w = (h*cols+rows/2)/rows; }
    [w] if (!w) { [] w = 1; }
    [h] if (!h) { [] h = 1; }
    [memAlloc,w,h] var pixels = memAlloc(4*w*h);
    [pixels] if (!pixels) { [] return 0; }
    [store64,list] store64(list+32,0);
    [mattePivot,list] var pivot = mattePivot(list);
    [load64,list] var count = load64(list);
    [matteList,p] var old = matteList(p);
    [putRecordWord,matteWord,p,list] putRecordWord(matteWord(p),list);
    [] var y = 0;
    [y,h] while (y<h) {
        [y,rows,h] var sy = (2*y+1)*rows/(2*h);
        [] var x = 0;
        [x,w] while (x<w) {
            [x,cols,w] var sx = (2*x+1)*cols/(2*w);
            [pivot,matteProjected,p,sy,cols,sx,matteTap,list,count] var ink = pivot ? matteProjected(p,sy*cols+sx,pivot) : matteTap(p,list,count,sx,sy);
            [store32,pixels,y,w,x,fxPaper,ink] store32(pixels,4*(y*w+x),fxPaper(ink,x,y));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [putRecordWord,matteWord,p,old] putRecordWord(matteWord(p),old);
    [snapshot,pixels,w,h] var ref = snapshot(pixels,w,h);
    [memFree,pixels] memFree(pixels);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec,w,h] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(w,h,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}
unverified proc matteTransformThumb(p,i) uses [matteRevise,matteIsolatePivot,store64,matteRow,matteEffectImage,matteDiscard] {
    [matteRevise,p,i] var list = matteRevise(p,i,11,0);
    [list] if (!list) { [] return 0; }
    [matteIsolatePivot,list,i] matteIsolatePivot(list,i);
    [store64,matteRow,list,i] store64(matteRow(list,i)+8,1);
    [matteEffectImage,p,list] var image = matteEffectImage(p,list,336,165);
    [matteDiscard,list] matteDiscard(list);
    [image] return image;
}

// Editor tags: 1 filter, 2 blend or resampling, 3 reset, 4/5 colors,
// 6/7 cancel/apply, -20..-27 sliders, -30..-37 signed value fields.
unverified proc matteParamLabel(kind,filter,j) uses [tr] {
    [kind] if (kind==2) {
        [j,tr] return j==0 ? tr("水平位移 px","Move X  px") : j==1 ? tr("垂直位移 px","Move Y  px") :
            j==2 ? tr("寬度 %","Width  %") : j==3 ? tr("高度 %","Height  %") :
            j==4 ? tr("順時針旋轉 °","Clockwise  °") : j==5 ? tr("水平傾斜 %","Shear X  %") :
            j==6 ? tr("水平透視 %","Perspective X  %") : tr("垂直透視 %","Perspective Y  %");
    }
    [j] if (j==0) { [tr] return tr("強度 %","Strength  %"); }
    [filter] if (filter==1) { [j,tr] return j==1 ? tr("亮度增益 %","Gain  %") :
        j==2 ? tr("對比 %","Contrast  %") : tr("飽和度 %","Saturation  %"); }
    [filter] if (filter==5) { [j,tr] return j==1 ? tr("紅色 %","Red  %") :
        j==2 ? tr("綠色 %","Green  %") : tr("藍色 %","Blue  %"); }
    [filter,tr] return filter==6 ? tr("臨界值","Threshold") : tr("每色頻階數","Levels / channel");
}
unverified proc matteParamBound(kind,filter,j,top) uses [] {
    [kind] if (kind==1) {
        [top] if (!top) { [j,filter] return j && filter==7 ? 2 : 0; }
        [j,filter] return !j ? 100 : filter==6 ? 255 : filter==7 ? 256 : 400;
    }
    [j] if (j==2 || j==3) { [top] return top ? 1600 : 10; }
    [j] var limit = j<2 ? 15360 : j==4 ? 360 : j==5 ? 200 : 80;
    [top,limit] return top ? limit : -limit;
}
unverified proc matteParamAddr(spec,j) uses [load64] {
    [load64,spec] if (load64(spec)==2) { [spec,j] return spec+8+j*8; }
    [j] if (!j) { [spec] return spec+80; }
    [load64,spec] var filter = load64(spec+8);
    [filter,j,spec] return filter==1 || filter==5 || (j==1 && (filter==6 || filter==7)) ? spec+8+j*8 : 0;
}
unverified proc matteParseNumber(field) uses [msg,msg1,classOf] {
    [msg,field] var editor = msg(field,"currentEditor");
    [editor,msg,field] var raw = editor ? msg(editor,"string") : msg(field,"stringValue");
    [msg1,raw,msg,classOf] var text = msg1(raw,"stringByTrimmingCharactersInSet:",msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet"));
    [msg,text] var n = msg(text,"length");
    [n] if (!n || n>6) { [] return -99999; }
    [msg1,text] var c = msg1(text,"characterAtIndex:",0);
    [c] var i = c==45 || c==43;
    [i,n] if (i==n) { [] return -99999; }
    [] var value = 0;
    [i,n] while (i<n) {
        [msg1,text,i] var digit = msg1(text,"characterAtIndex:",i)-48;
        [digit] if (digit<0 || digit>9) { [] return -99999; }
        [value,digit] value = value*10+digit;
        [i] i = i+1;
    }
    [c,value] return c==45 ? -value : value;
}

unverified proc matteProof(root,side) uses [matteDraftSpec,store64,matteEffectImage,matteDraft,msg1] {
    [matteDraftSpec] var row = matteDraftSpec()-128;
    [store64,row,side] store64(row+8,side);
    [matteEffectImage,matteDraft] var image = matteEffectImage(matteDraft[1],matteDraft[0],370,214);
    [store64,row] store64(row+8,1);
    [msg1,root,side,image] msg1(msg1(root,"viewWithTag:",40+side),"setImage:",image);
    [image] return image!=0;
}
unverified proc mattePair(root) uses [tr,dynCaption,msg1,msgV,classOf,vec,msg,dynControl,ns,layerName,layerActive] {
    [] var side = 0;
    [side] while (side<2) {
        [side] var x = 20+390*side;
        [side,tr] var title = side ? tr("效果預覽","With effect") : tr("套用前","Without effect");
        [dynCaption,root,side,x,title] var caption = dynCaption(root,42+side,x,529,370,0,title);
        [msg1,caption,msgV,classOf,vec] msg1(caption,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(14,0,0,0)));
        [msg1,caption,msg,classOf,side] msg1(caption,"setTextColor:",msg(classOf("NSColor"),side ? "systemTealColor" : "labelColor"));
        [msg,msgV,classOf,vec,x] var image = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(x,309,370,214)),"autorelease");
        [msg1,image] msg1(image,"setImageScaling:",3);
        [msg1,image] msg1(image,"setWantsLayer:",1);
        [msgV,msg,image,vec] msgV(msg(image,"layer"),"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
        [msg1,msg,image] msg1(msg(image,"layer"),"setMasksToBounds:",1);
        [msg1,msg,image,classOf] msg1(msg(image,"layer"),"setBackgroundColor:",msg(msg(classOf("NSColor"),"textBackgroundColor"),"CGColor"));
        [dynControl,root,image,side,ns,title] if (!dynControl(root,image,40+side,ns(title))) { [] return 0; }
        [side] side = side+1;
    }
    [dynCaption,root] var name = dynCaption(root,44,512,528,268,0,"");
    [msg1,name] msg1(name,"setAlignment:",2);
    [msg1,msg,name] msg1(msg(name,"cell"),"setLineBreakMode:",4);
    [msg1,name,layerName,layerActive] msg1(name,"setStringValue:",layerName(layerActive()));
    [msg1,name,msg] msg1(name,"setToolTip:",msg(name,"stringValue"));
    [] return 1;
}

unverified proc matteInspectorBuild(root,kind) uses [mattePair,tr,dynCaption,msg,msgV,classOf,vec,msg1,ns,uiBlendFull,dynControl,fxName,matteButton,dynButton] {
    [mattePair,root] if (!mattePair(root)) { [] return 0; }
    [kind] var transform = kind==2;
    [transform,tr] var captionText = transform ? tr("取樣方式","Resampling") : tr("混合模式","Blend mode");
    [transform] var x = transform ? 20 : 410;
    [dynCaption,root,x,captionText] dynCaption(root,45,x,261,124,0,captionText);
    [msg,msgV,classOf,vec,x] var mode = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(x+122,255,252,32)),"autorelease");
    [] var i = 0;
    [i,transform] while (i<(transform ? 2 : 12)) {
        [msg1,mode,ns,transform,i,tr,uiBlendFull] msg1(mode,"addItemWithTitle:",ns(transform ? (i ? tr("雙線性","Bilinear") : tr("最鄰近","Nearest neighbor")) : uiBlendFull(i)));
        [i] i = i+1;
    }
    [dynControl,root,mode,ns,captionText] if (!dynControl(root,mode,2,ns(captionText))) { [] return 0; }
    [transform] if (transform) {
        [dynCaption,root,tr] dynCaption(root,46,410,261,370,0,tr("兩軸透視的絕對值合計不可超過 80%。","Combined X and Y perspective cannot exceed 80%."));
    } else {
        [dynCaption,root,tr] dynCaption(root,46,20,261,114,0,tr("濾鏡","Filter"));
        [msg,msgV,classOf,vec] var chooser = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(142,255,252,32)),"autorelease");
        [] i = 1;
        [i] while (i<=8) {
            [msg1,chooser,ns,fxName,i] msg1(chooser,"addItemWithTitle:",ns(fxName(i)));
            [i] i = i+1;
        }
        [dynControl,root,chooser,ns,tr] if (!dynControl(root,chooser,1,ns(tr("濾鏡","Filter")))) { [] return 0; }
        [dynCaption,root,tr] dynCaption(root,47,20,161,370,0,tr("白色套用完整效果，黑色保留原圖。","White applies the effect. Black keeps the original."));
        [dynCaption,root,tr] dynCaption(root,48,20,132,370,0,tr("可在管理視窗選「編輯灰階」修改作用範圍。","Use Paint Grayscale to refine the affected area."));
        [matteButton,root] if (!matteButton(root,4,530,197,256,"") || !matteButton(root,5,530,154,256,"")) { [] return 0; }
        [dynCaption,root,tr] dynCaption(root,49,410,201,120,0,tr("暗部色彩","Shadows"));
        [dynCaption,root,tr] dynCaption(root,50,410,158,120,0,tr("亮部色彩","Highlights"));
        [dynCaption,root] dynCaption(root,51,410,201,370,0,"");
        [dynCaption,root] dynCaption(root,52,410,173,370,0,"");
    }
    [] i = 0;
    [i,transform] while (i<(transform ? 8 : 4)) {
        [transform,i] x = (transform ? i<4 : !i) ? 20 : 410;
        [transform,i] var y = 203-(transform ? i%4 : i ? i-1 : 0)*40;
        [dynCaption,root,i,x,y] dynCaption(root,60+i,x,y,121,0,"");
        [msg,msgV,classOf,vec,x,y] var slider = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(x+124,y-3,170,26)),"autorelease");
        [msgV,slider,vec] msgV(slider,"setAltIncrementValue:",0,0,0,0,vec(1,0,0,0));
        [msg1,slider] msg1(slider,"setContinuous:",0);
        [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(""));
        [msg1,field] msg1(field,"setAlignment:",2);
        [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),"monospacedDigitSystemFontOfSize:weight:",0,0,0,0,vec(13,0,0,0)));
        [msgV,field,vec,x,y] msgV(field,"setFrame:",0,0,0,0,vec(x+300,y-1,70,25));
        [dynControl,root,slider,i,field] if (!dynControl(root,slider,-20-i,0) || !dynControl(root,field,-30-i,0)) { [] return 0; }
        [i] i = i+1;
    }
    [dynCaption,root] dynCaption(root,29,20,49,760,0,"");
    [dynButton,root,tr] return dynButton(root,3,14,154,tr("還原預設值","Reset Defaults")) &&
        dynButton(root,6,548,112,tr("取消","Cancel")) &&
        dynButton(root,7,664,122,tr("套用","Apply"));
}
unverified proc matteFilterHint(filter) uses [tr] {
    [filter,tr] return filter==2 ? tr("將每個色頻轉為互補值。","Invert each color channel.") :
        filter==3 ? tr("依照亮度移除色彩。","Convert luminance to shades of gray.") :
        tr("保留明暗層次，增添暖棕色調。","Give the layer a warm, brown tint.");
}
unverified proc matteFilterExtras(root,spec,filter) uses [msg1,load64,ns,colorHex,tr,msgV,classOf,rgba,matteFilterHint] {
    [filter] var duo = filter==8;
    [msg1,root,filter] msg1(msg1(root,"viewWithTag:",1),"selectItemAtIndex:",filter-1);
    [] var i = 0;
    [i] while (i<2) {
        [msg1,root,i] var button = msg1(root,"viewWithTag:",4+i);
        [msg1,button,duo] msg1(button,"setHidden:",!duo);
        [msg1,root,i,duo] msg1(msg1(root,"viewWithTag:",49+i),"setHidden:",!duo);
        [duo] if (duo) {
            [load64,spec,i] var rgb = load64(spec+16+i*8);
            [ns,colorHex,rgb] var text = ns(colorHex(rgb));
            [msg1,button,text] msg1(button,"setTitle:",text);
            [msg1,button,ns,i,tr,text] msg1(button,"setAccessibilityLabel:",msg1(ns(i ? tr("亮部 ","Highlights ") : tr("暗部 ","Shadows ")),"stringByAppendingString:",text));
            [msg1,button,msgV,classOf,rgba,rgb] msg1(button,"setBezelColor:",msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb)));
        }
        [i] i = i+1;
    }
    [filter] var show = filter>=2 && filter<=4;
    [msg1,root,show] msg1(msg1(root,"viewWithTag:",51),"setHidden:",!show);
    [msg1,root,show] msg1(msg1(root,"viewWithTag:",52),"setHidden:",!show);
    [show] if (show) {
        [msg1,root,ns,matteFilterHint,filter] msg1(msg1(root,"viewWithTag:",51),"setStringValue:",ns(matteFilterHint(filter)));
        [msg1,root,ns,tr] msg1(msg1(root,"viewWithTag:",52),"setStringValue:",ns(tr("可調整強度和混合模式。","Adjust the strength and blend mode to taste.")));
    }
    [] return 1;
}
unverified proc matteInspectorRefresh(root) uses [matteDraftSpec,load64,matteFilterExtras,msg1,matteParamAddr,ns,matteParamLabel,matteParamBound,capture,put,tr,num,finish,docHeight,docWidth,msgV,vec,matteProof,matteDraft,matteEnabled,matteNotice,selection] {
    [matteDraftSpec] var spec = matteDraftSpec();
    [load64,spec] var kind = load64(spec);
    [load64,spec] var filter = load64(spec+8);
    [kind] if (kind==1) { [matteFilterExtras,root,spec,filter] matteFilterExtras(root,spec,filter); }
    [msg1,root,load64,spec] msg1(msg1(root,"viewWithTag:",2),"selectItemAtIndex:",load64(spec+72));
    [] var i = 0;
    [i,kind] while (i<(kind==2 ? 8 : 4)) {
        [msg1,root,i] var field = msg1(root,"viewWithTag:",-30-i);
        [msg1,root,i] var slider = msg1(root,"viewWithTag:",-20-i);
        [msg1,root,i] var caption = msg1(root,"viewWithTag:",60+i);
        [matteParamAddr,spec,i] var addr = matteParamAddr(spec,i);
        [msg1,field,addr] msg1(field,"setHidden:",!addr);
        [msg1,slider,addr] msg1(slider,"setHidden:",!addr);
        [msg1,caption,addr] msg1(caption,"setHidden:",!addr);
        [addr] if (addr) {
            [ns,matteParamLabel,kind,filter,i] var captionText = ns(matteParamLabel(kind,filter,i));
            [load64,addr] var value = load64(addr);
            [matteParamBound,kind,filter,i] var lo = matteParamBound(kind,filter,i,0);
            [matteParamBound,kind,filter,i] var hi = matteParamBound(kind,filter,i,1);
            [capture] capture();
            [put,tr] put(tr("整數範圍 ","Integer range  "));
            [num,lo] num(lo);
            [put,tr] put(tr(" 至 "," to "));
            [num,hi] num(hi);
            [msg1,field,ns,finish] msg1(field,"setToolTip:",ns(finish()));
            [kind,i] if (kind==2 && i<2) {
                [i,docHeight,docWidth] hi = i ? docHeight() : docWidth();
                [value,hi] if (value>hi || value< -hi) { [value] hi = value<0 ? -value : value; }
                [hi] lo = -hi;
            }
            [msg1,caption,captionText] msg1(caption,"setStringValue:",captionText);
            [msg1,field,captionText] msg1(field,"setAccessibilityLabel:",captionText);
            [msg1,slider,captionText] msg1(slider,"setAccessibilityLabel:",captionText);
            [msgV,slider,vec,lo] msgV(slider,"setMinValue:",0,0,0,0,vec(lo,0,0,0));
            [msgV,slider,vec,hi] msgV(slider,"setMaxValue:",0,0,0,0,vec(hi,0,0,0));
            [msg1,slider,value] msg1(slider,"setIntegerValue:",value);
            [msg1,field,value] msg1(field,"setIntegerValue:",value);
        }
        [i] i = i+1;
    }
    [matteProof,root] if (!matteProof(root,1)) { [] return 0; }
    [matteDraft,matteEnabled] var disabled = !matteDraft[3] && !matteEnabled(matteDraft[1],matteDraft[2]);
    [matteNotice,root,disabled,tr,kind,matteDraft,selection] matteNotice(root,disabled ? tr("這張遮罩仍會停用。右側僅預覽單獨啟用此效果的結果。","This mask will stay disabled. The right preview shows it enabled on this layer.") :
        kind==2 ? tr("變形作用於整張繪圖層，忽略目前選區。輸入整數後按 Return 更新預覽。","Transforms ignore the selection. Enter whole numbers and press Return to preview.") :
        matteDraft[3] && selection[0] ? tr("目前選區會成為濾鏡的灰階遮罩。","The current selection becomes the filter’s grayscale mask.") :
        tr("預覽只顯示目前圖層。輸入整數後按 Return 更新預覽。","Only this layer is shown. Enter whole numbers and press Return to preview."),0);
    [] return 1;
}

unverified proc matteInspectorWindow(p,i,create) uses [matteDraftBegin,msgV,msg,classOf,vec,matteDraftClose,msg1,ns,load64,matteDraftSpec,tr,matteInspectorBuild,matteProof,matteInspectorRefresh] {
    [matteDraftBegin,p,i,create] if (!matteDraftBegin(p,i,create)) { [] return 0; }
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),"initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,800,566));
    [window] if (!window) { [matteDraftClose] return matteDraftClose(); }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [load64,matteDraftSpec] var kind = load64(matteDraftSpec());
    [msg1,window,ns,kind,create,tr] msg1(window,"setTitle:",ns(kind==1 ?
        (create ? tr("新增濾鏡遮罩","Add Filter Mask") : tr("調整濾鏡遮罩","Edit Filter Mask")) :
        (create ? tr("新增變形遮罩","Add Transform Mask") : tr("調整變形遮罩","Edit Transform Mask"))));
    [msg,window] var root = msg(window,"contentView");
    [matteInspectorBuild,root,kind,matteProof,matteInspectorRefresh] if (!matteInspectorBuild(root,kind) || !matteProof(root,0) || !matteInspectorRefresh(root)) {
        [msg,window] msg(window,"close");
        [matteDraftClose] return matteDraftClose();
    }
    [msg1,window,root,kind] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",kind==1 ? 1 : 2));
    [window] return window;
}

unverified proc matteReadParams(root,code,spec) uses [load64,store64,msg,msg1,matteParamAddr,matteParseNumber,matteParamBound,capture,put,matteParamLabel,tr,num,matteNotice,finish,matteEffectValid] {
    [load64,spec] var kind = load64(spec);
    [load64,spec] var filter = load64(spec+8);
    [store64,spec,msg,msg1,root] store64(spec+72,msg(msg1(root,"viewWithTag:",2),"indexOfSelectedItem"));
    [] var i = 0;
    [i,kind] while (i<(kind==2 ? 8 : 4)) {
        [matteParamAddr,spec,i] var ptr = matteParamAddr(spec,i);
        [ptr] if (ptr) {
            [msg1,root,i] var field = msg1(root,"viewWithTag:",-30-i);
            [code,i,msg,msg1,root,matteParseNumber,field] var value = code== -20-i ? msg(msg1(root,"viewWithTag:",code),"integerValue") : matteParseNumber(field);
            [matteParamBound,kind,filter,i] var lo = matteParamBound(kind,filter,i,0);
            [matteParamBound,kind,filter,i] var hi = matteParamBound(kind,filter,i,1);
            [value,lo,hi] if (value<lo || value>hi) {
                [capture] capture();
                [put,matteParamLabel,kind,filter,i] put(matteParamLabel(kind,filter,i));
                [put,tr] put(tr(" 請輸入整數，範圍 "," requires an integer from "));
                [num,lo] num(lo);
                [put,tr] put(tr(" 至 "," to "));
                [num,hi] num(hi);
                [matteNotice,root,finish] matteNotice(root,finish(),1);
                [msg1,field] msg1(field,"selectText:",0);
                [] return 0;
            }
            [store64,ptr,value] store64(ptr,value);
        }
        [i] i = i+1;
    }
    [matteEffectValid,spec] if (!matteEffectValid(spec)) {
        [matteNotice,root,tr] return matteNotice(root,tr("水平及垂直透視的絕對值合計必須在 80% 以內。","The absolute values of both perspective settings must total 80% or less."),1);
    }
    [] return 1;
}
unverified proc matteDraftApply(root,spec) uses [matteDraft,tr,fxName,load64,msg1,ns,uiValue,matteCount,matteEffectCommit,matteNotice] {
    [matteDraft] var p = matteDraft[1];
    [matteDraft] var i = matteDraft[2];
    [matteDraft] var create = matteDraft[3];
    [] var name = 0;
    [create] if (create) {
        [create,tr,fxName,load64,spec] var captionText = create==2 ? tr("變形","Transform") : fxName(load64(spec+8));
        [msg1,ns,captionText] var prefix = msg1(ns(captionText),"stringByAppendingString:",ns(" "));
        [msg1,prefix,ns,uiValue,matteCount,p] name = msg1(prefix,"stringByAppendingString:",ns(uiValue(matteCount(p)+1,"")));
    }
    [matteEffectCommit,p,i,spec,name,create] if (!matteEffectCommit(p,i,spec,name,create!=0)) {
        [matteNotice,root,tr] return matteNotice(root,tr("無法套用效果，請檢查遮罩數量、設定與可用記憶體。","Could not apply the effect. Check mask limits, settings and available memory."),1);
    }
    [] return 1;
}

// Return 0 to cancel, 1 to keep editing, or 2 after a successful Apply.
// Check all visible text fields, including a value not yet submitted
// with Return. Invalid edits never replace the last good preview.
unverified proc matteInspectorRespond(root,code) uses [matteDraftIsCurrent,matteDraftSpec,load64,matteDraftSet,msg,msg1,matteParseNumber,matteNotice,tr,store64,memAlloc,copyMem,matteReadParams,memFree,matteDraftApply,askColor,matteInspectorRefresh] {
    [code] if ((code<1 || code>7 || code==6) && (code> -20 || code< -37 || code== -28 || code== -29)) { [] return 0; }
    [matteDraftIsCurrent] if (!matteDraftIsCurrent()) { [] return 0; }
    [matteDraftSpec] var spec = matteDraftSpec();
    [load64,spec] var kind = load64(spec);
    [load64,spec] var filter = load64(spec+8);
    [code] if (code==3) {
        [matteDraftSet,spec,kind,filter] matteDraftSet(spec,kind,filter);
    } else {
        [code,kind] if (code==1 && kind==1) {
            [msg,msg1,root] var selected = msg(msg1(root,"viewWithTag:",1),"indexOfSelectedItem")+1;
            [selected] if (selected<1 || selected>8) { [] return 0; }
            [selected,filter] if (selected!=filter) {
                [load64,spec] var mode = load64(spec+72);
                [matteParseNumber,msg1,root] var strength = matteParseNumber(msg1(root,"viewWithTag:",-30));
                [strength] if (strength<0 || strength>100) {
                    [msg1,root,filter] msg1(msg1(root,"viewWithTag:",1),"selectItemAtIndex:",filter-1);
                    [matteNotice,root,tr] matteNotice(root,tr("強度必須是 0 至 100 之間的整數。","Enter a whole number from 0 to 100 for strength."),1);
                    [] return 1;
                }
                [matteDraftSet,spec,selected] matteDraftSet(spec,1,selected);
                [store64,spec,mode] store64(spec+72,mode);
                [store64,spec,strength] store64(spec+80,strength);
            }
        } else {
            [memAlloc] var trial = memAlloc(96);
            [trial] if (!trial) { [] return 0; }
            [copyMem,trial,spec] copyMem(trial,spec,96);
            [matteReadParams,root,code,trial] var ok = matteReadParams(root,code,trial);
            [ok] if (ok) { [copyMem,spec,trial] copyMem(spec,trial,96); }
            [memFree,trial] memFree(trial);
            [ok] if (!ok) { [] return 1; }
        }
    }
    [code] if (code==7) { [matteDraftApply,root,spec] return matteDraftApply(root,spec) ? 2 : 1; }
    [code,kind,filter] if ((code==4 || code==5) && kind==1 && filter==8) {
        [spec,code] var ptr = spec+16+(code-4)*8;
        [askColor,code,tr,load64,ptr] var color = askColor(code==4 ? tr("暗部色彩","Shadow color") : tr("亮部色彩","Highlight color"),load64(ptr));
        [color] if (color>=0) { [store64,ptr,color] store64(ptr,color); }
    }
    [matteInspectorRefresh,root] return matteInspectorRefresh(root);
}
unverified proc matteInspector(parent,p,i,create) uses [matteFits,docWidth,docHeight,matteNotice,tr,matteInspectorWindow,msg,classOf,msg1,host,matteInspectorRespond,matteDraftClose,matteRefresh] {
    [create,matteFits,docWidth,docHeight] if (create && !matteFits(docWidth(),docHeight(),1)) {
        [matteNotice,parent,tr] return matteNotice(parent,tr("遮罩資料將超過 640 MiB，請先減少遮罩或縮小畫布。","Masks would exceed 640 MiB. Remove a mask or reduce the canvas size."),1);
    }
    [matteInspectorWindow,p,i,create] var window = matteInspectorWindow(p,i,create);
    [window] if (!window) {
        [matteNotice,parent,tr] return matteNotice(parent,tr("無法建立效果預覽，請檢查圖層和可用記憶體。","Could not preview this effect. Check the layer and available memory."),1);
    }
    [msg,window] var root = msg(window,"contentView");
    [msg,window] msg(window,"center");
    [] var reply = 1;
    [reply] while (reply==1) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
        [matteInspectorRespond,root,code] reply = matteInspectorRespond(root,code);
        [msg,pool] msg(pool,"drain");
    }
    [msg,window] msg(window,"close");
    [matteDraftClose] matteDraftClose();
    [msg1,msg,parent] msg1(msg(parent,"window"),"makeKeyAndOrderFront:",0);
    [reply] if (reply==2) { [matteRefresh,parent] matteRefresh(parent,1); }
    [] return 1;
}
