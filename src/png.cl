// Mac document boundary. The caller owns the CGImage and the event's
// autorelease pool. Encode the full canvas, independently of the viewport.
// NSBitmapImageFileTypeTIFF = 0, JPEG = 3, PNG = 4.
unverified proc encodeBitmap(image,format) uses [classOf,msg,msg1,msg2,msgV,qvec,load64,symbol] {
    [image] if (!image) { [] return 0; }
    [classOf,msg,msg1,image] var bitmap = msg1(msg(classOf("NSBitmapImageRep"),"alloc"),"initWithCGImage:",image);
    [bitmap] if (!bitmap) { [] return 0; }
    [classOf,msg] var properties = msg(classOf("NSMutableDictionary"),"dictionary");
    [format] if (format==3) {
        // NSImageCompressionFactor takes a floating-point NSNumber.
        [classOf,msgV,qvec] var quality = msgV(classOf("NSNumber"),"numberWithDouble:",0,0,0,0,qvec(236,0,0,0));
        [msg2,properties,quality,load64,symbol] msg2(properties,"setObject:forKey:",quality,load64(symbol("NSImageCompressionFactor")));
    }
    [msg2,bitmap,format,properties] var encoded = msg2(bitmap,"representationUsingType:properties:",format,properties);
    [msg,bitmap] msg(bitmap,"release");
    [encoded,msg] return encoded && msg(encoded,"length") ? encoded : 0;
}

unverified proc saveBitmap(image,url,jpeg) uses [msg,encodeBitmap,msg2] {
    [msg,url] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [encodeBitmap,image,jpeg] var encoded = encodeBitmap(image,jpeg ? 3 : 4);
    [encoded] if (!encoded) { [] return 0; }
    [msg2,encoded,url] return msg2(encoded,"writeToURL:atomically:",url,1) ? 1 : 0;
}

unverified proc savePNG(image,url) uses [saveBitmap] {
    [saveBitmap,image,url] return saveBitmap(image,url,0);
}

// Panel responses: 1 = saved, 0 = cancelled, -1 = panel or write failure.
unverified proc saveBitmapPanel(image,jpeg) uses [classOf,ns,msg,msg1,saveBitmap,tr] {
    [image] if (!image) { [] return -1; }
    [classOf,msg] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel,ns,jpeg,tr] msg1(panel,"setNameFieldStringValue:",ns(jpeg ? tr("未命名.jpg","Untitled.jpg") : tr("未命名.png","Untitled.png")));
    [msg1,panel,ns,jpeg,tr] msg1(panel,"setPrompt:",ns(jpeg ? tr("輸出","Export") : tr("儲存","Save")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [classOf,msg1,ns,jpeg] var fileType = msg1(classOf("UTType"),"typeWithIdentifier:",ns(jpeg ? "public.jpeg" : "public.png"));
    [fileType] if (fileType) {
        [msg1,panel,classOf,fileType] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",fileType));
    } else {
        // Compatibility for hosts without UniformTypeIdentifiers loaded.
        [msg1,panel,classOf,ns,jpeg] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns(jpeg ? "jpg" : "png")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel,saveBitmap,image,jpeg] return saveBitmap(image,msg(panel,"URL"),jpeg) ? 1 : -1;
}

unverified proc savePanel(image) uses [saveBitmapPanel] {
    [saveBitmapPanel,image] return saveBitmapPanel(image,0);
}

// A failed or interrupted prompt must keep the document open. The caller
// may close only after explicit discard or successful completion of save.
unverified proc closePrompt(format) uses [classOf,ns,msg,msg1,tr] {
    [format] var vectors = format==1;
    [classOf,msg] var alert = msg(classOf("NSAlert"),"new");
    [alert] if (!alert) { [] return 0; }
    [msg1,alert,ns,vectors,tr] msg1(alert,"setMessageText:",ns(vectors ?
        tr("要儲存向量圖形嗎？","Save your vector artwork?") :
        tr("要儲存整份繪圖專案嗎？","Save the entire project?")));
    [msg1,alert,ns,vectors,tr,format] msg1(alert,"setInformativeText:",ns(vectors ?
        tr("向量物件另存為 SVG。捨棄後，未儲存的向量編輯將遺失。",
            "Save your artwork as an SVG file. Discarding changes will erase your unsaved vector edits.") :
        format==2 ? tr("只有能完整保留的 KRA 才會存回原檔，其餘作品可另存 ORA。捨棄後會遺失變更。",
            "Save updates the KRA only when all data can be preserved. Otherwise you can save an ORA. Discarding loses your changes.") :
        tr("ORA 包含點陣圖層及向量原稿。捨棄後，未儲存的變更將遺失。",
            "The ORA file includes your paint layers and original vector artwork. Discarding changes will erase your unsaved edits.")));
    [msg1,alert,ns,vectors,tr,format] msg1(alert,"addButtonWithTitle:",ns(vectors ? tr("儲存 SVG","Save SVG") : format==2 ? tr("儲存專案","Save Project") : tr("儲存 ORA","Save ORA")));
    [msg1,alert,ns,tr] var cancelButton = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancelButton,msg,ns] msg1(cancelButton,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,ns,tr] var discardButton = msg1(alert,"addButtonWithTitle:",ns(tr("捨棄變更","Discard Changes")));
    [msg1,discardButton] msg1(discardButton,"setHasDestructiveAction:",1);
    [msg,alert] var choice = msg(alert,"runModal");
    [msg,alert] msg(alert,"release");
    [choice] return choice==1000 ? 2 : choice==1002 ? 1 : 0;
}
