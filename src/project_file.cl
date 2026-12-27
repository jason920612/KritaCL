// Retained URL and identity, KRA flag, retained source warnings.
buffer projectFile[4];
// Keep the KRA source protected even after a successful Save As ORA.
// Device, inode, retained origin URL. Reset only on document replacement.
buffer kraOrigin[3];

unverified proc forgetSaveTarget() uses [projectFile,msg] {
    [msg,projectFile] msg(projectFile[0],"release");
    [msg,projectFile] msg(projectFile[1],"release");
    [msg,projectFile] msg(projectFile[3],"release");
    [projectFile] projectFile[3] = 0;
    [projectFile] projectFile[2] = 0;
    [projectFile] projectFile[0] = 0;
    [projectFile] projectFile[1] = 0;
    [] return 1;
}

unverified proc forgetProjectFile() uses [forgetSaveTarget,msg,kraOrigin] {
    [forgetSaveTarget] forgetSaveTarget();
    [msg,kraOrigin] msg(kraOrigin[2],"release");
    [kraOrigin] kraOrigin[2] = 0;
    [kraOrigin] kraOrigin[0] = 0;
    [kraOrigin] kraOrigin[1] = 0;
    [] return 1;
}

unverified proc bindSavedProject(url) uses [projectFile,projectIdentity,msg,forgetSaveTarget] {
    [projectIdentity,url] var identity = projectIdentity(url);
    // Retain first. A second save reuses the current URL, which may have
    // no other owners after draining the save panel's autorelease pool.
    [identity] if (identity) { [msg,url] msg(url,"retain"); }
    [forgetSaveTarget] forgetSaveTarget();
    [identity] if (!identity) { [] return 0; }
    [projectFile,url] projectFile[0] = url;
    [projectFile,msg,identity] projectFile[1] = msg(identity,"retain");
    [] return 1;
}

unverified proc savedFileMatches() uses [projectFile,projectIdentity,msg1] {
    [projectFile,projectIdentity] var identity = projectIdentity(projectFile[0]);
    [identity,msg1,projectFile] return identity && msg1(identity,"isEqualToData:",projectFile[1]);
}

// A KRA origin can be read-only. Keep its URL even in that case so that
// an explicit Export Copy cannot replace a file that Save would protect.
unverified proc kraBound() uses [projectFile] { [projectFile] return projectFile[2]; }
unverified proc kraProtected() uses [projectFile] { [projectFile] return projectFile[2] && projectFile[3]; }

unverified proc addKraWarning(list,reason) uses [msg1,ns] {
    [reason] if (!reason) { [list] return list; }
    [list] if (!list) { [reason] return reason; }
    [msg1,list,ns,reason] return msg1(msg1(list,"stringByAppendingString:",ns("\n")),"stringByAppendingString:",reason);
}

unverified proc trackKraFile(info) uses [msg,kraOrigin] {
    [msg,info,kraOrigin] kraOrigin[0] = msg(info,"fileSystemNumber");
    [msg,info,kraOrigin] kraOrigin[1] = msg(info,"fileSystemFileNumber");
    [] return 1;
}

// Called only after the decoder has committed the new document. The
// identity was sampled before reading the file, outside the decode pool.
unverified proc rememberKraSource(url,identity,members) uses [kraSourceRisks,msg,msg1,ns,projectIdentity,addKraWarning,tr,projectFile,trackKraFile,draftInfo,kraOrigin] {
    [kraSourceRisks,members] var risk = kraSourceRisks(members);
    [trackKraFile,draftInfo,url] trackKraFile(draftInfo(url));
    [msg,url] var ext = msg(msg(url,"pathExtension"),"lowercaseString");
    [msg1,ext,ns,identity,projectIdentity,url] if (!msg1(ext,"isEqualToString:",ns("kra")) || !identity ||
        !msg1(identity,"isEqualToData:",projectIdentity(url))) {
        [addKraWarning,risk,ns,tr] risk = addKraWarning(risk,ns(tr(
            "開啟時無法確認 KRA 原檔的路徑或版本。",
            "The original KRA path or version could not be confirmed while opening.")));
    }
    [projectFile,msg,url] projectFile[0] = msg(url,"retain");
    [projectFile,msg,identity] projectFile[1] = msg(identity,"retain");
    [projectFile] projectFile[2] = 1;
    [kraOrigin,msg,url] kraOrigin[2] = msg(url,"retain");
    [projectFile,msg,risk] projectFile[3] = msg(risk,"retain");
    [] return 1;
}

