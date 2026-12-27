// Never touch the user's general pasteboard. This module allocates an
// isolated server-side pasteboard and releases it on every normal exit.
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc clipSample(i,x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,i,rasterOffset,x,y] return load32(layerPointer(i),rasterOffset(x,y));
}

unverified proc checkExtentPaste(board) uses [selectBox,bucket,clipboardOn,paintUndo,deselect,setExtent,clipSample,selection,historyCursor] {
    // A copy from the bottom right of a large document must not reuse
    // that source position when pasted into a much smaller one.
    [selectBox] selectBox(2047,998,2050,999);
    [bucket,clipboardOn,board,paintUndo,deselect] if (!bucket(2050,999,16711680,100) ||
        !clipboardOn(board,0) || !paintUndo() || !deselect()) { [] return 41; }
    [setExtent,clipboardOn,board,clipSample,paintUndo] if (!setExtent(19,23) ||
        !clipboardOn(board,2) || clipSample(1,7,10)!=4294901760 ||
        clipSample(1,10,11)!=4294901760 || clipSample(1,11,11) || !paintUndo()) { [] return 42; }
    [clipboardOn,board,selection] if (!clipboardOn(board,5) || selection[3]!=18 ||
        selection[4]!=22 || !clipboardOn(board,6)) { [] return 43; }
    // The original four-pixel span must shrink to fit.
    [setExtent,clipboardOn,board,clipSample,paintUndo] if (!setExtent(2,4) || !clipboardOn(board,2) ||
        clipSample(1,0,1)!=4294901760 || clipSample(1,1,1)!=4294901760 ||
        clipSample(1,0,2) || !paintUndo()) { [] return 44; }
    [historyCursor] historyCursor[2] = 0;
    [] return 0;
}

unverified proc checkEllipsePaste(board) uses [selectBox,selectEllipse,bucket,clipboardOn,clipSample,paintUndo,selection,layerCount] {
    [selectBox] selectBox(90,90,98,98);
    [bucket,clipboardOn,board] if (!bucket(90,90,65280,100) || !clipboardOn(board,0)) { [] return 51; }
    [selectEllipse] selectEllipse(110,90,118,98);
    [clipboardOn,board,clipSample,paintUndo] if (!clipboardOn(board,3) || clipSample(0,110,90) ||
        clipSample(0,112,90)!=4278255360 || clipSample(0,114,94)!=4278255360 ||
        !paintUndo()) { [] return 52; }
    [selectEllipse] selectEllipse(90,90,98,98);
    [clipboardOn,board,clipSample] if (!clipboardOn(board,1) || clipSample(0,94,94) ||
        clipSample(0,90,90)!=4278255360) { [] return 53; }
    // Cut preserves unselected pixels. Its floating paste brings back
    // just the ellipse, leaving the corners of the new layer transparent.
    [clipboardOn,board,clipSample,selection,layerCount] if (!clipboardOn(board,2) || selection[0] ||
        selection[5] || layerCount()!=2 || clipSample(1,90,90) ||
        clipSample(1,94,94)!=4278255360 || clipSample(1,98,98)) { [] return 54; }
    [paintUndo,layerCount,clipSample] if (!paintUndo() || !paintUndo() || layerCount()!=1 ||
        clipSample(0,94,94)!=4278255360 || !paintUndo()) { [] return 55; }
    [] return 0;
}

unverified proc checkProtectedCopy(board) uses [stackInfo,layerId,clipboardOn,clipLocal,load32,msg,clipSample,paintDirty] {
    // The protected source exposes its 8-bit preview to Copy. Cut must
    // refuse permission before publishing anything to the pasteboard.
    [stackInfo,layerId] stackInfo[2] = layerId(0);
    [clipboardOn,board,clipLocal,load32] if (!clipboardOn(board,0) ||
        load32(clipLocal[0],0)!=2155872256 || load32(clipLocal[0],4)!=4278190335) { [] return 61; }
    [msg,board] var change = msg(board,"changeCount");
    [clipboardOn,board,msg,change] if (clipboardOn(board,1) || msg(board,"changeCount")!=change ||
        clipboardOn(board,3) || clipboardOn(board,4)) { [] return 62; }
    [paintDirty,clipSample] if (paintDirty() || clipSample(0,23,34)!=2155872256 ||
        clipSample(0,24,34)!=4278190335) { [] return 63; }
    [stackInfo] stackInfo[2] = 0;
    [] return 0;
}

