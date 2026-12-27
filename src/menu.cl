// AppKit actions run on the main thread. The short callback records only
// the selector and sender. Our event loop dispatches after AppKit returns,
// so modal dialogs never nest a document edit inside another transaction.
buffer menuTarget[2];
unverified proc installAction(cls,method,signature) uses [abiCall,symbol,sel,abiActionPtr,utf] {
    [abiCall,symbol,cls,sel,method,abiActionPtr,utf,signature] return abiCall(symbol("class_addMethod"),cls,sel(method),abiActionPtr(),utf(signature),0,0,0);
}
unverified proc menuGroup(bar,title) uses [msg1,msg3,msg,classOf,ns] {
    [msg3,bar,ns,title] var rootItem = msg3(bar,"addItemWithTitle:action:keyEquivalent:",ns(title),0,ns(""));
    [msg1,msg,classOf,ns,title] var group = msg1(msg(classOf("NSMenu"),"alloc"),"initWithTitle:",ns(title));
    [msg1,rootItem,group] msg1(rootItem,"setSubmenu:",group);
    [msg,group] msg(group,"release");
    [group] return group;
}
unverified proc item(group,title,key,mods,tag) uses [msg3,msg1,ns,menuTarget] {
    [msg3,group,ns,title,menuTarget,key] var entry = msg3(group,"addItemWithTitle:action:keyEquivalent:",ns(title),menuTarget[1],ns(key));
    [msg1,entry,menuTarget] msg1(entry,"setTarget:",menuTarget[0]);
    [msg1,entry,mods] msg1(entry,"setKeyEquivalentModifierMask:",mods);
    [msg1,entry,tag] msg1(entry,"setTag:",tag);
    [entry] return entry;
}
unverified proc installMenu() uses [abiCall,symbol,classOf,utf,installAction,menuTarget,msg,sel,host,msg1,menuGroup,item] {
    [abiCall,symbol,classOf,utf] var cls = abiCall(symbol("objc_allocateClassPair"),classOf("NSObject"),utf("KritaCLDelegate"),0,0,0,0,0);
    [cls,installAction] if (!cls || !installAction(cls,"kritaCommand:","v@:@") ||
        !installAction(cls,"windowShouldClose:","B@:@") || !installAction(cls,"applicationShouldTerminate:","Q@:@")) {
        [] return 0;
    }
    [abiCall,symbol,cls] abiCall(symbol("objc_registerClassPair"),cls,0,0,0,0,0,0);
    [menuTarget,msg,cls] menuTarget[0] = msg(cls,"new");
    [menuTarget,sel] menuTarget[1] = sel("kritaCommand:");
    [msg1,host,menuTarget] msg1(host[0],"setDelegate:",menuTarget[0]);
    [msg1,host,menuTarget] msg1(host[1],"setDelegate:",menuTarget[0]);
    [msg,classOf] var bar = msg(classOf("NSMenu"),"new");
    [menuGroup,bar] var app = menuGroup(bar,"KritaCL");
    [item,app] item(app,"結束 KritaCL","q",1048576,4);
    [menuGroup,bar] var file = menuGroup(bar,"檔案");
    [item,file] item(file,"新增畫布","n",1048576,9);
    [item,file] item(file,"開啟 OpenRaster…","o",1179648,8);
    [item,file] item(file,"開啟 KritaCL 分層 KRA…","",0,112);
    [item,file] item(file,"匯入 PNG 或 JPEG 至目前圖層…","o",1048576,5);
    [item,file] item(file,"匯入 KRA 合成圖至目前圖層…","",0,110);
    [item,file] item(file,"儲存分層檔案…","s",1048576,7);
    [item,file] item(file,"匯出 PNG…","s",1572864,3);
    [item,file] item(file,"匯出 JPEG…","s",1179648,6);
    [item,file] item(file,"匯出 KRA 副本（實驗）…","",0,111);
    [item,file] item(file,"匯出逐層動畫 GIF…","",0,113);
    [item,file] item(file,"關閉","w",1048576,4);
    [menuGroup,bar] var edit = menuGroup(bar,"編輯");
    [item,edit] item(edit,"復原","z",1048576,12);
    [item,edit] item(edit,"重做","z",1179648,13);
    [item,edit] item(edit,"剪下","x",1048576,121);
    [item,edit] item(edit,"拷貝","c",1048576,120);
    [item,edit] item(edit,"貼為新圖層","v",1048576,122);
    [item,edit] item(edit,"貼到目前圖層","v",1179648,123);
    [item,edit] item(edit,"清除選取範圍或目前圖層","",0,14);
    [item,edit] item(edit,"全選","a",1048576,81);
    [item,edit] item(edit,"取消選取","d",1048576,82);
    [item,edit] item(edit,"水平翻轉","",0,83);
    [item,edit] item(edit,"垂直翻轉","",0,84);
    [item,edit] item(edit,"順時針旋轉 90°","",0,85);
    [item,edit] item(edit,"逆時針旋轉 90°","",0,86);
    [item,edit] item(edit,"向左移動  ←","",0,87);
    [item,edit] item(edit,"向右移動  →","",0,88);
    [item,edit] item(edit,"向下移動  ↓","",0,89);
    [item,edit] item(edit,"向上移動  ↑","",0,90);
    [menuGroup,bar] var view = menuGroup(bar,"檢視");
    [item,view] item(view,"符合視窗","0",0,17);
    [item,view] item(view,"放大","+",0,18);
    [item,view] item(view,"縮小","-",0,16);
    [item,view] item(view,"僅顯示畫布","",0,19);
    [menuGroup,bar] var tools = menuGroup(bar,"工具");
    [item,tools] item(tools,"圓筆","b",0,31);
    [item,tools] item(tools,"橡皮擦","e",0,34);
    [item,tools] item(tools,"滴管","i",0,54);
    [item,tools] item(tools,"平移","h",0,24);
    [item,tools] item(tools,"填色","f",0,23);
    [item,tools] item(tools,"線性漸層","g",0,25);
    [item,tools] item(tools,"矩形選取","r",0,35);
    [item,tools] item(tools,"直線","l",0,57);
    [item,tools] item(tools,"矩形","u",0,52);
    [item,tools] item(tools,"橢圓","o",0,51);
    [item,tools] item(tools,"切換實心或外框","y",0,36);
    [item,tools] item(tools,"筆跡平滑","v",0,29);
    [menuGroup,bar] var layers = menuGroup(bar,"圖層");
    [item,layers] item(layers,"新增繪圖圖層","",0,130);
    [item,layers] item(layers,"複製圖層","j",1048576,131);
    [item,layers] item(layers,"向下合併兩個正常圖層","e",1048576,132);
    [item,layers] item(layers,"平面化影像","",0,133);
    [item,layers] item(layers,"上移一層","",0,134);
    [item,layers] item(layers,"下移一層","",0,135);
    [item,layers] item(layers,"刪除目前圖層","",0,136);
    [menuGroup,bar] var filters = menuGroup(bar,"濾鏡");
    [item,filters] item(filters,"反相","",0,100);
    [item,filters] item(filters,"灰階","",0,101);
    [item,filters] item(filters,"復古棕褐色","",0,102);
    [item,filters] item(filters,"提高亮度","",0,103);
    [item,filters] item(filters,"降低亮度","",0,104);
    [item,filters] item(filters,"高斯模糊","",0,105);
    [item,filters] item(filters,"銳化","",0,106);
    [menuGroup,bar] var animation = menuGroup(bar,"動畫");
    [item,animation] item(animation,"顯示或隱藏時間軸","t",0,140);
    [item,animation] item(animation,"播放或暫停","p",0,141);
    [item,animation] item(animation,"上一格",",",0,142);
    [item,animation] item(animation,"下一格",".",0,143);
    [item,animation] item(animation,"每秒 6 格","",0,145);
    [item,animation] item(animation,"每秒 12 格","",0,146);
    [item,animation] item(animation,"每秒 24 格","",0,147);
    [item,animation] item(animation,"匯出逐層動畫 GIF…","",0,113);
    [msg1,host,bar] msg1(host[0],"setMainMenu:",bar);
    [msg,bar] msg(bar,"release");
    [] return 1;
}
unverified proc takeAction() uses [darwinIntrinsics,menuTarget,msg] {
    [darwinIntrinsics] var method = darwinIntrinsics[3];
    [method] if (!method) { [] return 0; }
    [darwinIntrinsics] var sender = darwinIntrinsics[4];
    [darwinIntrinsics] darwinIntrinsics[3] = 0;
    [darwinIntrinsics] darwinIntrinsics[4] = 0;
    [method,menuTarget,msg,sender] return method==menuTarget[1] ? msg(sender,"tag") : 4;
}
unverified proc nudge(direction,step) uses [moveLayer,state,paintUp] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [moveLayer,direction,step] return moveLayer(direction==0 ? -step : direction==1 ? step : 0,
        direction==2 ? step : direction==3 ? -step : 0);
}
unverified proc boardEvent(id) uses [paintUp,state,clipboardAction,dismissPickers] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [clipboardAction,id] clipboardAction(id);
    [] return 1;
}
unverified proc layerCommand(id) uses [pauseFrames,paintUp,state,dismissPickers,layerAdd,layerDuplicate,layerMergeDown,layerFlatten,layerShift,layerDelete,msg1,host,ns] {
    [pauseFrames] pauseFrames();
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [id,layerAdd,layerDuplicate,layerMergeDown,layerFlatten,layerShift,layerDelete] var ok = id==0 ? layerAdd() :
        id==1 ? layerDuplicate() : id==2 ? layerMergeDown() : id==3 ? layerFlatten() :
        id==4 ? layerShift(1) : id==5 ? layerShift(-1) : id==6 ? layerDelete() : 0;
    [ok,id] if (!ok && id<=2) {
        [msg1,host,ns,id] msg1(host[1],"setTitle:",ns(id==2 ? "KritaCL   ·   請選擇兩個可見、正常混合且未鎖定的相鄰圖層" :
            "KritaCL   ·   已達十二層上限"));
    }
    [] return 1;
}
unverified proc eventAction(w,h) uses [takeAction,keyEvent,controlAction,flipLayer,rotateLayer,filterLayer,nudge,paintUp,state,boardEvent,layerCommand,timelineCommand,pauseFrames] {
    [takeAction] var tag = takeAction();
    [tag] if (tag>=140 && tag<=147) { [timelineCommand,tag] return timelineCommand(tag-140); }
    [tag] if (tag) { [pauseFrames] pauseFrames(); }
    [tag] if (tag>=130 && tag<=136) { [layerCommand,tag] return layerCommand(tag-130); }
    [tag] if (tag>=120 && tag<=123) { [boardEvent,tag] return boardEvent(tag-120); }
    [tag] if (tag>=110 && tag<=113) { [tag] return tag-100; }
    [tag] if (tag>=81 && tag<=106) {
        [paintUp] paintUp();
        [state] state[10] = 0;
    }
    [tag] if (tag>=100 && tag<=106) { [filterLayer,tag] return filterLayer(tag-100); }
    [tag] if (tag>=87 && tag<=90) { [nudge,tag] return nudge(tag-87,1); }
    [tag] if (tag==85 || tag==86) { [rotateLayer,tag] return rotateLayer(tag==85); }
    [tag] if (tag==81 || tag==82) { [keyEvent,tag,w,h] return keyEvent(tag==81 ? 0 : 2,1048576,w,h); }
    [tag] if (tag==83 || tag==84) { [flipLayer,tag] return flipLayer(tag-83); }
    [tag] if (tag>=20) { [keyEvent,tag,w,h] return keyEvent(tag-20,0,w,h); }
    [tag] if (tag==19) { [keyEvent,w,h] return keyEvent(48,0,w,h); }
    [tag] if (tag>=10) { [controlAction,tag,w,h] return controlAction(tag-10,w,h); }
    [tag] return tag;
}
