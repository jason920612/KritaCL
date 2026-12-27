// ORA stores the immutable source separately. Its ordinary PNG layer is
// a preview so unaware readers can still render the current adjustments.
buffer deepPending[5]; // autoreleased data, logical index + 1, gain, contrast, saturation
unverified proc deepReset() uses [deepSource,stackInfo,msg] {
    [deepSource] if (deepSource[0]) { [msg,deepSource] msg(deepSource[0],"release"); }
    [deepSource] deepSource[0] = 0;
    [stackInfo] stackInfo[2] = 0;
    [] return 1;
}
unverified proc deepAttributes() uses [stackInfo,layerCount,layerId,put,num] {
    [stackInfo] if (!stackInfo[2]) { [] return 0; }
    [] var i = 0;
    [i,layerCount,layerId,stackInfo] while (i<layerCount() && layerId(i)!=stackInfo[2]) { [i] i = i+1; }
    [put] put(" kritacl:rgba16='");
    [num,i] num(i+1);
    [put] put("' kritacl:gain='");
    [num,stackInfo] num(stackInfo[3]);
    [put] put("' kritacl:contrast='");
    [num,stackInfo] num(stackInfo[4]);
    [put] put("' kritacl:chroma='");
    [num,stackInfo] num(stackInfo[5]);
    [put] put("'");
    [] return 1;
}
unverified proc deepSheet(archive,directory) uses [stackInfo,zipEntry,deepSource] {
    [stackInfo] if (!stackInfo[2]) { [] return 0; }
    [zipEntry,archive,directory,deepSource] return zipEntry(archive,directory,"KritaCL/source.rgba16",deepSource[0]) ? 1 : -1;
}
// Classify the original samples before reducing them for the preview.
// Return 0 for invalid input, 1 for opaque, 2 for any non-opaque alpha.
unverified proc deepSampleType(data) uses [msg,docBytes,load32] {
    [docBytes] var bytes = docBytes()*2;
    [data,bytes,msg] if (!data || msg(data,"length")!=bytes) { [] return 0; }
    [msg,data] var src = msg(data,"bytes");
    [] var kind = 1;
    [] var i = 0;
    [i,bytes] while (i<bytes) {
        [load32,src,i] var rg = load32(src,i);
        [load32,src,i] var ba = load32(src,i+4);
        [ba] var a = ba/65536;
        [rg,ba,a] if (rg%65536>a || rg/65536>a || ba%65536>a) { [] return 0; }
        [a] if (a<65535) { [] kind = 2; }
        [i] i = i+8;
    }
    [kind] return kind;
}
unverified proc deepCheck(data) uses [deepSampleType] {
    [deepSampleType,data] return deepSampleType(data)!=0;
}
unverified proc deepStage(root,members) uses [msg1,ns,deepPending,oraAttr,oraLayerIndex,oraNumber,msg,deepCheck,oraIs] {
    [deepPending] deepPending[0] = 0;
    [msg1,members,ns] var data = msg1(members,"objectForKey:",ns("KritaCL/source.rgba16"));
    [oraLayerIndex,oraAttr,root] var index = oraLayerIndex(oraAttr(root,"kritacl:rgba16","0"));
    [index] if (!index) { [data] return !data; }
    [msg,msg1,root] var total = msg(msg1(root,"childAtIndex:",0),"childCount");
    [oraAttr,root] var marker = oraAttr(root,"kritacl:paper","");
    [index,total,oraIs,marker] if (index<1 || index>=total ||
        (!oraIs(marker,"white") && !oraIs(marker,"transparent"))) { [] return 0; }
    [oraNumber,oraAttr,root] var gain = oraNumber(oraAttr(root,"kritacl:gain",""),0);
    [oraNumber,oraAttr,root] var contrast = oraNumber(oraAttr(root,"kritacl:contrast",""),0);
    [oraNumber,oraAttr,root] var chroma = oraNumber(oraAttr(root,"kritacl:chroma",""),0);
    [gain,contrast,chroma,deepCheck,data] if (gain<0 || gain>400 || contrast<0 || contrast>400 ||
        chroma<0 || chroma>400 || !deepCheck(data)) { [] return 0; }
    [deepPending,data] deepPending[0] = data;
    [deepPending,index] deepPending[1] = index;
    [deepPending,gain] deepPending[2] = gain;
    [deepPending,contrast] deepPending[3] = contrast;
    [deepPending,chroma] deepPending[4] = chroma;
    [] return 1;
}

