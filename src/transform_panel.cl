// Reject junk after a number and missing values. The sentinel 10000 is
// outside all three user ranges.
unverified proc transformNumber(field,low,high) uses [msg,msg1] {
    [msg,field] var s = msg(field,"stringValue");
    [msg,s] var n = msg(s,"length");
    [n] if (!n || n>5) { [] return 10000; }
    [msg1,s] var neg = msg1(s,"characterAtIndex:",0)==45;
    [neg] var i = neg;
    [i,n] if (i>=n) { [] return 10000; }
    [] var value = 0;
    [i,n] while (i<n) {
        [msg1,s,i] var c = msg1(s,"characterAtIndex:",i);
        [c] if (c<48 || c>57) { [] return 10000; }
        [value,c] value = value*10+c-48;
        [i] i = i+1;
    }
    [neg] if (neg) { [value] value = -value; }
    [value,low,high] return value<low || value>high ? 10000 : value;
}

unverified proc transformField(container,y,title,initial) uses [msg1,classOf,ns,msgV,vec] {
    [msg1,classOf,ns,title] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(title));
    [msgV,caption,vec,y] msgV(caption,"setFrame:",0,0,0,0,vec(0,y,220,24));
    [msg1,container,caption] msg1(container,"addSubview:",caption);
    [msg1,classOf,ns,initial] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(initial));
    [msgV,field,vec,y] msgV(field,"setFrame:",0,0,0,0,vec(223,y,89,25));
    [msg1,container,field] msg1(container,"addSubview:",field);
    [field] return field;
}

unverified proc transformPanel() uses [tr,paintUp,state,classOf,msg,msg1,msg3,msgV,ns,vec,transformField,transformNumber,affineLayer] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("縮放與旋轉","Scale and Rotate")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("以選取範圍或畫布中心為基準。超出範圍的部分會裁切。請先解除 Alpha 鎖定。","Scale and rotate around the center of the selection or canvas. Pixels outside the bounds will be clipped. Unlock alpha before applying.")));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,142)),"autorelease");
    [tr,transformField,view] var width = transformField(view,108,tr("寬度 %（1–1000）","Width % (1–1000)"),"100");
    [tr,transformField,view] var height = transformField(view,75,tr("高度 %（1–1000）","Height % (1–1000)"),"100");
    [tr,transformField,view] var angle = transformField(view,42,tr("順時針角度（−360 至 360）","Clockwise angle (−360° to 360°)"),"0");
    [tr,msg3,classOf,ns] var linear = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns(tr("雙線性插值（關閉可保留像素邊緣）","Bilinear sampling (off for pixel art)")),0,0);
    [msgV,linear,vec] msgV(linear,"setFrame:",0,0,0,0,vec(0,5,318,26));
    [msg1,linear] msg1(linear,"setState:",1);
    [msg1,view,linear] msg1(view,"addSubview:",linear);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,width] var sx = transformNumber(width,1,1000);
        [transformNumber,height] var sy = transformNumber(height,1,1000);
        [transformNumber,angle] var degrees = transformNumber(angle,-360,360);
        [sx,sy,degrees] if (sx<=1000 && sy<=1000 && degrees<=360) {
            [affineLayer,sx,sy,degrees,msg,linear] return affineLayer(sx,sy,degrees,msg(linear,"state")==1);
        }
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入範圍內的整數。","Enter whole numbers within the indicated ranges.")));
    }
    [] return 0;
}

// The previous extent is valid until a whole new document is installed.
// A failure leaves both the old pixel layout and its history usable.
unverified proc newCanvas(w,h) uses [paintUp,setExtent,fileOperation,restoreExtent] {
    [paintUp] paintUp();
    [setExtent,w,h] var old = setExtent(w,h);
    [old] if (!old) { [] return -1; }
    [fileOperation] var ok = fileOperation(9);
    [ok] if (ok!=1) { [restoreExtent,old] restoreExtent(old); }
    [ok] return ok;
}
unverified proc createCanvas(w,h,transparent) uses [newCanvas,setPaperTransparent] {
    [newCanvas,w,h] var result = newCanvas(w,h);
    [result,transparent] if (result==1 && transparent) { [setPaperTransparent] setPaperTransparent(1); }
    [result] return result;
}

unverified proc newCanvasPanel() uses [tr,msg,msg1,msg3,msgV,vec,classOf,ns,transformField,transformNumber,createCanvas,validExtent,uiValue,docWidth,docHeight,transparentPaper] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("新增畫布","New Canvas")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("sRGB、每色頻 8 位元。每邊 1 至 4096 像素，總計最多 4,194,304 像素。","8-bit sRGB. Each side can be 1 to 4096 pixels, up to 4,194,304 pixels in total.")));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,113)),"autorelease");
    [tr,transformField,view,uiValue,docWidth] var width = transformField(view,79,tr("寬度（像素）","Width (px)"),uiValue(docWidth(),""));
    [tr,transformField,view,uiValue,docHeight] var height = transformField(view,44,tr("高度（像素）","Height (px)"),uiValue(docHeight(),""));
    [tr,msg3,classOf,ns] var clear = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns(tr("透明背景","Transparent background")),0,0);
    [msgV,clear,vec] msgV(clear,"setFrame:",0,0,0,0,vec(0,5,310,26));
    [msg1,clear,transparentPaper] msg1(clear,"setState:",transparentPaper());
    [msg1,view,clear] msg1(view,"addSubview:",clear);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("建立畫布","Create Canvas")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,width] var w = transformNumber(width,1,4096);
        [transformNumber,height] var h = transformNumber(height,1,4096);
        [validExtent,w,h] if (validExtent(w,h)) { [createCanvas,w,h,msg,clear] return createCanvas(w,h,msg(clear,"state")==1); }
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入 1 到 4096 的整數，寬乘高不可超過 4,194,304。","Enter whole numbers from 1 to 4096. Width times height cannot exceed 4,194,304.")));
    }
    [] return 0;
}
