// Masks & Selections is a modal editor over the current document.
// Owners are physical layer slots, negated ancestor IDs, or -1000000.
// The picker stores IDs separately from names so identically named
// ancestors and Unicode titles can be selected without parsing labels.
unverified proc matteOwner(root) uses [msg,msg1] {
    [msg,msg1,root] return msg(msg(msg1(root,"viewWithTag:",1),"selectedItem"),"tag");
}
unverified proc matteTargets(root,initial) uses [msg1,msg,layerActive,layerSlot,folderOf,layerCapacity,ns,tr,layerName,classOf,folderName,folderParent] {
    [msg1,root] var picker = msg1(root,"viewWithTag:",1);
    [msg,picker] msg(picker,"removeAllItems");
    [layerActive] var layer = layerActive();
    [layerSlot,layer] var owner = layerSlot(layer);
    [folderOf,layer] var group = folderOf(layer);
    [] var depth = 0;
    [depth,layerCapacity] while (depth<=layerCapacity()+1) {
        [ns,tr] var title = ns(tr("文件  ·  命名選區","Document  ·  Saved selections"));
        [owner] if (owner>=0) {
            [msg1,ns,tr,layerName,layer] title = msg1(ns(tr("目前圖層  ·  ","Current layer  ·  ")),"stringByAppendingString:",layerName(layer));
        } else {
            [owner] if (owner!= -1000000) {
                [msg,msg1,classOf,depth] var ordinal = msg(msg1(classOf("NSNumber"),"numberWithInteger:",depth),"stringValue");
                [msg1,ns,tr,ordinal] var prefix = msg1(ns(tr("上層群組 ","Parent group ")),"stringByAppendingString:",ordinal);
                [msg1,prefix,ns] prefix = msg1(prefix,"stringByAppendingString:",ns("  ·  "));
                [folderName,owner] var name = folderName(-owner);
                [name,msg1,prefix] title = name ? msg1(prefix,"stringByAppendingString:",name) : prefix;
            }
        }
        [msg1,picker,title] msg1(picker,"addItemWithTitle:",title);
        [msg1,msg,picker,owner] msg1(msg(picker,"lastItem"),"setTag:",owner);
        [initial,owner] if (initial==owner) { [msg1,picker,depth] msg1(picker,"selectItemAtIndex:",depth); }
        [owner] if (owner== -1000000) { [] return 1; }
        [group] owner = group ? -group : -1000000;
        [group] if (group) { [folderParent,group] group = folderParent(group); }
        [depth] depth = depth+1;
    }
    [] return 0;
}