// Validate the bottom-up index against the final decoded stack. Its
// synthetic paper must have passed oraIsPaper and been removed. Use
// the current decoded layer to compare all premultiplied BGRA bytes before
// the new document can replace the old one or discard its undo history.
unverified proc deepPreviewMatches(stack,count,pixels,scratch) uses [deepPending,msg,msg1,oraIs,oraAttr,oraPath,toneRender,abiCall,symbol,docBytes] {
    [deepPending] if (!deepPending[0]) { [] return 1; }
    [deepPending] var index = deepPending[1]-1;
    [msg,stack,count,index] if (msg(stack,"childCount")!=count+1 || index<0 || index>=count) { [] return 0; }
    [msg1,stack,count,index] var node = msg1(stack,"childAtIndex:",count-1-index);
    [oraIs,oraAttr,node,oraPath,index] if (!oraIs(oraAttr(node,"src",""),oraPath(index))) { [] return 0; }
    [toneRender,msg,deepPending,scratch] toneRender(msg(deepPending[0],"bytes"),0,scratch,deepPending[2],deepPending[3],deepPending[4]);
    [abiCall,symbol,scratch,pixels,docBytes] return !abiCall(symbol("memcmp"),scratch,pixels,docBytes(),0,0,0,0);
}

// PNG and TIFF stage the preview before replacing the document. ORA has
// already matched its staged preview against the original RGBA16 source.
// Attaching the source must not rewrite or pin the installed paint plane.
unverified proc deepAttach(data,p,gain,contrast,chroma) uses [msg,deepSource,stackInfo] {
    [deepSource,data,msg] deepSource[0] = msg(data,"retain");
    [stackInfo,p] stackInfo[2] = p+1;
    [stackInfo,gain] stackInfo[3] = gain;
    [stackInfo,contrast] stackInfo[4] = contrast;
    [stackInfo,chroma] stackInfo[5] = chroma;
    [] return 1;
}

