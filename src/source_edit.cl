// The source and the replacement pixels are staged before the stack is
// touched. editCommit and tileRollback both trace the immutable pool.
unverified proc sourceInstall(index,node,src) uses [load64,finishStroke,swapVerifyLayers,layerActive,generatedKind,layerSlot,sourceDrop,opacityExit,layerInsert,editBegin,installLayerName,ns,tr,cloneLayerIssue,sourceRegister,putRecordWord,generatedCommitPixels] {
    [node] if (!node) { [] return 0; }
    [load64,node] var kind = load64(node+16);
    [src,finishStroke,swapVerifyLayers,index,layerActive,generatedKind,layerSlot,kind] if (!src || !finishStroke() || !swapVerifyLayers() || index< -1 ||
        (index>=0 && (index!=layerActive() || generatedKind(layerSlot(index))!=kind))) {
        [sourceDrop,node] sourceDrop(node);
        [] return 0;
    }
    [opacityExit] opacityExit();
    [index,layerInsert,layerSlot] var p = index<0 ? layerInsert() : layerSlot(index);
    [p] if (p<0) { [sourceDrop,node] sourceDrop(node); [] return 0; }
    [index] if (index>=0) { [editBegin,p] editBegin(p); }
    else {
        [installLayerName,layerActive,ns,kind,tr] installLayerName(layerActive(),ns(kind==2 ? tr("外部檔案","File Layer") : tr("填充","Fill Layer")));
    }
    [cloneLayerIssue,p] cloneLayerIssue(p);
    [sourceRegister,node] sourceRegister(node);
    [putRecordWord,p,kind] putRecordWord(224*p+220,kind);
    [putRecordWord,p,node] putRecordWord(224*p+221,node);
    [generatedCommitPixels,p,src] return generatedCommitPixels(p,src);
}

// Recreate the original raster first. Repeating the exact operations in
// order preserves clipped margins, pattern phase and bilinear rounding.
// The input is borrowed. An identity returns the same pointer, otherwise
// the caller owns a new plane. Retain only one intermediate at a time.
unverified proc sourceGeoReplay(node,src) uses [sourceGeoData,sourceGeoBytes,sourceGeoValid,docWidth,docHeight,load32,memAlloc,canvasPlane,memFree] {
    [sourceGeoData,node] var data = sourceGeoData(node);
    [sourceGeoBytes,node] var bytes = sourceGeoBytes(node);
    [src,node,sourceGeoValid,data,bytes,docWidth,docHeight] if (!src || !node || !sourceGeoValid(data,bytes,docWidth(),docHeight())) { [] return 0; }
    [bytes] if (!bytes) { [src] return src; }
    [load32,data] var w = load32(data,0);
    [load32,data] var h = load32(data,4);
    [src] var current = src;
    [] var at = 8;
    [at,bytes] while (at<bytes) {
        [load32,data,at] var nw = load32(data,at);
        [load32,data,at] var nh = load32(data,at+4);
        [memAlloc,nw,nh] var next = memAlloc(4*nw*nh);
        [next,canvasPlane,current,w,h,nw,nh,load32,data,at] var ok = next && canvasPlane(current,next,w,h,nw,nh,load32(data,at+8),load32(data,at+12));
        [current,src] if (current!=src) { [memFree,current] memFree(current); }
        [ok] if (!ok) {
            [next] if (next) { [memFree,next] memFree(next); }
            [] return 0;
        }
        [next] current = next;
        [nw] w = nw;
        [nh] h = nh;
        [at] at = at+16;
    }
    [current] return current;
}

// Install only after the new descriptor and the preview are both ready.
// A failed reload must leave the old pixels and link fully usable.
unverified proc sourceRegenerate(index,node,src) uses [sourceNodeAt,layerSlot,sourceGeoSet,sourceGeoData,sourceGeoBytes,docWidth,docHeight,sourceDrop,sourceGeoReplay,sourceInstall,memFree] {
    [node] if (!node) { [] return 0; }
    [sourceNodeAt,layerSlot,index] var old = sourceNodeAt(layerSlot(index));
    [index,old,sourceGeoSet,node,sourceGeoData,sourceGeoBytes,docWidth,docHeight] if ((index>=0 && !old) || !sourceGeoSet(node,sourceGeoData(old),sourceGeoBytes(old),docWidth(),docHeight())) {
        [sourceDrop,node] sourceDrop(node);
        [] return 0;
    }
    [sourceGeoReplay,node,src] var pixels = sourceGeoReplay(node,src);
    [sourceInstall,index,node,pixels] var ok = sourceInstall(index,node,pixels);
    [pixels,src] if (pixels && pixels!=src) { [memFree,pixels] memFree(pixels); }
    [ok] return ok;
}

