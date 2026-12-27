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

unverified proc transformPanel() uses [tr,finishStroke,state,classOf,msg,msg1,msg3,msgV,ns,vec,transformField,transformNumber,affineLayer] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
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
unverified proc newCanvas(w,h) uses [finishStroke,setExtent,fileOperation,restoreExtent] {
    [finishStroke] if (!finishStroke()) { [] return -1; }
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

// Canvas presets and custom dimensions share the same density validation.
unverified proc createPrintCanvas(w,h,clear,ppi) uses [validResolution,createCanvas,setResolution] {
    [validResolution,ppi,clear] if (!validResolution(ppi) || clear<0 || clear>1) { [] return -1; }
    [createCanvas,w,h,clear] var result = createCanvas(w,h,clear);
    [result] if (result==1) { [setResolution,ppi] setResolution(ppi,ppi); }
    [result] return result;
}

unverified proc createA4(landscape,clear) uses [createPrintCanvas] {
    [landscape] if (landscape<0 || landscape>1) { [] return -1; }
    [createPrintCanvas,landscape,clear] return createPrintCanvas(landscape ? 3508 : 2480,
        landscape ? 2480 : 3508,clear,300000);
}

// Presets own both dimensions and density. All choices honor the
// transparent background checkbox, including 8K UHD at the default 72 ppi.
unverified proc createCanvasPreset(choice,clear) uses [createA4,createPrintCanvas] {
    [choice] if (choice==1 || choice==2) { [createA4,choice,clear] return createA4(choice-1,clear); }
    [choice] if (choice==3 || choice==4) {
        [createPrintCanvas,choice,clear] return createPrintCanvas(choice==3 ? 3508 : 4961,choice==3 ? 4961 : 3508,clear,300000);
    }
    [choice] if (choice==5) { [createPrintCanvas,clear] return createPrintCanvas(7680,4320,clear,72000); }
    [] return -1;
}

unverified proc newCanvasPanel() uses [tr,msg,msg1,msg3,msgV,vec,classOf,ns,transformField,transformNumber,createPrintCanvas,createCanvasPreset,maxCanvasSide,maxPlaneBytes,validExtent,uiValue,docWidth,docHeight,docXRes,resolutionText,parseResolution,transparentPaper,capture,put,num,finish] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [alert] if (!alert) { [] return -1; }
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("新增畫布","New Canvas")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr(
        "選擇預設尺寸，或選「自訂」並輸入寬、高與解析度。每邊最多 7680 像素，總計最多 33,177,600 像素。",
        "Choose a preset or select Custom to use the fields below. Each side can be up to 7680 pixels, with a total of up to 33,177,600 pixels.")));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,186)),"autorelease");
    [view] if (!view) { [] return -1; }
    [tr,msg1,classOf,ns] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("尺寸","Preset")));
    [msg,msgV,classOf,vec] var preset = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),
        "initWithFrame:pullsDown:",0,0,0,0,vec(54,149,262,28)),"autorelease");
    [caption,preset] if (!caption || !preset) { [] return -1; }
    [msgV,caption,vec] msgV(caption,"setFrame:",0,0,0,0,vec(0,152,54,21));
    [msg1,preset,ns,tr] msg1(preset,"setAccessibilityLabel:",ns(tr("預設尺寸","Canvas preset")));
    [msg1,preset,ns,tr] msg1(preset,"addItemWithTitle:",ns(tr("自訂","Custom")));
    [msg1,preset,ns,tr] msg1(preset,"addItemWithTitle:",ns(tr("A4 直式 · 2480 × 3508 · 300 ppi","A4 Portrait · 2480 × 3508 · 300 ppi")));
    [msg1,preset,ns,tr] msg1(preset,"addItemWithTitle:",ns(tr("A4 橫式 · 3508 × 2480 · 300 ppi","A4 Landscape · 3508 × 2480 · 300 ppi")));
    [msg1,preset,ns,tr] msg1(preset,"addItemWithTitle:",ns(tr("A3 直式 · 3508 × 4961 · 300 ppi","A3 Portrait · 3508 × 4961 · 300 ppi")));
    [msg1,preset,ns,tr] msg1(preset,"addItemWithTitle:",ns(tr("A3 橫式 · 4961 × 3508 · 300 ppi","A3 Landscape · 4961 × 3508 · 300 ppi")));
    [msg1,preset,ns] msg1(preset,"addItemWithTitle:",ns("8K UHD · 7680 × 4320 · 72 ppi"));
    [msg1,preset] msg1(preset,"selectItemAtIndex:",0);
    [msg1,view,caption] msg1(view,"addSubview:",caption);
    [msg1,view,preset] msg1(view,"addSubview:",preset);
    [tr,transformField,view,uiValue,docWidth] var width = transformField(view,114,tr("自訂寬度（像素）","Custom width (px)"),uiValue(docWidth(),""));
    [tr,transformField,view,uiValue,docHeight] var height = transformField(view,79,tr("自訂高度（像素）","Custom height (px)"),uiValue(docHeight(),""));
    [tr,transformField,view,resolutionText,docXRes] var density = transformField(view,44,tr("自訂解析度（ppi）","Custom resolution (ppi)"),resolutionText(docXRes()));
    [tr,msg3,classOf,ns] var clear = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns(tr("透明背景","Transparent background")),0,0);
    [width,height,density,clear] if (!width || !height || !density || !clear) { [] return -1; }
    [tr,msg1,width,ns] msg1(width,"setAccessibilityLabel:",ns(tr("自訂寬度（像素）","Custom width (px)")));
    [tr,msg1,height,ns] msg1(height,"setAccessibilityLabel:",ns(tr("自訂高度（像素）","Custom height (px)")));
    [tr,msg1,density,ns] msg1(density,"setAccessibilityLabel:",ns(tr("自訂解析度（ppi）","Custom resolution (ppi)")));
    [msgV,clear,vec] msgV(clear,"setFrame:",0,0,0,0,vec(0,5,310,26));
    [msg1,clear,transparentPaper] msg1(clear,"setState:",transparentPaper());
    [msg1,view,clear] msg1(view,"addSubview:",clear);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("建立畫布","Create Canvas")));
    [tr,msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] var answer = msg(alert,"runModal");
    [answer] while (answer==1000) {
        [msg,clear] var transparent = msg(clear,"state")==1;
        [msg,preset] var choice = msg(preset,"indexOfSelectedItem");
        [choice,transformNumber,width,maxCanvasSide] var w = choice ? 0 : transformNumber(width,1,maxCanvasSide());
        [choice,transformNumber,height,maxCanvasSide] var h = choice ? 0 : transformNumber(height,1,maxCanvasSide());
        [choice,parseResolution,msg,density] var ppi = choice ? 0 : parseResolution(msg(density,"stringValue"));
        [choice,w,h,ppi,validExtent] if (choice || (validExtent(w,h) && ppi)) {
            [choice,transparent,createCanvasPreset,createPrintCanvas,w,h,ppi] var result = choice ?
                createCanvasPreset(choice,transparent) : createPrintCanvas(w,h,transparent,ppi);
            [result] if (result>=0) { [result] return result; }
            [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr(
                "無法建立畫布。請嘗試較小的尺寸，或釋放記憶體後再試。",
                "Couldn’t create the canvas. Try a smaller size or free up memory and try again.")));
        } else { [w,h,maxCanvasSide] if (w>maxCanvasSide() || h>maxCanvasSide()) {
            [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr(
                "寬度和高度都須為 1 到 7680 之間的整數。",
                "Enter a whole number from 1 to 7680 for each dimension.")));
            [msg1,msg,alert,w,maxCanvasSide,width,height] msg1(msg(alert,"window"),"makeFirstResponder:",w>maxCanvasSide() ? width : height);
        } else { [w,h,validExtent] if (!validExtent(w,h)) {
            [capture] capture();
            [tr,put] put(tr("總像素超過 33,177,600。若寬度為 ","This exceeds 33,177,600 pixels. At a width of "));
            [num,w] num(w);
            [tr,put] put(tr(" 像素，高度最多為 "," pixels, the maximum height is "));
            [num,maxPlaneBytes,w] num(maxPlaneBytes()/4/w);
            [tr,put] put(tr(" 像素。"," pixels."));
            [msg1,alert,ns,finish] msg1(alert,"setInformativeText:",ns(finish()));
            [msg1,msg,alert,height] msg1(msg(alert,"window"),"makeFirstResponder:",height);
        } else {
            [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr(
                "請輸入 1 到 1000000 ppi 的數值，例如 300 或 118.11。解析度保留至小數第三位。",
                "Enter 1 to 1000000 ppi, such as 300 or 118.11. Resolution is rounded to three decimal places.")));
            [msg1,msg,alert,density] msg1(msg(alert,"window"),"makeFirstResponder:",density);
        } } }
        [msg,alert] answer = msg(alert,"runModal");
    }
    [] return 0;
}
