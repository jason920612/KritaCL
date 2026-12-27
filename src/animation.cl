// Cels are paint layers in stack order. A layer index still addresses
// the editable layer and its saved hold. Playback phases, timeline cards
// and animation file records use dense zero-based cel ordinals.
unverified proc celCount() uses [stackInfo] {
    [stackInfo] return stackInfo[0]-stackInfo[8];
}
unverified proc celLayer(ordinal) uses [celCount,layerCount,adjustKind] {
    [ordinal,celCount] if (ordinal<0 || ordinal>=celCount()) { [] return -1; }
    [layerCount,celCount] if (layerCount()==celCount()) { [ordinal] return ordinal; }
    [] var i = 0;
    [i,layerCount] while (i<layerCount()) {
        [adjustKind,i] if (!adjustKind(i)) {
            [ordinal] if (!ordinal) { [i] return i; }
            [ordinal] ordinal = ordinal-1;
        }
        [i] i = i+1;
    }
    [] return -1;
}
unverified proc celOrdinal(index) uses [layerCount,adjustKind,celCount] {
    [index,layerCount,adjustKind] if (index<0 || index>=layerCount() || adjustKind(index)) { [] return -1; }
    [layerCount,celCount] if (layerCount()==celCount()) { [index] return index; }
    [] var rank = 0;
    [index] while (index) {
        [index] index = index-1;
        [adjustKind,index] if (!adjustKind(index)) { [rank] rank = rank+1; }
    }
    [rank] return rank;
}
unverified proc celLinked(index) uses [celOrdinal,celLayer,layerMask] {
    [celOrdinal,index] var rank = celOrdinal(index);
    [rank,layerMask,celLayer,index] return rank>=0 &&
        (layerMask(celLayer(rank-1))==index+1 || layerMask(celLayer(rank+1))==index+1);
}

// A hold is measured in frames, rather than milliseconds, so changing
// project FPS retimes the whole sequence. Holds follow their physical
// layers through reordering, duplication, deletion and history swaps.
unverified proc celHold(index) uses [layerSlot,slotHold] {
    [layerSlot,index] var slot = layerSlot(index);
    [slot,slotHold] return slot>=0 && slotHold(slot) ? slotHold(slot) : 1;
}
unverified proc installCelHold(index,hold) uses [layerSlot,adjustKind,putSlotHold] {
    [layerSlot,index] var slot = layerSlot(index);
    [slot,hold,adjustKind,index] if (slot<0 || hold<1 || hold>240 || adjustKind(index)) { [] return 0; }
    [slot,hold,putSlotHold] putSlotHold(slot,hold==1 ? 0 : hold);
    [] return 1;
}
unverified proc changeCelHold(hold) uses [paintUp,layerActive,adjustKind,celHold,editBegin,installCelHold,editCommit] {
    [paintUp] paintUp();
    [layerActive] var index = layerActive();
    [hold,celHold,index,adjustKind] if (adjustKind(index) || hold<1 || hold>240 || hold==celHold(index)) { [] return 0; }
    [editBegin] editBegin(-1);
    [installCelHold,index,hold] installCelHold(index,hold);
    [editCommit] return editCommit(0);
}

// Bottom layer first. Each frame is a single unblended cel.
// Ignore stack visibility so the artist can isolate a cel for editing.
// Export has its own scratch buffer and never overwrites the live preview.
buffer animationPreview[1];
// Cache the adjacent cels by revision, frame and extent unless a linked
// mask samples the active stroke.
buffer onionCache[6]; // pixels, revision, index, width, height, paper

