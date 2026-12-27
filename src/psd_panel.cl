// A PSD is always an interchange copy. Neither reading it nor exporting
// it binds a Save URL or acknowledges pending edits to an ORA project.
unverified proc loadPSD(url,mergedOnly) uses [msg,classOf,readBoundedFile,psdFileLimit,psdRead,psdResetICC] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [readBoundedFile,psdFileLimit,url] var data = readBoundedFile(url,psdFileLimit());
    [data,psdRead,mergedOnly] var ok = data && psdRead(data,mergedOnly);
    [psdResetICC] psdResetICC();
    [msg,pool] msg(pool,"drain");
    [ok] return ok;
}
unverified proc retainPsdCopy() uses [msg,classOf,psdEncode] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,psdEncode] var data = msg(psdEncode(),"retain");
    [msg,pool] msg(pool,"drain");
    [data] return data;
}
unverified proc savePSD(url) uses [msg,writePreparedCopy,retainPsdCopy] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [writePreparedCopy,retainPsdCopy,url] return writePreparedCopy(retainPsdCopy(),url);
}

// Some PSD importers, including Krita 5.3.5, enable a user mask even
// when its native disabled flag is set. Export the flag and all samples,
// but let the artist check this before choosing a destination.
unverified proc psdHasDisabledMask() uses [layerCount,layerSlot,slotMap,slotDisabled] {
    [layerCount] var i = layerCount();
    [i] while (i) {
        [i] i = i-1;
        [layerSlot,i] var slot = layerSlot(i);
        [slot,slotMap,slotDisabled] if (slot>=0 && slotMap(slot) && slotDisabled(slot)) { [] return 1; }
    }
    [] return 0;
}

unverified proc configurePSDPanel(kind) uses [psdHasDisabledMask,msg,msg1,classOf,ns,tr,psdCanExport,copyLimitAlert,copyPanelMessage,matteAdvanced] {
    [kind,copyLimitAlert] if (kind==47 && copyLimitAlert(1)) { [] return 0; }
    [kind,psdCanExport] if (kind==47 && !psdCanExport()) {
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("無法匯出分層 PSD","Cannot export layered PSD")));
        [msg1,alert,ns,tr,matteAdvanced] msg1(alert,"setInformativeText:",ns(
            matteAdvanced() ? tr("目前的 PSD 匯出無法保留命名、多重或群組遮罩及選取庫。請儲存完整 ORA，或改用合成影像匯出。",
               "Layered PSD export cannot preserve named, multiple or group masks and saved selections. Save the full ORA or export a composite image.") :
            tr("PSD 無法保留以另一圖層 Alpha 為遮罩的連結。請儲存完整 ORA，再解除連結或平面化後匯出。",
               "PSD cannot preserve links to another layer’s alpha. Save a full ORA, then remove the links or flatten before exporting.")));
        [msg,alert] msg(alert,"runModal");
        [] return 0;
    }
    [kind,msg,classOf] var panel = kind==47 ? msg(classOf("NSSavePanel"),"savePanel") :
        msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return 0; }
    [kind] if (kind==47) {
        [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("未命名副本.psd","Untitled Copy.psd")));
        [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("匯出副本","Export Copy")));
        [msg1,panel,copyPanelMessage,tr,psdHasDisabledMask] msg1(panel,"setMessage:",copyPanelMessage(psdHasDisabledMask() ?
            tr("含有停用中的遮罩。PSD 會記錄停用狀態，但 Krita 5.3.5 讀入時會重新啟用。向量將轉成 8 位元點陣，請另存 ORA 保留完整原稿。",
               "This copy includes disabled masks. Krita 5.3.5 enables them on import despite their PSD flags. Vectors become 8-bit pixels. Keep an ORA for the complete project.") :
            tr("匯出 8 位元 sRGB 副本，保留繪圖層、群組與透明度遮罩。向量會轉成點陣，白底會另成一層。請另存 ORA 保留原稿、選區與動畫時間。",
            "Export an 8-bit sRGB copy with paint layers, groups and masks. Vectors become pixels and white paper becomes a layer. Keep an ORA for originals, selections and frame timing.")));
        [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
        [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    } else {
        [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
        [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
        [msg1,panel,ns,tr,kind] msg1(panel,"setMessage:",ns(kind==46 ?
            tr("將 PSD 內嵌的 8 位元 RGB 合成圖開成單層文件。原始圖層與遮罩不會載入。",
               "Open the embedded 8-bit RGB composite as a single layer. Original layers and masks will be omitted.") :
            tr("開啟 8 位元 RGB PSD，最多 12 個繪圖層。檔案和未壓縮色版各限 416 MiB，展開圖層最多 480 MiB。畫布外的像素會裁掉。不支援的圖層可改用「開啟 PSD 合成圖」。",
               "Open an 8-bit RGB PSD with up to 12 paint layers. File and channel data are each limited to 416 MiB, full-size layers to 480 MiB. Pixels outside the canvas are cropped. For unsupported layers, try Open PSD Composite.")));
    }
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("psd"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("psd")));
    }
    [panel] return panel;
}

unverified proc psdPanel(kind) uses [configurePSDPanel,msg] {
    [kind] if (kind!=45 && kind!=46) { [] return 0; }
    [configurePSDPanel,kind] var panel = configurePSDPanel(kind);
    [msg,panel] return msg(panel,"runModal")==1 ? msg(panel,"URL") : 0;
}

unverified proc savePSDPanel() uses [stackInfo,adjustCopyPanel,configurePSDPanel,presentLayeredCopy,retainPsdCopy] {
    [stackInfo] if (stackInfo[8]) { [adjustCopyPanel] return adjustCopyPanel(47); }
    [configurePSDPanel] var panel = configurePSDPanel(47);
    [panel,presentLayeredCopy,retainPsdCopy] return panel ? presentLayeredCopy(panel,retainPsdCopy(),1) : 0;
}
