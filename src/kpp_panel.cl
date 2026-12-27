// Render a pressure sweep with the same transfer curves, deposition,
// tip and pattern as the live stroke. Keep the selected bank untouched.
unverified proc kpSwatch(record,w,h) uses [kpBank,msg1,classOf,msg,kpInt,kpPressure,kpNib,kpTexture,kpShape,store32,kpDeposit,load32,kpDistance] {
    [w,h,kpBank,record] if (w<80 || w<=h || h<32 || w>2048 || h>512 || !kpBank(32,record)) { [] return 0; }
    [msg1,classOf,w,h] var data = msg1(classOf("NSMutableData"),"dataWithLength:",w*h*4);
    [msg,data] var pixels = msg(data,"mutableBytes");
    [kpInt,record] var step = kpInt(record,"spacing");
    [kpInt,record] var opacity = kpInt(record,"opacity");
    [h] var full = h*2/3;
    [full] var cursor = full*128;
    [w,full] var end = w-full;
    [pixels,cursor,w,full] while (pixels && cursor<=(w-full/2)*256) {
        [cursor] var cx = cursor/256;
        [cx,full,end] var t = (cx-full/2)*256/end;
        [h,t] var cy = h/2+(t-128)*(t-128)*h/98304-h/16;
        [t] var pressure = 64+192*(256-(t-160)*(t-160)/100)/256;
        [full,kpPressure,pressure] var d = (full*kpPressure(32,0,pressure)+128)/256;
        [opacity,kpPressure,pressure] var limit = (opacity*255*kpPressure(32,1,pressure)+12800)/25600;
        [kpNib,kpPressure,pressure] var flow = (kpNib[44]*255*kpPressure(32,2,pressure)+12800)/25600;
        [cy,d] var y = cy-d/2;
        [d,y,cy,h] while (d>0 && y<=cy+d/2 && y<h) {
            [cx,d] var x = cx-d/2;
            [x,cx,d,w] while (x<=cx+d/2 && x<w) {
                [y,w,x] var pos = 4*(y*w+x);
                [kpTexture,x,y,kpShape,d,cx,cy] var mask = kpTexture(32,x,y,kpShape(32,d,x-cx,y-cy));
                [store32,pixels,pos,kpDeposit,load32,mask,limit,flow,kpNib] store32(pixels,pos,kpDeposit(load32(pixels,pos),mask,limit,flow,kpNib[51]));
                [x] x = x+1;
            }
            [y] y = y+1;
        }
        [cursor,kpDistance,d,step] cursor = cursor+kpDistance(d,step);
    }
    [kpNib] kpNib[32] = 0;
    [data] return data;
}

unverified proc kpPreview(record) uses [kpSwatch,msg,kpInt,store32,brushMix,load32,snapshot,msgV,classOf,vec,releaseImage] {
    [kpSwatch,record] var data = kpSwatch(record,192,44);
    [msg,data] var pixels = msg(data,"mutableBytes");
    [pixels] if (!pixels) { [] return 0; }
    [kpInt,record] var ink = kpInt(record,"erase") ? 4294221460 : 4285975252;
    [] var i = 0;
    [i] while (i<192*44*4) {
        [store32,pixels,i,brushMix,ink,load32] store32(pixels,i,brushMix(4279969581,ink,load32(pixels,i)));
        [i] i = i+4;
    }
    [snapshot,pixels] var ref = snapshot(pixels,192,44);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(96,22,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}

unverified proc kpDigits(n) uses [msg,msg1,classOf] {
    [msg,msg1,classOf,n] return msg(msg1(classOf("NSNumber"),"numberWithInteger:",n),"stringValue");
}
unverified proc kpPicker(parent,index,top) uses [msg,msgV,classOf,vec,msg1,ns,tr,kpCount,kpAt,kpText,kpInt,kpDigits,kpPreview] {
    [msg,msgV,classOf,vec,top] var list = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),
        "initWithFrame:pullsDown:",0,0,0,0,vec(0,top,452,32)),"autorelease");
    [msg1,list,ns,tr] msg1(list,"setAccessibilityLabel:",ns(tr("Krita 筆刷預設","Krita brush presets")));
    [] var i = 0;
    [i,kpCount] while (i<kpCount()) {
        [kpAt,i] var record = kpAt(i);
        [msg1,classOf,kpText,record] var title = msg1(classOf("NSMutableString"),"stringWithString:",kpText(record,"name"));
        [msg1,title,ns,kpInt,record,tr] msg1(title,"appendString:",ns(kpInt(record,"erase") ? tr("  ·  橡皮擦  ","  ·  Eraser  ") : "  ·  "));
        [msg1,title,kpDigits,kpInt,record] msg1(title,"appendString:",kpDigits(kpInt(record,"diameter")));
        [msg1,title,ns] msg1(title,"appendString:",ns(" px  ·  "));
        [msg1,title,kpDigits,kpInt,record] msg1(title,"appendString:",kpDigits(kpInt(record,"opacity")));
        [msg1,title,ns] msg1(title,"appendString:",ns("%"));
        [kpInt,record] if (kpInt(record,"approx")) { [msg1,title,ns,tr] msg1(title,"appendString:",ns(tr("  (近似)","  (approx.)"))); }
        [msg1,list,title] msg1(list,"addItemWithTitle:",title);
        [msg1,list,i,kpPreview,record] msg1(msg1(list,"itemAtIndex:",i),"setImage:",kpPreview(record));
        [i] i = i+1;
    }
    [msg1,list,index,kpCount] msg1(list,"selectItemAtIndex:",index>=0 && index<kpCount() ? index : 0);
    [msg1,parent,list] msg1(parent,"addSubview:",list);
    [list] return list;
}