// Sample at four stratified positions per image pixel. Cost depends on
// the preview dimensions, never the document area. Snapshot owns its copy.
unverified proc matteThumb(owner,i,width,height) uses [mattePixels,docWidth,docHeight,memAlloc,load32,store32,snapshot,memFree,msgV,msg,classOf,vec,releaseImage,matteEffectKind,matteTint,matteList,fxPaper,matteTintBase] {
    [mattePixels,owner,i] var map = mattePixels(owner,i);
    [matteEffectKind,owner,i,matteTint,matteList] var tint = matteEffectKind(owner,i)==3 ? matteTint(matteList(owner)) : 0;
    [docWidth] var cols = docWidth();
    [docHeight] var rows = docHeight();
    [map,cols,rows,width,height] if (!map || cols<1 || rows<1 || width<1 || height<1 || width>640 || height>400) { [] return 0; }
    [width] var w = width;
    [height] var h = height;
    [cols,h,rows,w] if (cols*h>rows*w) { [w,rows,cols] h = (w*rows+cols/2)/cols; }
    else { [h,cols,rows] w = (h*cols+rows/2)/rows; }
    [w] if (!w) { [] w = 1; }
    [h] if (!h) { [] h = 1; }
    [memAlloc,w,h] var pixels = memAlloc(w*h*4);
    [pixels] if (!pixels) { [] return 0; }
    [] var y = 0;
    [y,h] while (y<h) {
        [y,rows,h,cols] var a = (4*y+1)*rows/(4*h)*cols;
        [y,rows,h,cols] var b = (4*y+3)*rows/(4*h)*cols;
        [] var x = 0;
        [x,w] while (x<w) {
            [x,cols,w] var u = (4*x+1)*cols/(4*w);
            [x,cols,w] var v = (4*x+3)*cols/(4*w);
            [tint] if (tint) {
                [store32,pixels,y,w,x,fxPaper,load32,matteTintBase,tint,a,u] store32(pixels,4*(y*w+x),fxPaper(load32(matteTintBase(tint),4*(a+u)),x,y));
            } else {
                [load32,map,a,u,b,v] var sum = load32(map,a+u)%256+load32(map,b+u)%256+load32(map,a+v)%256+load32(map,b+v)%256;
                [store32,pixels,y,w,x,sum] store32(pixels,4*(y*w+x),4278190080+(sum+2)/4*65793);
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [snapshot,pixels,w,h] var ref = snapshot(pixels,w,h);
    [memFree,pixels] memFree(pixels);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec,w,h] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(w,h,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}

unverified proc matteButton(root,code,x,y,w,text) uses [msg3,classOf,ns,msgV,vec,msg1,msg,dynControl] {
    [msg3,classOf,ns,text] var button = msg3(classOf("NSButton"),"buttonWithTitle:target:action:",ns(text),0,0);
    [msgV,button,vec,x,y,w] msgV(button,"setFrame:",0,0,0,0,vec(x,y,w,32));
    [code] if (code==6) { [msg1,button,msg,ns] msg1(button,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding")); }
    [code] if (code==7) { [msg1,button,msg,ns] msg1(button,"setKeyEquivalent:",msg(ns("%0D"),"stringByRemovingPercentEncoding")); }
    [dynControl,root,button,code,ns,text] return dynControl(root,button,code,ns(text));
}

// Build the entire bounded set of row targets in the window's outer
// autorelease pool. AppKit controls keep weak references to their targets.
// Negative action codes distinguish row IDs from standard modal responses.
unverified proc matteStackView(root) uses [msg,msgV,classOf,vec,msg1,msg3,ns,dynControl] {
    [msg,msgV,classOf,vec] var scroll = msg(msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(20,146,344,242)),"autorelease");
    [msg,msgV,classOf,vec] var doc = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,324,240)),"autorelease");
    [scroll,doc] if (!scroll || !doc) { [] return 0; }
    [msg1,scroll] msg1(scroll,"setHasVerticalScroller:",1);
    [msg1,scroll] msg1(scroll,"setAutohidesScrollers:",1);
    [msg1,scroll] msg1(scroll,"setBorderType:",2);
    [msg1,scroll,doc] msg1(scroll,"setDocumentView:",doc);
    [msg1,root,scroll] msg1(root,"addSubview:",scroll);
    [] var i = 0;
    [i] while (i<256) {
        [msg3,classOf,ns] var row = msg3(classOf("NSButton"),"buttonWithTitle:target:action:",ns(""),0,0);
        [msg1,row] msg1(row,"setBordered:",0);
        [msg1,row] msg1(row,"setAlignment:",0);
        [msg1,row] msg1(row,"setImagePosition:",2);
        [msg1,msg,row] msg1(msg(row,"cell"),"setLineBreakMode:",4);
        [msg1,row] msg1(row,"setHidden:",1);
        [msg1,row] msg1(row,"setWantsLayer:",1);
        [msgV,msg,row,vec] msgV(msg(row,"layer"),"setCornerRadius:",0,0,0,0,vec(6,0,0,0));
        [dynControl,doc,row,i] if (!dynControl(doc,row,-200-i,0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc matteBuild(root) uses [dynCaption,tr,msg,msgV,classOf,vec,dynControl,ns,matteStackView,msg1,matteButton] {
    [dynCaption,root,tr] dynCaption(root,20,21,478,76,0,tr("管理目標","Target"));
    [msg,msgV,classOf,vec] var picker = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(96,474,548,32)),"autorelease");
    [dynControl,root,picker,ns,tr,matteStackView] if (!dynControl(root,picker,1,ns(tr("遮罩所屬位置","Mask target"))) || !matteStackView(root)) { [] return 0; }
    [dynCaption,root] var count = dynCaption(root,21,644,479,88,1,"");
    [msg1,count] msg1(count,"setAlignment:",2);
    [dynCaption,root] var heading = dynCaption(root,22,21,392,344,0,"");
    [msg1,heading,msg,classOf] msg1(heading,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [msg1,heading,msgV,classOf,vec] msg1(heading,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(14,0,0,0)));
    [dynCaption,root,tr] dynCaption(root,23,387,392,192,0,tr("灰階預覽","Grayscale preview"));
    [dynCaption,root] var flag = dynCaption(root,24,576,392,156,1,"");
    [msg1,flag] msg1(flag,"setAlignment:",2);
    [msg,msgV,classOf,vec] var image = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(386,215,346,173)),"autorelease");
    [msg1,image] msg1(image,"setImageScaling:",3);
    [msg1,image] msg1(image,"setWantsLayer:",1);
    [msgV,msg,image,vec] msgV(msg(image,"layer"),"setCornerRadius:",0,0,0,0,vec(8,0,0,0));
    [msg1,msg,image,classOf] msg1(msg(image,"layer"),"setBackgroundColor:",msg(msg(classOf("NSColor"),"textBackgroundColor"),"CGColor"));
    [dynControl,root,image,ns,tr] if (!dynControl(root,image,25,ns(tr("目前遮罩的灰階影像","Current grayscale mask")))) { [] return 0; }
    [dynCaption,root] var name = dynCaption(root,26,386,185,346,1,"");
    [msg1,name,msg,classOf] msg1(name,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [msg1,msg,name] msg1(msg(name,"cell"),"setLineBreakMode:",4);
    [dynCaption,root] dynCaption(root,27,36,250,308,1,"");
    [dynCaption,root] dynCaption(root,28,394,287,330,1,"");
    [dynCaption,root] dynCaption(root,29,22,65,710,0,"");
    [dynCaption,root,tr] dynCaption(root,30,21,431,709,0,tr("請選擇繪圖層以新增濾鏡、變形或上色遮罩。","Choose a paint layer to add filter, transform or colorize masks."));
    [matteButton,root,tr] return matteButton(root,-100,14,424,180,tr("濾鏡遮罩…","Filter Mask…")) &&
        matteButton(root,-101,194,424,180,tr("變形遮罩…","Transform Mask…")) &&
        matteButton(root,-103,375,424,182,tr("上色遮罩…","Colorize Mask…")) &&
        matteButton(root,-104,379,100,179,tr("更新底色","Update Colors")) &&
        matteButton(root,-105,558,100,181,tr("轉成繪圖層","To Paint Layer")) &&
        matteButton(root,-102,558,424,181,tr("調整效果…","Edit Effect…")) &&
        matteButton(root,10,14,100,83,tr("上移","Up")) &&
        matteButton(root,11,95,100,79,tr("下移","Down")) &&
        matteButton(root,9,172,100,100,tr("複製","Duplicate")) &&
        matteButton(root,12,270,100,101,tr("刪除…","Delete…")) &&
        matteButton(root,5,379,143,179,tr("重新命名…","Rename…")) &&
        matteButton(root,8,558,143,181,tr("停用","Disable")) &&
        matteButton(root,13,379,100,179,tr("載入為選區","Load as Selection")) &&
        matteButton(root,7,558,100,181,tr("編輯灰階","Paint Grayscale")) &&
        matteButton(root,2,14,15,135,tr("新增白色遮罩","Add White Mask")) &&
        matteButton(root,3,150,15,135,tr("新增黑色遮罩","Add Black Mask")) &&
        matteButton(root,4,286,15,188,tr("從選區新增","Add from Selection")) &&
        matteButton(root,6,624,15,115,tr("完成","Done"));
}

unverified proc matteRows(root,owner,n,active,refresh) uses [msg,msg1,msgV,vec,matteEnabled,matteTitle,matteThumb,ns,tr,classOf,matteEffectKind,msg2] {
    [msg,msg1,root] var doc = msg(msg1(root,"viewWithTag:",-200),"superview");
    [msg,doc] var rows = msg(doc,"subviews");
    [doc,msg,rows] if (!doc || msg(rows,"count")!=256) { [] return 0; }
    [n] var height = n>6 ? n*40 : 240;
    [msgV,doc,vec,height] msgV(doc,"setFrameSize:",0,0,0,0,vec(324,height,0,0));
    [] var i = 0;
    [i] while (i<256) {
        [msg1,rows,i] var row = msg1(rows,"objectAtIndex:",i);
        [i,n] if (i<n) {
            [owner,matteEnabled,i] var enabled = owner== -1000000 || matteEnabled(owner,i);
            [matteTitle,owner,i] var title = matteTitle(owner,i);
            [title] if (!title) { [] return 0; }
            [refresh] if (refresh) {
                [msgV,row,vec,height,n,i] msgV(row,"setFrame:",0,0,0,0,vec(4,height-(n-i)*40+2,316,36));
                [matteEffectKind,owner,i] var kind = matteEffectKind(owner,i);
                [kind,msg2,classOf,ns,tr,matteThumb,owner,i] var thumb = kind==2 ? msg2(classOf("NSImage"),"imageWithSystemSymbolName:accessibilityDescription:",
                    ns("arrow.up.left.and.arrow.down.right"),ns(tr("變形","Transform"))) : matteThumb(owner,i,40,28);
                [msg1,row,thumb] msg1(row,"setImage:",thumb);
                [ns,enabled,tr] var prefix = ns(enabled ? "   " : tr("   停用  ·  ","   Off  ·  "));
                [kind,msg1,title,ns,tr] if (kind && !(kind==2 && msg1(title,"hasPrefix:",ns(tr("變形 ","Transform "))))) {
                    [msg1,prefix,ns,kind,tr] prefix = msg1(prefix,"stringByAppendingString:",ns(kind==3 ? tr("底色  ·  ","Color  ·  ") : kind==1 ? tr("濾鏡  ·  ","Filter  ·  ") : tr("變形  ·  ","Transform  ·  ")));
                }
                [msg1,row,prefix,title] msg1(row,"setTitle:",msg1(prefix,"stringByAppendingString:",title));
                [msg1,row,msg] msg1(row,"setAccessibilityLabel:",msg(row,"title"));
                [msg1,row,title] msg1(row,"setToolTip:",title);
                [msg1,row] msg1(row,"setHidden:",0);
            }
            [msg,classOf,i,active] var color = msg(classOf("NSColor"),i==active ? "selectedContentBackgroundColor" : "clearColor");
            [msg1,msg,row,color] msg1(msg(row,"layer"),"setBackgroundColor:",msg(color,"CGColor"));
            [msg1,row,msg,classOf,i,active,enabled] msg1(row,"setContentTintColor:",msg(classOf("NSColor"),i==active ? "whiteColor" : enabled ? "labelColor" : "secondaryLabelColor"));
        } else {
            [refresh,msg,row] if (refresh && !msg(row,"isHidden")) {
                [msg1,row] msg1(row,"setHidden:",1);
                [msg1,row] msg1(row,"setImage:",0);
            }
        }
        [i] i = i+1;
    }
    [n] if (n) { [msgV,msg1,rows,active,vec] msgV(msg1(rows,"objectAtIndex:",active),"scrollRectToVisible:",0,0,0,0,vec(0,0,316,36)); }
    [] return 1;
}

unverified proc matteNotice(root,text,error) uses [msg1,msg,classOf,ns] {
    [msg1,root] var field = msg1(root,"viewWithTag:",29);
    [msg1,field,msg,classOf,error] msg1(field,"setTextColor:",msg(classOf("NSColor"),error ? "systemOrangeColor" : "secondaryLabelColor"));
    [msg1,field,ns,text] msg1(field,"setStringValue:",ns(text));
    [] return 0;
}
unverified proc matteRefresh(root,refresh) uses [matteOwner,matteCount,matteActive,matteRows,matteEnabled,msg,msg1,classOf,ns,tr,matteEditOwner,matteThumb,matteTitle,msgV,vec,selection,matteNotice,matteEffectKind,slotFilter,mattePivot,matteList,matteTransformThumb,matteTint] {
    [matteOwner,root] var owner = matteOwner(root);
    [owner] var saved = owner== -1000000;
    [matteCount,owner] var n = matteCount(owner);
    [n,matteActive,owner] var i = n ? matteActive(owner) : -1;
    [n,i,matteRows,root,owner,refresh] if (n>256 || (n && (i<0 || i>=n)) || !matteRows(root,owner,n,i,refresh)) { [] return 0; }
    [n,saved,matteEnabled,owner,i] var active = n && !saved && matteEnabled(owner,i);
    [msg,msg1,classOf,n] var value = msg(msg1(classOf("NSNumber"),"numberWithInteger:",n),"stringValue");
    [msg1,root,value,ns] msg1(msg1(root,"viewWithTag:",21),"setStringValue:",msg1(value,"stringByAppendingString:",ns(" / 256")));
    [msg1,root,ns,saved,tr,owner] msg1(msg1(root,"viewWithTag:",22),"setStringValue:",ns(saved ? tr("命名選區","Saved selections") :
        owner<0 ? tr("群組遮罩","Group masks") : tr("圖層遮罩","Layer masks")));
    [msg1,root] var flag = msg1(root,"viewWithTag:",24);
    [msg1,flag,ns,n,saved,active,tr,matteEditOwner,owner] msg1(flag,"setStringValue:",ns(!n || saved ? "" : !active ? tr("已停用","Disabled") :
        matteEditOwner()==owner ? tr("正在編輯","Editing") : tr("已啟用","Enabled")));
    [msg1,flag,msg,classOf,active] msg1(flag,"setTextColor:",msg(classOf("NSColor"),active ? "systemTealColor" : "secondaryLabelColor"));
    [matteEffectKind,owner,i] var kind = matteEffectKind(owner,i);
    [owner,slotFilter] var paint = owner>=0 && !slotFilter(owner);
    [paint,matteTint,matteList,owner] var tint = paint ? matteTint(matteList(owner)) : 0;
    [msg1,root] var tintButton = msg1(root,"viewWithTag:",-103);
    [msg1,tintButton,paint] msg1(tintButton,"setHidden:",!paint);
    [msg1,tintButton,paint,tint,n] msg1(tintButton,"setEnabled:",paint && (tint || n<256));
    [msg1,tintButton,ns,tint,tr] msg1(tintButton,"setTitle:",ns(tint ? tr("編輯上色…","Edit Colors…") : tr("上色遮罩…","Colorize Mask…")));
    [msg1,tintButton,msg] msg1(tintButton,"setAccessibilityLabel:",msg(tintButton,"title"));
    [msg1,root,kind] msg1(msg1(root,"viewWithTag:",-104),"setHidden:",kind!=3);
    [msg1,root,kind] msg1(msg1(root,"viewWithTag:",-105),"setHidden:",kind!=3);
    [msg1,root,kind] msg1(msg1(root,"viewWithTag:",13),"setHidden:",kind==3);
    [paint,mattePivot,matteList,owner] var pivot = paint ? mattePivot(matteList(owner)) : 0;
    [kind,pivot,i] var conflict = kind==2 && pivot && pivot!=i+1;
    [msg1,root,paint] msg1(msg1(root,"viewWithTag:",30),"setHidden:",paint);
    [msg1,root,paint] msg1(msg1(root,"viewWithTag:",-100),"setHidden:",!paint);
    [msg1,root,paint] msg1(msg1(root,"viewWithTag:",-101),"setHidden:",!paint);
    [msg1,root,paint] msg1(msg1(root,"viewWithTag:",-102),"setHidden:",!paint);
    [msg1,root,paint,n] msg1(msg1(root,"viewWithTag:",-100),"setEnabled:",paint && n<256);
    [msg1,root,paint,n,pivot] msg1(msg1(root,"viewWithTag:",-101),"setEnabled:",paint && n<256 && !pivot);
    [msg1,root,ns,pivot,tr] msg1(msg1(root,"viewWithTag:",-101),"setToolTip:",ns(pivot ?
        tr("請先停用目前的變形遮罩。","Disable the active transform mask first.") :
        tr("變形作用於整張繪圖層。","Transform the whole paint layer.")));
    [msg1,root,paint,kind] msg1(msg1(root,"viewWithTag:",-102),"setEnabled:",paint && kind!=0 && kind!=3);
    [msg1,root,ns,kind,tr] msg1(msg1(root,"viewWithTag:",23),"setStringValue:",ns(kind==3 ? tr("底色預覽","Base colors") : kind==2 ? tr("變形預覽","Transform preview") :
        kind==1 ? tr("濾鏡範圍","Filter coverage") : tr("灰階預覽","Grayscale preview")));
    [msg1,root,msg] msg1(msg1(root,"viewWithTag:",25),"setAccessibilityLabel:",msg(msg1(root,"viewWithTag:",23),"stringValue"));
    [kind,matteTransformThumb,owner,i,n,matteThumb] var preview = kind==2 ? matteTransformThumb(owner,i) : n ? matteThumb(owner,i,336,165) : 0;
    [msg1,root,preview] msg1(msg1(root,"viewWithTag:",25),"setImage:",preview);
    [n,matteTitle,owner,i,ns] var name = n ? matteTitle(owner,i) : ns("");
    [msg1,root,name] msg1(msg1(root,"viewWithTag:",26),"setStringValue:",name);
    [msg1,root,name] msg1(msg1(root,"viewWithTag:",26),"setToolTip:",name);
    [msg1,root,ns,saved,tr] msg1(msg1(root,"viewWithTag:",27),"setStringValue:",ns(saved ? tr("尚未儲存選區","No saved selections") :
        tr("尚未新增遮罩","No masks yet")));
    [msg1,root,n] msg1(msg1(root,"viewWithTag:",27),"setHidden:",n>0);
    [msg1,root,ns,n,tr,saved] msg1(msg1(root,"viewWithTag:",28),"setStringValue:",ns(n ? tr("無法建立預覽","Preview unavailable") :
        saved ? tr("先在畫布選取範圍，再儲存選區","Make a selection on the canvas to save it") :
        tr("新增遮罩後可在這裡預覽","Add a mask to preview it here")));
    [msg1,root,preview] msg1(msg1(root,"viewWithTag:",28),"setHidden:",preview!=0);
    [msg1,root,saved] msg1(msg1(root,"viewWithTag:",2),"setHidden:",saved);
    [msg1,root,saved] msg1(msg1(root,"viewWithTag:",3),"setHidden:",saved);
    [msg1,root,saved,n] msg1(msg1(root,"viewWithTag:",2),"setEnabled:",!saved && n<256);
    [msg1,root,saved,n] msg1(msg1(root,"viewWithTag:",3),"setEnabled:",!saved && n<256);
    [msg1,root] var add = msg1(root,"viewWithTag:",4);
    [msgV,add,vec,saved] msgV(add,"setFrame:",0,0,0,0,vec(saved ? 14 : 286,15,188,32));
    [msg1,add,ns,saved,tr] msg1(add,"setTitle:",ns(saved ? tr("儲存目前選區…","Save Selection…") : tr("從選區新增","Add from Selection")));
    [msg1,add,msg] msg1(add,"setAccessibilityLabel:",msg(add,"title"));
    [msg1,add,n,selection] msg1(add,"setEnabled:",n<256 && selection[0]);
    [msg1,root,n] msg1(msg1(root,"viewWithTag:",5),"setEnabled:",n>0);
    [msg1,root,active,kind] msg1(msg1(root,"viewWithTag:",7),"setEnabled:",active && kind<2);
    [msg1,root,saved,kind] msg1(msg1(root,"viewWithTag:",7),"setHidden:",saved || kind==3);
    [msg1,root] var toggle = msg1(root,"viewWithTag:",8);
    [msg1,toggle,ns,active,n,tr] msg1(toggle,"setTitle:",ns(active || !n ? tr("停用","Disable") : tr("啟用","Enable")));
    [msg1,toggle,msg] msg1(toggle,"setAccessibilityLabel:",msg(toggle,"title"));
    [msg1,toggle,saved,n,conflict] msg1(toggle,"setEnabled:",!saved && n>0 && !conflict);
    [msg1,toggle,saved] msg1(toggle,"setHidden:",saved);
    [msg1,root,n,kind,active] msg1(msg1(root,"viewWithTag:",9),"setEnabled:",n>0 && n<256 && kind!=3 && !(kind==2 && active));
    [msg1,root,i,n,kind] msg1(msg1(root,"viewWithTag:",10),"setEnabled:",i>=0 && i+1<n && kind!=3);
    [msg1,root,i,tint] msg1(msg1(root,"viewWithTag:",11),"setEnabled:",i>0 && (!tint || i>1));
    [msg1,root,n] msg1(msg1(root,"viewWithTag:",12),"setEnabled:",n>0);
    [msg1,root,n,kind] msg1(msg1(root,"viewWithTag:",13),"setEnabled:",n>0 && kind<2);
    [msgV,msg1,root,vec,saved] msgV(msg1(root,"viewWithTag:",5),"setFrame:",0,0,0,0,vec(379,143,saved ? 360 : 179,32));
    [msgV,msg1,root,vec,saved] msgV(msg1(root,"viewWithTag:",13),"setFrame:",0,0,0,0,vec(379,100,saved ? 360 : 179,32));
    [matteNotice,root,n,tr,saved,selection,active,conflict,kind] matteNotice(root,n>=256 ? tr("已達 256 張上限。請先刪除不需要的項目。","Limit reached. Delete an item before adding another.") :
        saved ? (selection[0] ? tr("選區會隨文件保存。載入時會取代目前選區。","Saved selections belong to this document. Loading replaces the current selection.") :
        tr("請先在畫布建立選區，或從遮罩載入選區。","Create a selection on the canvas or load one from a mask.")) :
        kind==3 ? tr("修改線稿後按「更新底色」。轉成繪圖層會保留提示，並停用上色遮罩。","Update after changing the ink. Converting keeps the hints and disables this mask.") :
        conflict ? tr("同一圖層只能啟用一張變形遮罩。請先停用另一張，再啟用這張。","Only one transform can be active per layer. Disable the other transform before enabling this one.") :
        kind==2 ? (active ? tr("變形作用於整張圖層。請先停用，再複製或新增變形。","This transform affects the whole layer. Disable it before duplicating or adding another.") :
            tr("變形已停用。預覽顯示啟用後的結果。","This transform is disabled. The preview shows how it would look when enabled.")) :
        kind==1 && active ? tr("白色套用濾鏡，黑色保留原圖。選「調整效果」即可變更濾鏡設定。","White applies the filter. Black preserves the original. Choose Edit Effect to change settings.") :
        n && !active ? tr("這張遮罩已停用。請先啟用，再編輯灰階。","Enable this mask before painting it.") :
        tr("白色顯示，黑色隱藏。選取左側遮罩後即可編輯。","White reveals and black hides. Select a mask on the left to edit it."),n>=256);
    [] return 1;
}

unverified proc matteWindow(owner) uses [msgV,msg,classOf,vec,msg1,ns,tr,matteBuild,matteTargets,matteRefresh] {
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),"initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,752,523));
    [window] if (!window) { [] return 0; }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,tr] msg1(window,"setTitle:",ns(tr("遮罩與選區","Masks & Selections")));
    [msg,window] var root = msg(window,"contentView");
    [matteBuild,root,matteTargets,owner,matteRefresh] if (!matteBuild(root) || !matteTargets(root,owner) || !matteRefresh(root,1)) { [] return 0; }
    [msg1,window,root] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",1));
    [window] return window;
}

