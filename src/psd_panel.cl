// A PSD is always an interchange copy. Neither reading it nor exporting
// it binds a Save URL or acknowledges pending edits to an ORA project.
unverified proc loadPSD(url,mergedOnly) uses [msg,classOf,readProjectFile,psdRead,psdResetICC] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [readProjectFile,url] var data = readProjectFile(url);
    [data,psdRead,mergedOnly] var ok = data && psdRead(data,mergedOnly);
    [psdResetICC] psdResetICC();
    [msg,pool] msg(pool,"drain");
    [ok] return ok;
}
unverified proc savePSD(url) uses [msg,classOf,psdEncode,msg2] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [psdEncode] var data = psdEncode();
    [data,msg2,url] var ok = data && msg2(data,"writeToURL:atomically:",url,1);
    [msg,pool] msg(pool,"drain");
    [ok] return ok;
}

// Some PSD importers, including Krita 5.3.5, enable a user mask even
// when its native disabled flag is set. Export the flag and all samples,
// but let the artist check this before choosing a destination.
unverified proc psdHasDisabledMask() uses [layerCount,stackInfo,layerSlot] {
    [layerCount] var i = layerCount();
    [i] while (i) {
        [i] i = i-1;
        [layerSlot,i] var slot = layerSlot(i);
        [stackInfo,slot] if (slot>=0 && stackInfo[2468+slot] && stackInfo[2480+slot]) { [] return 1; }
    }
    [] return 0;
}

unverified proc psdPanel(kind) uses [psdHasDisabledMask,msg,msg1,classOf,ns,tr,psdCanExport,kraSheetMode,layerCount] {
    [kind,psdCanExport] if (kind==47 && !psdCanExport()) {
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("無法匯出分層 PSD","Cannot export layered PSD")));
        [msg1,alert,ns,tr,kraSheetMode,layerCount] msg1(alert,"setInformativeText:",ns(
            kraSheetMode() && layerCount()==12 ?
            tr("向量轉成點陣需要一個額外圖層。請先儲存完整 ORA，再合併兩層或移除向量。",
               "Rasterizing vectors needs another layer. Save a full ORA first, then merge two layers or remove the vectors.") :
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
        [msg1,panel,ns,tr,psdHasDisabledMask] msg1(panel,"setMessage:",ns(psdHasDisabledMask() ?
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
            tr("開啟 8 位元 RGB PSD，最多 12 個繪圖層。畫布外的像素會裁掉。不支援的圖層可改用「開啟 PSD 合成圖」。",
               "Open an 8-bit RGB PSD with up to 12 paint layers. Pixels outside the canvas are cropped. For unsupported layers, try Open PSD Composite.")));
    }
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("psd"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("psd")));
    }
    [msg,panel] return msg(panel,"runModal")==1 ? msg(panel,"URL") : 0;
}

unverified proc savePSDPanel() uses [stackInfo,adjustCopyPanel,psdPanel,savePSD] {
    [stackInfo] if (stackInfo[2540]) { [adjustCopyPanel] return adjustCopyPanel(47); }
    [psdPanel] var url = psdPanel(47);
    [url,savePSD] return !url ? 0 : savePSD(url) ? 1 : -1;
}