// Ordinary cels remain independent of the visibility of their own paint
// layer. Apply visible filters above them in the same group or an ancestor.
// An adjustment changes color only, never the silhouette used by onion skin.
// Stack storage is four words per slot. Use one negative list pointer per
// masked ancestor, and three words per filter (slot and opacity packed
// together, linked alpha pointer, attached map). Each group closes before
// any filters in its parent so these see the group's final silhouette.
unverified proc celClose(n,group,ancestor) uses [matteList,putCelStep,folderParent] {
    [group,ancestor] while (group && group!=ancestor) {
        [matteList,group] var list = matteList(-group);
        [list] if (list) {
            [putCelStep,n,list] putCelStep(n,-list);
            [n] n = n+1;
        }
        [folderParent,group] group = folderParent(group);
    }
    [n] return n;
}
unverified proc celPlan(index) uses [folderOf,stackInfo,layerCount,layerSlot,slotFilter,folderContribution,folderContains,celClose,slotLink,putCelStep,slotOpacity,tileView,renderMaskMap] {
    [folderOf,index] var group = folderOf(index);
    [] var n = 0;
    [index] var i = index+1;
    [stackInfo,i,layerCount] while (stackInfo[8] && i<layerCount()) {
        [layerSlot,i] var p = layerSlot(i);
        [slotFilter,p,folderContribution,folderContains,folderOf,i,index] if (slotFilter(p) && folderContribution(p,-1) && folderContains(folderOf(i),index)) {
            [folderOf,i] var ancestor = folderOf(i);
            [celClose,n,group,ancestor] n = celClose(n,group,ancestor);
            [ancestor] group = ancestor;
            [slotLink,p] var source = slotLink(p);
            [putCelStep,n,p,slotOpacity] putCelStep(n,101*p+slotOpacity(p));
            [putCelStep,n,source,tileView] putCelStep(n+1,source ? tileView(source-1) : 0);
            [putCelStep,n,renderMaskMap,p] putCelStep(n+2,renderMaskMap(p));
            [n] n = n+3;
        }
        [i] i = i+1;
    }
    [celClose,n,group] return celClose(n,group,0);
}

