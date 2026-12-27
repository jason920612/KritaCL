// KRA and PSD do not have a faithful mapping for these filter settings.
// Reuse their encoders with one visible paint layer over transparent
// paper. The pixels already include paper, filters, groups, masks and
// the visible vector sheet. No history transaction or plane write occurs.
buffer adjustCopyStack[3050];

unverified proc adjustCopyArchive(kind) uses [swapVerifyLayers,stackInfo,state,projectPixels,vectorState,planes,adjustCopyStack,installLayerName,ns,tr,psdEncode,kraArchivePass] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [kind,stackInfo,state] if ((kind!=11 && kind!=47) || !stackInfo[2540] || !state[9]) { [] return 0; }
    [state] var canvas = state[9];
    [projectPixels,canvas] var pixels = projectPixels(canvas);
    [pixels] if (!pixels) { [] return 0; }

    // The encoding pass is synchronous. Its only references to the
    // document are the metadata prefix, the active plane and the
    // composite. Keep the modal panel and file I/O outside this scope.
    [planes] var originalPlane = planes[0];
    [vectorState] var vectors = vectorState[0];
    [] var i = 0;
    [i] while (i<3050) {
        [adjustCopyStack,i,stackInfo] adjustCopyStack[i] = stackInfo[i];
        [stackInfo,i] stackInfo[i] = 0;
        [i] i = i+1;
    }
    [stackInfo] stackInfo[0] = 1;
    [stackInfo] stackInfo[14] = 1;
    [stackInfo] stackInfo[26] = 100;
    [stackInfo] stackInfo[1206] = 1;
    [stackInfo,adjustCopyStack] stackInfo[2541] = adjustCopyStack[2541];
    [stackInfo,adjustCopyStack] stackInfo[2542] = adjustCopyStack[2542];
    [vectorState] vectorState[0] = 0;
    [planes,pixels] planes[0] = pixels;
    [state,pixels] state[9] = pixels;
    [installLayerName,ns,tr] var named = installLayerName(0,ns(tr("合成圖","Merged image")));
    [named,kind,psdEncode,kraArchivePass] var data = !named ? 0 : kind==47 ? psdEncode() : kraArchivePass(2);

    // Restore the original stack on both success and failure, including
    // the original owner of each mask and the unsaved vector artwork.
    [state,canvas] state[9] = canvas;
    [planes,originalPlane] planes[0] = originalPlane;
    [vectorState,vectors] vectorState[0] = vectors;
    [i] while (i) {
        [i] i = i-1;
        [stackInfo,i,adjustCopyStack] stackInfo[i] = adjustCopyStack[i];
        [adjustCopyStack,i] adjustCopyStack[i] = 0;
    }
    [data] return data;
}

unverified proc adjustSaveCopy(kind,url) uses [msg,classOf,adjustCopyArchive,msg2] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [adjustCopyArchive,kind] var data = adjustCopyArchive(kind);
    [data,msg2,url] var ok = data && msg2(data,"writeToURL:atomically:",url,1);
    [msg,pool] msg(pool,"drain");
    [ok] return ok;
}

unverified proc adjustCopyPanel(kind) uses [stackInfo,classOf,msg,msg1,ns,tr,adjustSaveCopy] {
    [kind,stackInfo] if ((kind!=11 && kind!=47) || !stackInfo[2540]) { [] return -1; }
    [msg,classOf] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel,ns,tr,kind] msg1(panel,"setTitle:",ns(kind==47 ?
        tr("匯出 PSD 合成副本","Export Merged PSD Copy") :
        tr("匯出 KRA 合成副本","Export Merged KRA Copy")));
    [msg1,panel,ns,tr,kind] msg1(panel,"setNameFieldStringValue:",ns(kind==47 ?
        tr("合成副本.psd","Merged Copy.psd") : tr("合成副本.kra","Merged Copy.kra")));
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("匯出合成副本","Export Merged Copy")));
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "這份作品含有濾鏡圖層。匯出會把可見內容與向量合成一個 8 位元點陣圖層。副本無法分開編輯圖層、遮罩或濾鏡。要保留完整原稿，請取消並儲存 ORA。",
        "This document contains filter layers. Export merges visible artwork and vectors into one 8-bit paint layer. Layers, masks and filters cannot be edited separately in the copy. Cancel and save an ORA to keep the editable project.")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [ns,kind] var suffix = ns(kind==47 ? "psd" : "kra");
    [msg1,classOf,suffix] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",suffix);
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,suffix] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",suffix));
    }
    [msg,panel] var result = msg(panel,"runModal");
    [result] if (result!=1) { [result] return result==0 ? 0 : -1; }
    [adjustSaveCopy,kind,msg,panel] return adjustSaveCopy(kind,msg(panel,"URL")) ? 1 : -1;
}
