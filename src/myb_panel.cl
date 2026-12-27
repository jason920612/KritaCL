// Keep the preset thumbnail separate from the rendered simulation.
// Imported presets are never painted into the active document to preview.
unverified proc mybView(root,index,x,y,w,h,title) uses [msg,msgV,classOf,vec,msg1,dynControl,ns] {
    [msg,msgV,classOf,vec,x,y,w,h] var view = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(x,y,w,h)),"autorelease");
    [msg1,view] msg1(view,"setImageScaling:",3);
    [msg1,view] msg1(view,"setWantsLayer:",1);
    [msgV,msg,view,vec] msgV(msg(view,"layer"),"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
    [msg1,msg,view] msg1(msg(view,"layer"),"setMasksToBounds:",1);
    [dynControl,root,view,index,ns,title] return dynControl(root,view,index,ns(title));
}
// NSScrollView does not have a writable control tag. Only the modal
// window owns these two views, refreshed on each build.
buffer mybLogs[2];
unverified proc mybReportView(root,index,x,w,title) uses [msg,msgV,classOf,vec,msg1,ns,mybLogs] {
    [msg,msgV,classOf,vec,x,w] var frame = msg(msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(x,77,w,145)),"autorelease");
    [msg,msgV,classOf,vec,w] var log = msg(msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,w-12,145)),"autorelease");
    [msg1,frame] msg1(frame,"setHasVerticalScroller:",1);
    [msg1,frame] msg1(frame,"setAutohidesScrollers:",1);
    [msg1,frame] msg1(frame,"setBorderType:",2);
    [msg1,log] msg1(log,"setEditable:",0);
    [msg1,log] msg1(log,"setRichText:",0);
    [msg1,log] msg1(log,"setVerticallyResizable:",1);
    [msg1,log] msg1(log,"setHorizontallyResizable:",0);
    [msg1,log] msg1(log,"setAutoresizingMask:",2);
    [msg1,log,ns,title] msg1(log,"setAccessibilityLabel:",ns(title));
    [msg1,log,msgV,classOf,vec] msg1(log,"setFont:",msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(13,0,0,0)));
    [msgV,log,vec] msgV(log,"setTextContainerInset:",0,0,0,0,vec(8,7,0,0));
    [msg1,msg,log] msg1(msg(log,"textContainer"),"setWidthTracksTextView:",1);
    [msg1,frame,log] msg1(frame,"setDocumentView:",log);
    [index,mybLogs,log] mybLogs[index-31] = log;
    [msg1,root,frame] msg1(root,"addSubview:",frame);
    [] return 1;
}
unverified proc mybBuild(root) uses [msg,msgV,classOf,vec,dynControl,ns,tr,dynCaption,mybView,mybReportView,dynButton] {
    [msg,msgV,classOf,vec] var picker = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(18,444,774,32)),"autorelease");
    [dynControl,root,picker,ns,tr] if (!dynControl(root,picker,1,ns(tr("MyPaint 預設","MyPaint preset")))) { [] return 0; }
    [dynCaption,root,tr] dynCaption(root,21,22,415,165,0,tr("原始預覽圖","Preset thumbnail"));
    [dynCaption,root,tr] dynCaption(root,22,212,415,338,0,tr("KritaCL 試畫  ·  輕壓至重壓","KritaCL stroke  ·  light to firm"));
    [dynCaption,root] dynCaption(root,23,562,415,224,1,"");
    [mybView,root,tr] mybView(root,24,22,258,152,152,tr("預設預覽","Original preview"));
    [mybView,root,tr] mybView(root,25,212,258,574,152,tr("模擬筆跡","Simulated stroke"));
    [dynCaption,root,tr] dynCaption(root,26,22,314,157,1,tr("沒有預覽圖","No thumbnail"));
    [dynCaption,root,tr] dynCaption(root,27,22,224,422,0,tr("可用參數與曲線","Supported settings and inputs"));
    [dynCaption,root,tr] dynCaption(root,28,477,224,310,0,tr("略過的設定","Unsupported settings"));
    [mybReportView,root,tr] mybReportView(root,31,22,437,tr("可用參數","Supported settings"));
    [mybReportView,root,tr] mybReportView(root,32,476,310,tr("未支援的設定","Unsupported settings"));
    [dynCaption,root] dynCaption(root,29,22,48,764,0,"");
    [dynButton,root,tr] return dynButton(root,2,14,156,tr("匯入 .myb…","Import .myb…")) &&
        dynButton(root,3,168,106,tr("移除…","Remove…")) &&
        dynButton(root,6,562,102,tr("取消","Cancel")) &&
        dynButton(root,7,665,130,tr("使用筆刷","Use Brush"));
}
unverified proc mybIndex(root) uses [msg,msg1] {
    [msg,msg1,root] var idx = msg(msg1(root,"viewWithTag:",1),"indexOfSelectedItem");
    [idx] return idx==0 ? -1 : idx==1 ? -2 : idx-1;
}
unverified proc mybList(root,id) uses [msg1,msg,ns,tr,mybCount,mybTitle] {
    [msg1,root] var picker = msg1(root,"viewWithTag:",1);
    [msg,picker] msg(picker,"removeAllItems");
    [msg1,picker,ns,tr] msg1(picker,"addItemWithTitle:",ns(tr("範例  ·  Reeds   乾筆","Sample  ·  Reeds   Dry ink")));
    [msg1,picker,ns,tr] msg1(picker,"addItemWithTitle:",ns(tr("範例  ·  ReedsWet   濕筆","Sample  ·  ReedsWet   Wet pigment")));
    [] var i = 1;
    [i,mybCount] while (i<=mybCount()) {
        [msg1,picker,ns,tr,mybTitle,i] msg1(picker,"addItemWithTitle:",msg1(ns(tr("已匯入  ·  ","Imported  ·  ")),"stringByAppendingString:",mybTitle(i)));
        [i] i = i+1;
    }
    [msg1,picker,id,mybCount] msg1(picker,"selectItemAtIndex:",id>0 && id<=mybCount() ? id+1 : id== -2 ? 1 : 0);
    [] return 1;
}
unverified proc mybText(index,str) uses [msg1,msgV,vec,mybLogs] {
    [index,mybLogs] var log = mybLogs[index-31];
    [msg1,log,str] msg1(log,"setString:",str);
    [msgV,log,vec] msgV(log,"scrollPoint:",0,0,0,0,vec(0,0,0,0));
    [] return 1;
}
unverified proc mybRefresh(root,notice) uses [mybIndex,mybDecode,mybDataFor,msg,msg1,classOf,mybThumbnail,mybDetails,mybText,ns,tr] {
    [mybIndex,root] var id = mybIndex(root);
    [mybDecode,mybDataFor,id] var settings = mybDecode(mybDataFor(id,0));
    [mybDataFor,id] var png = mybDataFor(id,1);
    [png,msg,msg1,classOf] var picture = png ? msg(msg1(msg(classOf("NSImage"),"alloc"),"initWithData:",png),"autorelease") : 0;
    [msg1,root,picture] msg1(msg1(root,"viewWithTag:",24),"setImage:",picture);
    [msg1,root,picture] msg1(msg1(root,"viewWithTag:",26),"setHidden:",picture!=0);
    [msg1,root,id] msg1(msg1(root,"viewWithTag:",3),"setEnabled:",id>0);
    [msg1,root,settings] msg1(msg1(root,"viewWithTag:",7),"setEnabled:",settings!=0);
    [settings,mybThumbnail] var preview = settings ? mybThumbnail(settings) : 0;
    [msg1,root,preview] msg1(msg1(root,"viewWithTag:",25),"setImage:",preview);
    [settings,mybDetails] var details = settings ? mybDetails(settings,0) : 0;
    [settings,mybDetails] var missed = settings ? mybDetails(settings,1) : 0;
    [msg,missed] var partial = msg(missed,"length")>0;
    [mybText,msg,details,ns,tr] mybText(31,msg(details,"length") ? details : ns(tr("未提供已支援的參數","No supported settings supplied")));
    [mybText,partial,missed,ns,tr] mybText(32,partial ? missed : ns(tr("無","None")));
    [msg1,root] var badge = msg1(root,"viewWithTag:",23);
    [msg1,badge,ns,partial,tr] msg1(badge,"setStringValue:",ns(partial ? tr("部分設定略過","Some settings skipped") : tr("MyPaint 版本 3","MyPaint version 3")));
    [msg1,badge,msg,classOf,partial] msg1(badge,"setTextColor:",msg(classOf("NSColor"),partial ? "systemOrangeColor" : "secondaryLabelColor"));
    [settings,preview] if (!settings || !preview) { [ns,tr] notice = ns(tr("無法載入預設或產生試畫。","Could not load the preset or render its sample.")); }
    [msg1,root,notice,ns,tr] msg1(msg1(root,"viewWithTag:",29),"setStringValue:",notice ? notice :
        ns(tr("使用前景色繪製。試畫按視窗縮放，並模擬筆壓與速度。","Paints with your foreground color. The scaled sample simulates pressure and speed.")));
    [settings] return settings!=0;
}
unverified proc mybWindow(id) uses [msgV,msg,classOf,vec,msg1,ns,tr,mybBuild,mybList,mybRefresh,mybShelf,mybMessage] {
    [msgV,msg,classOf,vec] var window = msgV(msg(classOf("NSPanel"),"alloc"),
        "initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,808,492));
    [window] if (!window) { [] return 0; }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,tr] msg1(window,"setTitle:",ns(tr("MyPaint 筆刷庫","MyPaint Brushes")));
    [msg,window] var root = msg(window,"contentView");
    [mybBuild,root] if (!mybBuild(root)) { [] return 0; }
    [mybList,root,id] mybList(root,id);
    [mybRefresh,root,mybShelf,mybMessage] mybRefresh(root,mybShelf[2]==8 ? mybMessage() : 0);
    [msg1,window,root] msg1(window,"setInitialFirstResponder:",msg1(root,"viewWithTag:",1));
    [window] return window;
}