unverified proc sameKraDestination(url) uses [msg,msg1,classOf,msg2,kraOrigin] {
    [url,kraOrigin] if (!kraOrigin[2] || !url) { [] return 0; }
    [msg,kraOrigin] var from = msg(kraOrigin[2],"URLByResolvingSymlinksInPath");
    [msg,url] var to = msg(url,"URLByResolvingSymlinksInPath");
    [msg,from] var a = msg(msg(from,"path"),"stringByStandardizingPath");
    [msg,to] var b = msg(msg(to,"path"),"stringByStandardizingPath");
    [a,b,msg1] if (!a || !b || !msg1(a,"caseInsensitiveCompare:",b)) { [] return 1; }
    [msg,classOf] var fm = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,fm,a] var first = msg2(fm,"attributesOfItemAtPath:error:",a,0);
    [msg2,fm,b] var second = msg2(fm,"attributesOfItemAtPath:error:",b,0);
    [second,msg,kraOrigin] if (second && kraOrigin[1] && msg(second,"fileSystemNumber")==kraOrigin[0] &&
        msg(second,"fileSystemFileNumber")==kraOrigin[1]) { [] return 1; }
    [first,second,msg] return first && second && msg(first,"fileSystemNumber")==msg(second,"fileSystemNumber") &&
        msg(first,"fileSystemFileNumber")==msg(second,"fileSystemFileNumber");
}

unverified proc allowCopyURL(url) uses [sameKraDestination,msg,classOf,msg1,ns,tr] {
    [sameKraDestination,url] if (!sameKraDestination(url)) { [] return 1; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("請為副本選擇其他檔名","Choose a different filename for the copy")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("未寫入任何檔案。副本與原始 KRA 必須分開儲存。",
        "Nothing was written. Save the copy separately from the original KRA.")));
    [msg,alert] msg(alert,"runModal");
    [] return 0;
}

