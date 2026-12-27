// OpenRaster 0.0.6, isolated stacks. Paths are logical indices
// (bottom first). Names belong to the XML, never to archive paths.
unverified proc oraPath(i) uses [] {
    [i] return i==0 ? "data/layer0.png" : i==1 ? "data/layer1.png" :
        i==2 ? "data/layer2.png" : i==3 ? "data/layer3.png" :
        i==4 ? "data/layer4.png" : i==5 ? "data/layer5.png" :
        i==6 ? "data/layer6.png" : i==7 ? "data/layer7.png" :
        i==8 ? "data/layer8.png" : i==9 ? "data/layer9.png" :
        i==10 ? "data/layer10.png" : "data/layer11.png";
}

unverified proc oraOperation(mode) uses [] {
    // Exclusion is not a baseline OpenRaster operation. Use the declared
    // extension namespace so it cannot be mistaken for another SVG mode.
    [mode] return mode==0 ? "svg:src-over" : mode==1 ? "svg:multiply" :
        mode==2 ? "svg:screen" : mode==3 ? "svg:overlay" :
        mode==4 ? "svg:darken" : mode==5 ? "svg:lighten" :
        mode==6 ? "svg:difference" : mode==7 ? "kritacl:exclusion" :
        mode==8 ? "svg:hard-light" : mode==9 ? "svg:color-dodge" :
        mode==10 ? "svg:color-burn" : mode==11 ? "svg:soft-light" : "";
}

// Flush the current capture before asking for the layer name so even
// generated names can use their own Codelang capture. Work on NSString
// ranges between ASCII delimiters, keeping UTF-16 surrogate pairs intact.
// Numeric escapes preserve whitespace that XML attributes normalize.
unverified proc appendXMLName(xml,index) uses [msg1,msg2,ns,finish,layerName,folderName,msg,capture] {
    [msg1,xml,ns,finish] msg1(xml,"appendString:",ns(finish()));
    [folderName,layerName,index] var name = index<0 ? folderName(-index) : layerName(index);
    [msg1,name] var bytes = msg1(name,"lengthOfBytesUsingEncoding:",4);
    [bytes] if (bytes<1 || bytes>96) { [] return 0; }
    [msg,name] var n = msg(name,"length");
    [] var start = 0;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,name,i] var c = msg1(name,"characterAtIndex:",i);
        [c] if ((c<32 && c!=9 && c!=10 && c!=13) || c==65534 || c==65535) { [] return 0; }
        [c] var entity = c==38 ? "&amp;" : c==60 ? "&lt;" : c==62 ? "&gt;" :
            c==39 ? "&apos;" : c==34 ? "&quot;" : c==9 ? "&#9;" : c==10 ? "&#10;" : c==13 ? "&#13;" : "";
        [entity] if (entity!="") {
            [start,i] if (start<i) {
                [msg1,xml,msg2,name,start,i] msg1(xml,"appendString:",msg2(name,"substringWithRange:",start,i-start));
            }
            [msg1,xml,ns,entity] msg1(xml,"appendString:",ns(entity));
            [i] start = i+1;
        }
        [i] i = i+1;
    }
    [start,n] if (start<n) { [msg1,xml,name,start] msg1(xml,"appendString:",msg1(name,"substringFromIndex:",start)); }
    [capture] capture();
    [] return 1;
}

