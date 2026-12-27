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
unverified proc installDockMenu(view) uses [menuGroup,menuItem,dockItems,msg1,msg,classOf,tr] {
    [menuItem,view,dockItems,tr] dockItems[3] = menuItem(view,tr("僅顯示畫布","Canvas Only"),"",0,19);
    [menuGroup,view,tr] var panels = menuGroup(view,tr("面板","Panels"));
    [menuItem,panels,dockItems,tr] dockItems[0] = menuItem(panels,tr("色彩","Color"),"",0,331);
    [menuItem,panels,dockItems,tr] dockItems[1] = menuItem(panels,tr("筆刷","Brush"),"",0,332);
    [menuItem,panels,dockItems,tr] dockItems[2] = menuItem(panels,tr("圖層","Layers"),"",0,333);
    [msg1,panels,msg,classOf] msg1(panels,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,panels,tr] menuItem(panels,tr("全部停靠左側","Dock All on the Left"),"",0,334);
    [menuItem,panels,tr] menuItem(panels,tr("左右分欄","Split Left and Right"),"",0,335);
    [menuItem,panels,tr] menuItem(panels,tr("重設面板配置","Reset Panel Layout"),"",0,336);
    [] return 1;
}
// Attached grayscale masks have a separate submenu from the existing
// linked-layer Alpha commands. Tags 390–402 correspond to model IDs 0–12.
buffer opacityItems[13];
unverified proc installOpacityMenu(layers) uses [menuGroup,menuItem,msg,msg1,classOf,opacityItems,tr] {
    [menuGroup,layers,tr] var group = menuGroup(layers,tr("透明度遮罩  Mask","Transparency Mask"));
    [msg1,group] msg1(group,"setAutoenablesItems:",0);
    [opacityItems,menuItem,group,tr] opacityItems[0] = menuItem(group,tr("新增白色遮罩  Reveal All","Add White Mask (Reveal All)"),"",0,390);
    [opacityItems,menuItem,group,tr] opacityItems[1] = menuItem(group,tr("新增黑色遮罩  Hide All","Add Black Mask (Hide All)"),"",0,391);
    [opacityItems,menuItem,group,tr] opacityItems[2] = menuItem(group,tr("從選區新增  Add from Selection","Add from Selection"),"",0,392);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group,tr] opacityItems[3] = menuItem(group,tr("編輯遮罩  Edit Mask","Edit Mask"),"m",1179648,393);
    [opacityItems,menuItem,group,tr] opacityItems[12] = menuItem(group,tr("單獨檢視遮罩  Show Mask","Show Mask Alone"),"",0,402);
    [opacityItems,menuItem,group,tr] opacityItems[4] = menuItem(group,tr("停用遮罩  Disable","Disable Mask"),"",0,394);
    [opacityItems,menuItem,group,tr] opacityItems[5] = menuItem(group,tr("反相遮罩  Invert","Invert Mask"),"",0,395);
    [opacityItems,menuItem,group,tr] opacityItems[10] = menuItem(group,tr("填黑隱藏  Fill Black","Fill Black to Hide"),"",0,400);
    [opacityItems,menuItem,group,tr] opacityItems[11] = menuItem(group,tr("填白顯示  Fill White","Fill White to Reveal"),"",0,401);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group,tr] opacityItems[6] = menuItem(group,tr("遮罩轉選區  Mask to Selection","Mask to Selection"),"",0,396);
    [opacityItems,menuItem,group,tr] opacityItems[9] = menuItem(group,tr("以選區取代  Replace from Selection","Replace Mask from Selection"),"",0,399);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [opacityItems,menuItem,group,tr] opacityItems[7] = menuItem(group,tr("套用至圖層  Apply Mask","Apply Mask"),"",0,397);
    [opacityItems,menuItem,group,tr] opacityItems[8] = menuItem(group,tr("移除遮罩  Discard","Discard Mask"),"",0,398);
    [] return 1;
}
unverified proc refreshOpacityMenu() uses [opacityItems,opacityAvailable,opacityEditing,opacitySolo,opacityBadge,layerActive,msg1,ns,tr] {
    [opacityItems] if (!opacityItems[0]) { [] return 0; }
    [] var i = 0;
    [i] while (i<13) {
        [msg1,opacityItems,i,opacityAvailable] msg1(opacityItems[i],"setEnabled:",opacityAvailable(i));
        [i] i = i+1;
    }
    [msg1,opacityItems,opacityEditing] msg1(opacityItems[3],"setState:",opacityEditing());
    [msg1,opacityItems,opacitySolo] msg1(opacityItems[12],"setState:",opacitySolo());
    [msg1,opacityItems,ns,opacityEditing,tr] msg1(opacityItems[3],"setTitle:",ns(opacityEditing() ?
        tr("結束遮罩編輯  Done","Done Editing Mask") : tr("編輯遮罩  Edit Mask","Edit Mask")));
    [msg1,opacityItems,ns,opacityBadge,layerActive,tr,opacityEditing] msg1(opacityItems[4],"setTitle:",ns(!opacityEditing() && opacityBadge(layerActive())==2 ?
        tr("啟用遮罩  Enable","Enable Mask") : tr("停用遮罩  Disable","Disable Mask")));
    [] return 1;
}

