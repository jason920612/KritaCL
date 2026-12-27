// Check every channel of the retained source, the graded RGBA16 composite
// and its BGRA8 preview independently. The blue and alpha ramps cross
// 8-bit rounding boundaries, so resampling the preview itself will fail.
unverified proc canvasDeepStage(stage,gain) uses [docWidth,docHeight,layerCount,layerSlot,stackInfo,transparentPaper,deepSource,msg,msg1,classOf,layerPointer,deepComposite,load32,paper] {
    [stage] var w = stage==0 ? 4 : stage==2 ? 2 : 3;
    [stage] var h = stage==1 ? 4 : stage==2 ? 2 : 3;
    [docWidth,docHeight,w,h,layerCount,transparentPaper] if (docWidth()!=w || docHeight()!=h ||
        layerCount()!=2 || !transparentPaper()) { [] return 0; }
    [stackInfo,layerSlot,gain] if (stackInfo[1202]!=layerSlot(0)+1 || stackInfo[1203]!=gain ||
        stackInfo[1204]!=100 || stackInfo[1205]!=100) { [] return 0; }
    [msg,deepSource,w,h] if (msg(deepSource[0],"length")!=w*h*8) { [] return 0; }
    [msg,deepSource] var raw = msg(deepSource[0],"bytes");
    [msg,msg1,classOf,w,h] var out = msg(msg1(classOf("NSMutableData"),"dataWithLength:",w*h*8),"mutableBytes");
    [layerPointer] var preview = layerPointer(0);
    [raw,out,preview,deepComposite] if (!raw || !out || !preview || !deepComposite(out,0)) { [] return 0; }
    [] var i = 0;
    [i,w,h] while (i<w*h) {
        [i,w] var x = i%w;
        [i,w] var y = i/w;
        // Original indices 0..11 rotate into rows [8,4,0], [9,5,1], ...
        // Crop to [5,1], [6,2]. At 3x3 the new samples are midpoints.
        // Twice the original index keeps half samples exact until rounding.
        [stage,x,y,i] var k = stage==0 ? 2*i : stage==1 ? 2*(8-4*x+y) :
            stage==2 ? 2*(5-4*x+y) : 10-4*x+y;
        [k] var r = 4660+(k+1)/2;
        [k] var g = 7777+(3*k+1)/2;
        [k] var b = 3002+(5*k+1)/2;
        [k] var a = 60000+(7*k+1)/2;
        [load32,raw,i,r,g,b,a] if (load32(raw,i*8)!=r+65536*g ||
            load32(raw,i*8+4)!=b+65536*a) { [] return 0; }
        [r,gain] r = r*gain/100;
        [g,gain] g = g*gain/100;
        [b,gain] b = b*gain/100;
        [load32,out,i,r,g,b,a] if (load32(out,i*8)!=r+65536*g ||
            load32(out,i*8+4)!=b+65536*a) { [] return 0; }
        [r,g,b,a] var pixel = (a+128)/257*16777216+(r+128)/257*65536+(g+128)/257*256+(b+128)/257;
        [load32,preview,paper,i,pixel] if (load32(preview,i*4)!=pixel ||
            load32(paper[0],i*4)!=pixel) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc checkCanvasDeep(url) uses [vectorReset,createCanvas,layerAdd,msg1,classOf,msg,store32,deepBind,gradeSource,canvasDeepStage,canvasTransform,canvasChange,paintUndo,paintRedo,saveORA,newCanvas,loadORA,layerSelect,layerDelete,stackInfo,layerCount,docWidth,docHeight,paintDirty] {
    [vectorReset] vectorReset();
    [createCanvas,layerAdd] if (createCanvas(4,3,1)!=1 || !layerAdd()) { [] return 301; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",12*8);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 302; }
    [] var i = 0;
    [i] while (i<12) {
        [store32,p,i] store32(p,i*8,4660+i+(7777+3*i)*65536);
        [store32,p,i] store32(p,i*8+4,3002+5*i+(60000+7*i)*65536);
        [i] i = i+1;
    }
    [deepBind,data,gradeSource,canvasDeepStage] if (!deepBind(data,0,100,100,100) ||
        !gradeSource(200,100,100) || !canvasDeepStage(0,200)) { [] return 303; }
    [canvasTransform,canvasDeepStage] if (canvasTransform(3)!=1 || !canvasDeepStage(1,200)) { [] return 304; }
    [canvasChange,canvasDeepStage] if (canvasChange(2,2,0,8191*16384+8191)!=1 ||
        !canvasDeepStage(2,200)) { [] return 305; }
    [canvasChange,canvasDeepStage] if (canvasChange(3,3,2,0)!=1 || !canvasDeepStage(3,200)) { [] return 306; }
    [paintUndo,canvasDeepStage] if (!paintUndo() || !canvasDeepStage(2,200)) { [] return 307; }
    [paintUndo,canvasDeepStage] if (!paintUndo() || !canvasDeepStage(1,200)) { [] return 308; }
    [paintUndo,canvasDeepStage] if (!paintUndo() || !canvasDeepStage(0,200)) { [] return 309; }
    [paintUndo,canvasDeepStage,paintRedo] if (!paintUndo() || !canvasDeepStage(0,100) ||
        !paintRedo() || !canvasDeepStage(0,200)) { [] return 310; }
    [paintRedo,canvasDeepStage] if (!paintRedo() || !canvasDeepStage(1,200) ||
        !paintRedo() || !canvasDeepStage(2,200) || !paintRedo() || !canvasDeepStage(3,200)) { [] return 311; }
    [saveORA,url,newCanvas,loadORA] if (!saveORA(url) || newCanvas(1,2)!=1 || !loadORA(url)) { [] return 312; }
    [canvasDeepStage,paintDirty] if (!canvasDeepStage(3,200) || paintDirty()) { [] return 313; }

    // The original is now absent from the live stack, but the delete
    // record must still restore the exact prior source across canvas undo.
    [layerSelect] layerSelect(0);
    [layerDelete,stackInfo,layerCount] if (!layerDelete() || stackInfo[1202] || layerCount()!=1) { [] return 314; }
    [canvasChange,stackInfo,docWidth,docHeight] if (canvasChange(5,4,0,8193*16384+8193)!=1 ||
        stackInfo[1202] || docWidth()!=5 || docHeight()!=4) { [] return 315; }
    [paintUndo,stackInfo,docWidth,docHeight,layerCount] if (!paintUndo() || stackInfo[1202] ||
        docWidth()!=3 || docHeight()!=3 || layerCount()!=1) { [] return 316; }
    [paintUndo,canvasDeepStage,paintDirty] if (!paintUndo() || !canvasDeepStage(3,200) || paintDirty()) { [] return 317; }
    [paintRedo,stackInfo,docWidth,docHeight] if (!paintRedo() || !paintRedo() || stackInfo[1202] ||
        docWidth()!=5 || docHeight()!=4) { [] return 318; }
    [paintUndo,canvasDeepStage,paintDirty] if (!paintUndo() || !paintUndo() ||
        !canvasDeepStage(3,200) || paintDirty()) { [] return 319; }
    [] return 0;
}
