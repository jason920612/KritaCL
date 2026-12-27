// A KRA import deliberately reads only the full-resolution merged image.
// Never treat preview.png as an editable document or as full-size pixels.
unverified proc importKra(dst,url) uses [unpackRasterZip,readProjectFile,msg1,ns,msg,completeRaster,load32,abiCall,symbol,rasterThumbnail,fitRaster,releaseImage] {
    [dst] if (!dst) { [] return 0; }
    [unpackRasterZip,readProjectFile,url] var members = unpackRasterZip(readProjectFile(url),1);
    [members] if (!members) { [] return 0; }
    [msg1,members,ns] var mime = msg1(members,"objectForKey:",ns("mimetype"));
    [msg1,mime,ns,members] if ((!msg1(mime,"isEqualToData:",msg1(ns("application/x-krita"),"dataUsingEncoding:",4)) &&
        !msg1(mime,"isEqualToData:",msg1(ns("application/x-kra"),"dataUsingEncoding:",4))) ||
        !msg1(members,"objectForKey:",ns("maindoc.xml"))) { [] return 0; }
    [msg1,members,ns] var png = msg1(members,"objectForKey:",ns("mergedimage.png"));
    [png,msg,completeRaster,load32] if (!png || !completeRaster(png,msg(png,"length")) ||
        load32(msg(png,"bytes"),0)!=1196314761) { [] return 0; }
    [abiCall,symbol,png] var source = abiCall(symbol("CGImageSourceCreateWithData"),png,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [rasterThumbnail,source] var image = rasterThumbnail(source);
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [image] if (!image) { [] return 0; }
    [fitRaster,dst,image] var ok = fitRaster(dst,image);
    [releaseImage,image] releaseImage(image);
    [ok] return ok;
}

unverified proc kraMode(mode) uses [] {
    // Native identifiers from Krita's KoCompositeOpRegistry. In particular
    // "soft_light" is the Photoshop formula, distinct from SVG Soft Light.
    [mode] return mode==0 ? "normal" : mode==1 ? "multiply" : mode==2 ? "screen" :
        mode==3 ? "overlay" : mode==4 ? "darken" : mode==5 ? "lighten" :
        mode==6 ? "diff" : mode==7 ? "exclusion" : mode==8 ? "hard_light" :
        mode==9 ? "dodge" : mode==10 ? "burn" : mode==11 ? "soft_light_svg" : "";
}

// Group layers are native KRA nodes. They contain an ordered <layers>
// element, with no raster device of their own. Leaf filenames continue
// to use bottom-up logical indices independent of changes in depth.
unverified proc kraTransition(xml,prev,target) uses [folderCommon,folderNext,folderParent,put,appendXMLName,folderMode,kraMode,folderOpacity,num,folderVisible,folderMask,finish,matteList,kraMatteXML,kraGroupOrder] {
    [folderCommon,prev,target] var common = folderCommon(prev,target);
    [prev,common] while (prev!=common) {
        [put] put("</layers></layer>\n");
        [folderParent,prev] prev = folderParent(prev);
    }
    [prev,target] while (prev!=target) {
        [prev,folderNext,target] prev = folderNext(prev,target);
        [prev] if (!prev) { [finish] finish(); [] return 0; }
        [put] put("<layer nodetype='grouplayer' passthrough='0' colorspacename='RGBA' x='0' y='0' locked='0' name='");
        [appendXMLName,xml,prev] if (!appendXMLName(xml,-prev)) { [] return 0; }
        [put] put("' filename='group");
        [num,prev] num(prev);
        [put] put("' compositeop='");
        [put,folderMode,kraMode,prev] put(kraMode(folderMode(prev)));
        [put] put("' opacity='");
        [num,folderOpacity,prev] num((folderOpacity(prev)*255+50)/100);
        [put] put("' visible='");
        [num,folderVisible,prev] num(folderVisible(prev));
        [folderMask,prev] var mask = folderMask(prev);
        [mask] if (mask) {
            [put] put("' kritacl:mask='");
            [num,mask] num(mask);
        }
        [put] put("'>\n<layers>\n");
        [matteList,prev,kraMatteXML,xml,kraGroupOrder] if (matteList(-prev) && !kraMatteXML(xml,-prev,11+kraGroupOrder(prev,0))) { [] return 0; }
    }
    [] return 1;
}

// The ZIP mimetype is application/x-krita. The IMAGE element has a
// different, historic MIME value. Syntax 2 requires a DOC doctype.
unverified proc kraXML(count,sheet) uses [kraXMLMode] {
    [kraXMLMode,count,sheet] return kraXMLMode(count,sheet,2);
}

unverified proc kraXMLMode(count,sheet,format) uses [kraLayerEnd,kraTransition,folderOf,capture,put,num,finish,appendXMLName,layerMode,kraMode,layerLock,layerOpacity,layerVisible,layerActive,layerGroup,layerMask,ns,msg1,docWidth,docHeight,msg,classOf,transparentPaper,docXRes,docYRes,putResolution,kraMaskDevices,matteAdvanced,kraMatteXML,hasSourceLayers] {
    [format,kraMaskDevices,matteAdvanced,hasSourceLayers] if (hasSourceLayers() || (format==2 ? kraMaskDevices(0,0)<0 : matteAdvanced())) { [] return 0; }
    [msg,classOf] var xml = msg(classOf("NSMutableString"),"string");
    [transparentPaper] var hidden = transparentPaper();
    [capture] capture();
    [put] put("<?xml version='1.0' encoding='UTF-8'?>\n<!DOCTYPE DOC>\n");
    [put] put("<DOC xmlns='http://www.calligra.org/DTD/krita' xmlns:kritacl='urn:kritacl:document:1' editor='KritaCL' syntaxVersion='2.0'>\n");
    [put] put("<IMAGE width='");
    [num,docWidth] num(docWidth());
    [put] put("' height='");
    [num,docHeight] num(docHeight());
    [put] put("' name='KritaCL' colorspacename='RGBA' mime='application/x-kra' x-res='");
    [putResolution,docXRes] putResolution(docXRes());
    [put] put("' y-res='");
    [putResolution,docYRes] putResolution(docYRes());
    [put] put("'");
    // External KRA files already have a complete paint stack. Inserting
    // a hidden sheet on every save would grow that stack on each trip.
    [hidden] if (hidden) { [put,format] put(format==2 ? " kritacl:paper='none'" : " kritacl:paper='transparent'"); }
    [put] put(">\n<layers>\n");
    [kraMatteXML,xml] if (!kraMatteXML(xml,-1000000,24)) { [] return 0; }
    [sheet] if (sheet) {
        [put] put("<layer nodetype='paintlayer' colorspacename='RGBA' name='向量原稿（點陣）' filename='layer");
        [num,count] num(count+1);
        [put] put("' x='0' y='0' opacity='255' visible='");
        [num,sheet] num(sheet-1);
        [put] put("' locked='0' compositeop='normal' channelflags='1111' channellockflags='1111'/>\n");
    }
    [count] var i = count;
    [] var parent = 0;
    [i] while (i>0) {
        [i] i = i-1;
        [kraTransition,xml,parent,folderOf,i] if (!kraTransition(xml,parent,folderOf(i))) { [] return 0; }
        [folderOf,i] parent = folderOf(i);
        [put] put("<layer nodetype='paintlayer' colorspacename='RGBA' x='0' y='0' locked='0' channelflags='1111' name='");
        [appendXMLName,xml,i] if (!appendXMLName(xml,i)) { [] return 0; }
        [put] put("' filename='layer");
        [num,i] num(i+1);
        [put] put("' compositeop='");
        [kraMode,layerMode,i] var op = kraMode(layerMode(i));
        [op] if (op=="") { [finish] finish(); [] return 0; }
        [put,op] put(op);
        [put] put("' channellockflags='");
        [put,layerLock,i] put(layerLock(i) ? "1110" : "1111");
        [put] put("' opacity='");
        [num,layerOpacity,i] num((layerOpacity(i)*255+50)/100);
        [put] put("' visible='");
        [num,layerVisible,i] num(layerVisible(i));
        [layerGroup,i] if (layerGroup(i)) {
            [put] put("' kritacl:group='");
            [num,layerGroup,i] num(layerGroup(i));
        }
        [layerMask,i] if (layerMask(i)) {
            [put] put("' kritacl:mask='");
            [num,layerMask,i] num(layerMask(i));
        }
        [put] put("'");
        [kraLayerEnd,i,layerActive,format,xml] if (!kraLayerEnd(xml,i,layerActive()==i,format)) { [] return 0; }
    }
    [kraTransition,xml,parent] if (!kraTransition(xml,parent,0)) { [] return 0; }
    [hidden,format] if (!hidden || format!=2) {
        [put] put("<layer nodetype='paintlayer' colorspacename='RGBA' name='白紙' filename='paper' x='0' y='0' opacity='255' visible='");
        [num,hidden] num(1-hidden);
        [put] put("' locked='0' compositeop='normal'/>\n");
    }
    [put] put("</layers>\n</IMAGE>\n</DOC>\n");
    [msg1,xml,ns,finish] msg1(xml,"appendString:",ns(finish()));
    [msg1,xml] return msg1(xml,"dataUsingEncoding:",4);
}

unverified proc kraMember(i,suffix) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("KritaCL/layers/");
    [i] if (i<0) { [put] put("paper"); }
    else {
        [put] put("layer");
        [num,i] num(i+1);
    }
    [put,suffix] put(suffix);
    [finish] return finish();
}