// Frame preview, ghosts and both animation encoders consume the same
// premultiplied image. A temporary bitmap owns the masked copy, leaving
// the plane and the current frame preview untouched on export.
unverified proc celImage(index) uses [layerSlot,tileView,renderMaskMap,celPlan,adjustSample,snapshot,docWidth,docHeight,newBitmap,abiCall,symbol,gfx,load32,store32,renderCoverage,brushMix,slotFilter,slotLink,celStep,matteColor,mattePivot,matteProjected,cloneLayerCount,cloneLayerKind,cloneLayerPixel] {
    [layerSlot,index] var p = layerSlot(index);
    [p,slotFilter] if (p<0 || slotFilter(p)) { [] return 0; }
    [celPlan,index] var end = celPlan(index);
    [tileView,p] var src = tileView(p);
    [p,tileView,slotLink] var link = slotLink(p) ? tileView(slotLink(p)-1) : 0;
    [renderMaskMap,p] var map = renderMaskMap(p);
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [map,mattePivot] var pivot = map<0 ? mattePivot(-map) : 0;
    [cloneLayerCount,cloneLayerKind,p] var cloned = cloneLayerCount() && cloneLayerKind(p);
    [cloned,map,link,end] if (!cloned && !map && !link && !end) { [snapshot,src,w,h] return snapshot(src,w,h); }
    [newBitmap,w,h] var ctx = newBitmap(0,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [abiCall,symbol,ctx] var dst = abiCall(symbol("CGBitmapContextGetData"),ctx,0,0,0,0,0,0);
    [] var image = 0;
    [dst] if (dst) {
        [] var pos = 0;
        [w,h] var bytes = w*h*4;
        [pos,bytes] while (pos<bytes) {
            [pivot,matteProjected,p,pos,load32,src,cloned,cloneLayerPixel] var color = pivot ? matteProjected(p,pos/4,pivot) : cloned ? cloneLayerPixel(p,pos) : load32(src,pos);
            [map,pivot] if (map<0 && !pivot) { [matteColor,color,map,pos] color = matteColor(color,-map,pos/4); }
            [color] if (color) {
                [renderCoverage,link,map,pos] var weight = renderCoverage(link,map,pos);
                [weight] if (weight<255) { [weight,brushMix,color] color = weight ? brushMix(0,color,weight) : 0; }
                [] var j = 0;
                [j,end,color] while (j<end && color) {
                    [celStep,j] var step = celStep(j);
                    [step] if (step<0) {
                        [matteColor,color,step,pos] color = matteColor(color,-step,pos/4);
                        [j] j = j+1;
                    } else {
                        [adjustSample,step,color,pos,celStep,j] color = adjustSample(step/101,color,pos,step%101,celStep(j+1),celStep(j+2));
                        [j] j = j+3;
                    }
                }
            }
            [store32,dst,pos,color] store32(dst,pos,color);
            [pos] pos = pos+4;
        }
        [abiCall,gfx,ctx] image = abiCall(gfx[3],ctx,0,0,0,0,0,0);
    }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [image] return image;
}

unverified proc composeCel(index,dst,background) uses [layerCount,layerOpacity,copyMem,celImage,newBitmap,abiVec,abiCall,qvec,vec,gfx,releaseImage,docBytes,docWidth,docHeight] {
    [index,layerCount,dst,background] if (index<0 || index>=layerCount() || !dst || !background) { [] return 0; }
    [copyMem,dst,background,docBytes] copyMem(dst,background,docBytes());
    [layerOpacity,index] var opacity = layerOpacity(index);
    [opacity] if (!opacity) { [dst] return dst; }
    [celImage,index] var image = celImage(index);
    [image] if (!image) { [] return 0; }
    [newBitmap,dst,docWidth,docHeight] var context = newBitmap(dst,docWidth(),docHeight());
    [context] if (context) {
        [abiVec,gfx,context,qvec,opacity] abiVec(gfx[21],context,0,0,0,0,0,qvec((opacity*256+50)/100,0,0,0));
        [abiVec,gfx,context,image,vec,docWidth,docHeight] abiVec(gfx[13],context,image,0,0,0,0,vec(0,0,docWidth(),docHeight()));
        [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    }
    [releaseImage,image] releaseImage(image);
    [context,dst] return context ? dst : 0;
}

// GIF uses an opaque white matte. PNG and preview use the document background.
unverified proc composeFrame(index,dst) uses [composeCel,blankPlanes] {
    [composeCel,index,dst,blankPlanes] return composeCel(index,dst,blankPlanes[1]);
}

// Use the source's alpha as a mask, independent of its ink color. Both
// ghosts honor cel opacity and remain independent of the paper setting.
unverified proc onionTint(context,index,previous) uses [layerOpacity,celImage,docWidth,docHeight,abiCall,gfx,abiVec,symbol,vec,qvec,releaseImage] {
    [layerOpacity,index] var opacity = layerOpacity(index);
    [opacity] if (!opacity) { [] return 1; }
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [celImage,index] var image = celImage(index);
    [image] if (!image) { [] return 0; }
    [abiCall,gfx,context] abiCall(gfx[18],context,0,0,0,0,0,0);
    [abiVec,symbol,context,image,vec,w,h] abiVec(symbol("CGContextClipToMask"),context,image,0,0,0,0,vec(0,0,w,h));
    [abiVec,gfx,context,qvec,previous,opacity] abiVec(gfx[5],context,0,0,0,0,0,
        qvec(previous ? 245 : 32,previous ? 42 : 100,previous ? 52 : 248,(opacity*90+50)/100));
    [abiVec,gfx,context,vec,w,h] abiVec(gfx[6],context,0,0,0,0,0,vec(0,0,w,h));
    [abiCall,gfx,context] abiCall(gfx[20],context,0,0,0,0,0,0);
    [releaseImage,image] releaseImage(image);
    [] return 1;
}

unverified proc onionBackground(index) uses [onionCache,revision,layerActive,celLinked,celOrdinal,celLayer,pen,memAlloc,copyMem,blankPlanes,transparentPaper,docBytes,docWidth,docHeight,newBitmap,onionTint,abiCall,gfx,maxPlaneBytes,opacityState] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [pen,layerActive,index,celLinked,opacityState] var cacheable = !pen[0] || (index==layerActive() && !celLinked(index) && opacityState[0]>=0);
    [cacheable,onionCache,revision,index,w,h,transparentPaper] if (cacheable && onionCache[5]==transparentPaper() && onionCache[1]==revision[0] &&
        onionCache[2]==index && onionCache[3]==w && onionCache[4]==h) { [onionCache] return onionCache[0]; }
    [onionCache] if (!onionCache[0]) { [onionCache,memAlloc,maxPlaneBytes] onionCache[0] = memAlloc(maxPlaneBytes()); }
    [onionCache] var dst = onionCache[0];
    [dst] if (!dst) { [] return 0; }
    [onionCache] onionCache[3] = 0;
    [copyMem,dst,blankPlanes,docBytes,transparentPaper] copyMem(dst,blankPlanes[1-transparentPaper()],docBytes());
    [newBitmap,dst,w,h] var context = newBitmap(dst,w,h);
    [context] if (!context) { [] return 0; }
    // Invalid neighbors have zero opacity. Never wrap at either end.
    [celOrdinal,index] var rank = celOrdinal(index);
    [onionTint,context,rank,celLayer] var ok = onionTint(context,celLayer(rank-1),1) && onionTint(context,celLayer(rank+1),0);
    [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    [ok] if (!ok) { [] return 0; }
    [cacheable] if (cacheable) {
        [onionCache,revision] onionCache[1] = revision[0];
        [onionCache,index] onionCache[2] = index;
        [onionCache,w] onionCache[3] = w;
        [onionCache,h] onionCache[4] = h;
        [onionCache,transparentPaper] onionCache[5] = transparentPaper();
    }
    [dst] return dst;
}

// Stable pointer, owned by this module, valid until the next frame.
unverified proc animationPixels(index,onion) uses [celCount,celOrdinal,animationPreview,memAlloc,blankPlanes,transparentPaper,onionBackground,composeCel,maxPlaneBytes] {
    [index,celOrdinal] if (celOrdinal(index)<0) { [] return 0; }
    [animationPreview] if (!animationPreview[0]) {
        [animationPreview,memAlloc,maxPlaneBytes] animationPreview[0] = memAlloc(maxPlaneBytes());
    }
    [onion,celCount,animationPreview] if (onion && celCount()>1 && animationPreview[0]) {
        [onionBackground,index] var bg = onionBackground(index);
        [bg] if (bg) { [composeCel,index,animationPreview,bg] return composeCel(index,animationPreview[0],bg); }
    }
    [composeCel,index,animationPreview,blankPlanes,transparentPaper] return composeCel(index,animationPreview[0],blankPlanes[1-transparentPaper()]);
}
unverified proc animationFrame(index) uses [animationPixels] {
    [animationPixels,index] return animationPixels(index,0);
}

// Phase increases monotonically across the forward and return legs of
// ping-pong. Its period excludes both repeated endpoints, even for two cels.
unverified proc playbackPeriod(count,mode) uses [] {
    [count,mode] return count<=1 ? 1 : mode==2 ? 2*(count-1) : count;
}
unverified proc playbackCel(count,mode,phase) uses [playbackPeriod] {
    [count] if (count<=1) { [] return 0; }
    [phase,playbackPeriod,count,mode] phase = phase%playbackPeriod(count,mode);
    [count,mode,phase] return mode==1 ? count-1-phase : phase<count ? phase : 2*(count-1)-phase;
}
// A single pass includes the entire final exposure. Ping-pong playback
// returns to the first cel, whose hold already ran at the start.
unverified proc playbackStep(count,mode,once,phase,steps) uses [playbackPeriod] {
    [count] if (count<=1) { [] return -1; }
    [playbackPeriod,count,mode] var period = playbackPeriod(count,mode);
    [once,phase,steps,period] if (once && phase+steps>=period) { [] return -1; }
    [phase,steps,period] return (phase+steps)%period;
}

// Treat each decoded cel as a complete RGBA8 canvas, even for a tiny
// GIF patch. Keep the old worst case of 432 MiB of staged pixel data.
// A second, 512 MiB allowance charges full 64x64 tiles and 704 KiB per
// slot for the layer directory, records and history pages. This also
// bounds the number of 1x1 frames before allocating any timing records.
unverified proc animationCapacity(w,h) uses [validExtent] {
    [validExtent,w,h] if (!validExtent(w,h)) { [] return 0; }
    [w,h] var raw = 452984832/(w*h*4);
    [w,h] var tiles = ((w+63)/64)*((h+63)/64);
    [tiles] var staged = 536870912/(tiles*16384+720896);
    [raw,staged] return raw<staged ? raw : staged;
}
unverified proc celCapacity() uses [animationCapacity,docWidth,docHeight] {
    [animationCapacity,docWidth,docHeight] return animationCapacity(docWidth(),docHeight());
}

// Both encoders use the same limit as the decoder, so a re-open never
// needs to discard trailing frames. Warn before choosing a destination.
unverified proc animationLimitAlert() uses [celCount,celCapacity,msg,classOf,msg1,ns,tr,capture,put,num,finish] {
    [celCount] var count = celCount();
    [celCapacity] var limit = celCapacity();
    [count,limit] if (count<=limit) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("動畫超出此尺寸的畫格上限","Too many frames for this canvas size")));
    [capture] capture();
    [put,tr] put(tr("作品有 ","This project has "));
    [num,count] num(count);
    [put,tr] put(tr(" 格。以目前尺寸匯出及讀回 GIF 或 APNG，最多可處理 "," frames. At this size KritaCL can export and reopen up to "));
    [num,limit] num(limit);
    [put,tr] put(tr(" 格。請先儲存完整 ORA，再縮小畫布或將動畫分段。"," frames in a GIF or APNG. Save the full ORA, then resize the canvas or split the animation."));
    [msg1,alert,ns,finish] msg1(alert,"setInformativeText:",ns(finish()));
    [msg,alert] msg(alert,"runModal");
    [] return 1;
}