unverified proc checkCopy(board) uses [clipboardOn,selection,selectBox,bucket,clipSample,layerToggleLock,layerToggle,msg1,ns,paintSaved,paintDirty,paintUndo,paintRedo,checkProtectedCopy] {
    [clipboardOn,board,selection] if (!clipboardOn(board,5) || selection[3]!=1199 ||
        selection[4]!=799 || !clipboardOn(board,6) || selection[0]) { [] return 11; }
    // Copy a 4 x 2 rectangle with red, blue and transparent columns.
    [selectBox] selectBox(23,34,23,35);
    [bucket] bucket(23,34,16711680,50);
    [selectBox] selectBox(24,34,24,35);
    [bucket] bucket(24,34,255,100);
    [selectBox] selectBox(23,34,26,35);
    [paintSaved] paintSaved();
    [clipboardOn,clipSample,paintDirty] if (clipboardOn(0,1) || clipSample(0,23,34)!=2155872256 || paintDirty()) { [] return 12; }
    [clipboardOn,board,msg1,ns,paintDirty] if (!clipboardOn(board,0) || paintDirty() ||
        !msg1(board,"dataForType:",ns("public.png"))) { [] return 13; }
    [checkProtectedCopy,board] var failed = checkProtectedCopy(board);
    [failed] if (failed) { [failed] return failed; }
    // Alpha lock blocks destructive edits. Hidden pixels cannot be cut.
    [layerToggleLock] layerToggleLock(0);
    [clipboardOn,board] if (clipboardOn(board,1) || clipboardOn(board,3) || clipboardOn(board,4)) { [] return 14; }
    [layerToggleLock] layerToggleLock(0);
    [layerToggle] layerToggle(0);
    [clipboardOn,board] if (clipboardOn(board,1) || clipboardOn(board,3)) { [] return 15; }
    [layerToggle] layerToggle(0);
    [clipboardOn,board,clipSample] if (!clipboardOn(board,1) || clipSample(0,23,34) || clipSample(0,24,35)) { [] return 16; }
    [paintUndo,paintRedo,clipSample] if (!paintUndo() || clipSample(0,23,34)!=2155872256 ||
        clipSample(0,24,35)!=4278190335 || !paintRedo()) { [] return 17; }
    [] return 0;
}

unverified proc checkPaste(board) uses [clipboardOn,selection,clipSample,layerCount,layerActive,moveLayer,paintUndo,paintRedo,selectBox,bucket] {
    // Floating paste restores the cut pixels at their original location,
    // clears the mask for movement, and undoes in one transaction.
    [clipboardOn,board,selection,layerCount,layerActive,clipSample] if (!clipboardOn(board,2) ||
        layerCount()!=2 || layerActive()!=1 || selection[0] || clipSample(1,23,34)!=2155872256 ||
        clipSample(1,24,34)!=4278190335 || clipSample(1,25,34)) { [] return 21; }
    [moveLayer,clipSample] if (!moveLayer(12,7) || clipSample(1,23,34) || clipSample(1,35,41)!=2155872256) { [] return 22; }
    [paintUndo,paintRedo,layerCount,clipSample] if (!paintUndo() || !paintUndo() || layerCount()!=1 ||
        !paintRedo() || layerCount()!=2 || clipSample(1,23,34)!=2155872256 || !paintUndo()) { [] return 23; }
    [clipboardOn,board,clipSample] if (!clipboardOn(board,3) || clipSample(0,23,34)!=2155872256) { [] return 24; }
    // A smaller selection clips the source horizontally, without altering
    // the pixels just outside the target. Empty source pixels do not erase.
    [selectBox] selectBox(70,80,73,81);
    [bucket] bucket(70,80,65280,100);
    [selectBox] selectBox(71,80,72,81);
    [clipboardOn,board,clipSample] if (!clipboardOn(board,3) || clipSample(0,70,80)!=4278255360 ||
        clipSample(0,71,80)!=4278190335 || clipSample(0,72,80)!=4278255360 ||
        clipSample(0,73,80)!=4278255360) { [] return 25; }
    [clipboardOn,board,clipSample,paintUndo] if (!clipboardOn(board,4) || clipSample(0,71,80) ||
        !paintUndo() || clipSample(0,71,80)!=4278190335) { [] return 26; }
    [] return 0;
}

