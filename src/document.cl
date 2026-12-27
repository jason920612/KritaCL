// Install a fully decoded document in one step. Call only with distinct,
// live staging allocations owned by the decoder. Do not reset history or
// touch a pixel until the entire descriptor has been validated.
unverified proc replaceDocument(count,active,pixels,metadata) uses [replaceGrouped] {
    [replaceGrouped,count,active,pixels,metadata] return replaceGrouped(count,active,pixels,metadata,0);
}
unverified proc replaceGrouped(count,active,pixels,metadata,groups) uses [opacityCollect,folderUIReset,load32,finishStroke,resetSelection,stackInfo,tileDocument,layerTile,historyCursor,revision,docTiles,deepReset,forgetProjectFile,historyReset,clearCanvasHistory,swapInstallDocument,layerReserve,abiCall,symbol,stackBank,layerCapacity,putOrderSlot,putSlotVisible,putSlotOpacity,putSlotMode,putSlotLock,putSlotLink,putSlotGroup,putSlotTag,layerCompact,load64,tileState,stackSlotBytes,tileDirBytes,swapReject,cloneClear] {
    [count,active,pixels,metadata] if (!pixels || !metadata || count<1 || active<0 || active>=count) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count) {
        [load32,metadata,i] var mask = load32(metadata,i*16+12)/8;
        [load32,i,metadata,mask,count] if (mask>count || mask==i+1 || load32(metadata,i*16)>1 || load32(metadata,i*16+4)>100 ||
            load32(metadata,i*16+8)>11) { [] return 0; }
        [i] i = i+1;
    }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [groups,count] var needed = groups>count ? groups : count;
    [layerReserve,needed] if (!layerReserve(needed)) { [swapReject] return swapReject(1); }
    [tileDocument,count,pixels] if (!tileDocument(count,pixels)) { [] return 0; }
    [resetSelection] resetSelection();
    [forgetProjectFile] forgetProjectFile();
    [cloneClear] cloneClear();
    [historyReset] historyReset();
    [clearCanvasHistory] clearCanvasHistory();
    [swapInstallDocument] swapInstallDocument();
    [opacityCollect] opacityCollect(1);
    [deepReset] deepReset();
    [layerCompact,needed] layerCompact(needed);
    [stackInfo] stackInfo[7] = 0;
    [folderUIReset] folderUIReset();
    [stackInfo] stackInfo[6] = 0;
    [stackInfo] stackInfo[8] = 0;
    [stackInfo] stackInfo[9] = 0;
    [stackInfo] stackInfo[10] = 0;
    [abiCall,symbol,stackBank,layerCapacity,stackSlotBytes] abiCall(symbol("memset"),stackBank[1],0,stackSlotBytes()*layerCapacity(),0,0,0,0);
    [stackInfo,count] stackInfo[0] = count;
    [stackInfo,active] stackInfo[1] = active;
    [] i = 0;
    [i,layerCapacity] while (i<layerCapacity()) {
        [i,putOrderSlot] putOrderSlot(i,i);
        [i,count,load32,metadata,putSlotVisible] putSlotVisible(i,i<count ? load32(metadata,16*i) : 1);
        [i,count,load32,metadata,putSlotOpacity] putSlotOpacity(i,i<count ? load32(metadata,16*i+4) : 100);
        [i,count,load32,metadata,putSlotMode] putSlotMode(i,i<count ? load32(metadata,16*i+8) : 0);
        [count,i,load32,metadata] var flags = i<count ? load32(metadata,16*i+12) : 0;
        [i,flags,putSlotLock] putSlotLock(i,flags%2);
        [i,flags,putSlotLink] putSlotLink(i,flags/8);
        [i,flags,putSlotGroup] putSlotGroup(i,flags/2%4);
        [] var t = 0;
        [i,count,t,docTiles] while (i<count && t<docTiles()) {
            [load64,tileState,i,t,tileDirBytes] if (load64(tileState[0]+tileDirBytes()*i+8*t)) { [putSlotTag,i,t] putSlotTag(i,t,1); }
            [t] t = t+1;
        }
        [i] i = i+1;
    }
    [] i = 0;
    [i,docTiles] while (i<docTiles()) {
        [layerTile,i] layerTile(i);
        [i] i = i+1;
    }
    [historyCursor] historyCursor[0] = 0;
    [historyCursor] historyCursor[1] = 0;
    [historyCursor] historyCursor[2] = 0;
    [revision] revision[2] = revision[2]+1;
    [revision] revision[0] = revision[2];
    [revision] revision[1] = revision[2];
    [] return 1;
}