// GIF delays are whole centiseconds. Round cumulative timestamps so a
// 12 fps loop of 12 cels lasts one second. Some viewers stretch a delay
// below 2 cs to 100 ms, so the exported rate tops out at 50 fps.
unverified proc gifDelay(first,hold,fps) uses [] {
    [hold,fps] if (hold<1 || hold>240 || fps<1 || fps>60) { [] return 0; }
    [fps] if (fps>50) { [] fps = 50; }
    [first,hold,fps] return ((first+hold)*100+fps/2)/fps-(first*100+fps/2)/fps;
}
unverified proc gifTicks(i,fps) uses [celHold,celLayer,celCount,gifDelay] {
    [fps,i,celCount] if (fps<1 || fps>60 || i<0 || i>=celCount()) { [] return 0; }
    [] var first = 0;
    [] var j = 0;
    [j,i] while (j<i) {
        [first,celHold,celLayer,j] first = first+celHold(celLayer(j));
        [j] j = j+1;
    }
    [gifDelay,first,celHold,celLayer,i,fps] return gifDelay(first,celHold(celLayer(i)),fps);
}

unverified proc gifProperties(key,value) uses [msg2,classOf,load64,symbol] {
    [msg2,classOf,value,key] var gif = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",value,key);
    [msg2,classOf,gif,load64,symbol] return msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",gif,load64(symbol("kCGImagePropertyGIFDictionary")));
}

