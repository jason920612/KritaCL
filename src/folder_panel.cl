// All ordinary menu actions address the active leaf's direct parent. The
// chooser also reaches outer groups that contain only nested folders.
buffer folderMenus[15];

unverified proc installFolderMenu(layers) uses [menuGroup,menuItem,msg1,msg,classOf,folderMenus] {
    [menuGroup,layers] var menu = menuGroup(layers,"圖層群組");
    [msg1,menu] msg1(menu,"setAutoenablesItems:",0);
    [folderMenus,menuItem,menu] folderMenus[0] = menuItem(menu,"從目前圖層建立群組","g",1048576,340);
    [folderMenus,menuItem,menu] folderMenus[1] = menuItem(menu,"移入上方圖層所在群組","",0,341);
    [folderMenus,menuItem,menu] folderMenus[2] = menuItem(menu,"移入下方圖層所在群組","",0,342);
    [folderMenus,menuItem,menu] folderMenus[3] = menuItem(menu,"移入指定群組…","",0,343);
    [folderMenus,menuItem,menu] folderMenus[4] = menuItem(menu,"將目前圖層移出一級","",0,344);
    [msg1,menu,msg,classOf] msg1(menu,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [folderMenus,menuItem,menu] folderMenus[6] = menuItem(menu,"目前群組屬性…","",0,346);
    [folderMenus,menuItem,menu] folderMenus[7] = menuItem(menu,"顯示或隱藏目前群組","",0,347);
    [folderMenus,menuItem,menu] folderMenus[8] = menuItem(menu,"上移目前群組","",0,348);
    [folderMenus,menuItem,menu] folderMenus[9] = menuItem(menu,"下移目前群組","",0,349);
    [folderMenus,menuItem,menu] folderMenus[10] = menuItem(menu,"以群組下方圖層的 Alpha 遮罩整組","",0,350);
    [folderMenus,menuItem,menu] folderMenus[11] = menuItem(menu,"移除目前群組的遮罩","",0,351);
    [folderMenus,menuItem,menu] folderMenus[5] = menuItem(menu,"解散目前群組並保留圖層","g",1179648,345);
    [msg1,menu,msg,classOf] msg1(menu,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [folderMenus,menuItem,menu] folderMenus[12] = menuItem(menu,"收合或展開目前群組","",0,352);
    [folderMenus,menuItem,menu] folderMenus[13] = menuItem(menu,"展開所有群組","",0,353);
    [folderMenus,menuItem,menu] folderMenus[14] = menuItem(menu,"指定群組操作…","",0,354);
    [] return 1;
}

// A group mask must never become a child of the masked group.
unverified proc folderJoinable(id) uses [folderOf,layerActive,folderMask,folderParent] {
    [layerActive] var active = layerActive();
    [id,folderOf,active] if (!id || folderOf(active)==id) { [] return 0; }
    [id] while (id) {
        [folderMask,id,active] if (folderMask(id)==active+1) { [] return 0; }
        [folderParent,id] id = folderParent(id);
    }
    [] return 1;
}

unverified proc refreshFolderMenu() uses [folderMenus,folderCount,folderOf,layerActive,folderJoinable,folderExists,folderFirst,folderLast,folderMask,folderParent,layerCount,msg1] {
    [folderMenus] if (!folderMenus[0]) { [] return 0; }
    [layerActive] var active = layerActive();
    [folderOf,active] var id = folderOf(active);
    [folderCount] var count = folderCount();
    [msg1,folderMenus,count] msg1(folderMenus[0],"setEnabled:",count<12);
    [msg1,folderMenus,folderJoinable,folderOf,active] msg1(folderMenus[1],"setEnabled:",folderJoinable(folderOf(active+1)));
    [msg1,folderMenus,folderJoinable,folderOf,active] msg1(folderMenus[2],"setEnabled:",folderJoinable(folderOf(active-1)));
    [] var choice = 0;
    [] var i = 1;
    [i,choice] while (i<=12 && !choice) {
        [folderExists,i,folderJoinable] choice = folderExists(i) && folderJoinable(i);
        [i] i = i+1;
    }
    [msg1,folderMenus,choice] msg1(folderMenus[3],"setEnabled:",choice);
    [] i = 4;
    [i] while (i<=12) {
        [msg1,folderMenus,i,id] msg1(folderMenus[i],"setEnabled:",id!=0);
        [i] i = i+1;
    }
    [id] if (id) {
        [folderParent,id] var parent = folderParent(id);
        [folderFirst,id] var below = folderFirst(id)-1;
        [folderLast,id] var above = folderLast(id)+1;
        [msg1,folderMenus,above,parent,folderLast,layerCount] msg1(folderMenus[8],"setEnabled:",above<(parent ? folderLast(parent)+1 : layerCount()));
        [msg1,folderMenus,below,parent,folderFirst] msg1(folderMenus[9],"setEnabled:",below>=(parent ? folderFirst(parent) : 0));
        [msg1,folderMenus,below,folderMask,id] msg1(folderMenus[10],"setEnabled:",below>=0 && folderMask(id)!=below+1);
        [msg1,folderMenus,folderMask,id] msg1(folderMenus[11],"setEnabled:",folderMask(id)!=0);
    }
    [msg1,folderMenus,count] msg1(folderMenus[13],"setEnabled:",count>0);
    [msg1,folderMenus,count] msg1(folderMenus[14],"setEnabled:",count>0);
    [] return 1;
}

// Title is an NSString, so Unicode names never make a lossy round trip
// through a C string. The label is shared with VoiceOver.
unverified proc folderControl(view,y,title,initial) uses [msg,msg1,classOf,ns,msgV,vec] {
    [msg1,classOf,ns,title] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(title));
    [msgV,caption,vec,y] msgV(caption,"setFrame:",0,0,0,0,vec(0,y+1,104,21));
    [msg1,view,caption] msg1(view,"addSubview:",caption);
    [] var input = 0;
    [initial] if (initial) {
        [msg1,classOf,initial] input = msg1(classOf("NSTextField"),"textFieldWithString:",initial);
        [msgV,input,vec,y] msgV(input,"setFrame:",0,0,0,0,vec(108,y,236,25));
    } else {
        [msg,msgV,classOf,vec,y] input = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),
            "initWithFrame:pullsDown:",0,0,0,0,vec(104,y-2,244,28)),"autorelease");
    }
    [input,caption] if (!input || !caption) { [] return 0; }
    [msg1,input,ns,title] msg1(input,"setAccessibilityLabel:",ns(title));
    [msg1,view,input] msg1(view,"addSubview:",input);
    [input] return input;
}
unverified proc folderAccept(alert,view,first,button) uses [msg,msg1,ns] {
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,button] msg1(alert,"addButtonWithTitle:",ns(button));
    [msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,msg,alert,first] msg1(msg(alert,"window"),"setInitialFirstResponder:",first);
    [] return 1;
}