unverified proc fileOperation(kind) uses [stackInfo,adjustCopyPanel,savePSDPanel,finishStroke,state,memAlloc,openPanel,layerImport,memFree,saveProject,paintSaved,exportPanel,openOraPanel,replaceDocument,store32,importKraPanel,saveKraPanel,openKraPanel,saveGIFPanel,saveAPNGPanel,frameRate,saveSVGPanel,loadSVGPanel,enterVectorEdit,vectorSaved,docBytes,blankPlanes,addRasterPanel,markProjectSaved,projectBaseline,vectorState] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [state] state[10] = 0;
    [kind,stackInfo] if (kind==11 && stackInfo[8]) { [adjustCopyPanel] return adjustCopyPanel(11); }
    [kind] if (kind==47) { [savePSDPanel] return savePSDPanel(); }
    [kind] if (kind==17) { [addRasterPanel] return addRasterPanel(); }
    [kind] if (kind==8) { [openOraPanel] return openOraPanel(); }
    [kind] if (kind==9) {
        [memAlloc] var blank = memAlloc(16);
        [blank] if (!blank) { [] return -1; }
        [store32,blank] store32(blank,0,1);
        [store32,blank] store32(blank,4,100);
        [replaceDocument,blank,blankPlanes] var ok = replaceDocument(1,0,blankPlanes[0],blank);
        [memFree,blank] memFree(blank);
        [ok] return ok ? 1 : -1;
    }
    [kind] if (kind==14) { [saveSVGPanel] return saveSVGPanel(); }
    [kind] if (kind==15) {
        [vectorState] var serial = vectorState[4];
        [loadSVGPanel] var status = loadSVGPanel();
        [status] if (status==1) {
            [vectorState,serial] vectorState[4] = serial+1;
            [vectorState] vectorState[2] = vectorState[4];
            [vectorState] vectorState[3] = vectorState[4];
            [enterVectorEdit] enterVectorEdit();
            [projectBaseline] projectBaseline[4] = projectBaseline[4]+1;
        }
        [status] return status;
    }
    [kind] if (kind==38) { [saveAPNGPanel,frameRate] return saveAPNGPanel(frameRate()); }
    [kind] if (kind==13) { [saveGIFPanel,frameRate] return saveGIFPanel(frameRate()); }
    [kind] if (kind==12) { [openKraPanel] return openKraPanel(); }
    [kind] if (kind==11) { [saveKraPanel] return saveKraPanel(); }
    [kind] if (kind==5 || kind==10) {
        [memAlloc,docBytes] var dst = memAlloc(docBytes());
        [dst] if (!dst) { [] return -1; }
        [openPanel,dst,kind,importKraPanel] var readResult = kind==10 ? importKraPanel(dst) : openPanel(dst);
        [readResult,layerImport,dst] if (readResult==1 && !layerImport(dst)) { [] readResult = -1; }
        [memFree,dst] memFree(dst);
        [readResult] return readResult;
    }
    [kind] if (kind==7 || kind==41) {
        [saveProject,kind] var saved = saveProject(kind==41);
        [saved] if (saved==1) { [paintSaved] paintSaved(); [vectorSaved] vectorSaved(); [markProjectSaved] markProjectSaved(); }
        [saved] return saved;
    }
    [kind] if (kind==3 || kind==6) { [exportPanel,kind] return exportPanel(kind==3 ? 0 : 1,100); }
    [kind] if (kind>=20 && kind<38) {
        [kind] var size = (kind-20)%3;
        [exportPanel,kind,size] return exportPanel((kind-20)/3,size==0 ? 50 : size==1 ? 100 : 200);
    }
    [] return -1;
}

