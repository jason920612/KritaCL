// AppKit actions run on the main thread. The short callback records only
// the selector and sender. Our event loop dispatches after AppKit returns,
// so modal dialogs never nest a document edit inside another transaction.
buffer menuTarget[2];
buffer brushItems[20];
buffer paperMenu[2];
buffer dockItems[4];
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
unverified proc menuItem(group,title,key,mods,tag) uses [msg3,msg1,ns,menuTarget,brushItems] {
    [msg3,group,ns,title,menuTarget,key] var entry = msg3(group,"addItemWithTitle:action:keyEquivalent:",ns(title),menuTarget[1],ns(key));
    [msg1,entry,menuTarget] msg1(entry,"setTarget:",menuTarget[0]);
    [msg1,entry,mods] msg1(entry,"setKeyEquivalentModifierMask:",mods);
    [msg1,entry,tag] msg1(entry,"setTag:",tag);
    [tag] if (tag>=170 && tag<=183) { [brushItems,tag,entry] brushItems[tag-170] = entry; }
    [tag] if (tag>=320 && tag<=322) { [brushItems,tag,entry] brushItems[tag-306] = entry; }
    [tag] if (tag>=324 && tag<=326) { [brushItems,tag,entry] brushItems[tag-307] = entry; }
    [entry] return entry;
}
unverified proc installDockMenu(view) uses [menuGroup,menuItem,dockItems,msg1,msg,classOf] {
    [menuItem,view,dockItems] dockItems[3] = menuItem(view,"僅顯示畫布","",0,19);
    [menuGroup,view] var panels = menuGroup(view,"面板");
    [menuItem,panels,dockItems] dockItems[0] = menuItem(panels,"色彩","",0,331);
    [menuItem,panels,dockItems] dockItems[1] = menuItem(panels,"筆刷","",0,332);
    [menuItem,panels,dockItems] dockItems[2] = menuItem(panels,"圖層","",0,333);
    [msg1,panels,msg,classOf] msg1(panels,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,panels] menuItem(panels,"全部停靠左側","",0,334);
    [menuItem,panels] menuItem(panels,"左右分欄","",0,335);
    [menuItem,panels] menuItem(panels,"重設面板配置","",0,336);
    [] return 1;
}
// Attached grayscale masks have a separate submenu from the existing
// linked-layer Alpha commands. Tags 390–402 correspond to model IDs 0–12.
buffer opacityItems[13];
unverified proc installOpacityMenu(layers) uses [menuGroup,menuItem,msg,msg1,classOf,opacityItems] {
    [menuGroup,layers] var group = menuGroup(layers,"透明度遮罩  Mask");
    [msg1,group] msg1(group,"setAutoenablesItems:",0);
    [opacityItems,menuItem,group] opacityItems[0] = menuItem(group,"新增白色遮罩  Reveal All","",0,390);
    [opacityItems,menuItem,group] opacityItems[1] = menuItem(group,"新增黑色遮罩  Hide All","",0,391);
    [opacityItems,menuItem,group] opacityItems[2] = menuItem(group,"從選區新增  Add from Selection","",0,392);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group] opacityItems[3] = menuItem(group,"編輯遮罩  Edit Mask","m",1179648,393);
    [opacityItems,menuItem,group] opacityItems[12] = menuItem(group,"單獨檢視遮罩  Show Mask","",0,402);
    [opacityItems,menuItem,group] opacityItems[4] = menuItem(group,"停用遮罩  Disable","",0,394);
    [opacityItems,menuItem,group] opacityItems[5] = menuItem(group,"反相遮罩  Invert","",0,395);
    [opacityItems,menuItem,group] opacityItems[10] = menuItem(group,"填黑隱藏  Fill Black","",0,400);
    [opacityItems,menuItem,group] opacityItems[11] = menuItem(group,"填白顯示  Fill White","",0,401);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group] opacityItems[6] = menuItem(group,"遮罩轉選區  Mask to Selection","",0,396);
    [opacityItems,menuItem,group] opacityItems[9] = menuItem(group,"以選區取代  Replace from Selection","",0,399);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group] opacityItems[7] = menuItem(group,"套用至圖層  Apply Mask","",0,397);
    [opacityItems,menuItem,group] opacityItems[8] = menuItem(group,"移除遮罩  Discard","",0,398);
    [] return 1;
}
unverified proc refreshOpacityMenu() uses [opacityItems,opacityAvailable,opacityEditing,opacitySolo,opacityBadge,layerActive,msg1,ns] {
    [opacityItems] if (!opacityItems[0]) { [] return 0; }
    [] var i = 0;
    [i] while (i<13) {
        [msg1,opacityItems,i,opacityAvailable] msg1(opacityItems[i],"setEnabled:",opacityAvailable(i));
        [i] i = i+1;
    }
    [msg1,opacityItems,opacityEditing] msg1(opacityItems[3],"setState:",opacityEditing());
    [msg1,opacityItems,opacitySolo] msg1(opacityItems[12],"setState:",opacitySolo());
    [msg1,opacityItems,ns,opacityEditing] msg1(opacityItems[3],"setTitle:",ns(opacityEditing() ?
        "結束遮罩編輯  Done" : "編輯遮罩  Edit Mask"));
    [msg1,opacityItems,ns,opacityBadge,layerActive] msg1(opacityItems[4],"setTitle:",ns(opacityBadge(layerActive())==2 ?
        "啟用遮罩  Enable" : "停用遮罩  Disable"));
    [] return 1;
}