unverified proc gifAdd(destination,scratch,index,ticks) uses [composeFrame,snapshot,msg3,classOf,gifProperties,load64,symbol,abiCall,releaseImage,docWidth,docHeight] {
    [ticks,composeFrame,index,scratch] if (!ticks || !composeFrame(index,scratch)) { [] return 0; }
    [snapshot,scratch,docWidth,docHeight] var frame = snapshot(scratch,docWidth(),docHeight());
    [frame] if (!frame) { [] return 0; }
    [msg3,classOf,ticks] var delay = msg3(classOf("NSDecimalNumber"),"decimalNumberWithMantissa:exponent:isNegative:",ticks,-2,0);
    [gifProperties,load64,symbol,delay] var options = gifProperties(load64(symbol("kCGImagePropertyGIFDelayTime")),delay);
    [abiCall,symbol,destination,frame,options] abiCall(symbol("CGImageDestinationAddImage"),destination,frame,options,0,0,0,0);
    [releaseImage,frame] releaseImage(frame);
    [] return 1;
}

unverified proc encodeGIF(fps) uses [swapVerifyLayers,celCount,celCapacity,msg,classOf,gifDelay,celLayer,celHold,abiCall,symbol,ns,msg1,gifProperties,load64,memAlloc,gifAdd,memFree,docBytes] {
    [celCount] var count = celCount();
    [count,celCapacity,fps] if (fps<1 || fps>60 || count<1 || count>celCapacity()) { [] return 0; }
    [swapVerifyLayers] if (!swapVerifyLayers()) { [] return 0; }
    // ImageIO completes encoding in memory before the atomic file replace.
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [data] if (!data) { [] return 0; }
    [abiCall,symbol,data,ns,count] var destination = abiCall(symbol("CGImageDestinationCreateWithData"),data,ns("com.compuserve.gif"),count,0,0,0,0);
    [destination] if (!destination) { [] return 0; }
    [msg1,classOf] var repeat = msg1(classOf("NSNumber"),"numberWithInteger:",0);
    [gifProperties,load64,symbol,repeat] var options = gifProperties(load64(symbol("kCGImagePropertyGIFLoopCount")),repeat);
    [abiCall,symbol,destination,options] abiCall(symbol("CGImageDestinationSetProperties"),destination,options,0,0,0,0,0);
    [memAlloc,docBytes] var scratch = memAlloc(docBytes());
    [] var i = 0;
    // Keep one running exposure sum. Rescanning every previous hold
    // for each cel made long animations unnecessarily expensive.
    [] var elapsed = 0;
    [scratch] var ok = scratch!=0;
    [i,count,ok] while (i<count && ok) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [celLayer,i] var layer = celLayer(i);
        [celHold,layer] var hold = celHold(layer);
        [gifAdd,destination,scratch,layer,gifDelay,elapsed,hold,fps] ok = gifAdd(destination,scratch,layer,gifDelay(elapsed,hold,fps));
        [msg,pool] msg(pool,"drain");
        [elapsed,hold] elapsed = elapsed+hold;
        [i] i = i+1;
    }
    [ok,abiCall,symbol,destination] ok = ok && abiCall(symbol("CGImageDestinationFinalize"),destination,0,0,0,0,0,0);
    [abiCall,symbol,destination] abiCall(symbol("CFRelease"),destination,0,0,0,0,0,0);
    [memFree,scratch] memFree(scratch);
    [msg,data] var bytes = msg(data,"length");
    [ok,bytes] if (!ok || !bytes || bytes>268435456) { [] return 0; }
    // ImageIO's AddImage call has no return value. Check the finished
    // container before replacing an existing animation.
    [abiCall,symbol,data] var source = abiCall(symbol("CGImageSourceCreateWithData"),data,0,0,0,0,0,0);
    [source] if (!source) { [] return 0; }
    [abiCall,symbol,source,count] ok = !abiCall(symbol("CGImageSourceGetStatus"),source,0,0,0,0,0,0) &&
        abiCall(symbol("CGImageSourceGetCount"),source,0,0,0,0,0,0)==count;
    [abiCall,symbol,source] abiCall(symbol("CFRelease"),source,0,0,0,0,0,0);
    [ok,data] return ok ? data : 0;
}