unverified proc kpLogView(parent,report) uses [msg,msgV,classOf,vec,msg1,ns,tr] {
    [msg,msgV,classOf,vec] var scroll = msg(msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,4,452,142)),"autorelease");
    [msg,msgV,classOf,vec] var log = msg(msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,436,140)),"autorelease");
    [msg1,scroll] msg1(scroll,"setBorderType:",2);
    [msg1,scroll] msg1(scroll,"setHasVerticalScroller:",1);
    [msg1,scroll] msg1(scroll,"setAutohidesScrollers:",1);
    [msg1,log] msg1(log,"setEditable:",0);
    [msg1,log] msg1(log,"setRichText:",0);
    [msg1,log] msg1(log,"setVerticallyResizable:",1);
    [msg1,log] msg1(log,"setHorizontallyResizable:",0);
    [msg1,log] msg1(log,"setAutoresizingMask:",2);
    [msg1,log,ns,tr] msg1(log,"setAccessibilityLabel:",ns(tr("逐項匯入結果","Individual import results")));
    [msg1,log,msgV,classOf,vec] msg1(log,"setFont:",msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(13,0,0,0)));
    [msgV,log,vec] msgV(log,"setTextContainerInset:",0,0,0,0,vec(8,7,0,0));
    [msg1,msg,log] msg1(msg(log,"textContainer"),"setWidthTracksTextView:",1);
    [msg1,log,report] msg1(log,"setString:",report);
    [msg1,scroll,log] msg1(scroll,"setDocumentView:",log);
    [msg1,parent,scroll] msg1(parent,"addSubview:",scroll);
    [] return 1;
}

unverified proc kpConfirmRemove(index) uses [msg,classOf,msg1,ns,tr,kpText,kpAt,kpRemove,kpShelfURL,saveBrushProfile,host,statusTitle] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("從筆刷庫移除這支筆刷？","Remove this brush from the library?")));
    [msg1,alert,kpText,kpAt,index] msg1(alert,"setInformativeText:",kpText(kpAt(index),"name"));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("移除","Remove")));
    [msg,alert] if (msg(alert,"runModal")!=1001) { [] return 0; }
    [kpRemove,index,kpShelfURL] if (kpRemove(index,kpShelfURL(1))) {
        [saveBrushProfile] saveBrushProfile();
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   已移除筆刷","KritaCL   ·   Brush removed"));
    } else {
        [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   移除失敗","KritaCL   ·   Could not remove brush"));
    }
    [] return 1;
}

unverified proc kpBrowse(report,added) uses [kpCount,kpLibrary,msg,classOf,msg1,ns,tr,kpDigits,kpResult,msgV,vec,kpLogView,kpPicker,kpConfirmRemove,kpUse,saveBrushProfile,kpText,kpAt,host,fileTitle] {
    [kpCount,kpLibrary,report,added] var canUse = kpCount() && !kpLibrary[2] && (!report || added>0);
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,classOf,ns,tr] var title = msg1(classOf("NSMutableString"),"stringWithString:",ns(tr("Krita 筆刷庫","Krita Brush Library")));
    [report] if (report) {
        [msg1,title,ns,tr] msg1(title,"appendString:",ns(tr("  ·  新增 ","  ·  Added ")));
        [msg1,title,kpDigits,added] msg1(title,"appendString:",kpDigits(added>0 ? added : 0));
    }
    [msg1,alert,title] msg1(alert,"setMessageText:",title);
    [msg1,alert,ns,kpLibrary,kpResult,added,canUse,tr,report] msg1(alert,"setInformativeText:",ns(kpLibrary[2] ? kpResult(9) : added<0 ? kpResult(10) : canUse ?
        tr("預覽依筆幅縮放。選單顯示筆徑和不透明度。","Previews are scaled to fit. The menu shows diameter and opacity.") :
        report ? tr("已保留原有筆刷。","Your existing brushes were kept.") :
        tr("請從「筆刷」選單匯入 .kpp 或 .bundle。","Import a .kpp or .bundle from the Brush menu.")));
    [report,canUse] var height = (report ? 154 : 0)+(canUse ? 36 : 0);
    [msg,msgV,classOf,vec,height] var parent = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,452,height)),"autorelease");
    [report] if (report) { [kpLogView,parent,report] kpLogView(parent,report); }
    [added,kpCount,kpLibrary] var selected = added>0 ? kpCount()-added : kpLibrary[1]-1;
    [canUse,kpPicker,parent,selected,report] var picker = canUse ? kpPicker(parent,selected,report ? 154 : 0) : 0;
    [height] if (height) { [msg1,alert,parent] msg1(alert,"setAccessoryView:",parent); }
    [picker] if (picker) { [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("使用筆刷","Use Brush"))); }
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("關閉","Close")));
    [picker,report] if (picker && !report) { [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("移除…","Remove…"))); }
    [msg,alert] var choice = msg(alert,"runModal");
    [msg,picker] var index = msg(picker,"indexOfSelectedItem");
    [picker,choice,report] if (picker && choice==1002 && !report) { [kpConfirmRemove,index] return kpConfirmRemove(index); }
    [picker,choice,kpUse,index] if (picker && choice==1000 && kpUse(index,0)) {
        [saveBrushProfile] saveBrushProfile();
        [msg1,ns,kpText,kpAt,index] var caption = msg1(ns("KritaCL   ·   "),"stringByAppendingString:",kpText(kpAt(index),"name"));
        [msg1,host,fileTitle,caption] msg1(host[1],"setTitle:",fileTitle(caption));
    }
    [] return 1;
}