unverified proc updateKraProject() uses [projectFile,kraEditRisks,savedFileMatches,msg,classOf,retainKraCopy,writeKraVerified] {
    [projectFile,kraEditRisks] if (projectFile[3] || kraEditRisks()) { [] return -3; }
    [savedFileMatches] if (!savedFileMatches()) { [] return -2; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [retainKraCopy] var archive = retainKraCopy();
    [archive,writeKraVerified,projectFile] var result = archive ? writeKraVerified(projectFile[0],archive,projectFile[1]) : -1;
    [msg,archive] msg(archive,"release");
    [msg,pool] msg(pool,"drain");
    [result] return result;
}

unverified proc kraSaveWarnings(result) uses [addKraWarning,projectFile,kraEditRisks,savedFileMatches,ns,tr] {
    [addKraWarning,projectFile,kraEditRisks] var why = addKraWarning(projectFile[3],kraEditRisks());
    [result,projectFile,savedFileMatches] if (result== -2 || (!projectFile[3] && !savedFileMatches())) {
        [addKraWarning,why,ns,tr] why = addKraWarning(why,ns(tr(
            "原檔已移動、被外部修改，或無法安全替換。",
            "The original file moved, changed outside KritaCL or cannot be replaced safely.")));
    }
    [result,why] if (result== -1 || !why) {
        [addKraWarning,why,ns,tr] why = addKraWarning(why,ns(tr(
            "無法建立、驗證或替換 KRA。請檢查磁碟空間與資料夾權限。",
            "KritaCL could not prepare, verify or replace the KRA. Check free space and folder permissions.")));
    }
    [why] return why;
}

// 0 unbound, -1 write failed, -2 conflict, -3 unsafe conversion, 1 saved. Recheck after the
// potentially long layer encode, immediately before the atomic write.
unverified proc updateSavedProject() uses [projectFile,savedFileMatches,oraArchive,msg,classOf,msg2,bindSavedProject,kraBound,updateKraProject] {
    [projectFile] var url = projectFile[0];
    [url] if (!url) { [] return 0; }
    [kraBound] if (kraBound()) { [updateKraProject] return updateKraProject(); }
    [savedFileMatches] if (!savedFileMatches()) { [] return -2; }
    // A close prompt can save and open another document in one event.
    // Drop the finished archive before that second decode begins.
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [oraArchive] var archive = oraArchive();
    [archive,savedFileMatches,msg2,url] var result = !archive ? -1 : !savedFileMatches() ? -2 :
        msg2(archive,"writeToURL:atomically:",url,1) ? 1 : -1;
    [msg,pool] msg(pool,"drain");
    [result] if (result==1) { [bindSavedProject,url] bindSavedProject(url); }
    [result] return result;
}

unverified proc saveProject(asNew) uses [saveOraPanel,updateSavedProject,msg,msg1,classOf,ns,tr,kraBound,confirmKraAlternative,kraSaveWarnings] {
    [asNew] if (asNew) { [saveOraPanel] return saveOraPanel(); }
    [updateSavedProject] var result = updateSavedProject();
    [result,kraBound] if (result<0 && kraBound()) {
        [confirmKraAlternative,kraSaveWarnings,result,saveOraPanel] return confirmKraAlternative(kraSaveWarnings(result)) ? saveOraPanel() : 0;
    }
    [result] if (result==1 || result== -1) { [result] return result; }
    [result] if (result== -2) {
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("原檔已變更或移動","The original file has changed or moved")));
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
            "為保留外部修改，請選擇新名稱儲存這份完整專案。",
            "Save this project under a new name to keep changes made outside KritaCL.")));
        [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("另存新檔…","Save As…")));
        [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
        [msg,alert] if (msg(alert,"runModal")!=1000) { [] return 0; }
    }
    [saveOraPanel] return saveOraPanel();
}

unverified proc showSavedProject() uses [projectFile,msg1,msg,host,fileTitle] {
    [projectFile] var url = projectFile[0];
    [url] if (!url) { [] return 0; }
    [msg1,host,msg,url,fileTitle] msg1(host[1],"setTitle:",fileTitle(msg(url,"lastPathComponent")));
    [] return 1;
}

// One line per cause keeps the alert usable even on a long timeline.
// Names are native strings, never format strings or XML fragments.
unverified proc kraRiskLine(list,item,name,more) uses [msg,msg1,ns,classOf] {
    [msg,list] if (msg(list,"length")) { [msg1,list,ns] msg1(list,"appendString:",ns("\n")); }
    [msg1,list,ns] msg1(list,"appendString:",ns("• "));
    [msg1,list,ns,item] msg1(list,"appendString:",ns(item));
    [name] if (name) {
        [msg1,list,ns] msg1(list,"appendString:",ns(" — "));
        [msg1,list,name] msg1(list,"appendString:",name);
        [more] if (more>0) {
            [msg1,list,ns] msg1(list,"appendString:",ns(" (+"));
            [msg1,list,msg,classOf,more] msg1(list,"appendString:",msg(msg1(classOf("NSNumber"),"numberWithInteger:",more),"stringValue"));
            [msg1,list,ns] msg1(list,"appendString:",ns(")"));
        }
    }
    [] return 1;
}

