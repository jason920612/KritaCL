// Reject a real layered import after at least one tile was staged.
// The previous document has different dimensions and a nonempty redo.
unverified proc tileLoadRetry(url) uses [saveKRA,createCanvas,selectBox,bucket,clearSelected,tileCount,tileHistoryCount,paintUndo,paintRedo,tileReleaseViews,tileFailAfter,loadKRA,revision,historyCursor,selection,docWidth,docHeight,load32,paper,tilePixel,layerCount] {
    [saveKRA,url,createCanvas] if (!saveKRA(url) || createCanvas(131,73,1)!=1) { [] return 740; }
    [tileCount,tileHistoryCount,selectBox,bucket] if (tileCount() || tileHistoryCount() ||
        !selectBox(130,72,130,72) || !bucket(130,72,255,100)) { [] return 741; }
    [tileReleaseViews] tileReleaseViews(-1);
    [tileCount,tilePixel,clearSelected,tileHistoryCount] if (tileCount()!=1 || tilePixel(0,38248)!=4278190335 ||
        !clearSelected() || tileCount() || tileHistoryCount()!=1) { [] return 742; }
    [tileFailAfter] tileFailAfter(0);
    [paintUndo,paintRedo,tileHistoryCount,tileCount] if (!paintUndo() || tileHistoryCount() || !paintRedo() ||
        tileCount() || !paintUndo() || tileCount()!=1) { [] return 743; }
    [revision] var id = revision[0];
    [tileFailAfter] tileFailAfter(1);
    [loadKRA,url] if (loadKRA(url)) { [] return 744; }
    [tileReleaseViews] tileReleaseViews(-1);
    [docWidth,docHeight,selection,revision,id,historyCursor,tileCount,tileHistoryCount] if (docWidth()!=131 || docHeight()!=73 ||
        !selection[0] || selection[1]!=130 || selection[2]!=72 || revision[0]!=id ||
        historyCursor[1]!=1 || historyCursor[2]!=1 || tileCount()!=1 || tileHistoryCount()) { [] return 745; }
    [tilePixel,load32,paper,paintRedo,paintUndo] if (tilePixel(0,38248)!=4278190335 ||
        load32(paper[0],38248)!=4278190335 || !paintRedo() || load32(paper[0],38248) || !paintUndo()) { [] return 746; }
    [loadKRA,url,layerCount,docWidth,docHeight,tileCount,tileHistoryCount,historyCursor] if (!loadKRA(url) ||
        layerCount()!=2 || docWidth()!=135 || docHeight()!=83 || tileCount()!=12 || tileHistoryCount() ||
        historyCursor[1] || historyCursor[2]) { [] return 747; }
    [] return 0;
}

unverified proc testTileFailure() uses [createCanvas,bucket,paintLineDown,paintMove,paintUp,paintUndo,paintRedo,layerDuplicate,layerCount,layerActive,selectBox,selection,resetSelection,tileFailAfter,tileReleaseViews,tileCount,tileHistoryCount,tileState,historyCursor,revision,oraSelectionCRC,paper,layerRead,docBytes,msg,msg1,msg2,ns,classOf,tileLoadRetry] {
    [createCanvas,bucket,selectBox] if (createCanvas(135,83,1)!=1 || !bucket(0,0,16711680,100) ||
        !selectBox(2,3,132,80)) { [] return 730; }
    [paintLineDown,paintMove,paintUp,paintUndo] if (!paintLineDown(3,7,4,255,100) || !paintMove(130,79) || !paintUp() || !paintUndo()) { [] return 731; }
    [oraSelectionCRC,paper,docBytes] var crc = oraSelectionCRC(paper[0],docBytes());
    [revision] var id = revision[0];
    [revision] var last = revision[2];
    [tileHistoryCount] var saved = tileHistoryCount();
    [saved,tileCount] if (saved<2 || tileCount()!=6) { [] return 732; }
    [tileReleaseViews] tileReleaseViews(-1);
    [tileFailAfter] tileFailAfter(1);
    [paintLineDown,paintMove,paintUp,tileState] if (!paintLineDown(7,68,5,65280,100) || !paintMove(131,10) || paintUp() || !tileState[9]) { [] return 733; }
    [tileReleaseViews] tileReleaseViews(-1);
    [selection,revision,id,last,historyCursor,oraSelectionCRC,layerRead,docBytes,paper,crc] if (!selection[0] || selection[1]!=2 || selection[4]!=80 ||
        revision[0]!=id || revision[2]!=last || historyCursor[1]!=1 || historyCursor[2]!=1 ||
        oraSelectionCRC(layerRead(0),docBytes())!=crc || oraSelectionCRC(paper[0],docBytes())!=crc) { [] return 734; }
    [tileFailAfter] tileFailAfter(3);
    [layerDuplicate,layerCount,layerActive,tileCount,tileHistoryCount,saved,revision,id,historyCursor] if (layerDuplicate() ||
        layerCount()!=1 || layerActive()!=0 || tileCount()!=6 || tileHistoryCount()!=saved || revision[0]!=id ||
        historyCursor[1]!=1 || historyCursor[2]!=1) { [] return 735; }
    [tileReleaseViews] tileReleaseViews(-1);
    [tileFailAfter] tileFailAfter(0);
    [paintRedo,paintUndo,oraSelectionCRC,paper,docBytes,crc] if (!paintRedo() || oraSelectionCRC(paper[0],docBytes())==crc ||
        !paintUndo() || oraSelectionCRC(paper[0],docBytes())!=crc) { [] return 736; }
    [tileFailAfter] tileFailAfter(-1);
    [resetSelection] resetSelection();
    [layerDuplicate,tileCount,tileHistoryCount,paintRedo] if (!layerDuplicate() || tileCount()!=12 || tileHistoryCount() || paintRedo()) { [] return 737; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var url = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [tileLoadRetry,url] var error = tileLoadRetry(url);
    [msg2,manager,url] msg2(manager,"removeItemAtURL:error:",url,0);
    [error] return error;
}

// The previous test ends with two filled 135 × 83 layers. Rotating the
// canvas exchanges twelve paint tiles with twelve canvas history tiles.
unverified proc testMemoryReport() uses [uiLanguage,msg1,ns,memoryReport,revision,canvasTransform,canvasSavedTiles,tileCount,tileHistoryCount,paintUndo,paintRedo] {
    [canvasTransform,canvasSavedTiles,tileCount,tileHistoryCount] if (!canvasTransform(3) || canvasSavedTiles()!=12 ||
        tileCount()!=12 || tileHistoryCount()) { [] return 750; }
    [revision] var id = revision[0];
    [uiLanguage] var saved = uiLanguage[0];
    [uiLanguage] uiLanguage[0] = 1;
    [ns,memoryReport] var en = ns(memoryReport());
    [uiLanguage] uiLanguage[0] = 0;
    [ns,memoryReport] var zh = ns(memoryReport());
    [uiLanguage,saved] uiLanguage[0] = saved;
    [msg1,en,zh,ns] if (!msg1(en,"containsString:",ns("Active layer   6 / 6 tiles")) ||
        !msg1(en,"containsString:",ns("Undo and redo   12 tiles  ·  192 KiB")) ||
        !msg1(zh,"containsString:",ns("圖塊合計   24 塊  ·  384 KiB")) ||
        !msg1(zh,"containsString:",ns("KritaCL 記憶體用量"))) { [] return 751; }
    [revision,id,paintUndo,paintRedo,canvasSavedTiles] if (revision[0]!=id || !paintUndo() ||
        canvasSavedTiles()!=12 || !paintRedo() || revision[0]!=id) { [] return 752; }
    [] return 0;
}