unverified proc mattePrompt(owner,i,op) uses [ns,tr,matteTitle,msg,classOf,msg1,msgV,vec,cleanLayerName] {
    [owner] var saved = owner== -1000000;
    [op,ns,tr,matteTitle,owner,i] var old = op==2 ? ns(tr("選區","Selection")) : matteTitle(owner,i);
    [old] if (!old) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [op,saved,tr] var title = op==8 ? (saved ? tr("刪除這個選區？","Delete this saved selection?") : tr("刪除這張遮罩？","Delete this mask?")) :
        op==2 ? tr("儲存目前選區","Save Selection") : saved ? tr("重新命名選區","Rename Selection") : tr("重新命名遮罩","Rename Mask");
    [msg1,alert,ns,title] msg1(alert,"setMessageText:",ns(title));
    [msg1,alert,ns,op,tr] var confirm = msg1(alert,"addButtonWithTitle:",ns(op==8 ? tr("刪除","Delete") : op==2 ? tr("儲存","Save") : tr("重新命名","Rename")));
    [msg1,alert,ns,tr] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [op] if (op==8) {
        [msg1,confirm] msg1(confirm,"setHasDestructiveAction:",1);
        [msg1,alert,old] msg1(alert,"setInformativeText:",old);
        [msg,alert,old] return msg(alert,"runModal")==1000 ? old : 0;
    }
    [msg1,classOf,old] var field = msg1(classOf("NSTextField"),"textFieldWithString:",old);
    [msg1,field,ns,tr] msg1(field,"setAccessibilityLabel:",ns(tr("名稱","Name")));
    [msgV,field,vec] msgV(field,"setFrame:",0,0,0,0,vec(0,0,334,26));
    [msg1,alert,field] msg1(alert,"setAccessoryView:",field);
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("名稱最多 96 個 UTF-8 位元組。","Enter a name up to 96 UTF-8 bytes long.")));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [cleanLayerName,msg,field] var name = cleanLayerName(msg(field,"stringValue"));
        [msg1,name] var n = msg1(name,"lengthOfBytesUsingEncoding:",4);
        [n] if (n && n<=96) { [name] return name; }
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("請輸入非空白名稱，上限為 96 個 UTF-8 位元組。","Enter a nonempty name of at most 96 UTF-8 bytes.")));
        [msg1,field] msg1(field,"selectText:",0);
    }
    [] return 0;
}