unverified proc folderPanel(id) uses [folderExists,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,vec,ns,folderControl,folderName,folderOpacity,uiValue,folderMode,uiBlendName,folderAccept,transformNumber,cleanLayerName,folderProperties,folderMask,layerName] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("圖層群組屬性"));
    [folderMask,id] var source = folderMask(id);
    [msg1,alert,ns,source,layerName] msg1(alert,"setInformativeText:",source ?
        msg1(ns("群組的 Alpha 遮罩來自圖層「"),"stringByAppendingString:",msg1(layerName(source-1),"stringByAppendingString:",ns("」。"))) :
        ns("先合成組內圖層，再套用整組的不透明度與混合模式。"));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,352,112)),"autorelease");
    [folderControl,view,folderName,id] var field = folderControl(view,77,"群組名稱",folderName(id));
    [folderControl,view,ns,uiValue,folderOpacity,id] var opacity = folderControl(view,42,"不透明度（%）",ns(uiValue(folderOpacity(id),"")));
    [folderControl,view] var modes = folderControl(view,7,"混合模式",0);
    [alert,view,field,opacity,modes] if (!alert || !view || !field || !opacity || !modes) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [msg1,modes,ns,i,uiBlendName] msg1(modes,"addItemWithTitle:",ns(i==1 ? "色彩增值" :
            i==9 ? "顏色加亮" : i==10 ? "顏色加深" : uiBlendName(i)));
        [i] i = i+1;
    }
    [msg1,modes,folderMode,id] msg1(modes,"selectItemAtIndex:",folderMode(id));
    [folderAccept,alert,view,field] folderAccept(alert,view,field,"套用");
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [cleanLayerName,msg,field] var name = cleanLayerName(msg(field,"stringValue"));
        [msg1,name] var bytes = msg1(name,"lengthOfBytesUsingEncoding:",4);
        [transformNumber,opacity] var pct = transformNumber(opacity,0,100);
        [msg,modes] var mode = msg(modes,"indexOfSelectedItem");
        [bytes,pct,mode] if (bytes>0 && bytes<=96 && pct<=100 && mode>=0 && mode<12) {
            [folderProperties,id,name,pct,mode] folderProperties(id,name,pct,mode);
            [] return 1;
        }
        [msg1,alert,ns,pct] msg1(alert,"setInformativeText:",ns(pct>100 ? "請輸入 0 到 100 的整數。" : "名稱不可空白，最多 96 個 UTF-8 位元組。"));
        [msg1,msg,alert,pct,field,opacity] msg1(msg(alert,"window"),"makeFirstResponder:",pct>100 ? opacity : field);
    }
    [] return 1;
}