// The delegate and the Finder open queue outlive any one menu bar.
// Only dispose an unregistered class. Successful registration is permanent.
unverified proc installMenuTarget() uses [menuTarget,abiCall,symbol,classOf,utf,installAction,initURLQueue,msg,sel] {
    [menuTarget] if (menuTarget[0]) { [] return 1; }
    [abiCall,symbol,classOf,utf] var cls = abiCall(symbol("objc_allocateClassPair"),classOf("NSObject"),utf("KritaCLDelegate"),0,0,0,0,0);
    [cls] if (!cls) { [] return 0; }
    [cls,installAction,initURLQueue] if (!installAction(cls,"kritaCommand:","v@:@") ||
        !installAction(cls,"windowShouldClose:","B@:@") || !installAction(cls,"applicationShouldTerminate:","Q@:@") ||
        !initURLQueue(cls)) {
        [abiCall,symbol,cls] abiCall(symbol("objc_disposeClassPair"),cls,0,0,0,0,0,0);
        [] return 0;
    }
    [abiCall,symbol,cls] abiCall(symbol("objc_registerClassPair"),cls,0,0,0,0,0,0);
    [menuTarget,msg,cls] menuTarget[0] = msg(cls,"new");
    [menuTarget,sel] menuTarget[1] = sel("kritaCommand:");
    [menuTarget] return menuTarget[0]!=0;
}