// Convert premultiplied BGRA8 to Krita's unassociated BGRA8, rounding
// to nearest. Input channels have already been clamped to alpha by paint.
unverified proc kraStraight(pixel) uses [] {
    [pixel] var a = pixel/16777216;
    [a] if (!a) { [] return 0; }
    [a] if (a==255) { [pixel] return pixel; }
    [pixel,a] var b = (pixel%256*255+a/2)/a;
    [pixel,a] var g = (pixel/256%256*255+a/2)/a;
    [pixel,a] var r = (pixel/65536%256*255+a/2)/a;
    [a,r,g,b] return a*16777216+r*65536+g*256+b;
}

// Tile version 2 permits either compressed planar samples or raw
// interleaved samples. Use the 0 flag and 64x64x4 raw bytes. Coordinates
// refer to pixels. Omit empty tiles and pad edge tiles with transparency.
unverified proc kraTile(data,pixels,x,y,clearFn) uses [abiCall,load32,kraStraight,store32,docWidth,docHeight] {
    [abiCall,clearFn,data] abiCall(clearFn,data,0,16385,0,0,0,0);
    [] var row = 0;
    [] var used = 0;
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [row,y,h] while (row<64 && y+row<h) {
        [row,y,x,w] var src = 4*((y+row)*w+x);
        [row] var dst = 1+row*256;
        [] var col = 0;
        [col,x,w] while (col<64 && x+col<w) {
            [pixels,load32,src,col] var color = pixels ? load32(pixels,src+4*col) : 4294967295;
            [color] if (color) {
                [store32,data,dst,col,kraStraight,color] store32(data,dst+4*col,kraStraight(color));
                [] used = 1;
            }
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [used] return used;
}

// The native ALPHA8 and BGRA8 devices share the v2 tile stream. ZIP
// compression handles the raw LZF payloads after default tiles are omitted.
unverified proc kraDevice(pixels,mask) uses [msg,msg1,msg2,classOf,symbol,abiCall,kraMaskTile,kraTile,capture,put,num,finish,ns,docColumns,docTiles] {
    [mask,pixels] if (mask && !pixels) { [] return 0; }
    [msg,classOf] var content = msg(classOf("NSMutableData"),"data");
    [msg1,classOf,mask] var tile = msg1(classOf("NSMutableData"),"dataWithLength:",mask ? 8193 : 16385);
    [msg,tile] var bytes = msg(tile,"mutableBytes");
    [content,bytes] if (!content || !bytes) { [] return 0; }
    [symbol] var clearFn = symbol("memset");
    [symbol] var compare = symbol("memcmp");
    [mask] if (mask==1) { [abiCall,clearFn,bytes] abiCall(clearFn,bytes+4097,255,4096,0,0,0,0); }
    [] var i = 0;
    [] var used = 0;
    [docColumns] var cols = docColumns();
    [docTiles] var total = docTiles();
    [i,total] while (i<total) {
        [i,cols] var x = i%cols*64;
        [i,cols] var y = i/cols*64;
        [mask,kraMaskTile,bytes,pixels,x,y,compare,kraTile,clearFn] if (mask ?
            kraMaskTile(bytes,pixels,x,y,compare) : kraTile(bytes,pixels,x,y,clearFn)) {
            [capture] capture();
            [num,x] num(x);
            [put] put(",");
            [num,y] num(y);
            [put,mask] put(mask ? ",LZF,4097\n" : ",LZF,16385\n");
            [msg1,content,ns,finish] msg1(content,"appendData:",msg1(ns(finish()),"dataUsingEncoding:",4));
            [msg2,content,bytes,mask] msg2(content,"appendBytes:length:",bytes,mask ? 4097 : 16385);
            [used] used = used+1;
        }
        [i] i = i+1;
    }
    [capture] capture();
    [put] put("VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE ");
    [put,mask] put(mask ? "1\nDATA " : "4\nDATA ");
    [num,used] num(used);
    [put] put("\n");
    [msg1,ns,finish] var header = msg1(ns(finish()),"dataUsingEncoding:",4);
    [msg1,classOf,header] var data = msg1(classOf("NSMutableData"),"dataWithData:",header);
    [msg1,data,content] msg1(data,"appendData:",content);
    [data] return data;
}

unverified proc kraPlanes(pixels) uses [kraDevice] {
    [kraDevice,pixels] return kraDevice(pixels,0);
}

unverified proc kraWriteLayers(outData,directory,count,icc,sheet,format) uses [oraMaskPreview,oraMaskWrite,classOf,msg,msg1,layerRead,zipEntry,kraMember,kraPlanes,transparentPaper] {
    [msg1,classOf] var clearPixel = msg1(classOf("NSMutableData"),"dataWithLength:",4);
    [count,sheet] var i = sheet ? count : count-1;
    [format,transparentPaper] var first = format==2 && transparentPaper() ? 0 : -1;
    [i,first] while (i>=first) {
        [i,layerRead,count,sheet] var ptr = i<0 ? 0 : i==count ? sheet : layerRead(i);
        [i,ptr] if (i>=0 && !ptr) { [] return 0; }
        // Release per-plane staging data as soon as the archive owns it.
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [i,count] var paint = i>=0 && i<count;
        [paint,format] if (paint && format==1) { [oraMaskPreview,i,ptr] ptr = oraMaskPreview(i,ptr,1); }
        [i,ptr,kraPlanes] var device = i<0 || ptr ? kraPlanes(ptr) : 0;
        [zipEntry,outData,directory,kraMember,i,device,paint,oraMaskWrite,format,clearPixel,icc] var ok =
            zipEntry(outData,directory,kraMember(i,""),device) &&
            (!paint || format==2 || oraMaskWrite(outData,directory,i,device,format)) &&
            zipEntry(outData,directory,kraMember(i,".defaultpixel"),clearPixel) &&
            zipEntry(outData,directory,kraMember(i,".icc"),icc);
        [msg,pool] msg(pool,"drain");
        [ok] if (!ok) { [] return 0; }
        [i] i = i-1;
    }
    [] return 1;
}

// The layered KRA and PSD readers each accept twelve raster layers
// and twelve isolated groups. A hidden vector sheet still needs a
// separate raster layer. An intact paper record has its own allowance.
unverified proc copyLimitFor(count,groups,sheet) uses [] {
    [count,groups] if (count<1 || count>12 || groups<0 || groups>12) { [] return 1; }
    [count,sheet] return count==12 && sheet ? 2 : 0;
}
// Even a sparse KRA or PSD can expand to one complete BGRA surface
// per leaf. Reserve at most 480 MiB for that bank, independent of the
// ZIP and channel byte limits. A KRA paper device is checked in place.
unverified proc copyPlanesFit(w,h,count) uses [validExtent,rasterRejected] {
    [count,w,h] if (count<1 || w<1 || h<1) { [] return 0; }
    [validExtent,w,h] if (!validExtent(w,h)) { [rasterRejected] return rasterRejected(1); }
    [count,w,h] if (count>503316480/(4*w*h)) { [rasterRejected] return rasterRejected(8); }
    [] return 1;
}
// Layered KRA and PSD cannot retain even a hidden generated source.
// Merged exports use their own explicit composite path.
unverified proc hasSourceLayers() uses [layerCount,generatedKind,layerSlot] {
    [layerCount] var i = layerCount();
    [i] while (i) {
        [i] i = i-1;
        [generatedKind,layerSlot,i] if (generatedKind(layerSlot(i))) { [] return 1; }
    }
    [] return 0;
}
unverified proc layeredCopyLimit() uses [copyLimitFor,layerCount,folderCount,kraSheetMode,docWidth,docHeight,copyPlanesFit,hasSourceLayers] {
    [hasSourceLayers] if (hasSourceLayers()) { [] return 6; }
    [kraSheetMode] var sheet = kraSheetMode();
    [copyLimitFor,layerCount,folderCount,sheet] var reason = copyLimitFor(layerCount(),folderCount(),sheet);
    [reason,copyPlanesFit,docWidth,docHeight,layerCount,sheet] return reason ? reason :
        copyPlanesFit(docWidth(),docHeight(),layerCount()+(sheet!=0)) ? 0 : 3;
}

// Stop before opening a destination chooser. A separate, explicitly
// merged copy of a filter document is checked as one raster layer.
unverified proc copyLimitAlert(psd) uses [layeredCopyLimit,msg,classOf,msg1,ns,tr,kraMaskDevices] {
    [layeredCopyLimit] var reason = layeredCopyLimit();
    [reason,psd] if (!reason && !psd) {
        [kraMaskDevices] var masks = kraMaskDevices(0,0);
        [masks] if (masks<0) { [masks] reason = masks== -2 ? 5 : 4; }
    }
    [reason] if (!reason) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr,psd] msg1(alert,"setMessageText:",ns(psd ?
        tr("無法匯出分層 PSD","Cannot export layered PSD") :
        tr("無法匯出分層 KRA","Cannot export layered KRA")));
    [msg1,alert,ns,tr,reason] msg1(alert,"setInformativeText:",ns(reason==6 ?
        tr("分層副本無法保留連動、外部檔案或填充圖層。請先另存完整 ORA，再將這些圖層轉成繪圖層，或匯出合成 PNG。",
           "Layered copies cannot preserve clone, file or fill layers. Save a full ORA first, then convert those layers to paint layers or export a merged PNG.") :
        reason==5 ?
        tr("KritaCL 無法將上色遮罩、濾鏡遮罩或變形遮罩寫入分層 KRA。請儲存 ORA 專案，以保留上色提示、底色及所有遮罩，包含已停用的遮罩。",
           "KritaCL cannot write colorize, filter or transform masks to a layered KRA. Save an ORA project to keep color hints, base colors and all masks, including disabled ones.") :
        reason==4 ?
        tr("分層 KRA 的透明度與選取遮罩合計最多 256 張，展開後最多 480 MiB。請先存成 ORA，再減少遮罩或縮小畫布。",
           "Layered KRA copies support up to 256 transparency and selection masks and 480 MiB of expanded mask pixels. Save an ORA before reducing the mask count or canvas size.") :
        reason==3 ?
        tr("讀回這份副本所需的圖層像素超過 480 MiB。隱藏圖層、空白圖層和點陣化向量都需要完整畫布空間。請先儲存 ORA，再合併圖層或縮小尺寸。",
           "Reopening this copy would require more than 480 MiB of layer pixels. Hidden layers, blank layers and rasterized vectors each need a full canvas. Save an ORA, then merge layers or reduce the canvas size.") :
        reason==2 ?
        tr("目前已有 12 個繪圖層。向量轉成點陣時，即使隱藏也需要額外一層。請先儲存完整 ORA，再合併兩層或移除向量。",
           "The project already has 12 paint layers. Rasterizing vectors requires another layer even when hidden. Save a full ORA first, then merge two layers or remove the vectors.") :
        tr("KritaCL 的分層副本最多可含 12 個繪圖層和 12 個群組。向量轉成點陣時也會占一層。請先儲存完整 ORA，再減少圖層或群組。",
           "KritaCL supports up to 12 paint layers and 12 groups in a layered copy. Rasterized vectors count as one layer. Save a full ORA first, then reduce the number of layers or groups.")));
    [msg,alert] msg(alert,"runModal");
    [] return 1;
}

// Another editor may rewrite the special paper record as ordinary
// paint. At the boundary, warn without blocking our own round trip.
unverified proc copyPanelMessage(info) uses [transparentPaper,layerCount,kraSheetMode,ns,tr,msg1] {
    [transparentPaper,layerCount,kraSheetMode] if (transparentPaper() || layerCount()+(kraSheetMode()!=0)<12) {
        [ns,info] return ns(info);
    }
    [ns,tr] var warning = ns(tr(
        "白紙會另存一層。其他軟體重存後可能成為第 13 個繪圖層，超出 KritaCL 分層讀回上限。\n",
        "White paper is stored separately. Another editor may save it as a 13th paint layer, preventing KritaCL from reopening the layers.\n"));
    [msg1,warning,ns,info] return msg1(warning,"stringByAppendingString:",ns(info));
}

// Experimental copy only. The user's primary editable format remains ORA.
// Formats 0 and 1 reconstruct pre-0.24 archives in compatibility tests.
// Format 2 always stores editable native masks and original paint.
unverified proc kraArchivePass(format) uses [layeredCopyLimit,swapVerifyLayers,stackInfo,oraMaskCount,oraZipLayout,layerCount,state,kraSheetMode,kraSheetPixels,projectPixels,msg,msg1,classOf,ns,zipEntry,kraXMLMode,snapshot,oraPreview,oraPNG,abiCall,symbol,gfx,kraWriteLayers,zipFinish,docWidth,docHeight,transparentPaper,kraMaskDevices] {
    [layeredCopyLimit,swapVerifyLayers] if (layeredCopyLimit() || !swapVerifyLayers()) { [] return 0; }
    // A live filter's empty plane would silently discard its effect.
    [format,stackInfo] if (format<0 || format>2 || stackInfo[8]) { [] return 0; }
    [layerCount] var count = layerCount();
    [kraSheetMode] var sheet = kraSheetMode();
    [state] if (!state[9]) { [] return 0; }
    [msg,classOf] var outData = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var directory = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("application/x-krita"),"dataUsingEncoding:",4);
    [zipEntry,outData,directory,mime,kraXMLMode,count,sheet,format] if (!zipEntry(outData,directory,"mimetype",mime) ||
        !zipEntry(outData,directory,"maindoc.xml",kraXMLMode(count,sheet,format))) { [] return 0; }
    [projectPixels,state] var mergedPixels = projectPixels(state[9]);
    [mergedPixels] if (!mergedPixels) { [] return 0; }
    [snapshot,mergedPixels,docWidth,docHeight] var merged = snapshot(mergedPixels,docWidth(),docHeight());
    [merged] if (!merged) { [] return 0; }
    [oraPreview,merged] var preview = oraPreview(merged);
    [zipEntry,outData,directory,oraPNG,merged,preview] if (!zipEntry(outData,directory,"mergedimage.png",oraPNG(merged)) ||
        !zipEntry(outData,directory,"preview.png",preview)) { [] return 0; }
    // The merged image has already been encoded. Reuse vector scratch
    // for the standalone sheet, including when hidden in the editor.
    [sheet,kraSheetPixels] var overlay = sheet ? kraSheetPixels() : 0;
    [sheet,overlay] if (sheet && !overlay) { [] return 0; }
    [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
    [icc] if (!icc) { [] return 0; }
    [zipEntry,outData,directory,icc,kraWriteLayers,count,overlay,format] var ok = zipEntry(outData,directory,"KritaCL/annotations/icc",icc) &&
        kraWriteLayers(outData,directory,count,icc,overlay,format);
    [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0);
    [oraMaskCount,count,ok,format,kraMaskDevices,outData,directory] var masks = !ok ? -1 : format==2 ? kraMaskDevices(outData,directory) : oraMaskCount(count);
    [count,sheet,format,transparentPaper] var deviceCount = count+(sheet!=0)+(format!=2 || !transparentPaper());
    [ok,zipFinish,outData,directory,deviceCount,masks,format] if (!ok || masks<0 ||
        !zipFinish(outData,directory,5+3*deviceCount+masks*(format==2 ? 2 : 1))) { [] return 0; }
    [oraZipLayout,outData] return oraZipLayout(outData,2) ? outData : 0;
}

// A document may fit the layer and group tables yet exceed the
// archive budget. Encode once before requesting a destination. Drain
// the per-layer temporaries before entering AppKit's modal event loop.
// Each retained archive goes either to the atomic writer or to release
// on cancellation. No destination URL is requested after an error.
unverified proc retainKraCopy() uses [msg,classOf,kraArchivePass] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,kraArchivePass] var data = msg(kraArchivePass(2),"retain");
    [msg,pool] msg(pool,"drain");
    [data] return data;
}
unverified proc writePreparedCopy(data,url) uses [msg,msg2] {
    [data,url,msg,msg2] var saved = data && url && msg(url,"isFileURL") && msg2(data,"writeToURL:atomically:",url,1);
    [msg,data] msg(data,"release");
    [saved] return saved;
}
unverified proc presentLayeredCopy(panel,data,psd) uses [msg,classOf,msg1,ns,tr,writePreparedCopy,reportRasterLimit,allowCopyURL] {
    [data] if (!data) {
        [reportRasterLimit] if (reportRasterLimit()) { [] return 0; }
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr,psd] msg1(alert,"setMessageText:",ns(psd ?
            tr("無法建立分層 PSD","Could not prepare the layered PSD") :
            tr("無法建立分層 KRA","Could not prepare the layered KRA")));
        [msg1,alert,ns,tr,psd] msg1(alert,"setInformativeText:",ns(psd ?
            tr("沒有寫入檔案。PSD 編碼上限為 416 MiB，包含未壓縮圖層、白紙、遮罩與合成圖。請檢查記憶體和暫存磁碟。若作品過大，請先儲存 ORA，再縮小尺寸或合併圖層。",
               "No file was written. The 416 MiB PSD encoding limit includes uncompressed layers, white paper, masks and the composite. Check memory and your scratch disk. For large projects, save an ORA before resizing or merging layers.") :
            tr("沒有寫入檔案。KRA 解壓後一般資料上限為 576 MiB，含遮罩共 640 MiB。請檢查記憶體和暫存磁碟。若作品過大，請先儲存 ORA，再縮小尺寸或合併圖層。",
               "No file was written. KritaCL limits expanded KRA data to 576 MiB, or 640 MiB including masks. Check memory and your scratch disk. For large projects, save an ORA before resizing or merging layers.")));
        [msg,alert] msg(alert,"runModal");
        [] return 0;
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) {
        [msg,data] msg(data,"release");
        [response] return response==0 ? 0 : -1;
    }
    [msg,panel] var url = msg(panel,"URL");
    [allowCopyURL,url] if (!allowCopyURL(url)) { [msg,data] msg(data,"release"); [] return 0; }
    [writePreparedCopy,data,url] return writePreparedCopy(data,url) ? 1 : -1;
}