unverified proc kpPanel(importing) uses [paintUp,dismissPickers,state,cursorHide,kpLibrary,msg,classOf,msg1,ns,tr,kpImportURL,kpShelfURL,kpBrowse,host,kpStudio] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [importing,kpStudio] var source = importing==2 ? kpStudio() : 0;
    [importing,kpLibrary] if (importing==1 && !kpLibrary[2]) {
        [msg,classOf] var dialog = msg(classOf("NSOpenPanel"),"openPanel");
        [msg1,classOf,ns] var types = msg1(classOf("NSMutableArray"),"arrayWithObject:",ns("kpp"));
        [msg1,types,ns] msg1(types,"addObject:",ns("bundle"));
        [msg1,dialog,types] msg1(dialog,"setAllowedFileTypes:",types);
        [msg1,dialog] msg1(dialog,"setCanChooseDirectories:",0);
        [msg1,dialog] msg1(dialog,"setAllowsMultipleSelection:",0);
        [msg1,dialog,ns,tr] msg1(dialog,"setPrompt:",ns(tr("匯入筆刷","Import Brushes")));
        [msg1,dialog,ns,tr] msg1(dialog,"setMessage:",ns(tr("選取 Krita 像素筆刷（.kpp）或資源包（.bundle）。","Choose a Krita pixel preset (.kpp) or resource bundle (.bundle).")));
        [msg,dialog] if (msg(dialog,"runModal")==1) { [msg,dialog] source = msg(dialog,"URL"); }
        else { [] importing = -1; }
    }
    [importing,kpLibrary] if (importing>0 && !kpLibrary[2]) {
        [msg,classOf] var report = msg(classOf("NSMutableString"),"string");
        [kpImportURL,source,kpShelfURL,report] var added = kpImportURL(source,kpShelfURL(1),report);
        [kpBrowse,report,added] kpBrowse(report,added);
    }
    [importing,kpLibrary] if (!importing || kpLibrary[2]) { [kpBrowse] kpBrowse(0,0); }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}

unverified proc kpStudio() uses [msg2,msg,classOf,ns] {
    [msg2,msg,classOf,ns] return msg2(msg(classOf("NSBundle"),"mainBundle"),"URLForResource:withExtension:",ns("Studio"),ns("bundle"));
}

// Use a temporary shelf even in an installed app. No preference reads,
// writes or modifications to the user's original library.
unverified proc kpSmoke() uses [msg,classOf,msg1,kpImportURL,kpStudio,kpShelfLoad,kpCount,msgV,vec,kpPicker,kpLogView,kpUse,paintDown,state,paintMove,paintUp,paintUndo,paintRedo,msg2] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var shelf = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg,classOf] var log = msg(classOf("NSMutableString"),"string");
    [kpImportURL,kpStudio,shelf,log,kpShelfLoad,kpCount] var ok = kpImportURL(kpStudio(),shelf,log)==3 && kpShelfLoad(shelf) && kpCount()==3;
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,452,190)),"autorelease");
    [kpPicker,view] var picker = kpPicker(view,0,154);
    [ok,kpLogView,view,log,msg,picker] ok = ok && kpLogView(view,log) && msg(picker,"numberOfItems")==3 && msg(msg(picker,"selectedItem"),"image");
    [] var i = 0;
    [ok,i] while (ok && i<3) {
        [kpUse,i,paintDown,state] ok = kpUse(i,0) && paintDown(80,80,state[0],0,100,0);
        [paintMove] paintMove(220,110);
        [paintUp,ok,paintUndo,paintRedo] ok = paintUp() && ok && paintUndo() && paintRedo();
        [i] i = i+1;
    }
    [msg2,manager,shelf,ok] return msg2(manager,"removeItemAtURL:error:",shelf,0) && ok;
}