unverified proc mattePerform(root,i,op,name) uses [matteOwner,cleanLayerName,msg,msg1,matteNotice,tr,matteAction,selection,leaveVectorMode,state,folderReveal,folderOf,layerActive,matteRefresh,matteFits,docWidth,docHeight] {
    [matteOwner,root] var owner = matteOwner(root);
    [name] if (name) {
        [cleanLayerName,name] name = cleanLayerName(name);
        [msg,name,msg1] if (!msg(name,"length") || msg1(name,"lengthOfBytesUsingEncoding:",4)>96) {
            [matteNotice,root,tr] return matteNotice(root,tr("名稱不可空白或超過 96 個 UTF-8 位元組。","A name must contain 1–96 UTF-8 bytes."),1);
        }
    }
    [op,matteFits,docWidth,docHeight] if ((op<=2 || op==5) && !matteFits(docWidth(),docHeight(),1)) {
        [matteNotice,root,tr] return matteNotice(root,tr("遮罩資料將超過 640 MiB。請先減少遮罩與命名選區，或縮小畫布。",
            "The masks would exceed 640 MiB. Remove a mask or saved selection, or reduce the canvas size."),1);
    }
    [matteAction,owner,i,op,name] if (!matteAction(owner,i,op,name)) {
        [matteNotice,root,op,selection,tr] return matteNotice(root,op==2 && !selection[0] ? tr("請先建立選區。","Make a selection first.") :
            op==9 ? tr("無法載入這個選區。","Could not load this selection.") :
            tr("無法完成操作。請確認目標與可用記憶體。","Could not complete this change. Check the target and available memory."),1);
    }
    [op] if (op==10) {
        [leaveVectorMode] leaveVectorMode();
        [state] state[10] = 0;
        [state] state[13] = 0;
        [state] state[3] = 0;
        [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive()));
        [] return 1;
    }
    [matteRefresh,root,op] if (!matteRefresh(root,op!=11 && op!=9)) { [] return 0; }
    [op] if (op==9) {
        [matteNotice,root,selection,tr] matteNotice(root,selection[0] ? tr("已載入選區。切換目標即可從這個選區新增遮罩。","Selection loaded. Switch targets to create a mask from it.") :
            tr("載入的遮罩全黑，已清除選區。","The mask was black. The selection was cleared."),0);
    }
    [] return 1;
}