unverified proc saveKRA(url) uses [msg,writePreparedCopy,retainKraCopy] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [writePreparedCopy,retainKraCopy,url] return writePreparedCopy(retainKraCopy(),url);
}

unverified proc kraPanel(dst) uses [msg,msg1,classOf,ns,presentLayeredCopy,retainKraCopy,importKra,copyLimitAlert,copyPanelMessage,tr] {
    [dst,copyLimitAlert] if (!dst && copyLimitAlert(0)) { [] return 0; }
    [msg,classOf,dst] var panel = dst ? msg(classOf("NSOpenPanel"),"openPanel") : msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [dst] if (dst) {
        [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
        [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
        [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr(
            "僅匯入 KRA 內的合成圖，原始圖層不會載入。圖片將等比例置中於白色畫布。",
            "Import the merged KRA image without its original layers. The image is scaled to fit and centered on a white canvas.")));
    } else {
        [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("未命名副本.kra","Untitled Copy.kra")));
        [msg1,panel,copyPanelMessage,tr] msg1(panel,"setMessage:",copyPanelMessage(tr(
            "輸出 8 位元 KRA 副本。透明度遮罩與已命名選取遮罩可在 Krita 編輯，合計最多 256 張、480 MiB。目前選區須先存成遮罩。向量會轉成點陣圖層，下層 Alpha 連結可能失效。請另存 ORA 保留原稿、調色與動畫時間。",
            "Export an 8-bit KRA copy with editable transparency and named selection masks (256 total, 480 MiB). Save the current selection as a mask first. Vector artwork is rasterized, and alpha links to lower layers may break. Save an ORA project to keep the original artwork, color adjustments, and frame timing.")));
        [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("輸出副本","Export Copy")));
        [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
        [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    }
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("kra"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("kra")));
    }
    [dst] if (!dst) { [presentLayeredCopy,panel,retainKraCopy] return presentLayeredCopy(panel,retainKraCopy(),0); }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel] var url = msg(panel,"URL");
    [dst,importKra,url] var ok = importKra(dst,url);
    [ok] return ok ? 1 : -1;
}

unverified proc importKraPanel(dst) uses [kraPanel] { [dst,kraPanel] return dst ? kraPanel(dst) : -1; }
unverified proc saveKraPanel() uses [kraPanel] { [kraPanel] return kraPanel(0); }