// OpenRaster paints the first child on top, opposite our stack order.
unverified proc oraStack(total) uses [docXRes,docYRes,putResolution,oraAdjustRoot,oraAdjustAttribute,folderOf,oraTransition,capture,put,num,finish,appendXMLName,layerOpacity,layerVisible,layerActive,layerMode,layerLock,layerGroup,layerMask,projectAttributes,selection,oraMaskAttribute,oraOperation,oraPath,msg1,ns,docWidth,docHeight,msg,classOf,transparentPaper,celHold] {
    [msg,classOf] var xml = msg(classOf("NSMutableString"),"string");
    [transparentPaper] var hidden = transparentPaper();
    [capture] capture();
    [put] put("<?xml version='1.0' encoding='UTF-8'?>\n<image version='0.0.6' w='");
    [num,docWidth] num(docWidth());
    [put] put("' h='");
    [num,docHeight] num(docHeight());
    [docXRes,docYRes] if (docXRes()!=72000 || docYRes()!=72000) {
        [put] put("' xres='");
        [putResolution,docXRes] putResolution(docXRes());
        [put] put("' yres='");
        [putResolution,docYRes] putResolution(docYRes());
    }
    [put] put("' xmlns:kritacl='urn:kritacl:document:1' kritacl:paper='");
    [put,hidden] put(hidden ? "transparent'" : "white'");
    [projectAttributes] projectAttributes();
    [oraAdjustRoot,total] if (!oraAdjustRoot(total)) { [finish] finish(); [] return 0; }
    [selection] if (selection[0]) { [put] put(" kritacl:selection='KritaCL/selection.bin'"); }
    [put] put(">\n  <stack>\n");
    [total] var i = total;
    [] var parent = 0;
    [i] while (i>0) {
        [i] i = i-1;
        [folderOf,i] var target = folderOf(i);
        [oraTransition,xml,parent,target] if (!oraTransition(xml,parent,target)) { [] return 0; }
        [target] parent = target;
        [put] put("    <layer name='");
        [appendXMLName,xml,i] if (!appendXMLName(xml,i)) { [] return 0; }
        [put] put("' src='");
        [put,oraPath,i] put(oraPath(i));
        [put] put("' x='0' y='0' composite-op='");
        [oraOperation,layerMode,i] var op = oraOperation(layerMode(i));
        [op] if (op=="") { [finish] finish(); [] return 0; }
        [put,op] put(op);
        [put] put("' opacity='");
        [layerOpacity,i] var percent = layerOpacity(i);
        [put,percent] put(percent==100 ? "1." : "0.");
        [num,percent] num(percent/10%10);
        [num,percent] num(percent%10);
        [put,layerVisible,i] put(layerVisible(i) ? "' visibility='visible'" : "' visibility='hidden'");
        [layerActive,i] if (i==layerActive()) { [put] put(" selected='true'"); }
        [oraMaskAttribute,i] oraMaskAttribute(i);
        [oraAdjustAttribute,i] oraAdjustAttribute(i);
        [layerLock,i] if (layerLock(i)) { [put] put(" kritacl:alpha-locked='true'"); }
        [celHold,i] var duration = celHold(i);
        [duration] if (duration<1 || duration>240) { [finish] finish(); [] return 0; }
        [duration] if (duration>1) {
            [put] put(" kritacl:hold='");
            [num,duration] num(duration);
            [put] put("'");
        }
        [layerMask,i] if (layerMask(i)) {
            [put] put(" kritacl:mask='");
            [num,layerMask,i] num(layerMask(i));
            [put] put("'");
        }
        [layerGroup,i] if (layerGroup(i)) {
            [put] put(" kritacl:group='");
            [num,layerGroup,i] num(layerGroup(i));
            [put] put("'");
        }
        [put] put("/>\n");
    }
    [oraTransition,xml,parent] if (!oraTransition(xml,parent,0)) { [] return 0; }
    // Preserve the white plane even on transparent canvases. Readers
    // that ignore the extension still honor ordinary layer visibility.
    [put] put("    <layer name='白紙' src='data/paper.png' x='0' y='0' opacity='1.00' visibility='");
    [put,hidden] put(hidden ? "hidden" : "visible");
    [put] put("'/>\n  </stack>\n</image>\n");
    [msg1,xml,ns,finish] msg1(xml,"appendString:",ns(finish()));
    [msg1,xml] return msg1(xml,"dataUsingEncoding:",4);
}

// Consumes the supplied CGImage reference. NSBitmapImageRep converts from
// premultiplied BGRA into the straight alpha samples required by PNG.
unverified proc oraPNG(image) uses [msg,msg1,msg2,classOf,releaseImage] {
    [image] if (!image) { [] return 0; }
    [msg,msg1,classOf,image] var bitmap = msg1(msg(classOf("NSBitmapImageRep"),"alloc"),"initWithCGImage:",image);
    [releaseImage,image] releaseImage(image);
    [bitmap] if (!bitmap) { [] return 0; }
    [msg2,bitmap,msg,classOf] var data = msg2(bitmap,"representationUsingType:properties:",4,msg(classOf("NSDictionary"),"dictionary"));
    [msg,bitmap] msg(bitmap,"release");
    [data] return data;
}

// Produce the opaque paper plane or the scaled preview in sRGB.
unverified proc oraRender(merged,w,h) uses [newBitmap,abiVec,gfx,vec,rgba,abiCall,oraPNG] {
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [merged] if (merged) {
        [abiVec,gfx,ctx,merged,vec,w,h] abiVec(gfx[13],ctx,merged,0,0,0,0,vec(0,0,w,h));
    } else {
        [abiVec,gfx,ctx,rgba] abiVec(gfx[5],ctx,0,0,0,0,0,rgba(16777215));
        [abiVec,gfx,ctx,vec,w,h] abiVec(gfx[6],ctx,0,0,0,0,0,vec(0,0,w,h));
    }
    [abiCall,gfx,ctx] var image = abiCall(gfx[3],ctx,0,0,0,0,0,0);
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [oraPNG,image] return oraPNG(image);
}

// Thumbnails fit a 240-pixel square. Preserve the aspect ratio, avoid
// enlarging small documents and keep a minimum of one pixel per axis.
unverified proc oraPreview(merged) uses [docWidth,docHeight,oraRender] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [w,h] var longest = w>h ? w : h;
    [longest] if (longest>240) {
        [w,longest] w = (w*240+longest/2)/longest;
        [h,longest] h = (h*240+longest/2)/longest;
    }
    [oraRender,merged,w,h] return oraRender(merged,w ? w : 1,h ? h : 1);
}