unverified proc matteRespond(root,code) uses [matteRefresh,matteOwner,matteCount,matteActive,mattePerform,msg1,msg,mattePrompt,ns,tr,matteTitle,fitLayerName,classOf,matteInspector,tintEditable,matteNotice,tintPanel,tintConvert,tintRebuild] {
    [code] if (code==1) { [matteRefresh,root] return matteRefresh(root,1); }
    [matteOwner,root] var owner = matteOwner(root);
    [matteCount,owner,matteActive] var i = matteCount(owner) ? matteActive(owner) : -1;
    [code] if (code<= -200 && code> -456) {
        [code] var row = -code-200;
        [row,i,matteCount,owner] if (row!=i && row<matteCount(owner)) { [mattePerform,root,row] mattePerform(root,row,11,0); }
        [] return 1;
    }
    [code] var effect = code>= -105 && code<= -100;
    [effect,code] if (!effect && (code<2 || code>13 || code==6)) { [] return 0; }
    [msg1,root,code] var button = msg1(root,"viewWithTag:",code);
    [msg,button] if (!msg(button,"isEnabled") || msg(button,"isHidden")) { [] return 1; }
    [code] if (code<= -103) {
        [code] if (code== -103) {
            [tintEditable,owner] if (!tintEditable(owner)) { [matteNotice,root,tr] matteNotice(root,tr("無法新增上色遮罩，請檢查專案容量。","Cannot add a colorize mask. Check project size."),1); [] return 1; }
            [tintPanel,root,owner] if (tintPanel(root,owner)) { [matteRefresh,root] matteRefresh(root,1); }
            [] return 1;
        }
        [code,tintConvert,owner] if (code== -105 && tintConvert(owner)) { [] return 0; }
        [code,tintRebuild,owner] if (code== -104 && tintRebuild(owner)) {
            [matteRefresh,root] matteRefresh(root,1);
            [matteNotice,root,tr] matteNotice(root,tr("已依目前線稿更新底色。","Updated colors from the current line art."),0); [] return 1;
        }
        [matteNotice,root,tr] matteNotice(root,tr("無法處理底色，請檢查可用記憶體。","Could not process base colors. Check available memory."),1); [] return 1;
    }
    [effect] if (effect) {
        [matteInspector,root,owner,i,code] matteInspector(root,owner,i,code== -102 ? 0 : -code-99);
        [] return 1;
    }
    [code] var op = code<=5 ? code-2 : code==7 ? 10 : code-4;
    [] var name = 0;
    [op,owner] if (op==3 || op==8 || (op==2 && owner== -1000000)) {
        [mattePrompt,owner,i,op] name = mattePrompt(owner,i,op);
        [name] if (!name) { [] return 1; }
        [op] if (op==8) { [] name = 0; }
    }
    [op] if (op==5) {
        [msg1,ns,tr,matteTitle,owner,i] var copy = msg1(ns(tr("副本  ·  ","Copy  ·  ")),"stringByAppendingString:",matteTitle(owner,i));
        [fitLayerName,copy] name = fitLayerName(copy);
    }
    [op,name] if (op<=2 && !name) {
        [msg,msg1,classOf,matteCount,owner] var suffix = msg(msg1(classOf("NSNumber"),"numberWithInteger:",matteCount(owner)+1),"stringValue");
        [msg1,ns,op,tr,suffix] name = msg1(ns(op==0 ? tr("白色遮罩 ","White Mask ") : op==1 ? tr("黑色遮罩 ","Black Mask ") :
            tr("選區遮罩 ","Selection Mask ")),"stringByAppendingString:",suffix);
    }
    [mattePerform,root,i,op,name] var ok = mattePerform(root,i,op,name);
    [ok,op] return !(ok && op==10);
}