unverified proc mybChoose() uses [msg,classOf,msg1,ns,tr] {
    [msg,classOf] var dialog = msg(classOf("NSOpenPanel"),"openPanel");
    [msg1,dialog,classOf,ns] msg1(dialog,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("myb")));
    [msg1,dialog] msg1(dialog,"setCanChooseDirectories:",0);
    [msg1,dialog] msg1(dialog,"setAllowsMultipleSelection:",0);
    [msg1,dialog,ns,tr] msg1(dialog,"setMessage:",ns(tr("選擇 MyPaint 版本 3 筆刷。若同一資料夾有同名的 _prev.png，也會載入預覽。","Choose a MyPaint v3 brush. A matching _prev.png in the same folder will supply its thumbnail.")));
    [msg,dialog] return msg(dialog,"runModal")==1 ? msg(dialog,"URL") : 0;
}
unverified proc mybConfirm(id) uses [msg,classOf,msg1,ns,tr,mybName] {
    [id] if (id<=0) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("從 MyPaint 筆刷庫移除這支筆刷？","Remove this preset from MyPaint Brushes?")));
    [msg1,alert,mybName,id,ns,tr] msg1(alert,"setInformativeText:",msg1(mybName(id),"stringByAppendingString:",
        ns(tr("\n原始檔會保留。","\nThe original files will be kept."))));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("移除","Remove")));
    [msg,alert] return msg(alert,"runModal")==1001;
}
// Import may encounter a newer library saved by another running copy.
// Resolve the old stroke choice by name and bytes, never by list position.
unverified proc mybAdd(url,shelf) uses [finishStroke,mybActive,msg,mybEntry,mybImport,kpFind,mybShelf,kpText,msg1,mybSource,kpData,myb,setBrushStyle] {
    [url,finishStroke] if (!url || !finishStroke()) { [] return 0; }
    [mybActive] var prior = mybActive();
    [prior,msg,mybEntry] var old = prior>0 ? msg(msg(mybEntry(prior),"retain"),"autorelease") : 0;
    [mybImport,url,shelf] var index = mybImport(url,shelf);
    [index,prior] if (index && prior>0) {
        [kpFind,mybShelf,kpText,old] var newID = 1+kpFind(mybShelf[0],kpText(old,"name"));
        [newID,msg1,mybSource,kpData,old] if (newID>0 && msg1(mybSource(newID),"isEqualToData:",kpData(old,"source"))) { [myb,newID] myb[0] = newID; }
        else { [setBrushStyle] setBrushStyle(0); }
    }
    [index] return index;
}
unverified proc mybRespond(root,code) uses [mybIndex,mybRefresh,mybChoose,mybAdd,mybShelfURL,mybList,mybMessage,mybConfirm,mybForget,mybCount,saveBrushProfile,mybUse,ns,tr,msg1,host,fileTitle,mybName] {
    [mybIndex,root] var id = mybIndex(root);
    [code] if (code==1) { [mybRefresh,root] mybRefresh(root,0); [] return 1; }
    [code] if (code==2) {
        [mybChoose] var url = mybChoose();
        [url] if (url) {
            [mybAdd,url,mybShelfURL] var added = mybAdd(url,mybShelfURL());
            [added] if (added) { [mybList,root,added] mybList(root,added); }
            [mybRefresh,root,mybMessage] mybRefresh(root,mybMessage());
        }
        [] return 1;
    }
    [code] if (code==3) {
        [mybConfirm,id] if (mybConfirm(id)) {
            [mybForget,id,mybShelfURL] if (mybForget(id,mybShelfURL())) {
                [mybList,root,id,mybCount] mybList(root,id<=mybCount() ? id : mybCount());
                [saveBrushProfile] saveBrushProfile();
            }
            [mybRefresh,root,mybMessage] mybRefresh(root,mybMessage());
        }
        [] return 1;
    }
    [code] if (code==7) {
        [mybUse,id] if (!mybUse(id,0)) {
            [mybRefresh,root,ns,tr] mybRefresh(root,ns(tr("無法套用預設。","Could not use this preset.")));
            [] return 1;
        }
        [saveBrushProfile] saveBrushProfile();
        [msg1,host,fileTitle,ns,mybName,id] msg1(host[1],"setTitle:",fileTitle(msg1(ns("KritaCL   ·   "),"stringByAppendingString:",mybName(id))));
    }
    [] return 0;
}
unverified proc mybPanel() uses [finishStroke,state,dismissPickers,cursorHide,msg,classOf,mybWindow,mybActive,mybRespond,msg1,host] {
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [mybWindow,mybActive] var window = mybWindow(mybActive());
    [window] if (window) {
        [msg,window] msg(window,"center");
        [msg,window] var root = msg(window,"contentView");
        [] var run = 1;
        [run] while (run) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [mybRespond,root,msg1,host,window] run = mybRespond(root,msg1(host[0],"runModalForWindow:",window));
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [] return 1;
}
unverified proc mybSmoke() uses [mybWindow,msg,mybList,mybIndex,mybRefresh,msg1,mybUse,mybActive,state,dynEvent,paintDown,paintMove,paintUp,paintUndo,paintRedo,setBrushStyle] {
    [mybWindow] var panel = mybWindow(-1);
    [panel] if (!panel) { [] return 0; }
    [msg,panel] var root = msg(panel,"contentView");
    [] var i = -1;
    [i] while (i>= -2) {
        [mybList,root,i] mybList(root,i);
        [mybIndex,root,i,mybRefresh,msg,msg1,mybUse,mybActive,state] if (mybIndex(root)!=i || !mybRefresh(root,0) ||
            !msg(msg1(root,"viewWithTag:",24),"image") || !msg(msg1(root,"viewWithTag:",25),"image") ||
            !mybUse(i,0) || mybActive()!=i || state[0]!=16) { [] return 0; }
        [dynEvent] dynEvent(200,0,0,0,20000,1);
        [paintDown] paintDown(28,52,16,983220,100,0);
        [dynEvent] dynEvent(240,0,0,0,120000,1);
        [paintMove] paintMove(198,96);
        [paintUp,paintUndo,paintRedo] if (!paintUp() || !paintUndo() || !paintRedo() || !paintUndo()) { [] return 0; }
        [i] i = i-1;
    }
    [msg,panel] msg(panel,"close");
    [setBrushStyle,mybActive] return setBrushStyle(0) && !mybActive();
}
