// These checks use the same preset constructors and physical-size
// formatter as the native panels without waiting on modal input.
unverified proc a4DecimalCases() uses [parseResolution,resolutionText,ns,msg1] {
    [parseResolution,ns] if (parseResolution(ns("1"))!=1000 ||
        parseResolution(ns("300.000000000024"))!=300000 ||
        parseResolution(ns("299.9999999999"))!=300000 ||
        parseResolution(ns("72.00349"))!=72003 ||
        parseResolution(ns("72.0035"))!=72004 ||
        parseResolution(ns("1000000.000000"))!=1000000000) { [] return 3201; }
    [parseResolution,ns] if (parseResolution(0) || parseResolution(ns("")) ||
        parseResolution(ns("0.9999")) || parseResolution(ns("-12")) ||
        parseResolution(ns("1000000.0001")) || parseResolution(ns("300.")) ||
        parseResolution(ns("1.2.3")) || parseResolution(ns("300ppi")) ||
        parseResolution(ns("10000000000000000000000")) ||
        parseResolution(ns("300.000002x"))) { [] return 3202; }
    [msg1,ns,resolutionText] if (!msg1(ns(resolutionText(72000)),"isEqualToString:",ns("72")) ||
        !msg1(ns(resolutionText(118110)),"isEqualToString:",ns("118.11")) ||
        !msg1(ns(resolutionText(300001)),"isEqualToString:",ns("300.001"))) { [] return 3203; }
    [] var v = 299000;
    [v] while (v<=300000) {
        [v,parseResolution,ns,resolutionText] if (parseResolution(ns(resolutionText(v)))!=v) { [] return 3204; }
        [v] v = v+1;
    }
    [] return 0;
}

unverified proc a4PresetCase(landscape) uses [changePrintDensity,selectionWeight,createA4,docWidth,docHeight,docTiles,docXRes,docYRes,transparentPaper,ns,msg1,capture,finish,putPrintSize,selectBox,bucket,layerPointer,load32,canvasTransform,paintUndo,paintRedo] {
    [landscape] var w = landscape ? 3508 : 2480;
    [landscape] var h = landscape ? 2480 : 3508;
    [createA4,landscape,w,h,docWidth,docHeight,docTiles,docXRes,docYRes,transparentPaper] if (
        createA4(landscape,landscape)!=1 || docWidth()!=w || docHeight()!=h || docTiles()!=2145 ||
        docXRes()!=300000 || docYRes()!=300000 || transparentPaper()!=landscape) { [] return 3205; }
    [capture] capture();
    [putPrintSize,w,h] putPrintSize(w,h);
    [msg1,finish,ns,landscape] if (!msg1(ns(finish()),"isEqualToString:",ns(
        landscape ? "300 ppi · 297 × 210 mm" : "300 ppi · 210 × 297 mm"))) { [] return 3206; }
    // Color a patch spanning the corner of four tiles. A clockwise turn
    // takes the bottom-right pixel to the left end of the final row.
    [selectBox,bucket,w,h] if (!selectBox(w-65,h-65,w-1,h-1) ||
        !bucket(w-1,h-1,255,100)) { [] return 3207; }
    [layerPointer] var ptr = layerPointer(0);
    [w,h] var last = (w*h-1)*4;
    [changePrintDensity,selectionWeight,w,h,docXRes,docYRes,load32,ptr,last,paintUndo,paintRedo] if (
        changePrintDensity(300000,300000) || changePrintDensity(90000,0) ||
        !changePrintDensity(90000,118110) || docXRes()!=90000 || docYRes()!=118110 ||
        !selectionWeight(w-1,h-1) || load32(ptr,last)!=4278190335 || !paintUndo() ||
        docXRes()!=300000 || docYRes()!=300000 || !paintRedo() || docYRes()!=118110 ||
        !paintUndo() || docXRes()!=300000 || docYRes()!=300000) { [] return 3220; }
    [load32,ptr,last,w,h,canvasTransform,docWidth,docHeight,docXRes,docYRes] if (
        load32(ptr,last)!=4278190335 || !canvasTransform(3) || docWidth()!=h ||
        docHeight()!=w || docXRes()!=300000 || docYRes()!=300000 ||
        load32(ptr,(w-1)*h*4)!=4278190335 || load32(ptr,last)) { [] return 3208; }
    [paintUndo,paintRedo,load32,ptr,last,w,h] if (!paintUndo() ||
        load32(ptr,last)!=4278190335 || !paintRedo() || load32(ptr,(w-1)*h*4)!=4278190335 ||
        !paintUndo() || !paintUndo() || load32(ptr,last)) { [] return 3209; }
    [] return 0;
}