unverified proc installMenu() uses [installMenuTarget,menuTarget,msg,msg1,classOf,host,menuGroup,menuItem,tr,english,installSelectionMenu,installDockMenu,installFolderMenu,installOpacityMenu,paperMenu,state,refreshBrushMenu,installSourceMenu] {
    [installMenuTarget] if (!installMenuTarget()) { [] return 0; }
    [msg,host,menuTarget] if (msg(host[0],"delegate")!=menuTarget[0]) {
        [msg1,host,menuTarget] msg1(host[0],"setDelegate:",menuTarget[0]);
    }
    [msg,host,menuTarget] if (msg(host[1],"delegate")!=menuTarget[0]) {
        [msg1,host,menuTarget] msg1(host[1],"setDelegate:",menuTarget[0]);
    }
    [msg,classOf] var bar = msg(classOf("NSMenu"),"new");
    [bar] if (!bar) { [] return 0; }
    [menuGroup,bar] var app = menuGroup(bar,"KritaCL");
    [menuItem,app,tr] menuItem(app,tr("關於 KritaCL","About KritaCL"),"",0,188);
    [msg1,app,msg,classOf] msg1(app,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuGroup,app] var language = menuGroup(app,"語言  Language");
    [msg1,menuItem,language,english] msg1(menuItem(language,"繁體中文","",0,410),"setState:",!english());
    [msg1,menuItem,language,english] msg1(menuItem(language,"English","",0,411),"setState:",english());
    [msg1,app,msg,classOf] msg1(app,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,app,tr] menuItem(app,tr("結束 KritaCL","Quit KritaCL"),"q",1048576,4);
    [menuGroup,bar,tr] var file = menuGroup(bar,tr("檔案","File"));
    [menuItem,file,tr] menuItem(file,tr("新增畫布…","New Canvas…"),"n",1048576,9);
    [menuItem,file,tr] menuItem(file,tr("開啟…","Open…"),"o",1048576,117);
    [menuItem,file,tr] menuItem(file,tr("開啟範例「山湖暮色」","Open Example “Mountain Lake at Dusk”"),"",0,189);
    [menuItem,file,tr] menuItem(file,tr("開啟羽化範例「星環夜色」","Open Feathering Example “Night Halo”"),"",0,198);
    [menuItem,file,tr] menuItem(file,tr("開啟遮罩範例「星海破曉」","Open Mask Example “Starlit Dawn”"),"",0,199);
    [menuItem,file,tr] menuItem(file,tr("開啟效果遮罩範例「旅行手札」","Open Effect Mask Example “Postcard”"),"",0,491);
    [menuItem,file,tr] menuItem(file,tr("開啟上色遮罩範例「彗星信差」","Open Colorize Mask Example “Comet Courier”"),"",0,495);
    [menuItem,file,tr] menuItem(file,tr("開啟連動圖層範例「風中的鯉魚旗」","Open Clone Layer Example “Carp in the Wind”"),"",0,509);
    [menuItem,file,tr] menuItem(file,tr("開啟漸層範例「極光之夜」","Open Gradient Example “Northern Lights”"),"",0,471);
    [menuItem,file,tr] menuItem(file,tr("開啟貝茲曲線範例「雲間鶴影」","Open Bézier Example “Crane at Dawn”"),"",0,466);
    [menuItem,file,tr] menuItem(file,tr("開啟濾鏡圖層範例「暮色雙調」","Open Filter Example “Two-Tone Dusk”"),"",0,442);
    [menuItem,file,tr] menuItem(file,tr("開啟自由變形範例「衛星移位」","Open Free Transform Example “Moving Moons”"),"",0,421);
    [menuItem,file,tr] menuItem(file,tr("開啟動畫範例「錦鯉躍水」","Open Animation Example “Leaping Koi”"),"",0,193);
    [menuItem,file,tr] menuItem(file,tr("開啟 OpenRaster…","Open ORA (OpenRaster)…"),"o",1179648,8);
    [menuItem,file,tr] menuItem(file,tr("開啟分層 KRA（實驗）…","Open Layered KRA (Experimental)…"),"",0,112);
    [menuItem,file,tr] menuItem(file,tr("開啟分層 PSD…","Open Layered PSD…"),"",0,430);
    [menuItem,file,tr] menuItem(file,tr("開啟 PSD 合成圖…","Open PSD Composite…"),"",0,431);
    [menuItem,file,tr] menuItem(file,tr("匯入 PNG 或 JPEG 為新圖層…","Import PNG or JPEG as New Layer…"),"o",1572864,118);
    [menuItem,file,tr] menuItem(file,tr("匯入 PNG 或 JPEG 至目前圖層…","Import PNG or JPEG into Current Layer…"),"",0,5);
    [menuItem,file,tr] menuItem(file,tr("匯入 KRA 合成圖至目前圖層…","Import KRA Composite into Current Layer…"),"",0,110);
    [menuItem,file,tr] menuItem(file,tr("儲存目前文件…","Save Current Document…"),"s",1048576,116);
    [menuItem,file,tr] menuItem(file,tr("儲存繪圖專案","Save Painting Project"),"",0,7);
    [menuItem,file,tr] menuItem(file,tr("另存完整專案 ORA…","Save Full ORA Project As…"),"s",1703936,194);
    [menuItem,file,tr] menuItem(file,tr("匯出 PNG…","Export PNG…"),"s",1572864,3);
    [menuItem,file,tr] menuItem(file,tr("匯出 JPEG…","Export JPEG…"),"s",1179648,6);
    [menuItem,file,tr] menuItem(file,tr("匯出 KRA 副本（實驗）…","Export KRA Copy (Experimental)…"),"",0,111);
    [menuItem,file,tr] menuItem(file,tr("匯出分層 PSD 副本…","Export Layered PSD Copy…"),"",0,432);
    [menuGroup,file,tr] var output = menuGroup(file,tr("更多匯出選項","More Export Options"));
    [menuItem,output,tr] menuItem(output,tr("合成 PNG　50%…","Composite PNG at 50%…"),"",0,220);
    [menuItem,output,tr] menuItem(output,tr("合成 PNG　200%…","Composite PNG at 200%…"),"",0,222);
    [menuItem,output,tr] menuItem(output,tr("合成 JPEG　50%…","Composite JPEG at 50%…"),"",0,223);
    [menuItem,output,tr] menuItem(output,tr("合成 JPEG　200%…","Composite JPEG at 200%…"),"",0,225);
    [menuItem,output,tr] menuItem(output,tr("16 位元 TIFF　50%…","16-Bit TIFF at 50%…"),"",0,226);
    [menuItem,output,tr] menuItem(output,tr("16 位元 TIFF　100%…","16-Bit TIFF at 100%…"),"",0,227);
    [menuItem,output,tr] menuItem(output,tr("16 位元 TIFF　200%…","16-Bit TIFF at 200%…"),"",0,228);
    [menuItem,output,tr] menuItem(output,tr("合成透明 PNG　16 位元…","16-Bit Transparent Composite PNG…"),"",0,236);
    [menuItem,output,tr] menuItem(output,tr("目前圖層透明 PNG…","Current Layer as Transparent PNG…"),"",0,230);
    [menuItem,output,tr] menuItem(output,tr("目前圖層透明 PNG　200%…","Current Layer as Transparent PNG at 200%…"),"",0,231);
    [menuItem,output,tr] menuItem(output,tr("選取範圍透明 PNG…","Selection as Transparent PNG…"),"",0,233);
    [menuItem,file,tr] menuItem(file,tr("匯出逐層動畫 GIF…","Export Layers as Animated GIF…"),"",0,113);
    [menuItem,file,tr] menuItem(file,tr("匯出逐層動畫 PNG（APNG）…","Export Layers as Animated PNG (APNG)…"),"",0,192);
    [menuItem,file,tr] menuItem(file,tr("顯示自動復原資料夾","Show Recovery Folder"),"",0,161);
    [menuItem,file,tr] menuItem(file,tr("關閉","Close"),"w",1048576,4);
    [menuGroup,bar,tr] var edit = menuGroup(bar,tr("編輯","Edit"));
    [menuItem,edit,tr] menuItem(edit,tr("復原","Undo"),"z",1048576,12);
    [menuItem,edit,tr] menuItem(edit,tr("重做","Redo"),"z",1179648,13);
    [menuItem,edit,tr] menuItem(edit,tr("復原紀錄…","Undo History…"),"",0,472);
    [menuItem,edit,tr] menuItem(edit,tr("剪下","Cut"),"x",1048576,121);
    [menuItem,edit,tr] menuItem(edit,tr("拷貝","Copy"),"c",1048576,120);
    [menuItem,edit,tr] menuItem(edit,tr("貼為新圖層","Paste as New Layer"),"v",1048576,122);
    [menuItem,edit,tr] menuItem(edit,tr("貼到目前圖層","Paste into Current Layer"),"v",1179648,123);
    [menuItem,edit,tr] menuItem(edit,tr("清除選取範圍或目前圖層","Clear Selection or Current Layer"),"",0,14);
    [menuItem,edit,tr] menuItem(edit,tr("全選","Select All"),"a",1048576,81);
    [menuItem,edit,tr] menuItem(edit,tr("取消選取","Deselect"),"d",1048576,82);
    [menuItem,edit,tr] menuItem(edit,tr("自由變形","Free Transform"),"t",1048576,420);
    [menuItem,edit,tr] menuItem(edit,tr("縮放與旋轉選取範圍或圖層…","Scale and Rotate Selection or Layer…"),"",0,162);
    [menuItem,edit,tr] menuItem(edit,tr("水平翻轉","Flip Horizontally"),"",0,83);
    [menuItem,edit,tr] menuItem(edit,tr("垂直翻轉","Flip Vertically"),"",0,84);
    [menuItem,edit,tr] menuItem(edit,tr("順時針旋轉 90°","Rotate 90° Clockwise"),"",0,85);
    [menuItem,edit,tr] menuItem(edit,tr("逆時針旋轉 90°","Rotate 90° Counterclockwise"),"",0,86);
    [menuItem,edit,tr] menuItem(edit,tr("向左移動  ←","Nudge Left  ←"),"",0,87);
    [menuItem,edit,tr] menuItem(edit,tr("向右移動  →","Nudge Right  →"),"",0,88);
    [menuItem,edit,tr] menuItem(edit,tr("向下移動  ↓","Nudge Down  ↓"),"",0,89);
    [menuItem,edit,tr] menuItem(edit,tr("向上移動  ↑","Nudge Up  ↑"),"",0,90);
    [installSelectionMenu,bar] installSelectionMenu(bar);
    [menuGroup,bar,tr] var imageMenu = menuGroup(bar,tr("影像","Image"));
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("調整畫布大小…","Resize Canvas…"),"",0,300);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("列印尺寸…","Print Size…"),"",0,308);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("記憶體用量…","Memory Usage…"),"",0,309);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("記憶體與暫存…","Memory & Scratch Disk…"),"",0,473);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("縮放影像…","Scale Image…"),"",0,301);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("裁切至選區邊界","Crop to Selection"),"",0,302);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("順時針旋轉 90°","Rotate 90° Clockwise"),"",0,303);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("逆時針旋轉 90°","Rotate 90° Counterclockwise"),"",0,304);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("旋轉 180°","Rotate 180°"),"",0,305);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("水平翻轉影像","Flip Image Horizontally"),"",0,306);
    [menuItem,imageMenu,tr] menuItem(imageMenu,tr("垂直翻轉影像","Flip Image Vertically"),"",0,307);
    [menuGroup,bar,tr] var view = menuGroup(bar,tr("檢視","View"));
    [menuItem,view,tr] menuItem(view,tr("符合視窗","Fit to Window"),"0",0,17);
    [menuItem,view,tr] menuItem(view,tr("放大","Zoom In"),"+",0,18);
    [menuItem,view,tr] menuItem(view,tr("縮小","Zoom Out"),"-",0,16);
    [installDockMenu,view] installDockMenu(view);
    [menuItem,view,paperMenu,tr] paperMenu[1] = menuItem(view,tr("水平鏡像檢視","Mirror View Horizontally"),"m",131072,195);
    [menuItem,view,tr] menuItem(view,tr("檢視向左旋轉 15°","Rotate View 15° Left"),"4",0,310);
    [menuItem,view,tr] menuItem(view,tr("檢視向右旋轉 15°","Rotate View 15° Right"),"6",0,311);
    [menuItem,view,tr] menuItem(view,tr("重設檢視角度","Reset View Rotation"),"5",0,312);
    [menuItem,view,tr] menuItem(view,tr("設定檢視角度…","Set View Angle…"),"",0,313);
    [menuGroup,bar,tr] var tools = menuGroup(bar,tr("工具","Tools"));
    [menuItem,tools,tr] menuItem(tools,tr("圓筆","Round Brush"),"b",0,31);
    [menuItem,tools,tr] menuItem(tools,tr("橡皮擦","Eraser"),"e",0,34);
    [menuItem,tools,tr] menuItem(tools,tr("滴管","Eyedropper"),"i",0,54);
    [menuItem,tools,tr] menuItem(tools,tr("平移","Pan"),"h",0,24);
    [menuItem,tools,tr] menuItem(tools,tr("填色","Flood Fill"),"f",0,23);
    [menuItem,tools,tr] menuItem(tools,tr("漸層","Gradient"),"g",0,25);
    [menuItem,tools,tr] menuItem(tools,tr("漸層編輯器…","Gradient Editor…"),"g",131072,470);
    [menuItem,tools,tr] menuItem(tools,tr("文字","Text"),"z",0,26);
    [menuItem,tools,tr] menuItem(tools,tr("直線","Line"),"l",0,57);
    [menuItem,tools,tr] menuItem(tools,tr("矩形","Rectangle"),"u",0,52);
    [menuItem,tools,tr] menuItem(tools,tr("橢圓","Ellipse"),"o",0,51);
    [menuItem,tools,tr] menuItem(tools,tr("切換實心或外框","Toggle Fill or Outline"),"y",0,36);
    [menuItem,tools,tr] menuItem(tools,tr("指定前景色…","Set Foreground Color…"),"c",0,28);
    [menuGroup,bar,tr] var brushBar = menuGroup(bar,tr("筆刷","Brush"));
    [menuItem,brushBar,tr] menuItem(brushBar,tr("從 PNG 匯入筆尖…","Import Brush Tip from PNG…"),"",0,184);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("使用已儲存的筆尖","Use Saved Brush Tip"),"",0,185);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("匯入 Krita 筆刷…","Import Krita Brushes…"),"",0,474);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("Krita 筆刷庫…","Krita Brush Library…"),"",0,475);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("載入範例筆刷…","Load Sample Brushes…"),"",0,476);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("筆刷動態…","Brush Dynamics…"),"",0,477);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("專用筆刷…","Specialty Brushes…"),"",0,478);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("自然與幾何筆刷…","Natural and Geometric Brushes…"),"",0,479);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("MyPaint 筆刷庫…","MyPaint Brushes…"),"",0,480);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("切換筆跡平滑","Toggle Stroke Smoothing"),"v",0,29);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,brushBar,tr] menuItem(brushBar,tr("噴槍","Airbrush"),"",0,320);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("混色筆","Smudge Brush"),"",0,321);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("鉛筆","Pencil"),"",0,322);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("進階筆刷設定…","Advanced Brush Settings…"),"",0,323);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,brushBar,tr] menuItem(brushBar,tr("水彩筆","Watercolor Brush"),"",0,324);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("粒子筆","Particle Brush"),"",0,325);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("自訂筆","Custom Brush"),"",0,326);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("特效筆刷設定…","Effect Brush Settings…"),"",0,327);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("編輯自訂筆…","Edit Custom Brush…"),"",0,328);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("匯入 Codelang 筆刷…","Import Codelang Brush…"),"",0,329);
    [menuItem,brushBar,tr] menuItem(brushBar,tr("匯出 Codelang 筆刷…","Export Codelang Brush…"),"",0,330);
    [msg1,brushBar,msg,classOf] msg1(brushBar,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuGroup,brushBar,tr] var sym = menuGroup(brushBar,tr("對稱繪製","Symmetry"));
    [menuItem,sym,tr] menuItem(sym,tr("關閉","Off"),"",0,170);
    [menuItem,sym,tr] menuItem(sym,tr("左右鏡射","Mirror Left and Right"),"",0,171);
    [menuItem,sym,tr] menuItem(sym,tr("上下鏡射","Mirror Top and Bottom"),"",0,172);
    [menuItem,sym,tr] menuItem(sym,tr("四向鏡射","Four-Way Mirror"),"",0,173);
    [menuGroup,brushBar,tr] var response = menuGroup(brushBar,tr("壓力曲線","Pressure Curve"));
    [menuItem,response,tr] menuItem(response,tr("線性","Linear"),"",0,174);
    [menuItem,response,tr] menuItem(response,tr("輕壓","Light Pressure"),"",0,175);
    [menuItem,response,tr] menuItem(response,tr("重壓","Heavy Pressure"),"",0,176);
    [menuGroup,brushBar,tr] var spacing = menuGroup(brushBar,tr("筆印間距","Brush Spacing"));
    [menuItem,spacing,tr] menuItem(spacing,tr("連續","Continuous"),"",0,177);
    [menuItem,spacing,tr] menuItem(spacing,tr("筆徑的 50%","50% of Brush Diameter"),"",0,178);
    [menuItem,spacing,tr] menuItem(spacing,tr("筆徑的 100%","100% of Brush Diameter"),"",0,179);
    [menuItem,spacing,tr] menuItem(spacing,tr("筆徑的 150%","150% of Brush Diameter"),"",0,180);
    [menuGroup,brushBar,tr] var smooth = menuGroup(brushBar,tr("平滑程度","Smoothing"));
    [menuItem,smooth,tr] menuItem(smooth,tr("關閉","Off"),"",0,181);
    [menuItem,smooth,tr] menuItem(smooth,tr("標準","Standard"),"",0,182);
    [menuItem,smooth,tr] menuItem(smooth,tr("加強","Strong"),"",0,183);
    [menuGroup,bar,tr] var layers = menuGroup(bar,tr("圖層","Layer"));
    [menuItem,layers,tr] menuItem(layers,tr("上一個混合模式","Previous Blending Mode"),"[",131072,196);
    [menuItem,layers,tr] menuItem(layers,tr("下一個混合模式","Next Blending Mode"),"]",131072,197);
    [menuItem,layers,paperMenu,tr] paperMenu[0] = menuItem(layers,tr("透明背景","Transparent Background"),"",0,190);
    [menuItem,layers,tr] menuItem(layers,tr("新增繪圖圖層","New Paint Layer"),"",0,130);
    [installSourceMenu,layers] installSourceMenu(layers);
    [menuItem,layers,tr] menuItem(layers,tr("重新命名目前圖層…","Rename Current Layer…"),"",0,137);
    [menuItem,layers,tr] menuItem(layers,tr("複製圖層","Duplicate Layer"),"j",1048576,131);
    [menuItem,layers,tr] menuItem(layers,tr("向下合併兩個正常圖層","Merge Down (Normal Layers)"),"e",1048576,132);
    [menuItem,layers,tr] menuItem(layers,tr("平面化影像","Flatten Image"),"",0,133);
    [menuItem,layers,tr] menuItem(layers,tr("上移一層","Raise Layer"),"",0,134);
    [menuItem,layers,tr] menuItem(layers,tr("下移一層","Lower Layer"),"",0,135);
    [menuItem,layers,tr] menuItem(layers,tr("刪除目前圖層","Delete Current Layer"),"",0,136);
    [installFolderMenu,layers] installFolderMenu(layers);
    [menuItem,layers,tr] menuItem(layers,tr("管理遮罩與選區…","Manage Masks & Selections…"),"",0,490);
    [menuItem,layers,tr] menuItem(layers,tr("上色遮罩…","Colorize Mask…"),"",0,492);
    [menuItem,layers,tr] menuItem(layers,tr("更新上色遮罩","Update Colorize Mask"),"",0,493);
    [menuItem,layers,tr] menuItem(layers,tr("將底色轉成繪圖層","Convert Base Colors to Paint Layer"),"",0,494);
    [installOpacityMenu,layers] installOpacityMenu(layers);
    [menuItem,layers,tr] menuItem(layers,tr("以下一層的 Alpha 遮罩目前圖層","Mask with Alpha of Layer Below"),"",0,150);
    [menuItem,layers,tr] menuItem(layers,tr("解除下層 Alpha 遮罩連結","Unlink Alpha Mask from Layer Below"),"",0,151);
    [menuItem,layers,tr] menuItem(layers,tr("將目前圖層加入 A 連動組","Link Visibility to Group A"),"",0,152);
    [menuItem,layers,tr] menuItem(layers,tr("將目前圖層加入 B 連動組","Link Visibility to Group B"),"",0,153);
    [menuItem,layers,tr] menuItem(layers,tr("將目前圖層加入 C 連動組","Link Visibility to Group C"),"",0,154);
    [menuItem,layers,tr] menuItem(layers,tr("移出連動組","Unlink Layer Visibility"),"",0,155);
    [menuItem,layers,tr] menuItem(layers,tr("連動顯示或隱藏組內圖層","Toggle Linked Layers’ Visibility"),"",0,156);
    [menuGroup,bar,tr] var filters = menuGroup(bar,tr("濾鏡","Filters"));
    [menuItem,filters,tr] menuItem(filters,tr("新增濾鏡圖層…","New Filter Layer…"),"f",1572864,440);
    [menuItem,filters,tr] menuItem(filters,tr("編輯濾鏡圖層…","Edit Filter Layer…"),"",0,441);
    [menuItem,filters,tr] menuItem(filters,tr("16 位元原圖調色…","Adjust 16-Bit Original…"),"",0,186);
    [menuItem,filters,tr] menuItem(filters,tr("反相","Invert"),"",0,100);
    [menuItem,filters,tr] menuItem(filters,tr("灰階","Grayscale"),"",0,101);
    [menuItem,filters,tr] menuItem(filters,tr("復古棕褐色","Sepia"),"",0,102);
    [menuItem,filters,tr] menuItem(filters,tr("提高亮度","Increase Brightness"),"",0,103);
    [menuItem,filters,tr] menuItem(filters,tr("降低亮度","Decrease Brightness"),"",0,104);
    [menuItem,filters,tr] menuItem(filters,tr("高斯模糊","Gaussian Blur"),"",0,105);
    [menuItem,filters,tr] menuItem(filters,tr("銳化","Sharpen"),"",0,106);
    [menuGroup,bar,tr] var vectors = menuGroup(bar,tr("向量","Vector"));
    [menuItem,vectors,tr] menuItem(vectors,tr("切換向量繪製","Toggle Vector Drawing"),"k",0,60);
    [menuItem,vectors,tr] menuItem(vectors,tr("選取與編輯物件","Select and Edit Objects"),"m",0,66);
    [menuItem,vectors,tr] menuItem(vectors,tr("貝茲鋼筆","Bézier Pen"),"j",0,450);
    [menuItem,vectors,tr] menuItem(vectors,tr("完成路徑","Finish Path"),"",0,451);
    [menuItem,vectors,tr] menuItem(vectors,tr("閉合或開啟路徑","Close or Open Path"),"",0,452);
    [menuItem,vectors,tr] menuItem(vectors,tr("從末端接續路徑","Extend from Last Node"),"",0,453);
    [menuItem,vectors,tr] menuItem(vectors,tr("插入節點","Insert Node"),"",0,454);
    [menuItem,vectors,tr] menuItem(vectors,tr("平滑節點","Smooth Node"),"",0,455);
    [menuItem,vectors,tr] menuItem(vectors,tr("轉為尖角","Make Corner"),"",0,456);
    [menuItem,vectors,tr] menuItem(vectors,tr("刪除節點","Remove Node"),"",0,457);
    [menuItem,vectors,tr] menuItem(vectors,tr("上一個節點","Previous Node"),"",0,458);
    [menuItem,vectors,tr] menuItem(vectors,tr("下一個節點","Next Node"),"",0,459);
    [menuItem,vectors,tr] menuItem(vectors,tr("複製物件","Duplicate Object"),"",0,460);
    [menuItem,vectors,tr] menuItem(vectors,tr("上移一層","Raise Object"),"",0,461);
    [menuItem,vectors,tr] menuItem(vectors,tr("下移一層","Lower Object"),"",0,462);
    [menuItem,vectors,tr] menuItem(vectors,tr("移到最上方","Bring to Front"),"",0,464);
    [menuItem,vectors,tr] menuItem(vectors,tr("移到最下方","Send to Back"),"",0,465);
    [menuItem,vectors,tr] menuItem(vectors,tr("刪除物件","Delete Object"),"",0,463);
    [menuItem,vectors,tr] menuItem(vectors,tr("開啟 KritaCL 向量 SVG…","Open KritaCL Vector SVG…"),"",0,115);
    [menuItem,vectors,tr] menuItem(vectors,tr("儲存向量 SVG…","Save Vector SVG…"),"",0,114);
    [menuItem,vectors,tr] menuItem(vectors,tr("轉為新點陣圖層並保留向量原稿","Rasterize to New Layer and Keep Vectors"),"",0,160);
    [menuGroup,bar,tr] var animation = menuGroup(bar,tr("動畫","Animation"));
    [menuItem,animation,tr] menuItem(animation,tr("顯示或隱藏時間軸","Show or Hide Timeline"),"t",0,140);
    [menuItem,animation,tr] menuItem(animation,tr("播放或暫停","Play or Pause"),"p",0,141);
    [menuItem,animation,tr] menuItem(animation,tr("上一格","Previous Frame"),",",0,142);
    [menuItem,animation,tr] menuItem(animation,tr("下一格","Next Frame"),".",0,143);
    [menuItem,animation,tr] menuItem(animation,tr("切換洋蔥皮預覽（前紅後藍）","Toggle Onion Skins (Previous Red, Next Blue)"),"",0,148);
    [menuItem,animation,tr] menuItem(animation,tr("切換播放方向（正向、反向、來回）","Cycle Playback (Forward, Reverse, Ping-Pong)"),"",0,149);
    [menuItem,animation,tr] menuItem(animation,tr("切換循環或單次播放","Toggle Loop or Play Once"),"",0,187);
    [menuItem,animation,tr] menuItem(animation,tr("設定目前圖層的停留時間…","Set Current Layer Hold Time…"),"",0,191);
    [menuItem,animation,tr] menuItem(animation,tr("每秒 6 格","6 Frames per Second"),"",0,145);
    [menuItem,animation,tr] menuItem(animation,tr("每秒 12 格","12 Frames per Second"),"",0,146);
    [menuItem,animation,tr] menuItem(animation,tr("每秒 24 格","24 Frames per Second"),"",0,147);
    [menuItem,animation,tr] menuItem(animation,tr("匯出逐層動畫 GIF…","Export Layers as Animated GIF…"),"",0,113);
    [menuItem,animation,tr] menuItem(animation,tr("匯出逐層動畫 PNG（APNG）…","Export Layers as Animated PNG (APNG)…"),"",0,192);
    // Every cached item now belongs to the new tree. AppKit takes ownership
    // of the new bar and releases the old one. Startup precedes paintInit().
    [state] if (state[9]) { [refreshBrushMenu] refreshBrushMenu(); }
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
unverified proc nudge(direction,step) uses [moveLayer,state,finishStroke,curveDrawing,curveNudge,vectorEditing,vectorSelected,viewNudge,opacityEditing] {
    [state,opacityEditing] if (state[10]==7 || state[10]==8 || opacityEditing()) { [] return 0; }
    [curveDrawing] if (curveDrawing()) { [] return 0; }
    [viewNudge,direction,step] var dx = viewNudge(direction,step,0);
    [viewNudge,direction,step] var dy = viewNudge(direction,step,1);
    [vectorEditing] if (vectorEditing()) {
        [vectorSelected,state] if (vectorSelected()<0 || state[10]) { [] return 0; }
        [curveNudge,dx,dy] return curveNudge(dx,dy);
    }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [state] state[10] = 0;
    [moveLayer,dx,dy] return moveLayer(dx,dy);
}
unverified proc boardEvent(id) uses [finishStroke,state,clipboardAction,dismissPickers,opacityEditing,mattePivot,matteList,layerSlot,layerActive,projectedSelectionWarning] {
    [id,opacityEditing] if (id && opacityEditing()) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [id,mattePivot,matteList,layerSlot,layerActive] if ((id==1 || id==3) && mattePivot(matteList(layerSlot(layerActive())))) {
        [projectedSelectionWarning] return projectedSelectionWarning();
    }
    [clipboardAction,id] clipboardAction(id);
    [] return 1;
}
unverified proc layerCommand(id) uses [folderReveal,folderOf,layerActive,pauseFrames,finishStroke,state,dismissPickers,layerAdd,layerDuplicate,layerMergeDown,layerFlatten,layerShift,layerDelete,msg1,host,statusTitle] {
    [pauseFrames] pauseFrames();
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [id,layerAdd,layerDuplicate,layerMergeDown,layerFlatten,layerShift,layerDelete] var ok = id==0 ? layerAdd() :
        id==1 ? layerDuplicate() : id==2 ? layerMergeDown() : id==3 ? layerFlatten() :
        id==4 ? layerShift(1) : id==5 ? layerShift(-1) : id==6 ? layerDelete() : 0;
    [ok,id] if (ok && (id==0 || id==1)) { [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive())); }
    [ok,id] if (!ok && id<=2) {
        [msg1,host,statusTitle,id] msg1(host[1],"setTitle:",id==2 ?
            statusTitle("KritaCL   ·   請選擇兩個可見、正常混合且未鎖定的相鄰圖層","KritaCL   ·   Select two adjacent, visible, unlocked layers in Normal mode") :
            statusTitle("KritaCL   ·   無法建立圖層，請檢查可用記憶體與暫存空間","KritaCL   ·   Could not create a layer. Check available memory and scratch space."));
    }
    [] return 1;
}
unverified proc brushCommand(id) uses [finishStroke,state,setBrushSymmetry,setPressureCurve,setBrushSpacing,setSmoothLevel] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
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
unverified proc refreshBrushMenu() uses [refreshOpacityMenu,refreshSelectionMenu,refreshFolderMenu,brushStyle,brushItems,brushSymmetry,pressureCurve,brushSpacing,smoothLevel,msg1,paperMenu,transparentPaper,mirroredView,dockItems,state,dockShown,refreshSourceMenu] {
    [refreshSourceMenu] refreshSourceMenu();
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
unverified proc eventAction(w,h) uses [rampEdit,fxState,warp,takeAction,state,blendPopup,dismissPickers,menuCommand] {
    [takeAction] var tag = takeAction();
    [tag] if (!tag) { [] return 0; }
    // A native menu interrupts a panel drag. Erase its insertion guide
    // even when the chosen action is a no-op (e.g. Undo on a clean page).
    [state,blendPopup] var redraw = state[10]==9 || blendPopup[0];
    [state] if (state[10]==9) { [state] state[10] = 0; }
    [redraw] if (redraw) { [dismissPickers] dismissPickers(); }
    [warp,fxState,rampEdit] var wasTransforming = warp[0]+fxState[0]+rampEdit[0];
    [menuCommand,tag,w,h] var result = menuCommand(tag,w,h);
    [redraw,result,wasTransforming,warp,fxState,rampEdit] return (redraw || wasTransforming!=warp[0]+fxState[0]+rampEdit[0]) && result<=2 ? 1 : result;
}
unverified proc menuCommand(tag,w,h) uses [finishStroke,swapPanel,historyPanel,memoryPanel,printPanel,rampEdit,rampResolve,rampRelease,rampHistory,rampOpen,objectAction,curveAction,fxOpen,fxState,fxResolve,fxCancel,warp,warpMenu,opacityUI,opacityEditing,selectionCommand,folderCommand,useEnginePreset,advancedPanel,effectPanel,brushEditor,brushFilePanel,turnView,viewAnglePanel,canvasCommand,dockCommand,keyEvent,controlAction,flipLayer,rotateLayer,filterLayer,nudge,paintUp,state,boardEvent,layerCommand,timelineCommand,pauseFrames,bindMask,layerActive,assignGroup,toggleGroup,leaveVectorMode,vectorRasterize,vectorMode,brushCommand,showDrafts,transformPanel,renameLayerPanel,gradePanel,importTipPanel,useSavedTip,msg1,host,statusTitle,refreshBrushMenu,togglePaper,holdPanel,toggleMirrorView,cycleBlend,kpPanel,dynPanel,specialPanel,artPanel,mybPanel,mattePanel,tintCommand,sourceCommand] {
    [finishStroke] if (!finishStroke()) { [state] state[10] = 0; [] return 1; }
    [rampEdit] if (rampEdit[0]) {
        [rampRelease] rampRelease();
        [tag] if (tag==470) { [] return 2; }
        [tag] if (tag==12 || tag==13) { [rampHistory,tag] return rampHistory(tag==13); }
        [tag] if (tag==410 || tag==411) { [tag] return tag; }
        [rampResolve] if (!rampResolve()) { [] return 1; }
    }
    [fxState] if (fxState[0]) {
        [tag] if (tag==12) { [fxCancel] return fxCancel(); }
        [tag] if (tag==440 || tag==441) { [] return 2; }
        [fxResolve] if (!fxResolve()) { [] return 1; }
    }
    [warp,tag] if (warp[0] || tag==420) {
        [warpMenu,tag] var handled = warpMenu(tag);
        [handled] if (handled>=0) { [handled] return handled; }
    }
    [tag] if (tag==410 || tag==411) { [tag] return tag; }
    [tag] if (tag==187) { [timelineCommand] return timelineCommand(-1); }
    [tag] if (tag>=140 && tag<=149) { [timelineCommand,tag] return timelineCommand(tag-140); }
    [pauseFrames] pauseFrames();
    [tag] if (tag>=500 && tag<=508) { [sourceCommand,tag] return sourceCommand(tag-500); }
    [tag] if (tag>=492 && tag<=494) { [tintCommand,tag] return tintCommand(tag-492); }
    [tag] if (tag==490) { [mattePanel] return mattePanel(); }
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
    [tag] if (tag==472) { [historyPanel] return historyPanel(); }
    [tag] if (tag==309) { [memoryPanel] return memoryPanel(); }
    [tag] if (tag==473) { [swapPanel] return swapPanel(); }
    [tag] if (tag>=474 && tag<=476) { [kpPanel,tag] return kpPanel(tag==476 ? 2 : tag==474); }
    [tag] if (tag==477) { [dynPanel] return dynPanel(); }
    [tag] if (tag==478) { [specialPanel] return specialPanel(); }
    [tag] if (tag==479) { [artPanel] return artPanel(); }
    [tag] if (tag==480) { [mybPanel] return mybPanel(); }
    [tag] if (tag==308) { [printPanel] return printPanel(); }
    [tag] if (tag>=300 && tag<=307) { [canvasCommand,tag,w,h] return canvasCommand(tag-300,w,h); }
    [tag] if (tag>=170 && tag<=183) { [brushCommand,tag] return brushCommand(tag-170); }
    [tag] if (tag==188) { [msg1,host] msg1(host[0],"orderFrontStandardAboutPanel:",0); [] return 1; }
    [tag] if (tag==194) { [] return 41; }
    [tag] if (tag==196 || tag==197) { [cycleBlend,tag] return cycleBlend(tag==196 ? -1 : 1); }
    [tag] if (tag==195) { [toggleMirrorView] return toggleMirrorView(); }
    [tag] if (tag>=430 && tag<=432) { [tag] return tag-385; }
    [tag] if (tag>=460 && tag<=465) { [objectAction,tag] return objectAction(tag-460); }
    [tag] if (tag>=450 && tag<=459) { [curveAction,tag] return curveAction(tag-450); }
    [tag] if (tag==440 || tag==441) { [fxOpen,tag] return fxOpen(tag==441); }
    [tag] if (tag==442) { [] return 48; }
    [tag] if (tag==470) { [rampOpen] return rampOpen(); }
    [tag] if (tag==491) { [] return 51; }
    [tag] if (tag==509) { [] return 53; }
    [tag] if (tag==495) { [] return 52; }
    [tag] if (tag==471) { [] return 50; }
    [tag] if (tag==466) { [] return 49; }
    [tag] if (tag==421) { [] return 44; }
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
            [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   已選用自訂筆尖","KritaCL   ·   Custom brush tip selected"));
        } else {
            [loaded,tag] if (loaded<0 || tag==185) {
                [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   請匯入有透明度或明暗變化的 PNG 筆尖","KritaCL   ·   Import a PNG brush tip with varying opacity or brightness"));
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

unverified proc projectedSelectionWarning() uses [msg1,host,statusTitle] {
    [msg1,host,statusTitle] msg1(host[1],"setTitle:",statusTitle("KritaCL   ·   請先停用變形遮罩，再剪下、清除選區或貼入原圖層","KritaCL   ·   Disable the transform mask before cutting, clearing a selection or pasting in place"));
    [] return 1;
}