// Check the live document on every Save, including after undo. Format 2
// preserves alpha locks, paint masks (even disabled), isolated groups,
// group tags and alpha links through the KritaCL XML attributes. Opening
// the timeline alone is a view change. Only timing data needs ORA.
unverified proc kraEditRisks() uses [msg,classOf,ns,tr,kraRiskLine,layerCount,folderCount,docBytes,selection,vectorCount,frameRate,stackInfo,layerId,layerName,adjustKind,celHold,kraMaskDevices,matteHasEffects,matteList,layerSlot,generatedKind] {
    [msg,classOf] var list = msg(classOf("NSMutableString"),"string");
    [list] if (!list) { [ns,tr] return ns(tr("無法檢查 KRA 相容性。","Could not check KRA compatibility.")); }
    [layerCount] var count = layerCount();
    [count] if (count<1 || count>12) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("KritaCL 的 KRA 檔須有 1 至 12 個繪圖層","KritaCL supports 1 to 12 paint layers in a KRA file"),0,0);
    }
    [folderCount] if (folderCount()>12) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("群組超過 12 個","More than 12 layer groups"),0,0);
    }
    // Same bank limit as copyPlanesFit, without setting an import error.
    [count,docBytes] if (count>503316480/docBytes()) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("圖層展開後超過 480 MiB","Expanded paint layers exceed 480 MiB"),0,0);
    }
    [count,folderCount,kraMaskDevices] if (count<=12 && folderCount()<=12 && kraMaskDevices(0,0)== -1) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("遮罩超過 256 張或展開後超過 480 MiB","More than 256 masks or 480 MiB of mask pixels"),0,0);
    }
    [selection] if (selection[0]) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("目前的選區","Current selection"),0,0);
    }
    [vectorCount] if (vectorCount()) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("可編輯的向量原稿","Editable vector artwork"),0,0);
    }
    [frameRate] if (frameRate()!=12) {
        [kraRiskLine,list,tr] kraRiskLine(list,tr("自訂動畫幀率","Custom animation frame rate"),0,0);
    }
    [] var deep = 0;
    [] var filters = 0;
    [] var filterName = 0;
    [] var sources = 0;
    [] var sourceName = 0;
    [] var effects = 0;
    [] var effectName = 0;
    [] var holds = 0;
    [] var holdName = 0;
    [count] var i = count;
    [i] while (i>0) {
        [i] i = i-1;
        [stackInfo,layerId,i] if (stackInfo[2] && layerId(i)==stackInfo[2]) { [layerName,i] deep = layerName(i); }
        [generatedKind,layerSlot,i] if (generatedKind(layerSlot(i))) {
            [sources] if (!sources) { [layerName,i] sourceName = layerName(i); }
            [sources] sources = sources+1;
        }
        [adjustKind,i] if (adjustKind(i)) {
            [filters] if (!filters) { [layerName,i] filterName = layerName(i); }
            [filters] filters = filters+1;
        }
        [matteHasEffects,matteList,layerSlot,i] if (matteHasEffects(matteList(layerSlot(i)))) {
            [effects] if (!effects) { [layerName,i] effectName = layerName(i); }
            [effects] effects = effects+1;
        }
        [celHold,i] if (celHold(i)!=1) {
            [holds] if (!holds) { [layerName,i] holdName = layerName(i); }
            [holds] holds = holds+1;
        }
    }
    [stackInfo] if (stackInfo[2]) {
        [kraRiskLine,list,tr,deep] kraRiskLine(list,tr("16 位元原稿與調色設定","16-bit source and color adjustments"),deep,0);
    }
    [filters,stackInfo] if (filters || stackInfo[8]) {
        [kraRiskLine,list,tr,filterName,filters] kraRiskLine(list,tr("可編輯的濾鏡圖層","Editable filter layers"),filterName,filters-1);
    }
    [sources] if (sources) {
        [kraRiskLine,list,tr,sourceName,sources] kraRiskLine(list,tr("無法在 KRA 保留連動、外部檔案或填充圖層",
            "Clone, file or fill layers require a full ORA project"),sourceName,sources-1);
    }
    [effects] if (effects) {
        [kraRiskLine,list,tr,effectName,effects] kraRiskLine(list,tr("KritaCL 無法在 KRA 保留上色遮罩、濾鏡遮罩或變形遮罩，包含已停用的遮罩",
            "KritaCL cannot preserve colorize, filter or transform masks in KRA, including disabled masks"),effectName,effects-1);
    }
    [holds] if (holds) {
        [kraRiskLine,list,tr,holdName,holds] kraRiskLine(list,tr("動畫逐格停留時間","Animation frame holds"),holdName,holds-1);
    }
    [msg,list] return msg(list,"length") ? list : 0;
}