unverified proc installMenu() uses [abiCall,symbol,classOf,utf,installAction,menuTarget,msg,sel,host,msg1,menuGroup,menuItem,installSelectionMenu,installDockMenu,installFolderMenu,installOpacityMenu,initURLQueue,paperMenu] {
    [abiCall,symbol,classOf,utf] var cls = abiCall(symbol("objc_allocateClassPair"),classOf("NSObject"),utf("KritaCLDelegate"),0,0,0,0,0);
    [cls,installAction,initURLQueue] if (!cls || !initURLQueue(cls) || !installAction(cls,"kritaCommand:","v@:@") ||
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
    [menuItem,app] menuItem(app,"關於 KritaCL","",0,188);
    [menuItem,app] menuItem(app,"結束 KritaCL","q",1048576,4);
    [menuGroup,bar] var file = menuGroup(bar,"檔案");
    [menuItem,file] menuItem(file,"新增畫布…","n",1048576,9);
    [menuItem,file] menuItem(file,"開啟…","o",1048576,117);
    [menuItem,file] menuItem(file,"開啟範例「山湖暮色」","",0,189);
    [menuItem,file] menuItem(file,"開啟羽化範例「星環夜色」","",0,198);
    [menuItem,file] menuItem(file,"開啟遮罩範例「星海破曉」","",0,199);
    [menuItem,file] menuItem(file,"開啟動畫範例「錦鯉躍水」","",0,193);
    [menuItem,file] menuItem(file,"開啟 OpenRaster…","o",1179648,8);
    [menuItem,file] menuItem(file,"開啟分層 KRA（實驗）…","",0,112);
    [menuItem,file] menuItem(file,"匯入 PNG 或 JPEG 為新圖層…","o",1572864,118);
    [menuItem,file] menuItem(file,"匯入 PNG 或 JPEG 至目前圖層…","",0,5);
    [menuItem,file] menuItem(file,"匯入 KRA 合成圖至目前圖層…","",0,110);
    [menuItem,file] menuItem(file,"儲存目前的 ORA 或 SVG…","s",1048576,116);
    [menuItem,file] menuItem(file,"儲存完整專案 ORA","",0,7);
    [menuItem,file] menuItem(file,"另存完整專案 ORA…","s",1703936,194);
    [menuItem,file] menuItem(file,"匯出 PNG…","s",1572864,3);
    [menuItem,file] menuItem(file,"匯出 JPEG…","s",1179648,6);
    [menuItem,file] menuItem(file,"匯出 KRA 副本（實驗）…","",0,111);
    [menuGroup,file] var output = menuGroup(file,"更多匯出選項");
    [menuItem,output] menuItem(output,"合成 PNG　50%…","",0,220);
    [menuItem,output] menuItem(output,"合成 PNG　200%…","",0,222);
    [menuItem,output] menuItem(output,"合成 JPEG　50%…","",0,223);
    [menuItem,output] menuItem(output,"合成 JPEG　200%…","",0,225);
    [menuItem,output] menuItem(output,"16 位元 TIFF　50%…","",0,226);
    [menuItem,output] menuItem(output,"16 位元 TIFF　100%…","",0,227);
    [menuItem,output] menuItem(output,"16 位元 TIFF　200%…","",0,228);
    [menuItem,output] menuItem(output,"合成透明 PNG　16 位元…","",0,236);
    [menuItem,output] menuItem(output,"目前圖層透明 PNG…","",0,230);
    [menuItem,output] menuItem(output,"目前圖層透明 PNG　200%…","",0,231);
    [menuItem,output] menuItem(output,"選取範圍透明 PNG…","",0,233);
    [menuItem,file] menuItem(file,"匯出逐層動畫 GIF…","",0,113);
    [menuItem,file] menuItem(file,"匯出逐層動畫 PNG（APNG）…","",0,192);
    [menuItem,file] menuItem(file,"顯示自動復原資料夾","",0,161);
    [menuItem,file] menuItem(file,"關閉","w",1048576,4);
    [menuGroup,bar] var edit = menuGroup(bar,"編輯");
    [menuItem,edit] menuItem(edit,"復原","z",1048576,12);
    [menuItem,edit] menuItem(edit,"重做","z",1179648,13);
    [menuItem,edit] menuItem(edit,"剪下","x",1048576,121);
    [menuItem,edit] menuItem(edit,"拷貝","c",1048576,120);
    [menuItem,edit] menuItem(edit,"貼為新圖層","v",1048576,122);
    [menuItem,edit] menuItem(edit,"貼到目前圖層","v",1179648,123);
    [menuItem,edit] menuItem(edit,"清除選取範圍或目前圖層","",0,14);
    [menuItem,edit] menuItem(edit,"全選","a",1048576,81);
    [menuItem,edit] menuItem(edit,"取消選取","d",1048576,82);
    [menuItem,edit] menuItem(edit,"縮放與旋轉選取範圍或圖層…","",0,162);
    [menuItem,edit] menuItem(edit,"水平翻轉","",0,83);
    [menuItem,edit] menuItem(edit,"垂直翻轉","",0,84);
    [menuItem,edit] menuItem(edit,"順時針旋轉 90°","",0,85);
    [menuItem,edit] menuItem(edit,"逆時針旋轉 90°","",0,86);
    [menuItem,edit] menuItem(edit,"向左移動  ←","",0,87);
    [menuItem,edit] menuItem(edit,"向右移動  →","",0,88);
    [menuItem,edit] menuItem(edit,"向下移動  ↓","",0,89);
    [menuItem,edit] menuItem(edit,"向上移動  ↑","",0,90);
    [installSelectionMenu,bar] installSelectionMenu(bar);
    [menuGroup,bar] var imageMenu = menuGroup(bar,"影像");
    [menuItem,imageMenu] menuItem(imageMenu,"調整畫布大小…","",0,300);
    [menuItem,imageMenu] menuItem(imageMenu,"縮放影像…","",0,301);
    [menuItem,imageMenu] menuItem(imageMenu,"裁切至選區邊界","",0,302);
    [menuItem,imageMenu] menuItem(imageMenu,"順時針旋轉 90°","",0,303);
    [menuItem,imageMenu] menuItem(imageMenu,"逆時針旋轉 90°","",0,304);
    [menuItem,imageMenu] menuItem(imageMenu,"旋轉 180°","",0,305);
    [menuItem,imageMenu] menuItem(imageMenu,"水平翻轉影像","",0,306);
    [menuItem,imageMenu] menuItem(imageMenu,"垂直翻轉影像","",0,307);
    [menuGroup,bar] var view = menuGroup(bar,"檢視");
    [menuItem,view] menuItem(view,"符合視窗","0",0,17);
    [menuItem,view] menuItem(view,"放大","+",0,18);
    [menuItem,view] menuItem(view,"縮小","-",0,16);
    [installDockMenu,view] installDockMenu(view);
    [menuItem,view,paperMenu] paperMenu[1] = menuItem(view,"水平鏡像檢視","m",131072,195);
    [menuItem,view] menuItem(view,"檢視向左旋轉 15°","4",0,310);
    [menuItem,view] menuItem(view,"檢視向右旋轉 15°","6",0,311);
    [menuItem,view] menuItem(view,"重設檢視角度","5",0,312);
    [menuItem,view] menuItem(view,"設定檢視角度…","",0,313);
    [menuGroup,bar] var tools = menuGroup(bar,"工具");
    [menuItem,tools] menuItem(tools,"圓筆","b",0,31);
    [menuItem,tools] menuItem(tools,"橡皮擦","e",0,34);
    [menuItem,tools] menuItem(tools,"滴管","i",0,54);
    [menuItem,tools] menuItem(tools,"平移","h",0,24);
    [menuItem,tools] menuItem(tools,"填色","f",0,23);
    [menuItem,tools] menuItem(tools,"線性漸層","g",0,25);
    [menuItem,tools] menuItem(tools,"文字","z",0,26);
    [menuItem,tools] menuItem(tools,"直線","l",0,57);
    [menuItem,tools] menuItem(tools,"矩形","u",0,52);
    [menuItem,tools] menuItem(tools,"橢圓","o",0,51);
    [menuItem,tools] menuItem(tools,"切換實心或外框","y",0,36);
    [menuItem,tools] menuItem(tools,"指定前景色…","c",0,28);
    [menuGroup,bar] var brushBar = menuGroup(bar,"筆刷");
    [menuItem,brushBar] menuItem(brushBar,"從 PNG 匯入筆尖…","",0,184);
    [menuItem,brushBar] menuItem(brushBar,"使用已儲存的筆尖","",0,185);
    [menuItem,brushBar] menuItem(brushBar,"切換筆跡平滑","v",0,29);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,brushBar] menuItem(brushBar,"噴槍","",0,320);
    [menuItem,brushBar] menuItem(brushBar,"混色筆","",0,321);
    [menuItem,brushBar] menuItem(brushBar,"鉛筆","",0,322);
    [menuItem,brushBar] menuItem(brushBar,"進階筆刷設定…","",0,323);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,brushBar] menuItem(brushBar,"水彩筆","",0,324);
    [menuItem,brushBar] menuItem(brushBar,"粒子筆","",0,325);
    [menuItem,brushBar] menuItem(brushBar,"自訂筆","",0,326);
    [menuItem,brushBar] menuItem(brushBar,"特效筆刷設定…","",0,327);
    [menuItem,brushBar] menuItem(brushBar,"編輯自訂筆…","",0,328);
    [menuItem,brushBar] menuItem(brushBar,"匯入 Codelang 筆刷…","",0,329);
    [menuItem,brushBar] menuItem(brushBar,"匯出 Codelang 筆刷…","",0,330);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuGroup,brushBar] var sym = menuGroup(brushBar,"對稱繪製");
    [menuItem,sym] menuItem(sym,"關閉","",0,170);
    [menuItem,sym] menuItem(sym,"左右鏡射","",0,171);
    [menuItem,sym] menuItem(sym,"上下鏡射","",0,172);
    [menuItem,sym] menuItem(sym,"四向鏡射","",0,173);
    [menuGroup,brushBar] var response = menuGroup(brushBar,"壓力曲線");
    [menuItem,response] menuItem(response,"線性","",0,174);
    [menuItem,response] menuItem(response,"輕壓","",0,175);
    [menuItem,response] menuItem(response,"重壓","",0,176);
    [menuGroup,brushBar] var spacing = menuGroup(brushBar,"筆印間距");
    [menuItem,spacing] menuItem(spacing,"連續","",0,177);
    [menuItem,spacing] menuItem(spacing,"筆徑的 50%","",0,178);
    [menuItem,spacing] menuItem(spacing,"筆徑的 100%","",0,179);
    [menuItem,spacing] menuItem(spacing,"筆徑的 150%","",0,180);
    [menuGroup,brushBar] var smooth = menuGroup(brushBar,"平滑程度");
    [menuItem,smooth] menuItem(smooth,"關閉","",0,181);
    [menuItem,smooth] menuItem(smooth,"標準","",0,182);
    [menuItem,smooth] menuItem(smooth,"加強","",0,183);
    [menuGroup,bar] var layers = menuGroup(bar,"圖層");
    [menuItem,layers] menuItem(layers,"上一個混合模式","[",131072,196);
    [menuItem,layers] menuItem(layers,"下一個混合模式","]",131072,197);
    [menuItem,layers,paperMenu] paperMenu[0] = menuItem(layers,"透明背景","",0,190);
    [menuItem,layers] menuItem(layers,"新增繪圖圖層","",0,130);
    [menuItem,layers] menuItem(layers,"重新命名目前圖層…","",0,137);
    [menuItem,layers] menuItem(layers,"複製圖層","j",1048576,131);
    [menuItem,layers] menuItem(layers,"向下合併兩個正常圖層","e",1048576,132);
    [menuItem,layers] menuItem(layers,"平面化影像","",0,133);
    [menuItem,layers] menuItem(layers,"上移一層","",0,134);
    [menuItem,layers] menuItem(layers,"下移一層","",0,135);
    [menuItem,layers] menuItem(layers,"刪除目前圖層","",0,136);
    [installFolderMenu,layers] installFolderMenu(layers);
    [installOpacityMenu,layers] installOpacityMenu(layers);
    [menuItem,layers] menuItem(layers,"以下一層的 Alpha 遮罩目前圖層","",0,150);
    [menuItem,layers] menuItem(layers,"解除下層 Alpha 遮罩連結","",0,151);
    [menuItem,layers] menuItem(layers,"將目前圖層加入 A 連動組","",0,152);
    [menuItem,layers] menuItem(layers,"將目前圖層加入 B 連動組","",0,153);
    [menuItem,layers] menuItem(layers,"將目前圖層加入 C 連動組","",0,154);
    [menuItem,layers] menuItem(layers,"移出連動組","",0,155);
    [menuItem,layers] menuItem(layers,"連動顯示或隱藏組內圖層","",0,156);
    [menuGroup,bar] var filters = menuGroup(bar,"濾鏡");
    [menuItem,filters] menuItem(filters,"16 位元原圖調色…","",0,186);
    [menuItem,filters] menuItem(filters,"反相","",0,100);
    [menuItem,filters] menuItem(filters,"灰階","",0,101);
    [menuItem,filters] menuItem(filters,"復古棕褐色","",0,102);
    [menuItem,filters] menuItem(filters,"提高亮度","",0,103);
    [menuItem,filters] menuItem(filters,"降低亮度","",0,104);
    [menuItem,filters] menuItem(filters,"高斯模糊","",0,105);
    [menuItem,filters] menuItem(filters,"銳化","",0,106);
    [menuGroup,bar] var vectors = menuGroup(bar,"向量");
    [menuItem,vectors] menuItem(vectors,"切換向量繪製","k",0,60);
    [menuItem,vectors] menuItem(vectors,"選取與編輯物件","m",0,66);
    [menuItem,vectors] menuItem(vectors,"開啟 KritaCL 向量 SVG…","",0,115);
    [menuItem,vectors] menuItem(vectors,"儲存向量 SVG…","",0,114);
    [menuItem,vectors] menuItem(vectors,"轉為新點陣圖層並保留向量原稿","",0,160);
    [menuGroup,bar] var animation = menuGroup(bar,"動畫");
    [menuItem,animation] menuItem(animation,"顯示或隱藏時間軸","t",0,140);
    [menuItem,animation] menuItem(animation,"播放或暫停","p",0,141);
    [menuItem,animation] menuItem(animation,"上一格",",",0,142);
    [menuItem,animation] menuItem(animation,"下一格",".",0,143);
    [menuItem,animation] menuItem(animation,"切換洋蔥皮預覽（前紅後藍）","",0,148);
    [menuItem,animation] menuItem(animation,"切換播放方向（正向、反向、來回）","",0,149);
    [menuItem,animation] menuItem(animation,"切換循環或單次播放","",0,187);
    [menuItem,animation] menuItem(animation,"設定目前圖層的停留時間…","",0,191);
    [menuItem,animation] menuItem(animation,"每秒 6 格","",0,145);
    [menuItem,animation] menuItem(animation,"每秒 12 格","",0,146);
    [menuItem,animation] menuItem(animation,"每秒 24 格","",0,147);
    [menuItem,animation] menuItem(animation,"匯出逐層動畫 GIF…","",0,113);
    [menuItem,animation] menuItem(animation,"匯出逐層動畫 PNG（APNG）…","",0,192);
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
unverified proc nudge(direction,step) uses [moveLayer,state,paintUp,vectorEditing,vectorSelected,vectorMove,viewNudge,opacityEditing] {
    [state,opacityEditing] if (state[10]==7 || state[10]==8 || opacityEditing()) { [] return 0; }
    [viewNudge,direction,step] var dx = viewNudge(direction,step,0);
    [viewNudge,direction,step] var dy = viewNudge(direction,step,1);
    [vectorEditing] if (vectorEditing()) {
        [vectorSelected,state] if (vectorSelected()<0 || state[10]) { [] return 0; }
        [vectorMove,dx,dy] return vectorMove(dx,dy);
    }
    [paintUp] paintUp();
    [state] state[10] = 0;
    [moveLayer,dx,dy] return moveLayer(dx,dy);
}
unverified proc boardEvent(id) uses [paintUp,state,clipboardAction,dismissPickers,opacityEditing] {
    [id,opacityEditing] if (id && opacityEditing()) { [] return 0; }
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
unverified proc brushCommand(id) uses [paintUp,state,setBrushSymmetry,setPressureCurve,setBrushSpacing,setSmoothLevel] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [id] if (id<4) { [setBrushSymmetry,id] setBrushSymmetry(id); }
    else {
        [id] if (id<7) { [setPressureCurve,id] setPressureCurve(id-4); }
        else {
            [id] if (id<11) { [setBrushSpacing,id] setBrushSpacing(50*(id-7)); }
            else { [setSmoothLevel,id] setSmoothLevel(id-11); }
        }
    }
    [] return 1;
}
// A preset always restores all three expanded panels. While Tab is
// active, change only the layout for the next return to the workspace.
unverified proc dockCommand(tag,w,h) uses [state,dismissPickers,dockLeft,dockRight,dockToggle,dockReset,dockMove,dockReframe] {
    [tag] if (tag<331 || tag>336) { [] return 0; }
    [state] if (state[10] && state[10]!=4 && state[10]!=9) { [] return 0; }
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [dockLeft] var oldLeft = dockLeft();
    [dockRight] var oldRight = dockRight();
    [tag] if (tag<=333) {
        [dockToggle,tag] dockToggle(tag-331);
    } else {
        [dockReset] dockReset();
        [tag] if (tag<336) {
            [dockMove] dockMove(0,1,-1);
            [dockMove] dockMove(1,1,-1);
            [tag] if (tag==334) { [dockMove] dockMove(2,1,-1); }
        }
    }
    [state] state[17] = 0;
    [state] if (!state[14]) { [dockReframe,w,h,oldLeft,oldRight] dockReframe(w,h,oldLeft,oldRight); }
    [] return 1;
}
unverified proc refreshBrushMenu() uses [refreshOpacityMenu,refreshSelectionMenu,refreshFolderMenu,brushStyle,brushItems,brushSymmetry,pressureCurve,brushSpacing,smoothLevel,msg1,paperMenu,transparentPaper,mirroredView,dockItems,state,dockShown] {
    [refreshOpacityMenu] refreshOpacityMenu();
    [refreshSelectionMenu] refreshSelectionMenu();
    [refreshFolderMenu] refreshFolderMenu();
    [msg1,dockItems,state] msg1(dockItems[3],"setState:",state[14]);
    [msg1,dockItems,dockShown] msg1(dockItems[0],"setState:",dockShown(0));
    [msg1,dockItems,dockShown] msg1(dockItems[1],"setState:",dockShown(1));
    [msg1,dockItems,dockShown] msg1(dockItems[2],"setState:",dockShown(2));
    [msg1,paperMenu,mirroredView] msg1(paperMenu[1],"setState:",mirroredView());
    [msg1,paperMenu,transparentPaper] msg1(paperMenu[0],"setState:",transparentPaper());
    [] var i = 0;
    [i] while (i<20) {
        [i,brushSymmetry,pressureCurve,brushSpacing,smoothLevel,brushStyle] var active = i<4 ? brushSymmetry()==i :
            i<7 ? pressureCurve()==i-4 : i<11 ? brushSpacing()==50*(i-7) :
            i<14 ? smoothLevel()==i-11 : brushStyle()==i-9;
        [msg1,brushItems,i,active] msg1(brushItems[i],"setState:",active);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc eventAction(w,h) uses [takeAction,state,blendPopup,dismissPickers,menuCommand] {
    [takeAction] var tag = takeAction();
    [tag] if (!tag) { [] return 0; }
    // A native menu interrupts a panel drag. Erase its insertion guide
    // even when the chosen action is a no-op (e.g. Undo on a clean page).
    [state,blendPopup] var redraw = state[10]==9 || blendPopup[0];
    [state] if (state[10]==9) { [state] state[10] = 0; }
    [redraw] if (redraw) { [dismissPickers] dismissPickers(); }
    [menuCommand,tag,w,h] var result = menuCommand(tag,w,h);
    [redraw,result] return redraw && result<=2 ? 1 : result;
}
unverified proc menuCommand(tag,w,h) uses [opacityUI,opacityEditing,selectionCommand,folderCommand,useEnginePreset,advancedPanel,effectPanel,brushEditor,brushFilePanel,turnView,viewAnglePanel,canvasCommand,dockCommand,keyEvent,controlAction,flipLayer,rotateLayer,filterLayer,nudge,paintUp,state,boardEvent,layerCommand,timelineCommand,pauseFrames,bindMask,layerActive,assignGroup,toggleGroup,leaveVectorMode,vectorRasterize,vectorMode,brushCommand,showDrafts,transformPanel,renameLayerPanel,gradePanel,importTipPanel,useSavedTip,msg1,host,ns,refreshBrushMenu,togglePaper,holdPanel,toggleMirrorView,cycleBlend] {
    [tag] if (tag==187) { [timelineCommand] return timelineCommand(22); }
    [tag] if (tag>=140 && tag<=149) { [timelineCommand,tag] return timelineCommand(tag-140); }
    [pauseFrames] pauseFrames();
    [tag] if (tag>=390 && tag<=402) { [opacityUI,tag] return opacityUI(tag-390); }
    [tag,opacityEditing] if (opacityEditing() && (tag==5 || tag==110 || tag==160 || tag==162 || tag==186 ||
        tag==327 || (tag>=83 && tag<=90) || (tag>=100 && tag<=106))) { [] return 0; }
    [tag] if (tag>=370 && tag<=387) { [selectionCommand,tag,w,h] return selectionCommand(tag,w,h); }
    [tag] if (tag>=340 && tag<=354) { [folderCommand,tag] return folderCommand(tag); }
    [tag] if (tag>=331 && tag<=336) { [dockCommand,tag,w,h] return dockCommand(tag,w,h); }
    [tag] if (tag>=320 && tag<=322) { [useEnginePreset,tag] return useEnginePreset(tag-315); }
    [tag] if (tag==323) { [advancedPanel] return advancedPanel(); }
    [tag] if (tag>=324 && tag<=326) { [useEnginePreset,tag] return useEnginePreset(tag-316); }
    [tag] if (tag==327) { [effectPanel] return effectPanel(); }
    [tag] if (tag==328) { [brushEditor] return brushEditor(); }
    [tag] if (tag==329 || tag==330) { [brushFilePanel,tag] return brushFilePanel(tag==330); }
    [tag] if (tag>=310 && tag<=312) { [turnView,tag,w,h] return turnView(tag==310 ? -15 : tag==311 ? 15 : 0,w,h); }
    [tag] if (tag==313) { [viewAnglePanel,w,h] return viewAnglePanel(w,h); }
    [tag] if (tag>=300 && tag<=307) { [canvasCommand,tag,w,h] return canvasCommand(tag-300,w,h); }
    [tag] if (tag>=170 && tag<=183) { [brushCommand,tag] return brushCommand(tag-170); }
    [tag] if (tag==188) { [msg1,host] msg1(host[0],"orderFrontStandardAboutPanel:",0); [] return 1; }
    [tag] if (tag==194) { [] return 41; }
    [tag] if (tag==196 || tag==197) { [cycleBlend,tag] return cycleBlend(tag==196 ? -1 : 1); }
    [tag] if (tag==195) { [toggleMirrorView] return toggleMirrorView(); }
    [tag] if (tag==199) { [] return 43; }
    [tag] if (tag==198) { [] return 42; }
    [tag] if (tag==193) { [] return 39; }
    [tag] if (tag==192) { [] return 38; }
    [tag] if (tag==191) { [holdPanel] holdPanel(); [] return 1; }
    [tag] if (tag==190) {
        [paintUp] paintUp();
        [state] state[10] = 0;
        [togglePaper] return togglePaper();
    }
    [tag] if (tag==189) { [] return 19; }
    [tag] if (tag==186) { [gradePanel] gradePanel(); [] return 1; }
    [tag] if (tag==184 || tag==185) {
        [paintUp] paintUp();
        [state] state[10] = 0;
        [tag,importTipPanel,useSavedTip] var loaded = tag==184 ? importTipPanel() : useSavedTip();
        [loaded] if (loaded==1) {
            [leaveVectorMode] leaveVectorMode();
            [state] state[3] = 0;
            [state] state[26] = 0;
            [refreshBrushMenu] refreshBrushMenu();
            [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   已選用自訂筆尖"));
        } else {
            [loaded,tag] if (loaded<0 || tag==185) {
                [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   請匯入有透明度或明暗變化的 PNG 筆尖"));
            }
        }
        [] return 1;
    }
    [tag] if (tag==137) { [renameLayerPanel] renameLayerPanel(); [] return 1; }
    [tag] if (tag==163) { [keyEvent,w,h] return keyEvent(15,131072,w,h); }
    [tag] if (tag==117 || tag==118) { [tag] return tag-101; }
    [tag] if (tag==116) { [vectorMode] return vectorMode() ? 14 : 7; }
    [tag] if (tag==162) { [transformPanel] transformPanel(); [] return 1; }
    [tag] if (tag==161) { [showDrafts] showDrafts(); [] return 1; }
    [tag] if (tag==160) {
        [vectorRasterize] if (vectorRasterize()) { [leaveVectorMode] leaveVectorMode(); }
        [] return 1;
    }
    [tag] if (tag>=220 && tag<238) { [tag] return tag-200; }
    [tag] if (tag==150) { [layerActive,bindMask] return layerActive()>0 ? bindMask(layerActive()-1) : 0; }
    [tag] if (tag==151) { [bindMask] return bindMask(-1); }
    [tag] if (tag>=152 && tag<=155) { [assignGroup,tag] return assignGroup(tag==155 ? 0 : tag-151); }
    [tag] if (tag==156) { [toggleGroup] return toggleGroup(); }
    [tag] if (tag>=130 && tag<=136) { [layerCommand,tag] return layerCommand(tag-130); }
    [tag] if (tag>=120 && tag<=123) { [boardEvent,tag] return boardEvent(tag-120); }
    [tag] if (tag>=110 && tag<=115) { [tag] return tag-100; }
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