unverified proc mattePanel() uses [finishStroke,cancelSelectionGesture,dismissPickers,state,cursorHide,msg,classOf,matteEditOwner,matteWindow,layerSlot,layerActive,msg1,host,matteRespond] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [matteEditOwner] var owner = matteEditOwner();
    [matteWindow,owner,layerSlot,layerActive] var window = matteWindow(owner== -1000001 ? layerSlot(layerActive()) : owner);
    [window] if (window) {
        [msg,window] msg(window,"center");
        [msg,window] var root = msg(window,"contentView");
        [] var running = 1;
        [running] while (running) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
            [matteRespond,root,code] running = matteRespond(root,code);
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}

unverified proc tintCommand(action) uses [finishStroke,cancelSelectionGesture,dismissPickers,state,cursorHide,layerSlot,layerActive,tintEditable,matteTint,matteList,tintPanel,tintRebuild,tintConvert,folderReveal,folderOf,msg1,host,statusTitle] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [layerSlot,layerActive] var owner = layerSlot(layerActive());
    [tintEditable,owner,action,matteTint,matteList] if (tintEditable(owner) && (!action || matteTint(matteList(owner)))) {
        [action] if (!action) { [tintPanel,owner] tintPanel(0,owner); [] return 1; }
        [action,tintRebuild,owner,tintConvert] if (action==1 ? tintRebuild(owner) : tintConvert(owner)) {
            [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive()));
            [msg1,host,action,statusTitle] msg1(host[1],"setTitle:",action==1 ? statusTitle("KritaCL   ·   已更新底色","KritaCL   ·   Base colors updated") :
                statusTitle("KritaCL   ·   已建立底色圖層並保留上色提示","KritaCL   ·   Created a paint layer and kept the color hints"));
            [] return 1;
        }
    }
    [msg1,host,action,statusTitle] msg1(host[1],"setTitle:",action ? statusTitle("KritaCL   ·   請選取含上色遮罩的繪圖層","KritaCL   ·   Select a paint layer with a colorize mask") :
        statusTitle("KritaCL   ·   請選取繪圖層並確認專案容量","KritaCL   ·   Select a paint layer and check the project size"));
    [] return 1;
}