unverified proc fileCommand(kind) uses [stackInfo,fileOperation,msg1,host,newCanvasPanel,showSavedProject,statusTitle,rasterLimitIssue,reportRasterLimit] {
    [rasterLimitIssue] rasterLimitIssue[0] = 0;
    [fileOperation,kind,newCanvasPanel] var result = kind==9 ? newCanvasPanel() : fileOperation(kind);
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [result,reportRasterLimit] if (result<0 && reportRasterLimit()) { [] return 0; }
    [result,kind,showSavedProject] if (result==1 && (kind==7 || kind==41) && showSavedProject()) { [] return 1; }
    [result] if (result) {
        [result,kind,statusTitle,stackInfo] var title = result<0 ? statusTitle("KritaCL   ·   檔案操作失敗","KritaCL   ·   File operation failed") :
            (kind==11 || kind==47) && stackInfo[8] ? statusTitle("KritaCL   ·   已匯出合成副本","KritaCL   ·   Merged copy exported") :
            kind==47 ? statusTitle("KritaCL   ·   已匯出分層 PSD 副本","KritaCL   ·   Layered PSD copy exported") :
            kind==41 ? statusTitle("KritaCL   ·   ORA 已另存","KritaCL   ·   ORA saved as a new file") :
            kind==38 ? statusTitle("KritaCL   ·   APNG 已匯出","KritaCL   ·   APNG exported") :
            kind>=20 ? statusTitle("KritaCL   ·   影像已匯出","KritaCL   ·   Image exported") :
            kind==17 ? statusTitle("KritaCL   ·   已匯入新圖層","KritaCL   ·   Image imported as a new layer") :
            kind==15 ? statusTitle("KritaCL   ·   SVG 已開啟","KritaCL   ·   SVG opened") :
            kind==14 ? statusTitle("KritaCL   ·   SVG 已儲存","KritaCL   ·   SVG saved") :
            kind==13 ? statusTitle("KritaCL   ·   GIF 已匯出","KritaCL   ·   GIF exported") :
            kind==12 ? statusTitle("KritaCL   ·   KRA 分層副本已開啟","KritaCL   ·   Layered KRA copy opened") :
            kind==11 ? statusTitle("KritaCL   ·   已匯出實驗性 KRA 副本","KritaCL   ·   Experimental KRA copy exported") :
            kind==10 ? statusTitle("KritaCL   ·   已匯入 KRA 合成圖","KritaCL   ·   Merged KRA image imported") :
            kind==9 ? statusTitle("KritaCL   ·   未命名","KritaCL   ·   Untitled") :
            kind==8 ? statusTitle("KritaCL   ·   ORA 已開啟","KritaCL   ·   ORA opened") :
            kind==7 ? statusTitle("KritaCL   ·   ORA 已儲存","KritaCL   ·   ORA saved") :
            kind==5 ? statusTitle("KritaCL   ·   已匯入目前圖層","KritaCL   ·   Image imported into the current layer") :
            kind==3 ? statusTitle("KritaCL   ·   PNG 已匯出","KritaCL   ·   PNG exported") :
            statusTitle("KritaCL   ·   JPEG 已匯出","KritaCL   ·   JPEG exported");
        [msg1,host,title] msg1(host[1],"setTitle:",title);
    }
    [result] return result==1;
}