unverified proc a4ResolutionHistory() uses [createPrintCanvas,createCanvas,createA4,setResolution,docXRes,docYRes,docWidth,docHeight,canvasTransform,canvasChange,canvasPlacement,paintUndo,paintRedo,layerAdd,layerFlatten,selectBox,selectionContains] {
    [createPrintCanvas,docXRes,docYRes] if (createPrintCanvas(41,17,1,118110)!=1 ||
        docXRes()!=118110 || docYRes()!=118110) { [] return 3210; }
    [setResolution,docXRes,docYRes] if (!setResolution(300125,144999) ||
        setResolution(240000,999) || setResolution(1000000001,200000) ||
        docXRes()!=300125 || docYRes()!=144999) { [] return 3211; }
    [layerAdd,layerFlatten,docXRes,docYRes,selectBox] if (!layerAdd() || !layerFlatten() ||
        docXRes()!=300125 || docYRes()!=144999 || !selectBox(1,1,32,16)) { [] return 3212; }
    // Rejected dimensions and densities must not replace the document,
    // clear its selection, or discard its history.
    [createPrintCanvas,createA4,docWidth,docHeight,selectionContains,docXRes,docYRes,paintUndo,paintRedo] if (
        createPrintCanvas(10,10,0,999)!=-1 || createA4(2,0)!=-1 ||
        createPrintCanvas(7680,4321,1,300000)!=-1 || docWidth()!=41 || docHeight()!=17 ||
        !selectionContains(32,16) || docXRes()!=300125 || docYRes()!=144999 ||
        !paintUndo() || !paintRedo()) { [] return 3213; }
    [canvasTransform,paintUndo,paintRedo,docXRes,docYRes] if (!canvasTransform(4) ||
        docXRes()!=144999 || docYRes()!=300125 || !paintUndo() || docXRes()!=300125 ||
        docYRes()!=144999 || !paintRedo() || docXRes()!=144999 || docYRes()!=300125) { [] return 3214; }
    [canvasChange,canvasPlacement,canvasTransform,docXRes,docYRes] if (
        !canvasChange(65,41,0,canvasPlacement(17,41,65,41,4)) || !canvasChange(29,29,2,0) ||
        !canvasTransform(5) || !canvasTransform(6) || !canvasTransform(7) ||
        docXRes()!=144999 || docYRes()!=300125) { [] return 3215; }
    [canvasTransform,docXRes,docYRes,paintUndo] if (!canvasTransform(3) ||
        docXRes()!=300125 || docYRes()!=144999 || !paintUndo() ||
        docXRes()!=144999 || docYRes()!=300125) { [] return 3216; }
    [createCanvas,docXRes,docYRes] if (createCanvas(16,9,0)!=1 ||
        docXRes()!=72000 || docYRes()!=72000) { [] return 3217; }
    [] return 0;
}

unverified proc testA4Res() uses [a4DecimalCases,a4PresetCase,a4ResolutionHistory] {
    [a4DecimalCases] var failure = a4DecimalCases();
    [failure] if (!failure) { [a4PresetCase] failure = a4PresetCase(0); }
    [failure] if (!failure) { [a4PresetCase] failure = a4PresetCase(1); }
    [failure] if (!failure) { [a4ResolutionHistory] failure = a4ResolutionHistory(); }
    [failure] return failure;
}
