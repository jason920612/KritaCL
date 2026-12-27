// Drive the same inspector routes as menu commands and pointer events.
// Test images fit in a preview so every output sample can be compared.
buffer adjustProof[2993];
unverified proc adjustCompareTest() uses [createCanvas,gradient,selectBox,selectFeather,revision,layerCount,menuCommand,fxState,fxChoose,fxSample,fxBins,docBytes,load32,paper,fxApply,paintUndo,paintRedo,adjustKind,stackInfo,historyCursor,layerPointer,layerSlot,selectionWeight,adjustProof,fxKey,layerOpacity,fxBegin] {
    [createCanvas,gradient,selectBox,selectFeather] if (createCanvas(73,41,1)!=1 ||
        !gradient(0,0,72,40,16215961,1510260,100) || !selectBox(8,4,66,37) || !selectFeather(4)) { [] return 2301; }
    [revision] var base = revision[0];
    [historyCursor] var head = historyCursor[1];
    [] var kind = 1;
    [kind] while (kind<=8) {
        [menuCommand,fxState,kind,fxChoose,fxSample,fxBins] if (!menuCommand(440,900,580) || fxState[0]!=1 ||
            !fxState[10] || !fxChoose(kind) || !fxSample(73,41) || !fxBins[256]) { [] return 2302; }
        [revision,base,historyCursor,head,layerCount,stackInfo] if (revision[0]!=base || historyCursor[1]!=head ||
            layerCount()!=1 || stackInfo[2540]) { [] return 2303; }
        [] var i = 0;
        [i,docBytes] while (i<docBytes()) {
            [load32,paper,i,fxState,layerPointer] if (load32(paper[0],i)!=load32(fxState[13],i) ||
                load32(paper[0],i)!=load32(layerPointer(0),i)) { [] return 2304; }
            [i] i = i+4;
        }
        [fxKey,fxState,layerCount,revision,base] if (!fxKey(53,0,0) || fxState[0] || layerCount()!=1 || revision[0]!=base) { [] return 2305; }
        [fxBegin,fxChoose,kind,fxSample] if (!fxBegin(0) || !fxChoose(kind) || !fxSample(73,41)) { [] return 2306; }
        // Save candidate samples in the test buffer before the inspector releases them.
        [] i = 0;
        [i] while (i<2993) {
            [adjustProof,i,load32,fxState] adjustProof[i] = load32(fxState[14],4*i);
            [i] i = i+1;
        }
        [fxApply,layerCount,stackInfo,historyCursor,head,adjustKind,kind,layerOpacity] if (!fxApply() || layerCount()!=2 ||
            stackInfo[2540]!=1 || historyCursor[1]!=head+1 || adjustKind(1)!=kind || layerOpacity(1)!=100) { [] return 2307; }
        [stackInfo,layerSlot] var map = stackInfo[2468+layerSlot(1)];
        [] i = 0;
        [i] while (i<2993) {
            [map,load32,i,selectionWeight,adjustProof,paper] if (!map || load32(map,i)%256!=selectionWeight(i%73,i/73) ||
                adjustProof[i]!=load32(paper[0],4*i)) { [] return 2308; }
            [i] i = i+1;
        }
        [menuCommand,fxState,fxApply,historyCursor,head] if (!menuCommand(441,900,580) ||
            fxState[0]!=2 || !fxApply() || historyCursor[1]!=head+1) { [] return 2309; }
        [paintUndo,paintRedo,adjustKind,kind,revision,base] if (!paintUndo() || revision[0]!=base ||
            !paintRedo() || adjustKind(1)!=kind || !paintUndo()) { [] return 2310; }
        [kind] kind = kind+1;
    }
    [] return 0;
}