unverified proc saveGIF(url,fps) uses [msg,encodeGIF,msg2] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [encodeGIF,fps] var data = encodeGIF(fps);
    [data,msg2,url] return data && msg2(data,"writeToURL:atomically:",url,1) ? 1 : 0;
}

// A large animation may fit the decoded-frame budget but exceed the
// container limit. Prepare it once before asking for a destination.
unverified proc presentAnimationCopy(panel,data) uses [msg,classOf,msg1,ns,tr,msg2] {
    [data] if (!data) {
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("無法建立動畫副本","Could not prepare the animation")));
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
            "沒有寫入檔案。GIF 和 APNG 的檔案上限為 256 MiB。請檢查記憶體和暫存磁碟，或先儲存 ORA，再縮小畫布或分段匯出。",
            "No file was written. GIF and APNG files are limited to 256 MiB. Check memory and your scratch disk, or save an ORA and export at a smaller size or in shorter sequences.")));
        [msg,alert] msg(alert,"runModal");
        [] return 0;
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel] var url = msg(panel,"URL");
    [url,msg,msg2,data] return url && msg(url,"isFileURL") && msg2(data,"writeToURL:atomically:",url,1) ? 1 : -1;
}

// Match the other export panels: 1 saved, 0 cancelled, -1 error.
unverified proc saveGIFPanel(fps) uses [gifTicks,animationLimitAlert,classOf,msg,msg1,ns,encodeGIF,presentAnimationCopy,tr,docBytes] {
    [gifTicks,fps] if (!gifTicks(0,fps)) { [] return -1; }
    [animationLimitAlert] if (animationLimitAlert()) { [] return 0; }
    [classOf,msg] var panel = msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [ns,tr] var info = ns(tr(
        "依停留時間由下往上輸出繪圖層，包含隱藏層。使用白底，套用遮罩與可見濾鏡圖層，略過繪圖層混合模式與群組效果。檔案上限 256 MiB。",
        "Export paint layers including hidden ones, bottom to top on white, with frame timing, masks and visible filter layers. Paint blend modes and group effects are skipped. File limit 256 MiB."));
    [docBytes] if (docBytes()>37748736) {
        [msg1,info,ns,tr] info = msg1(info,"stringByAppendingString:",ns(tr(
            "\n部分 Mac 應用程式無法開啟大型 GIF。與他人分享前，請先確認能否播放，或改用 APNG。",
            "\nSome Mac apps cannot open large GIFs. Check playback before sharing or use APNG.")));
    }
    [msg1,panel,info] msg1(panel,"setMessage:",info);
    [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("未命名.gif","Untitled.gif")));
    [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("輸出動畫","Export Animation")));
    [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
    [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithIdentifier:",ns("com.compuserve.gif"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("gif")));
    }
    [presentAnimationCopy,panel,encodeGIF,fps] return presentAnimationCopy(panel,encodeGIF(fps));
}