// The caller owns the decision to open a new ORA save panel. Cancelling
// this alert or the panel must leave the project and its draft intact.
unverified proc confirmKraAlternative(details) uses [msg,msg1,classOf,ns,tr] {
    [details,msg] if (!details || !msg(details,"length")) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [alert] if (!alert) { [] return 0; }
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("保留原始 KRA，另存完整 ORA 專案？","Keep the original KRA and save an ORA project?")));
    [msg1,alert,details,ns,tr] msg1(alert,"setInformativeText:",msg1(details,"stringByAppendingString:",ns(tr(
        "\n\n原始 KRA 不會變更。另存成功後，後續儲存會更新新的 ORA 檔。",
        "\n\nThe original KRA will stay unchanged. After you save, future saves will update the new ORA file."))));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("另存完整 ORA…","Save as ORA…")));
    [msg1,alert,ns,tr] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg,alert] return msg(alert,"runModal")==1000;
}

// Validate an encoded native save without loading it into the editor.
// The XML must describe the current paint stack, including its folders,
// active layer and masks. One scratch plane suffices for all devices.
unverified proc kraCheckDevices(files,icc,count,tmp) uses [copyMem,msg,msg1,ns,kraMember,load32,kraReadDevice,transparentPaper,kraMaskMember,kraMaskPixels,docWidth,docHeight,abiCall,symbol,docBytes,layerRead,kraRowOwner,matteCount,kraMaskIndex,matteList,mattePixels] {
    [transparentPaper] var i = transparentPaper() ? 0 : -1;
    [i,count] while (i<count) {
        [msg1,files,ns,kraMember,i] var profile = msg1(files,"objectForKey:",ns(kraMember(i,".icc")));
        [msg1,files,ns,kraMember,i] var fallback = msg1(files,"objectForKey:",ns(kraMember(i,".defaultpixel")));
        [msg1,files,ns,kraMember,i] var device = msg1(files,"objectForKey:",ns(kraMember(i,"")));
        [i] if (i>=0) { [abiCall,symbol,tmp,docBytes] abiCall(symbol("memset"),tmp,0,docBytes(),0,0,0,0); }
        [msg1,profile,icc,msg,fallback,load32,kraReadDevice,device,i,tmp] if (!msg1(profile,"isEqualToData:",icc) ||
            msg(fallback,"length")!=4 || load32(msg(fallback,"bytes"),0) || !kraReadDevice(device,i<0 ? 0 : tmp)) { [] return 0; }
        [i] if (i>=0) {
            [layerRead,i] var originalPixels = layerRead(i);
            [originalPixels,abiCall,symbol,tmp,docBytes] if (!originalPixels || abiCall(symbol("memcmp"),tmp,originalPixels,docBytes(),0,0,0,0)) { [] return 0; }
        }
        [i] i = i+1;
    }
    [] var row = 0;
    [row] while (row<25) {
        [kraRowOwner,row] var owner = kraRowOwner(row);
        [owner,matteCount] var n = owner== -1000001 ? 0 : matteCount(owner);
        [] i = 0;
        [i,n] while (i<n) {
            [kraMaskIndex,row,i,matteList,owner] var id = kraMaskIndex(row,i,matteList(owner)!=0);
            [msg1,files,ns,kraMaskMember,id] var pixels = msg1(files,"objectForKey:",ns(kraMaskMember(id,0)));
            [msg1,files,ns,kraMaskMember,id] var defaultPixel = msg1(files,"objectForKey:",ns(kraMaskMember(id,1)));
            [msg,defaultPixel] if (msg(defaultPixel,"length")!=1) { [] return 0; }
            [copyMem,tmp,msg,defaultPixel] copyMem(tmp,msg(defaultPixel,"bytes"),1);
            [mattePixels,owner,i] var plane = mattePixels(owner,i);
            [plane,load32,tmp,row,kraMaskPixels,pixels,defaultPixel,docWidth,docHeight,abiCall,symbol] if (!plane || load32(tmp,0)%256!=(row==24 ? 0 : 255) ||
                !kraMaskPixels(pixels,defaultPixel,0,0,tmp,docWidth(),docHeight()) ||
                abiCall(symbol("memcmp"),plane,tmp,docWidth()*docHeight(),0,0,0,0)) { [] return 0; }
            [i] i = i+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

unverified proc kraCheckArchive(data) uses [unpackRasterZip,msg,msg1,ns,kraLayers,kraXML,layerCount,transparentPaper,completeRaster,load32,oraDimension,docWidth,docHeight,memAlloc,memFree,docBytes,kraCheckDevices,kraMaskDevices] {
    [unpackRasterZip,data] var files = unpackRasterZip(data,2);
    [layerCount] var count = layerCount();
    [files,count] if (!files || count<1 || count>12) { [] return 0; }
    [kraMaskDevices] var masks = kraMaskDevices(0,0);
    [msg,files,count,transparentPaper,masks] if (masks<0 ||
        msg(files,"count")!=5+3*(count+1-transparentPaper())+2*masks) { [] return 0; }
    [msg1,files,ns] var mime = msg1(files,"objectForKey:",ns("mimetype"));
    [msg1,files,ns] var xml = msg1(files,"objectForKey:",ns("maindoc.xml"));
    [msg1,files,ns] var icc = msg1(files,"objectForKey:",ns("KritaCL/annotations/icc"));
    [msg1,mime,ns,kraLayers,xml,kraXML,count,msg,icc,load32] if (!msg1(mime,"isEqualToData:",msg1(ns("application/x-krita"),"dataUsingEncoding:",4)) ||
        !kraLayers(xml) || !msg1(xml,"isEqualToData:",kraXML(count,0)) ||
        msg(icc,"length")<128 || load32(msg(icc,"bytes"),36)!=1886610273) { [] return 0; }
    [] var i = 0;
    [i] while (i<2) {
        [msg1,files,ns,i] var png = msg1(files,"objectForKey:",ns(i ? "preview.png" : "mergedimage.png"));
        [msg,png] var p = msg(png,"bytes");
        [msg,png,completeRaster,load32,p,oraDimension,i,docWidth,docHeight] if (msg(png,"length")<45 ||
            !completeRaster(png,msg(png,"length")) || load32(p,0)!=1196314761 || load32(p,12)!=1380206665 ||
            (!i && (oraDimension(load32(p,16))!=docWidth() || oraDimension(load32(p,20))!=docHeight()))) { [] return 0; }
        [i] i = i+1;
    }
    [memAlloc,docBytes] var tmp = memAlloc(docBytes()+4);
    [tmp,kraCheckDevices,files,icc,count] var ok = tmp && kraCheckDevices(files,icc,count,tmp);
    [memFree,tmp] memFree(tmp);
    [ok] return ok;
}

// Darwin arm64 struct stat. The first word contains device, mode and
// link count. Check the inode, owner/group, nanosecond mtime and length
// too. An exchange changes ctime, so that field cannot identify a file
// across the rename. lstat never follows a replacement symlink.
unverified proc kraSameFile(path,saved,now) uses [abiCall,symbol,load64] {
    [abiCall,symbol,path,now,load64,saved] return !abiCall(symbol("lstat"),path,now,0,0,0,0,0) &&
        load64(now)==load64(saved) && load64(now+8)==load64(saved+8) && load64(now+16)==load64(saved+16) &&
        load64(now+48)==load64(saved+48) && load64(now+56)==load64(saved+56) && load64(now+96)==load64(saved+96);
}

// At offset four Darwin stores two 16-bit fields, mode and link count.
// Require S_IFREG (8 in the high nibble of mode) with exactly one name.
unverified proc kraSingleFile(info) uses [load32] {
    [load32,info] var fields = load32(info,4);
    [fields] return fields/65536==1 && fields/4096%16==8;
}

// A short write or read is a failed save. Sync first, then compare the
// entire file in bounded chunks before inflating those exact bytes.
// Keeping a second full archive in memory can cost another 640 MiB.
unverified proc kraCheckWrite(fd,data,chunk) uses [msg,abiCall,symbol] {
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [symbol] var preadFn = symbol("pread");
    [symbol] var compare = symbol("memcmp");
    [] var at = 0;
    [at,n] while (at<n) {
        [n,at] var size = n-at>1048576 ? 1048576 : n-at;
        [abiCall,preadFn,fd,chunk,size,at,compare,p] if (abiCall(preadFn,fd,chunk,size,at,0,0,0)!=size ||
            abiCall(compare,chunk,p+at,size,0,0,0,0)) { [] return 0; }
        [at,size] at = at+size;
    }
    [abiCall,preadFn,fd,chunk,n] return !abiCall(preadFn,fd,chunk,1,n,0,0,0);
}

// RENAME_SWAP requires two existing names. There is no plain rename
// fallback that could recreate a missing destination. If a concurrent
// replacement wins the last race, exchange it back while the published
// name still identifies our staging file. Never unlink an unknown file.
unverified proc kraExchange(path,temp,old,fresh,now) uses [kraSameFile,abiCall,symbol] {
    // RENAME_SWAP (2) | RENAME_NOFOLLOW_ANY (16).
    [symbol] var exchange = symbol("renamex_np");
    [abiCall,exchange,path,temp] if (abiCall(exchange,temp,path,18,0,0,0,0)) {
        [kraSameFile,path,old,now] return kraSameFile(path,old,now) ? -1 : -2;
    }
    [kraSameFile,path,fresh,now] if (!kraSameFile(path,fresh,now)) { [] return -2; }
    [kraSameFile,temp,old,now] var matched = kraSameFile(temp,old,now);
    [matched,abiCall,symbol,temp] if (matched && !abiCall(symbol("unlink"),temp,0,0,0,0,0,0)) { [] return 1; }
    [kraSameFile,path,fresh,now] if (kraSameFile(path,fresh,now)) {
        [abiCall,exchange,temp,path] abiCall(exchange,temp,path,18,0,0,0,0);
    }
    [matched] return matched ? -1 : -2;
}

unverified proc kraWriteStage(url,archive,identity,work) uses [msg,msg1,utf,abiCall,symbol,projectIdentity,load32,load64,kraCheckWrite,kraCheckArchive,kraExchange,kraSameFile,kraSingleFile] {
    [work] var old = work;
    [work] var fresh = work+160;
    [work] var now = work+320;
    [work] var temp = work+480;
    // Resolve parent aliases such as /var before using RENAME_NOFOLLOW_ANY.
    // Preserve the final name unchanged so that links are always rejected.
    [work] var path = work+1504;
    [msg,url] var dir = msg(msg(url,"URLByDeletingLastPathComponent"),"fileSystemRepresentation");
    [msg,url] var name = msg(msg(url,"lastPathComponent"),"fileSystemRepresentation");
    [dir,name,abiCall,symbol,path,utf,temp] if (!dir || !name || !abiCall(symbol("realpath"),dir,path,0,0,0,0,0) ||
        abiCall(symbol("strlcat"),path,utf("/"),1024,0,0,0,0)>=1024 ||
        abiCall(symbol("strlcpy"),temp,path,1024,0,0,0,0)>=1024 ||
        abiCall(symbol("strlcat"),path,name,1024,0,0,0,0)>=1024) { [] return -2; }
    [path,abiCall,symbol,old,kraSingleFile,msg1,projectIdentity,url,identity] if (abiCall(symbol("lstat"),path,old,0,0,0,0,0) ||
        !kraSingleFile(old) ||
        !msg1(projectIdentity(url),"isEqualToData:",identity)) { [] return -2; }
    [abiCall,symbol,temp,path,utf] if (abiCall(symbol("strlcat"),temp,utf(".KritaCL-write.XXXXXX"),1024,0,0,0,0)>=1024 ||
        abiCall(symbol("access"),path,2,0,0,0,0,0)) { [] return -1; }
    // mkostemp creates the file exclusively with mode 0600, O_CLOEXEC.
    [abiCall,symbol,temp] var fd = abiCall(symbol("mkostemp"),temp,16777216,0,0,0,0,0);
    [fd] if (fd<0 || fd>2147483647) { [] return -1; }
    [msg,archive] var n = msg(archive,"length");
    [abiCall,symbol,fd,msg,archive,n,load32,old] var ok = abiCall(symbol("write"),fd,msg(archive,"bytes"),n,0,0,0,0)==n &&
        !abiCall(symbol("fchmod"),fd,load32(old,4)%512,0,0,0,0,0) && !abiCall(symbol("fsync"),fd,0,0,0,0,0,0);
    // Stamp the descriptor before reading. Even a late change to a byte
    // already compared must invalidate this candidate before publication.
    [abiCall,symbol,fd,fresh,kraSingleFile] var known = !abiCall(symbol("fstat"),fd,fresh,0,0,0,0,0) && kraSingleFile(fresh);
    [ok,known,load64,fresh,n,kraCheckWrite,fd,archive,work] ok = ok && known && load64(fresh+96)==n &&
        kraCheckWrite(fd,archive,work+2528);
    [abiCall,symbol,fd] var closed = !abiCall(symbol("close"),fd,0,0,0,0,0,0);
    [] var result = -1;
    [ok,closed,kraCheckArchive,archive,kraSameFile,temp,fresh,now] if (ok && closed && kraCheckArchive(archive) &&
        kraSameFile(temp,fresh,now)) {
        [msg1,projectIdentity,url,identity,kraSameFile,path,old,now,kraExchange,temp,fresh] result =
            msg1(projectIdentity(url),"isEqualToData:",identity) && kraSameFile(path,old,now) ?
            kraExchange(path,temp,old,fresh,now) : -2;
    }
    [result,known,kraSameFile,temp,fresh,now] if (result!=1 && known && kraSameFile(temp,fresh,now)) {
        [abiCall,symbol,temp] abiCall(symbol("unlink"),temp,0,0,0,0,0,0);
    }
    [result] return result;
}

unverified proc writeKraVerified(url,archive,identity) uses [msg,classOf,projectFileLimit,memAlloc,memFree,kraWriteStage,kraBound,projectFile,draftInfo,projectIdentity,kraSameFile,trackKraFile] {
    [url,msg,identity] if (!url || !msg(url,"isFileURL") || !msg(identity,"length")) { [] return -2; }
    [msg,archive,projectFileLimit] if (msg(archive,"length")<76 || msg(archive,"length")>projectFileLimit()) { [] return -1; }
    // Three stat records, two PATH_MAX buffers and one readback block.
    [memAlloc] var work = memAlloc(2528+1048576);
    [work] if (!work) { [] return -1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [kraWriteStage,url,archive,identity,work] var result = kraWriteStage(url,archive,identity,work);
    // Bind only the inode we just verified. An external writer may have
    // replaced the destination between the exchange and this sample.
    [result,kraBound,url,projectFile,identity] if (result==1 && kraBound() && url==projectFile[0] && identity==projectFile[1]) {
        [draftInfo,url] var current = draftInfo(url);
        [projectIdentity,url] var nextIdentity = projectIdentity(url);
        [current,nextIdentity,kraSameFile,work] if (!current || !nextIdentity || !kraSameFile(work+1504,work+160,work+320)) {
            [] result = -2;
        } else {
            [trackKraFile,current] trackKraFile(current);
            [msg,projectFile] msg(projectFile[1],"release");
            [projectFile,msg,nextIdentity] projectFile[1] = msg(nextIdentity,"retain");
        }
    }
    [msg,pool] msg(pool,"drain");
    [memFree,work] memFree(work);
    [result] return result;
}