unverified proc checkExternal(board) uses [msg,msg1,msg2,ns,classOf,clipboardOn,clipSample,clipEncode,clipLocal,layerCount,layerAdd,selection,paintUndo] {
    // A fresh write changes the board's generation and bypasses the local
    // cache. Decode like an external app, retaining premultiplied alpha.
    [msg1,board,ns] var png = msg1(board,"dataForType:",ns("public.png"));
    [msg,board] msg(board,"clearContents");
    [msg2,board,png,ns] if (!msg2(board,"setData:forType:",png,ns("public.png"))) { [] return 31; }
    [clipboardOn,board,clipSample,selection] if (!clipboardOn(board,2) || selection[0] ||
        clipSample(1,598,399)!=2155872256 || clipSample(1,599,400)!=4278190335 ||
        clipSample(1,600,400) || clipSample(1,23,34)) { [] return 32; }
    [clipEncode,clipLocal] var tiff = clipEncode(clipLocal[0],4,2,0);
    [msg,board] msg(board,"clearContents");
    [msg2,board,tiff,ns] if (!tiff || !msg2(board,"setData:forType:",tiff,ns("public.tiff"))) { [] return 33; }
    [clipboardOn,board,clipSample] if (!clipboardOn(board,2) || clipSample(2,598,399)!=2155872256 ||
        clipSample(2,599,400)!=4278190335 || clipSample(2,600,400)) { [] return 34; }
    // A truncated representation is a no-op; never resurrect the stale
    // internal copy after an unrelated change to the pasteboard.
    [msg2,classOf,msg,png] var broken = msg2(classOf("NSData"),"dataWithBytes:length:",msg(png,"bytes"),8);
    [msg,board] msg(board,"clearContents");
    [msg2,board,broken,ns] msg2(board,"setData:forType:",broken,ns("public.png"));
    [clipboardOn,board,layerCount] if (clipboardOn(board,2) || clipboardOn(board,3) || layerCount()!=3) { [] return 35; }
    [msg,board] msg(board,"clearContents");
    [msg2,board,png,ns] msg2(board,"setData:forType:",png,ns("public.png"));
    [layerCount] while (layerCount()<12) {
        [layerAdd] if (!layerAdd()) { [] return 36; }
    }
    [clipboardOn,board,layerCount,paintUndo] if (!clipboardOn(board,2) || layerCount()!=13 || !paintUndo() || layerCount()!=12) { [] return 36; }
    [] return 0;
}

unverified proc main() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,checkCopy,checkPaste,checkExternal,memFree,clipLocal,put,num,setExtent,restoreExtent,checkExtentPaste,checkEllipsePaste] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent] var token = setExtent(2051,1000);
    [token,graphicsInit,paintInit] if (!token || !graphicsInit() || !paintInit()) { [] return 2; }
    [msg,classOf] var board = msg(classOf("NSPasteboard"),"pasteboardWithUniqueName");
    [board] if (!board) { [] return 3; }
    [checkExtentPaste,board] var failed = checkExtentPaste(board);
    [restoreExtent,token] restoreExtent(token);
    [failed] if (!failed) { [checkEllipsePaste,board] failed = checkEllipsePaste(board); }
    [failed] if (!failed) { [checkCopy,board] failed = checkCopy(board); }
    [failed] if (!failed) { [checkPaste,board] failed = checkPaste(board); }
    [failed] if (!failed) { [checkExternal,board] failed = checkExternal(board); }
    [msg,board] msg(board,"releaseGlobally");
    [clipLocal] if (clipLocal[0]) { [memFree,clipLocal] memFree(clipLocal[0]); }
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("clipboard test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("isolated clipboard tests passed\n");
    [] return 0;
}