unverified proc adjustInputTest() uses [createCanvas,bucket,fxBegin,fxLayout,fxBox,fxState,fxKey,fxPointer,workspacePointer,fxRowTop,fxSample,fxPreset,fxApply,menuCommand,layerOpacity,adjustKind,paintUndo,paintRedo,stackInfo,layerSlot,layerShift,layerToggle,load32,paper,revision] {
    [createCanvas,bucket,fxBegin,fxLayout] if (createCanvas(16,12,0)!=1 || !bucket(0,0,16711680,100) ||
        !fxBegin(0) || !fxLayout(900,580)) { [] return 2311; }
    [fxBox] var x = fxBox[0]+fxBox[8];
    [fxBox] var y = fxBox[1];
    [workspacePointer,x,y,fxState,fxKey] if (!workspacePointer(1,0,x+143,y+142,900,580,250) ||
        fxState[1]!=6 || !fxKey(124,131072,0) || fxState[2]!=138) { [] return 2312; }
    [fxPointer,x,y,fxRowTop,fxState] if (!fxPointer(1,x+130,y+fxRowTop(1)+32,900,580) ||
        !fxPointer(6,-11,12,900,580) || fxState[2] || !fxPointer(2,1201,1,900,580) ||
        fxState[7] || fxState[2]!=255) { [] return 2313; }
    [fxPointer,x,y,fxState,fxPreset] if (!fxPointer(1,x+158,y+180,900,580) || fxState[1]!=8 ||
        !fxPointer(1,x+65,y+308,900,580) || fxState[2]!=fxPreset(1,0) ||
        !fxPointer(1,x+133,y+269,900,580) || fxState[3]!=fxPreset(1,0)) { [] return 2314; }
    [fxPointer,x,y,fxRowTop,fxState] if (!fxPointer(1,x+134,y+fxRowTop(4)+32,900,580) ||
        !fxPointer(2,x+134,y,900,580) || fxState[5]!=50) { [] return 2315; }
    [fxPointer,y,fxBox,fxState,fxSample] if (!fxPointer(1,fxBox[0]+fxBox[4],y+fxBox[5]+1,900,580) ||
        fxState[6] || !fxPointer(2,1100,50,900,580) || fxState[6]!=1000 || !fxSample(16,12)) { [] return 2316; }
    [load32,fxState] var result = load32(fxState[14],0);
    [fxPointer,x,y,fxBox,layerOpacity,adjustKind,load32,paper,result] if (!fxPointer(1,x+209,y+fxBox[3]-30,900,580) ||
        layerOpacity(1)!=50 || adjustKind(1)!=8 || load32(paper[0],0)!=result) { [] return 2317; }
    [menuCommand,fxPointer,x,y,fxKey,adjustKind,paintUndo,paintRedo] if (!menuCommand(441,900,580) ||
        !fxPointer(1,x+182,y+75,900,580) || !fxKey(36,0,0) || adjustKind(1)!=2 ||
        !paintUndo() || adjustKind(1)!=8 || !paintRedo()) { [] return 2318; }
    [layerSlot] var p = layerSlot(1);
    [stackInfo,p,layerShift,load32,paper,layerToggle] if (!stackInfo[2492+p] || !layerShift(-1) ||
        load32(paper[0],0)!=4294901760 || !layerShift(1) || !layerToggle(1) || load32(paper[0],0)!=4294901760 ||
        !layerToggle(1) || load32(paper[0],0)==4294901760) { [] return 2319; }
    [fxBegin] if (!fxBegin(1)) { [] return 2320; }
    [revision] var stamp = revision[0];
    [revision] revision[0] = revision[0]+1;
    [fxApply] var stale = fxApply();
    [revision,stamp] revision[0] = stamp;
    [stale,fxKey] return !stale && fxKey(53,0,0) ? 0 : 2321;
}

