// The source badge and the Layer menu share the same modal commands.
buffer sourceItems[10];
unverified proc installSourceMenu(layers) uses [menuGroup,tr,msg1,sourceItems,menuItem,msg,classOf] {
    [menuGroup,layers,tr] var group = menuGroup(layers,tr("連動、外部檔案與填充","Clone, File & Fill Layers"));
    [msg1,group] msg1(group,"setAutoenablesItems:",0);
    [sourceItems,menuItem,group,tr] sourceItems[0] = menuItem(group,tr("新增連動圖層…","New Clone Layer…"),"",0,500);
    [sourceItems,menuItem,group,tr] sourceItems[1] = menuItem(group,tr("連結外部圖片…","Link Image File…"),"",0,501);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [sourceItems,menuItem,group,tr] sourceItems[2] = menuItem(group,tr("新增純色填充…","New Solid Fill…"),"",0,502);
    [sourceItems,menuItem,group,tr] sourceItems[3] = menuItem(group,tr("新增漸層填充…","New Gradient Fill…"),"",0,503);
    [sourceItems,menuItem,group,tr] sourceItems[4] = menuItem(group,tr("新增圖樣填充…","New Pattern Fill…"),"",0,504);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [sourceItems,menuItem,group,tr] sourceItems[5] = menuItem(group,tr("編輯圖層來源…","Edit Layer Source…"),"",0,505);
    [sourceItems,menuItem,group,tr] sourceItems[6] = menuItem(group,tr("重新載入外部圖片","Reload Linked Image"),"",0,506);
    [sourceItems,menuItem,group,tr] sourceItems[7] = menuItem(group,tr("重新指定外部圖片…","Relink Image File…"),"",0,507);
    [sourceItems,menuItem,group,tr] sourceItems[8] = menuItem(group,tr("轉成繪圖層","Convert to Paint Layer"),"",0,508);
    [] return 1;
}
unverified proc sourceAvailable(id) uses [generatedKind,layerSlot,layerActive] {
    [generatedKind,layerSlot,layerActive] var kind = generatedKind(layerSlot(layerActive()));
    [id] if (id==6 || id==7) { [kind] return kind==2; }
    [id] if (id==5 || id==8) { [kind] return kind>0; }
    [id] return id>=0 && id<=4;
}
unverified proc refreshSourceMenu() uses [sourceItems,msg1,sourceAvailable,generatedKind,layerSlot,layerActive,ns,tr] {
    [sourceItems] if (!sourceItems[0]) { [] return 0; }
    [] var i = 5;
    [i] while (i<=8) {
        [msg1,sourceItems,i,sourceAvailable] msg1(sourceItems[i],"setEnabled:",sourceAvailable(i));
        [i] i = i+1;
    }
    [generatedKind,layerSlot,layerActive] var kind = generatedKind(layerSlot(layerActive()));
    [msg1,sourceItems,ns,kind,tr] msg1(sourceItems[5],"setTitle:",ns(kind==1 ? tr("編輯連動與位置…","Edit Clone & Position…") :
        kind==2 ? tr("檢查外部圖片…","Inspect Linked Image…") :
        kind==3 ? tr("編輯填充…","Edit Fill…") : tr("編輯圖層來源…","Edit Layer Source…")));
    [] return 1;
}
unverified proc sourcePickFile(index) uses [msg,classOf,msg1,ns,tr,sourceReplace] {
    [msg,classOf] var panel = msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return -6; }
    [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
    [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
    [msg1,panel,ns,index,tr] msg1(panel,"setPrompt:",ns(index<0 ? tr("連結","Link") : tr("重新指定","Relink")));
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr("選一張 PNG 或 JPEG。圖片會等比例置中，完整 ORA 只記錄檔名及預覽。重開後請重新指定來源。",
        "Choose a PNG or JPEG to fit and center. A full ORA stores the filename and preview. Relink after reopening.")));
    [msg,classOf] var allowed = msg(classOf("NSMutableArray"),"array");
    [msg1,classOf,ns] var png = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.png"));
    [msg1,classOf,ns] var jpg = msg1(classOf("UTType"),"typeWithIdentifier:",ns("public.jpeg"));
    [png,jpg] if (png && jpg) {
        [msg1,allowed,png] msg1(allowed,"addObject:",png);
        [msg1,allowed,jpg] msg1(allowed,"addObject:",jpg);
        [msg1,panel,allowed] msg1(panel,"setAllowedContentTypes:",allowed);
    } else {
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("png"));
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("jpg"));
        [msg1,allowed,ns] msg1(allowed,"addObject:",ns("jpeg"));
        [msg1,panel,allowed] msg1(panel,"setAllowedFileTypes:",allowed);
    }
    [msg,panel] if (msg(panel,"runModal")!=1) { [] return -8; }
    [sourceReplace,index,msg,panel] return sourceReplace(index,msg(panel,"URL"));
}
// An archive is never allowed to initiate a filesystem lookup. An
// untrusted filename is only shown as a hint to the person relinking it.
unverified proc sourceInspect(index,issue) uses [sourceSpec,layerSlot,linkedExists,msg,classOf,msg1,linkedPath,tr,ns,linkedTrusted,sourceReload,sourcePickFile] {
    [sourceSpec,layerSlot,index] var ref = sourceSpec(layerSlot(index),2);
    [ref] if (!ref) { [] return 0; }
    [issue,linkedExists,ref] var status = issue== -2 ? 0 : linkedExists(ref);
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,msg,linkedPath,ref] msg1(alert,"setMessageText:",msg(linkedPath(ref),"lastPathComponent"));
    [status,tr] var message = status<0 ? tr("目前顯示專案內的預覽。重新指定圖片後，才能重新載入。取消會保留預覽。",
        "Showing the embedded preview. Relink the image to reload it. Cancel to keep the preview.") :
        !status ? tr("找不到或無法讀取來源。已保留上一張可用的預覽，可重新指定圖片。",
        "The source is missing or unreadable. The last preview is preserved. Choose another image to relink.") :
        tr("重新載入會更新預覽。若要改用其他圖片，請選「重新指定」。",
        "Reload to refresh the preview, or relink to choose a different image.");
    [ns,message] var detail = ns(message);
    [linkedTrusted,ref] if (linkedTrusted(ref)) {
        [msg1,detail,ns,linkedPath,ref] detail = msg1(msg1(detail,"stringByAppendingString:",ns("\n\n")),"stringByAppendingString:",linkedPath(ref));
    }
    [msg1,alert,detail] msg1(alert,"setInformativeText:",detail);
    [status] if (status==1) { [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("重新載入","Reload"))); }
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("重新指定…","Relink…")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg,alert] var result = msg(alert,"runModal");
    [status,result] if (status==1 && result==1000) { [sourceReload,index] return sourceReload(index); }
    [result,status] if (result==(status==1 ? 1001 : 1000)) { [sourcePickFile,index] return sourcePickFile(index); }
    [] return -8;
}
unverified proc sourceChooseFill(index,initial) uses [layerSlot,sourceSpec,sourceOriginalWidth,sourceOriginalHeight,fillPanelAt,state,uiBackdrop,sourceFill,memFree] {
    [layerSlot,index] var p = layerSlot(index);
    [index,sourceSpec,p] var spec = index<0 ? 0 : sourceSpec(p,3);
    [index,spec] if (index>=0 && !spec) { [] return 0; }
    [sourceOriginalWidth,p] var w = sourceOriginalWidth(p);
    [sourceOriginalHeight,p] var h = sourceOriginalHeight(p);
    [fillPanelAt,spec,initial,state,uiBackdrop,w,h] var choice = fillPanelAt(0,spec,initial,state[1],16777215-uiBackdrop[0],w,h);
    [choice] if (!choice) { [] return -8; }
    [sourceFill,index,choice] var ok = sourceFill(index,choice);
    [memFree,choice] memFree(choice);
    [ok] return ok;
}
unverified proc sourceCommand(id) uses [finishStroke,sourceAvailable,pauseFrames,cancelSelectionGesture,dismissPickers,state,cursorHide,layerActive,generatedKind,layerSlot,sourceClonePanel,sourcePickFile,sourceChooseFill,sourceInspect,sourceReload,sourceBake,folderReveal,folderOf,msg1,host,statusTitle,msg,classOf,ns,tr] {
    [finishStroke,sourceAvailable,id] if (!finishStroke() || !sourceAvailable(id)) { [] return 1; }
    [pauseFrames] pauseFrames();
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [layerActive] var index = layerActive();
    [generatedKind,layerSlot,index] var kind = generatedKind(layerSlot(index));
    [] var code = -8;
    [id,kind] if (!id || (id==5 && kind==1)) {
        [sourceClonePanel,id,index] if (sourceClonePanel(0,id ? index : -1)) { [] code = 1; }
    }
    [id] if (id==1 || id==7) { [sourcePickFile,id,index] code = sourcePickFile(id==1 ? -1 : index); }
    [id] if (id>=2 && id<=4) { [sourceChooseFill,id] code = sourceChooseFill(-1,id-1); }
    [id,kind] if (id==5 && kind==3) { [sourceChooseFill,index] code = sourceChooseFill(index,1); }
    [id,kind] if (id==5 && kind==2) { [sourceInspect,index] code = sourceInspect(index,0); }
    [id] if (id==6) {
        [sourceReload,index] code = sourceReload(index);
        [code] if (code== -7 || code== -2) { [sourceInspect,index,code] code = sourceInspect(index,code); }
    }
    [id] if (id==8) { [sourceBake,index] code = sourceBake(index); }
    [code] if (code== -8) { [] return 1; }
    [code] if (code==1) {
        [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive()));
        [msg1,host,id,statusTitle] msg1(host[1],"setTitle:",id==8 ? statusTitle("KritaCL   ·   已轉成繪圖層","KritaCL   ·   Converted to paint layer") :
            id<5 ? statusTitle("KritaCL   ·   已新增圖層","KritaCL   ·   Layer created") :
            statusTitle("KritaCL   ·   已更新圖層來源","KritaCL   ·   Layer source updated"));
        [] return 1;
    }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("無法更新圖層，已保留原稿","Layer unchanged")));
    [msg1,alert,ns,code,tr] msg1(alert,"setInformativeText:",ns(code== -1 || code== -4 ?
        tr("請選擇完整的單張 PNG 或 JPEG 圖片。","Choose a complete, single-frame PNG or JPEG image.") :
        code== -2 ? tr("找不到圖片或沒有讀取權限。","The image is missing or unreadable.") :
        code== -3 ? tr("圖片超過匯入的尺寸或容量限制。","The image exceeds the import limits.") :
        code== -5 ? tr("讀取期間來源已變更。請在儲存完成後重試。","The file changed while being read. Retry when the save completes.") :
        tr("請確認圖層來源、可用記憶體與暫存空間。","Check the source, available memory and scratch space.")));
    [msg,alert] msg(alert,"runModal");
    [] return 1;
}