// Borrow the editor's definition. Never publish a mutable draft.
unverified proc sourceFill(index,spec) uses [layerSlot,layerActive,generatedKind,fillPrepare,sourceOriginalWidth,sourceOriginalHeight,memAlloc,fillRender,memFree,fillRead,sourceNew,sourceRegenerate] {
    [layerSlot,index] var p = layerSlot(index);
    [index,layerActive,generatedKind,p] if (index< -1 || (index>=0 && (index!=layerActive() || generatedKind(p)!=3))) { [] return 0; }
    [fillPrepare,spec] var plan = fillPrepare(spec);
    [plan] if (!plan) { [] return 0; }
    [sourceOriginalWidth,p] var w = sourceOriginalWidth(p);
    [sourceOriginalHeight,p] var h = sourceOriginalHeight(p);
    [memAlloc,w,h] var pixels = memAlloc(4*w*h);
    [pixels,fillRender,plan,w,h] var ok = pixels && fillRender(plan,pixels,4*w*h,0,0,w,h);
    [memFree,plan] memFree(plan);
    [ok] if (ok) {
        [fillRead,spec] var copy = fillRead(spec,208);
        [sourceNew,copy] var node = sourceNew(3,copy);
        [node,copy] if (!node && copy) { [memFree,copy] memFree(copy); }
        [sourceRegenerate,index,node,pixels] ok = sourceRegenerate(index,node,pixels);
    }
    [pixels] if (pixels) { [memFree,pixels] memFree(pixels); }
    [ok] return ok;
}

// Consume a successful linkedPick or linkedRefresh candidate. Check its
// dimensions against the original sheet before replaying any operations.
unverified proc sourceFile(index,ref) uses [layerSlot,setExtent,sourceOriginalWidth,sourceOriginalHeight,linkedTakePixels,restoreExtent,linkedDrop,sourceNew,sourceRegenerate,memFree] {
    [ref] if (ref<=0) { [ref] return ref; }
    [layerSlot,index] var p = layerSlot(index);
    [setExtent,sourceOriginalWidth,p,sourceOriginalHeight] var token = setExtent(sourceOriginalWidth(p),sourceOriginalHeight(p));
    [token,linkedTakePixels,ref] var pixels = token ? linkedTakePixels(ref) : 0;
    [token] if (token) { [restoreExtent,token] restoreExtent(token); }
    [pixels] if (!pixels) { [linkedDrop,ref] linkedDrop(ref); [] return 0; }
    [sourceNew,ref] var node = sourceNew(2,ref);
    [node] if (!node) { [linkedDrop,ref] linkedDrop(ref); }
    [sourceRegenerate,index,node,pixels] var ok = sourceRegenerate(index,node,pixels);
    [memFree,pixels] memFree(pixels);
    [ok] return ok;
}

// These are explicit user actions. The decoder is synchronous, so no
// events can observe the borrowed extent while it places the image.
unverified proc sourceReadFile(index,url,reload) uses [layerSlot,layerActive,generatedKind,finishStroke,setExtent,sourceOriginalWidth,sourceOriginalHeight,linkedRefresh,sourceSpec,linkedPick,restoreExtent,sourceFile] {
    [layerSlot,index] var p = layerSlot(index);
    [index,reload,layerActive,generatedKind,p,finishStroke] if (index< -1 || (index<0 && reload) ||
        (index>=0 && (index!=layerActive() || generatedKind(p)!=2)) || !finishStroke()) { [] return 0; }
    [setExtent,sourceOriginalWidth,p,sourceOriginalHeight] var token = setExtent(sourceOriginalWidth(p),sourceOriginalHeight(p));
    [token] if (!token) { [] return 0; }
    [reload,linkedRefresh,sourceSpec,p,linkedPick,url] var ref = reload ? linkedRefresh(sourceSpec(p,2)) : linkedPick(url);
    [restoreExtent,token] restoreExtent(token);
    [sourceFile,index,ref] return sourceFile(index,ref);
}
unverified proc sourceReplace(index,url) uses [sourceReadFile] {
    [sourceReadFile,index,url] return sourceReadFile(index,url,0);
}
unverified proc sourceReload(index) uses [sourceReadFile] {
    [sourceReadFile,index] return sourceReadFile(index,0,1);
}
unverified proc sourceBake(index) uses [finishStroke,layerActive,layerSlot,generatedKind,cloneLayerBake,opacityExit,editBegin,putRecordWord,markStack,editCommit] {
    [finishStroke,index,layerActive] if (!finishStroke() || index<0 || index!=layerActive()) { [] return 0; }
    [layerSlot,index] var p = layerSlot(index);
    [generatedKind,p] var kind = generatedKind(p);
    [kind] if (kind==1) { [cloneLayerBake,index] return cloneLayerBake(index); }
    [kind] if (kind!=2 && kind!=3) { [] return 0; }
    [opacityExit] opacityExit();
    [editBegin] editBegin(-1);
    [putRecordWord,p] putRecordWord(224*p+220,0);
    [putRecordWord,p] putRecordWord(224*p+221,0);
    [putRecordWord,p] putRecordWord(224*p+222,0);
    [putRecordWord,p] putRecordWord(224*p+223,0);
    [markStack] markStack();
    [editCommit] return editCommit(1);
}