unverified proc adjustLifeTest() uses [createCanvas,bucket,adjustAdd,adjustUpdate,adjustKind,paintDown,layerToggleLock,layerMergeDown,layerDuplicate,layerDelete,layerAdd,layerFlatten,layerActive,layerSelect,layerCount,layerImport,paintUndo,paintRedo,stackInfo,bindMask,folderCreate,folderBindMask,folderOf,layerPointer,load32,paper,opacityCommand,opacityAvailable,opacityExit,exportValid,warpBegin,canvasTransform,docWidth,docHeight,layerSlot,layerSetOpacity] {
    [createCanvas,bucket,adjustAdd,adjustUpdate] if (createCanvas(67,33,0)!=1 || !bucket(0,0,255,100) ||
        adjustAdd(7,1,0,0) || adjustAdd(1,401,100,100) || !adjustAdd(2,0,0,0) ||
        adjustUpdate(8,16777216,0,0) || !adjustUpdate(5,50,50,50)) { [] return 2322; }
    [paintDown,bucket,layerToggleLock,layerMergeDown,layerImport,layerPointer,exportValid,warpBegin] if (
        paintDown(3,3,2,16777215,100,0) || bucket(0,0,0,100) || layerToggleLock(1) ||
        layerMergeDown() || layerImport(layerPointer(0)) || exportValid(3,100) || warpBegin()) { [] return 2323; }
    [opacityCommand,opacityAvailable,opacityExit,layerDuplicate,stackInfo,adjustKind,layerSlot] if (!opacityCommand(0) ||
        opacityAvailable(7) || opacityCommand(7) || !opacityExit() || !layerDuplicate() || stackInfo[2540]!=2 ||
        adjustKind(2)!=5 || stackInfo[2468+layerSlot(1)]!=stackInfo[2468+layerSlot(2)]) { [] return 2324; }
    [opacityCommand,stackInfo,layerSlot,paintUndo,paintRedo] if (!opacityCommand(5) ||
        stackInfo[2468+layerSlot(1)]==stackInfo[2468+layerSlot(2)] || !paintUndo() || !paintRedo()) { [] return 2325; }
    [layerSelect,bindMask,folderCreate,folderBindMask,folderOf,layerDelete,stackInfo] if (!layerSelect(0) || bindMask(1) ||
        !folderCreate() || folderBindMask(folderOf(0),2) || !layerSelect(1) || !layerDelete() || stackInfo[2540]!=1) { [] return 2326; }
    [layerAdd,layerActive,adjustKind,stackInfo,paintUndo,paintRedo] if (!layerAdd() || adjustKind(layerActive()) ||
        stackInfo[2540]!=1 || !paintUndo() || !paintUndo() || stackInfo[2540]!=2 || !paintRedo() || !paintUndo()) { [] return 2327; }
    [layerSetOpacity,canvasTransform,docWidth,docHeight,stackInfo,paintUndo] if (!layerSetOpacity(86) || !canvasTransform(3) ||
        docWidth()!=33 || docHeight()!=67 || stackInfo[2540]!=2 || !paintUndo() || docWidth()!=67) { [] return 2328; }
    [load32,paper] var sample = load32(paper[0],0);
    [layerFlatten,stackInfo,layerCount,load32,layerPointer,sample,paintUndo,paintRedo] if (!layerFlatten() ||
        stackInfo[2540] || layerCount()!=1 || load32(layerPointer(0),0)!=sample || !paintUndo() ||
        stackInfo[2540]!=2 || !paintRedo() || stackInfo[2540]) { [] return 2329; }
    [createCanvas,stackInfo] return createCanvas(1,1,1)==1 && !stackInfo[2540] ? 0 : 2330;
}

unverified proc adjustOverlayTest() uses [vectorReset,leaveVectorMode,createCanvas,bucket,vectorAdd,enterVectorEdit,fxBegin,fxChoose,fxSample,fxState,load32,fxKey,fxSetValue,fxCancel] {
    [vectorReset] vectorReset();
    [createCanvas,bucket,vectorAdd] if (createCanvas(16,12,1)!=1 || !bucket(0,0,16711680,100) ||
        !vectorAdd(8,1,2,9,10,0,255,100)) { [] return 2335; }
    [enterVectorEdit] enterVectorEdit();
    [fxBegin,fxChoose,fxSample] if (!fxBegin(0) || !fxChoose(2) || !fxSample(16,12)) { [] return 2336; }
    [load32,fxState] if (load32(fxState[13],4*(5*16+5))!=4278190335 ||
        load32(fxState[14],4*(5*16+5))!=4278190335 || load32(fxState[14],0)!=4278255615) { [] return 2337; }
    [fxKey,fxSetValue,fxSample,fxState] if (fxKey(6,1179648,0) || !fxSetValue(4,0) ||
        !fxSample(16,12) || !fxState[20] || !fxSetValue(4,100) || !fxSample(16,12) || fxState[20]) { [] return 2338; }
    [fxCancel] fxCancel();
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [] return 0;
}

unverified proc testAdjust() uses [adjustOverlayTest,cocoaInit,host,msg,classOf,graphicsInit,paintInit,controlInit,adjustCompareTest,adjustInputTest,adjustLifeTest,adjustRenderTests,adjustCopyTests,adjustOraTests,adjustCelTests,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [adjustCompareTest] var result = adjustCompareTest();
    [result] if (!result) { [adjustInputTest] result = adjustInputTest(); }
    [result] if (!result) { [adjustLifeTest] result = adjustLifeTest(); }
    [result] if (!result) { [adjustOverlayTest] result = adjustOverlayTest(); }
    [result] if (!result) { [adjustRenderTests] if (!adjustRenderTests()) { [] result = 2331; } }
    [result] if (!result) { [adjustCopyTests] if (!adjustCopyTests()) { [] result = 2332; } }
    [result] if (!result) { [adjustOraTests] if (!adjustOraTests()) { [] result = 2333; } }
    [result] if (!result) { [adjustCelTests] if (!adjustCelTests()) { [] result = 2334; } }
    [msg,pool] msg(pool,"drain");
    [result] if (result) { [put] put("Filter layer failure "); [num,result] num(result); [put] put("\n"); }
    else { [put] put("Filter layers, proof, brush masks, animation, 16-bit, merged copies, ORA and recovery OK\n"); }
    [result] return result;
}