// ORA is the complete editable project. Keep optional data in a namespaced
// extension so flat paint layers remain accessible to other readers.
unverified proc projectAttributes() uses [vectorCount,vectorMode,put,num,frameRate,deepAttributes,timeline] {
    [deepAttributes] deepAttributes();
    [put] put(" kritacl:fps='");
    [num,frameRate] num(frameRate());
    [put] put("'");
    [timeline] if (timeline[0]) { [put] put(" kritacl:timeline='visible'"); }
    [vectorCount] if (vectorCount()) {
        [put,vectorMode] put(vectorMode() ? " kritacl:vectors='visible'" : " kritacl:vectors='hidden'");
    }
    [] return 1;
}
unverified proc projectPixels(pixels) uses [vectorMode,vectorCount,vectorRender] {
    [vectorMode,vectorCount,vectorRender,pixels] return vectorMode() && vectorCount() ? vectorRender(pixels,-1,0,0,0,0) : pixels;
}
// A KRA copy gets an extra ordinary paint layer for the vector sheet.
// Render into independent scratch storage so export never mutates history.
unverified proc kraSheetMode() uses [vectorCount,vectorMode] {
    [vectorCount,vectorMode] return vectorCount() ? (vectorMode() ? 2 : 1) : 0;
}
unverified proc kraSheetPixels() uses [vectorRender,blankPlanes] {
    [vectorRender,blankPlanes] return vectorRender(blankPlanes[0],-1,0,0,0,0);
}
unverified proc projectSheet(archive,directory) uses [vectorCount,svgEncode,zipEntry,deepSheet] {
    [deepSheet,archive,directory] var extra = deepSheet(archive,directory);
    [extra] if (extra<0) { [] return -1; }
    [vectorCount] var n = vectorCount();
    [n] if (!n) { [extra] return extra; }
    [zipEntry,archive,directory,svgEncode,n,extra] return zipEntry(archive,directory,"KritaCL/vectors.svg",svgEncode(n,0)) ? extra+1 : -1;
}
// Bits 0..7 hold the vector count, bit 8 its visibility, bits 9..13
// the frame rate, and bit 14 the timeline view (never auto-start playback).
// Even an empty 12 fps document has a nonzero token.
unverified proc projectStage(root,members) uses [oraAttr,oraNumber,oraIs,msg1,ns,svgStage,deepStage] {
    [deepStage,root,members] if (!deepStage(root,members)) { [] return 0; }
    [oraAttr,root] var mode = oraAttr(root,"kritacl:vectors","none");
    [oraNumber,oraAttr,root] var fps = oraNumber(oraAttr(root,"kritacl:fps","12"),0);
    [fps] if (fps!=6 && fps!=12 && fps!=24) { [] return 0; }
    [oraAttr,root] var strip = oraAttr(root,"kritacl:timeline","hidden");
    [oraIs,strip] if (oraIs(strip,"visible")) { [fps] fps = fps+32; }
    else { [oraIs,strip] if (!oraIs(strip,"hidden")) { [] return 0; } }
    [msg1,members,ns] var data = msg1(members,"objectForKey:",ns("KritaCL/vectors.svg"));
    [oraIs,mode] if (oraIs(mode,"none")) { [fps,data] return data ? 0 : fps*512; }
    [oraIs,mode] var visible = oraIs(mode,"visible");
    [visible,oraIs,mode,data] if (!data || (!visible && !oraIs(mode,"hidden"))) { [] return 0; }
    [svgStage,data] var staged = svgStage(data);
    [staged,visible,fps] return staged>1 ? fps*512+visible*256+staged-1 : 0;
}
unverified proc projectInstall(token) uses [timeline,svgInstall,leaveVectorMode,enterVectorEdit,deepInstall,markProjectSaved] {
    [deepInstall] deepInstall();
    [timeline,token] timeline[0] = token/16384;
    [timeline] timeline[1] = 0;
    [timeline,token] timeline[2] = token/512%32;
    [svgInstall,token] svgInstall(token%256);
    [token] if (token/256%2) { [enterVectorEdit] enterVectorEdit(); }
    else { [leaveVectorMode] leaveVectorMode(); }
    [markProjectSaved] return markProjectSaved();
}