// Commands that operate on a specific folder rather than on the current
// leaf. They are shared by the menu and the explicit group chooser.
unverified proc folderAction(tag,id) uses [folderExists,folderJoinable,folderJoin,folderReveal,folderDissolve,folderPanel,folderToggle,folderShift,folderFirst,folderBindMask,folderDisclosure,folderFolded] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [tag] if (tag==343) {
        [folderJoinable,id,folderJoin] if (!folderJoinable(id) || !folderJoin(id)) { [] return 0; }
        [folderReveal,id] return folderReveal(id);
    }
    [tag] if (tag==345) {
        [folderDissolve,id] if (!folderDissolve(id)) { [] return 0; }
        [folderFolded,id] folderFolded[id] = 0;
        [] return 1;
    }
    [tag] if (tag==346) { [folderPanel,id] return folderPanel(id); }
    [tag] if (tag==347) { [folderToggle,id] return folderToggle(id); }
    [tag] if (tag==348 || tag==349) { [folderShift,tag,id] return folderShift(id,tag==348 ? 1 : -1); }
    [tag] if (tag==350) {
        [folderFirst,id] var below = folderFirst(id)-1;
        [below,folderBindMask,id] return below>=0 && folderBindMask(id,below);
    }
    [tag] if (tag==351) { [folderBindMask,id] return folderBindMask(id,-1); }
    [tag] if (tag==352) { [folderDisclosure,id] return folderDisclosure(id); }
    [] return 0;
}

// Prefix every name with a stable ID so NSPopUpButton never silently
// merges two groups with identical titles. Menu item tags preserve IDs.
unverified proc chooseFolder(join) uses [folderCount,msg,msg1,msgV,classOf,vec,ns,folderControl,folderName,folderExists,folderJoinable,layerActive,folderOf,folderAccept,folderAction,uiValue,folderDepth] {
    [folderCount] if (!folderCount()) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,join] msg1(alert,"setMessageText:",ns(join ? "移入指定群組" : "指定群組操作"));
    [msg1,alert,ns,join] msg1(alert,"setInformativeText:",ns(join ?
        "目前圖層會移至所選群組中距離最近的一端。不能移入以此圖層為遮罩的群組。" :
        "可直接調整外層群組。解散時會保留組內圖層與子群組。"));
    [msg,msgV,classOf,vec,join] var view = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,352,join ? 42 : 78)),"autorelease");
    [folderControl,view,join] var groups = folderControl(view,join ? 7 : 42,"群組",0);
    [alert,view,groups] if (!alert || !view || !groups) { [] return 0; }
    [folderOf,layerActive] var active = folderOf(layerActive());
    [] var i = 1;
    [i] while (i<=12) {
        [folderExists,i,join,folderJoinable] if (folderExists(i) && (!join || folderJoinable(i))) {
            [msg1,ns,uiValue,i,folderName] var name = msg1(ns(uiValue(i," · ")),"stringByAppendingString:",folderName(i));
            [msg1,groups,name] msg1(groups,"addItemWithTitle:",name);
            [msg,groups] var item = msg(groups,"lastItem");
            [msg1,item,i] msg1(item,"setTag:",i);
            [msg1,item,folderDepth,i] msg1(item,"setIndentationLevel:",folderDepth(i)-1);
            [active,i] if (active==i) { [msg1,groups,item] msg1(groups,"selectItem:",item); }
        }
        [i] i = i+1;
    }
    [msg,groups] if (!msg(groups,"numberOfItems")) { [] return 0; }
    [] var actions = 0;
    [join] if (!join) {
        [folderControl,view] actions = folderControl(view,7,"操作",0);
        [actions] if (!actions) { [] return 0; }
        [] i = 0;
        [i] while (i<8) {
            [msg1,actions,ns,i] msg1(actions,"addItemWithTitle:",ns(i==0 ? "群組屬性…" : i==1 ? "顯示或隱藏群組" :
                i==2 ? "上移群組" : i==3 ? "下移群組" : i==4 ? "以群組下方圖層的 Alpha 遮罩" :
                i==5 ? "移除群組遮罩" : i==6 ? "收合或展開群組" : "解散群組並保留圖層"));
            [i] i = i+1;
        }
    }
    [folderAccept,alert,view,groups,join] folderAccept(alert,view,groups,join ? "移入" : "執行");
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [msg,groups] var selected = msg(msg(groups,"selectedItem"),"tag");
        [msg,actions,join] var action = join ? 343 : 346+msg(actions,"indexOfSelectedItem");
        [folderAction,action,selected] if (folderAction(action==353 ? 345 : action,selected)) { [] return 1; }
        [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("此群組目前無法執行這項操作。請換一個群組或操作。"));
    }
    [] return 1;
}

unverified proc folderCommand(tag) uses [state,paintUp,dismissPickers,cursorHide,layerActive,folderOf,folderCreate,folderReveal,folderAction,folderExit,chooseFolder,folderUIReset] {
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [layerActive] var active = layerActive();
    [tag] if (tag==340) {
        [folderCreate] var id = folderCreate();
        [id,folderReveal] return id && folderReveal(id);
    }
    [tag] if (tag==341 || tag==342) {
        [folderAction,folderOf,active,tag] return folderAction(343,folderOf(active+(tag==341 ? 1 : -1)));
    }
    [tag] if (tag==343 || tag==354) { [chooseFolder,tag] return chooseFolder(tag==343); }
    [tag] if (tag==344) {
        [folderExit] if (!folderExit()) { [] return 0; }
        [folderReveal,folderOf,layerActive] return folderReveal(folderOf(layerActive()));
    }
    [tag] if (tag==353) { [folderUIReset] return folderUIReset(); }
    [folderAction,tag,folderOf,active] return folderAction(tag,folderOf(active));
}