// Bind a raw source to an existing layer without replacing the stack.
// The temporary directory owns the old preview after a successful swap
// or the incomplete candidate if packing fails.
unverified proc deepBind(data,p,gain,contrast,chroma) uses [tileDirBytes,deepSource,msg,docBytes,memAlloc,toneRender,tilePackPlane,docWidth,docHeight,tileSwapPlane,tileFreePlane,memFree,deepAttach,layerTile,docTiles,layerCapacity,putSlotTag] {
    [p,deepSource,data,msg,docBytes,layerCapacity] if (p<0 || p>=layerCapacity() || deepSource[0] || !data ||
        msg(data,"length")!=docBytes()*2) { [] return 0; }
    [tileDirBytes] var offset = tileDirBytes();
    [memAlloc,docBytes,offset] var stage = memAlloc(offset+docBytes());
    [stage] if (!stage) { [] return 0; }
    [toneRender,msg,data,stage,gain,contrast,chroma,offset] toneRender(msg(data,"bytes"),0,stage+offset,gain,contrast,chroma);
    [tilePackPlane,stage,docWidth,docHeight,offset] var ok = tilePackPlane(stage,stage+offset,docWidth(),docHeight());
    [ok] if (ok) { [tileSwapPlane,p,stage,docWidth,docHeight] tileSwapPlane(p,stage,docWidth(),docHeight()); }
    [tileFreePlane,stage] tileFreePlane(stage);
    [memFree,stage] memFree(stage);
    [ok] if (!ok) { [] return 0; }
    [deepAttach,data,p,gain,contrast,chroma] deepAttach(data,p,gain,contrast,chroma);
    [] var i = 0;
    [i,docTiles] while (i<docTiles()) {
        [p,i,putSlotTag] putSlotTag(p,i,1);
        [layerTile,i] layerTile(i);
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc deepInstall() uses [deepPending,deepAttach,layerSlot] {
    [deepPending] if (!deepPending[0]) { [] return 1; }
    [deepAttach,deepPending,layerSlot] return deepAttach(deepPending[0],layerSlot(deepPending[1]-1),
        deepPending[2],deepPending[3],deepPending[4]);
}

// Opening a 16-bit PNG or TIFF creates a protected source with a clean
// editable plane above it. A failed import leaves existing history intact.
unverified proc openDeep(data) uses [tr,deepInput,deepDimensions,finishStroke,setExtent,restoreExtent,memAlloc,memFree,store32,docBytes,toneRender,msg,replaceDocument,deepAttach,installLayerName,ns,deepSampleType,setPaperTransparent] {
    [deepInput,data] var raw = deepInput(data);
    [raw] if (!raw) { [] return 0; }
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [setExtent,deepDimensions] var old = setExtent(deepDimensions[0],deepDimensions[1]);
    [old] if (!old) { [] return 0; }
    [deepSampleType,raw] var kind = deepSampleType(raw);
    [kind] if (!kind) { [restoreExtent,old] restoreExtent(old); [] return 0; }
    [memAlloc,docBytes] var stage = memAlloc(32+docBytes()*2);
    [stage] if (!stage) { [restoreExtent,old] restoreExtent(old); [] return 0; }
    [store32,stage] store32(stage,0,1);
    [store32,stage] store32(stage,4,100);
    [store32,stage] store32(stage,16,1);
    [store32,stage] store32(stage,20,100);
    [toneRender,msg,raw,stage] toneRender(msg(raw,"bytes"),0,stage+32,100,100,100);
    [replaceDocument,stage] var ok = replaceDocument(2,1,stage+32,stage);
    [memFree,stage] memFree(stage);
    [ok] if (!ok) { [restoreExtent,old] restoreExtent(old); [] return 0; }
    [setPaperTransparent,kind] setPaperTransparent(kind==2);
    [tr,installLayerName,ns] installLayerName(0,ns(tr("原圖 16","16-bit Source")));
    [deepAttach,raw] return deepAttach(raw,0,100,100,100);
}
// Classify and decode the same immutable file contents. Return 2 for a
// timeline, 1 for a still, or 0 without installing a document on failure.
unverified proc openImageFile(url,tiff) uses [readBoundedFile,deepFileLimit,msg,msg1,ns,load32,openDeep,openAnimation,loadRasterData] {
    // An ordinary .png can be a 16-bit still. Leave content-based APNG
    // checks to the animation decoder unless the extension is explicit.
    [msg,url] var ext = msg(msg(url,"pathExtension"),"lowercaseString");
    [msg1,ext,ns] var animation = msg1(ext,"isEqualToString:",ns("gif")) || msg1(ext,"isEqualToString:",ns("apng"));
    [readBoundedFile,deepFileLimit,url,animation] var data = readBoundedFile(url,animation ? 268435456 : deepFileLimit());
    [data,msg] if (!data || msg(data,"length")<28) { [] return 0; }
    [tiff] if (!tiff) {
        [openAnimation,data] var animated = openAnimation(data);
        [animated] if (animated) { [animated] return animated==1 ? 2 : 0; }
    }
    [msg,data] var bytes = msg(data,"bytes");
    [tiff,load32,bytes] if (tiff || (load32(bytes,0)==1196314761 && load32(bytes,24)%256==16)) {
        [openDeep,data] return openDeep(data);
    }
    [loadRasterData,data] return loadRasterData(data,0);
}

unverified proc gradeSource(gain,contrast,chroma) uses [finishStroke,stackInfo,editBegin,toneRender,msg,deepSource,tileView,docTiles,editTiles,editCommit,tilePark] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [stackInfo] var p = stackInfo[2]-1;
    [p,gain,contrast,chroma,stackInfo] if (p<0 || gain<0 || gain>400 || contrast<0 || contrast>400 ||
        chroma<0 || chroma>400 || (gain==stackInfo[3] && contrast==stackInfo[4] && chroma==stackInfo[5])) { [] return 0; }
    [editBegin,p] editBegin(p);
    [stackInfo,gain] stackInfo[3] = gain;
    [stackInfo,contrast] stackInfo[4] = contrast;
    [stackInfo,chroma] stackInfo[5] = chroma;
    [toneRender,msg,deepSource,tileView,p,gain,contrast,chroma] toneRender(msg(deepSource[0],"bytes"),0,tileView(p),gain,contrast,chroma);
    [] var i = 0;
    [i,docTiles] while (i<docTiles()) {
        [editTiles,i] editTiles[i] = 1;
        [i] i = i+1;
    }
    [editCommit] var ok = editCommit(1);
    [tilePark,p] tilePark(p);
    [ok] return ok;
}
unverified proc gradePanel() uses [tr,finishStroke,state,msg,msg1,classOf,ns,msgV,vec,stackInfo,uiValue,transformField,transformNumber,gradeSource] {
    [finishStroke] if (!finishStroke()) { [] return 0; }
    [state] state[10] = 0;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("16 位元原圖調色","Adjust 16-Bit Source")));
    [stackInfo] if (!stackInfo[2]) {
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("請先開啟 16 位元 PNG、TIFF，或含有高精度原圖的 ORA 專案。","Open a 16-bit PNG, TIFF or an ORA project with a high-precision source first.")));
        [msg,alert] msg(alert,"runModal");
        [] return 0;
    }
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("每次都從原圖重新計算。各項範圍為 0–400%，100% 為原值。","Each adjustment starts from the original image. Set values from 0% to 400%. Use 100% for no change.")));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,100)),"autorelease");
    [tr,transformField,view,uiValue,stackInfo] var gain = transformField(view,70,tr("亮度增益 %","Gain %"),uiValue(stackInfo[3],""));
    [tr,transformField,view,uiValue,stackInfo] var contrast = transformField(view,37,tr("對比 %","Contrast %"),uiValue(stackInfo[4],""));
    [tr,transformField,view,uiValue,stackInfo] var chroma = transformField(view,4,tr("飽和度 %","Saturation %"),uiValue(stackInfo[5],""));
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("還原原圖","Reset to Original")));
    [msg1,msg,alert,gain] msg1(msg(alert,"window"),"setInitialFirstResponder:",gain);
    [msg,alert] var answer = msg(alert,"runModal");
    [answer] while (answer==1000) {
        [transformNumber,gain] var g = transformNumber(gain,0,400);
        [transformNumber,contrast] var c = transformNumber(contrast,0,400);
        [transformNumber,chroma] var s = transformNumber(chroma,0,400);
        [g,c,s] if (g<=400 && c<=400 && s<=400) { [gradeSource,g,c,s] return gradeSource(g,c,s); }
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入 0 至 400 的整數。","Enter whole numbers from 0 to 400.")));
        [msg,alert] answer = msg(alert,"runModal");
    }
    [answer,gradeSource] return answer==1002 ? gradeSource(100,100,100) : 0;
}
