// Compare the complete layer metadata, physical slots, active history
// branches and vector revision before and after each export attempt.
buffer copySnapshot[2];
unverified proc copyStateMatches(save) uses [layerCapacity,memFree,copySnapshot,memAlloc,stackInfo,recordWord,planeAt,revision,historyCursor,vectorState,store64,load64,stackSlotBytes] {
    [layerCapacity] var n = layerCapacity();
    [n,stackSlotBytes] var total = 11+(stackSlotBytes()/8)*n+n+14;
    [save] if (save) {
        [memFree,copySnapshot] memFree(copySnapshot[0]);
        [copySnapshot,memAlloc,total] copySnapshot[0] = memAlloc(8*total);
        [copySnapshot,total] copySnapshot[1] = total;
    }
    [copySnapshot,total] if (!copySnapshot[0] || copySnapshot[1]!=total) { [] return 0; }
    [] var i = 0;
    [i,total] while (i<total) {
        [i,n,stackSlotBytes] var k = i-11-(stackSlotBytes()/8)*n;
        [i,stackInfo,k,recordWord,n,planeAt,revision,historyCursor,vectorState] var v = i<11 ? stackInfo[i] : k<0 ? recordWord(i-11) :
            k<n ? planeAt(k) : k<n+3 ? revision[k-n] :
            k<n+6 ? historyCursor[k-n-3] : vectorState[k-n-6];
        [save] if (save) { [store64,copySnapshot,i,v] store64(copySnapshot[0]+i*8,v); }
        else { [load64,copySnapshot,i,v] if (load64(copySnapshot[0]+i*8)!=v) { [] return 0; } }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc copyFrameMatches(data,p) uses [abiCall,symbol,msg,docBytes] {
    [data,p,msg,docBytes,abiCall,symbol] return data && p && msg(data,"length")==docBytes() &&
        !abiCall(symbol("memcmp"),msg(data,"bytes"),p,docBytes(),0,0,0,0);
}

unverified proc copyLayerMatches(data) uses [layerCount,layerActive,layerMode,layerVisible,layerOpacity,folderCount,transparentPaper,oraMaskCount,stackInfo,paintDirty,copyFrameMatches,layerPointer,paper,layerName,oraIs,tr] {
    [layerCount,layerActive,layerMode,layerVisible,layerOpacity,folderCount,transparentPaper,oraMaskCount,stackInfo,paintDirty,copyFrameMatches,data,layerPointer,paper,layerName,oraIs,tr] return
        layerCount()==1 && !layerActive() && !layerMode(0) && layerVisible(0) && layerOpacity(0)==100 &&
        !folderCount() && transparentPaper() && !oraMaskCount(1) && !stackInfo[8] && !paintDirty() &&
        oraIs(layerName(0),tr("合成圖","Merged image")) &&
        copyFrameMatches(data,layerPointer(0)) && copyFrameMatches(data,paper[0]);
}

// A feathered mask crosses the 64-pixel tile boundary. Partly transparent
// paint and a translucent vector reveal accidental double compositing.
// Keep a redo step pending for both the working and the saved branch.
unverified proc adjustCopyTrial(kra,psd,clear) uses [vectorReset,leaveVectorMode,createCanvas,bucket,folderCreate,selectBox,selectFeather,adjustAdd,installLayerName,ns,layerToggle,paintUndo,vectorAdd,enterVectorEdit,stackInfo,layerSlot,msg2,classOf,docBytes,paper,projectPixels,layerPointer,load32,copyStateMatches,psdEncode,kraArchivePass,adjustSaveCopy,saveKRA,savePSD,gfx,adjustCopyArchive,copyFrameMatches,state,abiCall,symbol,msg,paintDirty,vectorDirty,vectorMode,selectionWeight,paintRedo,layerVisible,vectorUndo,vectorRedo,loadKRA,loadPSD,copyLayerMatches,slotMap] {
    [vectorReset] vectorReset();
    [leaveVectorMode] leaveVectorMode();
    [createCanvas,clear,bucket,folderCreate,selectBox,selectFeather,adjustAdd,installLayerName,ns] if (
        createCanvas(73,31,clear)!=1 || !bucket(0,0,16711680,68) || !folderCreate() ||
        !selectBox(7,3,66,27) || !selectFeather(2) || !adjustAdd(2,0,0,0) ||
        !installLayerName(1,ns("星光"))) { [] return 1; }
    [layerToggle,paintUndo,vectorAdd] if (!layerToggle(1) || !paintUndo() ||
        !vectorAdd(8,22,6,51,21,0,255,57)) { [] return 2; }
    [clear] if (clear) { [enterVectorEdit] enterVectorEdit(); }
    [layerSlot,slotMap] var map = slotMap(layerSlot(1));
    [map,stackInfo] if (!map || stackInfo[8]!=1) { [] return 3; }
    [msg2,classOf,map,docBytes] var mask = msg2(classOf("NSData"),"dataWithBytes:length:",map,docBytes()/4);
    [msg2,classOf,layerPointer,docBytes] var paint = msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes());
    [msg2,classOf,paper,docBytes] var base = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [projectPixels,paper] var merged = projectPixels(paper[0]);
    [] var center = 4*(73*13+36);
    [merged,load32,paper,center,clear] if (!merged || load32(paper[0],0)==load32(paper[0],center) ||
        (load32(merged,center)!=load32(paper[0],center))!=clear) { [] return 4; }
    [msg2,classOf,merged,docBytes] var expected = msg2(classOf("NSData"),"dataWithBytes:length:",merged,docBytes());
    [copyStateMatches] copyStateMatches(1);
    [psdEncode,kraArchivePass,adjustSaveCopy,kra,psd,saveKRA,savePSD,copyStateMatches] if (
        psdEncode() || kraArchivePass(2) || !adjustSaveCopy(11,kra) || !adjustSaveCopy(47,psd) ||
        saveKRA(kra) || savePSD(psd) || !copyStateMatches(0)) { [] return 5; }
    // Force the PSD encoder to fail after the metadata swap.
    [clear] if (!clear) {
        [gfx] var space = gfx[0];
        [gfx] gfx[0] = 0;
        [adjustCopyArchive] var invalid = adjustCopyArchive(47);
        [gfx,space] gfx[0] = space;
        [invalid,copyStateMatches] if (invalid || !copyStateMatches(0)) { [] return 6; }
    }
    [copyFrameMatches,paint,layerPointer,base,paper,state,abiCall,symbol,msg,mask,map,docBytes,paintDirty,vectorDirty,vectorMode,clear,selectionWeight] if (
        !copyFrameMatches(paint,layerPointer(0)) || !copyFrameMatches(base,paper[0]) || state[9]!=paper[0] ||
        abiCall(symbol("memcmp"),msg(mask,"bytes"),map,docBytes()/4,0,0,0,0) ||
        !paintDirty() || !vectorDirty() || vectorMode()!=clear || selectionWeight(36,13)!=255) { [] return 7; }
    [paintRedo,layerVisible,saveKRA,kra,savePSD,psd,paintUndo,copyFrameMatches,base,paper,vectorUndo,vectorRedo] if (
        !paintRedo() || layerVisible(1) || saveKRA(kra) || savePSD(psd) || !paintUndo() ||
        !copyFrameMatches(base,paper[0]) || !vectorUndo() || !vectorRedo()) { [] return 8; }
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [loadKRA,kra,copyLayerMatches,expected] if (!loadKRA(kra) || !copyLayerMatches(expected)) { [] return 9; }
    [loadPSD,psd,copyLayerMatches,expected] if (!loadPSD(psd,0) || !copyLayerMatches(expected)) { [] return 10; }
    [loadPSD,psd,copyFrameMatches,expected,paper] if (!loadPSD(psd,1) || !copyFrameMatches(expected,paper[0])) { [] return 11; }
    [] return 0;
}

unverified proc adjustCopyTests() uses [msg,classOf,msg1,ns,adjustCopyTrial,msg2,put,num] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var kra = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [msg1,base,ns] var psd = msg1(base,"URLByAppendingPathExtension:",ns("psd"));
    [adjustCopyTrial,kra,psd] var code = adjustCopyTrial(kra,psd,1);
    [code] if (!code) { [adjustCopyTrial,kra,psd] code = adjustCopyTrial(kra,psd,0); }
    [msg2,manager,kra] msg2(manager,"removeItemAtURL:error:",kra,0);
    [msg2,manager,psd] msg2(manager,"removeItemAtURL:error:",psd,0);
    [code] if (code) { [put] put("Merged KRA/PSD copy failure "); [num,code] num(code); [put] put("\n"); }
    [code] return !code;
}