// Build the complete archive in memory before replacing a destination.
// A missing layer or PNG encoding failure leaves the old file untouched.
unverified proc oraArchivePass(bake) uses [layerSlot,stackInfo,oraMaskCount,oraMaskPreview,oraMaskWrite,layerCount,layerActive,state,msg,msg1,classOf,ns,zipEntry,oraStack,snapshot,oraRender,oraPNG,layerRead,oraPath,zipFinish,projectSheet,oraSelectionEntry,projectPixels,docWidth,docHeight,oraPreview,oraZipLayout] {
    [layerCount] var total = layerCount();
    [state,total,layerActive] if (!state[9] ||
        total<1 || total>12 || layerActive()<0 || layerActive()>=total) { [] return 0; }
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var directory = msg(classOf("NSMutableData"),"data");
    [archive,directory] if (!archive || !directory) { [] return 0; }
    [msg1,ns] var mime = msg1(ns("image/openraster"),"dataUsingEncoding:",4);
    [zipEntry,archive,directory,mime] if (!zipEntry(archive,directory,"mimetype",mime)) { [] return 0; }
    [zipEntry,archive,directory,oraStack,total] if (!zipEntry(archive,directory,"stack.xml",oraStack(total))) { [] return 0; }
    [projectPixels,state] var previewPixels = projectPixels(state[9]);
    [previewPixels] if (!previewPixels) { [] return 0; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [snapshot,previewPixels,w,h] var merged = snapshot(previewPixels,w,h);
    [merged] if (!merged) { [] return 0; }
    [oraPreview,merged] var preview = oraPreview(merged);
    [zipEntry,archive,directory,oraPNG,merged] if (!zipEntry(archive,directory,"mergedimage.png",oraPNG(merged))) { [] return 0; }
    [zipEntry,archive,directory,preview] if (!zipEntry(archive,directory,"Thumbnails/thumbnail.png",preview)) { [] return 0; }
    [] var i = 0;
    [i,total] while (i<total) {
        [layerRead,i] var pixels = layerRead(i);
        [pixels] if (!pixels) { [] return 0; }
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        // An adjustment device is always blank. Its mask needs coverage
        // only, never a second copy of the entire empty paint plane.
        [bake,stackInfo,layerSlot,i] var previewMask = bake && !stackInfo[2492+layerSlot(i)];
        [oraMaskPreview,i,pixels,previewMask] var ptr = oraMaskPreview(i,pixels,previewMask);
        [ptr,oraPNG,snapshot,w,h] var data = ptr ? oraPNG(snapshot(ptr,w,h)) : 0;
        [zipEntry,archive,directory,oraPath,i,data,oraMaskWrite,previewMask] var added =
            zipEntry(archive,directory,oraPath(i),data) && oraMaskWrite(archive,directory,i,data,previewMask);
        [msg,pool] msg(pool,"drain");
        [added] if (!added) { [] return 0; }
        [i] i = i+1;
    }
    [zipEntry,archive,directory,oraRender,w,h] if (!zipEntry(archive,directory,"data/paper.png",oraRender(0,w,h))) { [] return 0; }
    [projectSheet,archive,directory] var extra = projectSheet(archive,directory);
    [extra] if (extra<0) { [] return 0; }
    [oraSelectionEntry,archive,directory] var selected = oraSelectionEntry(archive,directory);
    [oraMaskCount,total] var masks = oraMaskCount(total);
    [selected,extra,zipFinish,archive,directory,total,masks] if (selected<0 || masks<0 ||
        !zipFinish(archive,directory,total+5+extra+selected+masks)) { [] return 0; }
    // Match the reader's limits on both encoded and expanded data.
    [archive,oraZipLayout] return oraZipLayout(archive,0) ? archive : 0;
}

// Release any oversized first attempt before allocating the fallback.
unverified proc oraArchive() uses [swapVerifyLayers,msg,classOf,oraArchivePass,zipOverBudget] {
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [zipOverBudget] zipOverBudget[0] = 0;
    [msg,oraArchivePass] var archive = msg(oraArchivePass(1),"retain");
    [msg,pool] msg(pool,"drain");
    [archive,zipOverBudget] if (!archive && zipOverBudget[0]) { [oraArchivePass] return oraArchivePass(0); }
    [msg,archive] return msg(archive,"autorelease");
}

unverified proc saveORA(url) uses [msg,oraArchive,msg2] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [oraArchive] var archive = oraArchive();
    [archive,msg2,url] return archive && msg2(archive,"writeToURL:atomically:",url,1);
}

unverified proc saveOraPanel() uses [classOf,msg,msg1,ns,saveORA,draftRelinquish,bindSavedProject,tr] {
    [classOf,msg] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
        "儲存完整專案。其他編輯器可能無法還原濾鏡圖層、向量、連動標籤、遮罩與「排除」混合模式。",
        "Save the complete project. Other editors may not preserve filter layers, vector artwork, layer links, masks, or the Exclusion blend mode.")));
    [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("未命名.ora","Untitled.ora")));
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("儲存","Save")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [msg1,classOf,ns] var ora = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("ora"));
    [ora] if (ora) {
        [msg1,panel,classOf,ora] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ora));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("ora")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel] var url = msg(panel,"URL");
    [saveORA,url] if (!saveORA(url)) { [] return -1; }
    [draftRelinquish,url] draftRelinquish(url);
    [bindSavedProject,url] bindSavedProject(url);
    [] return 1;
}
