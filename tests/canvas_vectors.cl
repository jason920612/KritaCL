// Exercise the transform independently of the paint/history transaction.
// The caller supplies a private URL which may be overwritten.
unverified proc checkSheetGeometry() uses [newCanvas,vectorReset,vectorAdd,vectorGet,vectorSelected,vectorState,svgEncode,msg1,canvasVectors,setExtent,vectorSet,vectorScaledPoint] {
    [vectorReset] vectorReset();
    [newCanvas,vectorAdd] if (newCanvas(17,9)!=1 || !vectorAdd(7,0,0,15,8,2,255,70) ||
        !vectorAdd(8,16,8,0,0,0,16711680,100) || !vectorAdd(9,4,3,4,3,0,0,100)) { [] return 221; }
    [svgEncode] var origin = svgEncode(3,0);
    [vectorState] var version = vectorState[2];
    [canvasVectors,msg1,origin,svgEncode,vectorScaledPoint] if (!canvasVectors(9,17,3,0,0) ||
        vectorScaledPoint(-1,5,1,7,80,40)!= -1 || vectorScaledPoint(-3,-1,1,8,80,40)!= -1 ||
        canvasVectors(17,9,3,0,1) || canvasVectors(17,9,0,-1,1) ||
        !msg1(origin,"isEqualToData:",svgEncode(3,0))) { [] return 222; }
    [canvasVectors,vectorGet] if (!canvasVectors(9,17,3,0,1) || vectorGet(0,1)!=8 ||
        vectorGet(0,2) || vectorGet(0,3) || vectorGet(0,4)!=15) { [] return 223; }
    [setExtent] setExtent(9,17);
    [canvasVectors] if (!canvasVectors(17,9,4,0,1)) { [] return 224; }
    [setExtent] setExtent(17,9);
    [msg1,origin,svgEncode,canvasVectors,vectorGet] if (!msg1(origin,"isEqualToData:",svgEncode(3,0)) ||
        !canvasVectors(17,9,5,0,1) || vectorGet(0,1)!=16 || vectorGet(0,2)!=8 ||
        !canvasVectors(17,9,6,0,1) || vectorGet(0,1) || vectorGet(0,2)!=8 ||
        !canvasVectors(17,9,7,0,1) || !msg1(origin,"isEqualToData:",svgEncode(3,0))) { [] return 225; }
    // Unequal scales multiply center positions and exterior edges by 2
    // and 3 respectively. Stroke radius follows the mean scale of 2.5.
    [canvasVectors,vectorGet] if (!canvasVectors(34,27,1,0,1) ||
        vectorGet(0,1)!=1 || vectorGet(0,2)!=1 || vectorGet(0,3)!=31 || vectorGet(0,4)!=25 ||
        vectorGet(0,5)!=5 || vectorGet(1,1)!=33 || vectorGet(1,2)!=26 || vectorGet(1,3) || vectorGet(1,4) ||
        vectorGet(2,1)!=8 || vectorGet(2,2)!=9 || vectorGet(2,3)!=9 || vectorGet(2,4)!=11) { [] return 226; }
    [setExtent] setExtent(34,27);
    [canvasVectors] if (!canvasVectors(17,9,2,0,1)) { [] return 227; }
    [setExtent] setExtent(17,9);
    [msg1,origin,svgEncode,vectorState,version,vectorSelected] if (!msg1(origin,"isEqualToData:",svgEncode(3,0)) ||
        vectorState[2]!=version || vectorState[6]!=3 || vectorSelected()!=2) { [] return 228; }
    // Invalid last object on expansion must leave the first two untouched.
    [vectorSet] if (!vectorSet(7,0,0,1,1,4096,0,100)) { [] return 229; }
    [svgEncode] origin = svgEncode(3,0);
    [canvasVectors,origin,msg1,svgEncode] if (canvasVectors(34,18,2,0,0) || canvasVectors(34,18,2,0,1) ||
        !msg1(origin,"isEqualToData:",svgEncode(3,0))) { [] return 230; }
    [] return 0;
}

unverified proc checkSheetCrop(url) uses [newCanvas,vectorReset,setExtent,vectorAdd,canvasVectors,vectorGet,vectorHit,vectorCount,svgEncode,svgStage,classOf,msg,msg1,msg2,ns,enterVectorEdit,saveORA,loadORA,vectorSelect,vectorMove,vectorUndo,vectorPress,vectorDrag,state,vectorRasterize,load32,layerPointer,rasterOffset] {
    [vectorReset] vectorReset();
    [newCanvas] if (newCanvas(80,48)!=1) { [] return 231; }
    [setExtent] setExtent(128,96);
    [vectorAdd] if (!vectorAdd(8,10,8,80,44,0,16711680,100) ||
        !vectorAdd(7,19,14,110,65,1,255,100) || !vectorAdd(9,17,3,21,7,0,65280,100) ||
        !vectorAdd(8,120,70,124,80,0,0,100)) { [] return 232; }
    [svgEncode] var origin = svgEncode(4,0);
    [canvasVectors] if (!canvasVectors(80,48,0,(8192-20)*16384+8192-15,1)) { [] return 233; }
    [setExtent] setExtent(80,48);
    [vectorGet,vectorHit] if (vectorGet(0,1)!= -10 || vectorGet(1,1)!= -1 || vectorGet(1,3)!=90 ||
        vectorGet(2,2)!= -12 || vectorGet(3,3)!=104 || vectorHit(4,17)!=0 || vectorHit(0,0)!=1 ||
        vectorHit(79,0)!= -1 || vectorHit(-1,0)!= -1) { [] return 234; }
    [svgEncode] var signedData = svgEncode(4,0);
    [msg2,msg,classOf,signedData] var text = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",signedData,4);
    [msg1,text,ns] var good = msg1(text,"containsString:",ns("d='M -0.5 -0.5 L 90.5 50.5'")) &&
        msg1(text,"containsString:",ns("cx='-0.5' cy='-9.5'")) && msg1(text,"containsString:",ns("x='-10' y='-7'"));
    [msg,text] msg(text,"release");
    [good,svgStage,signedData] if (!good || svgStage(signedData)!=5) { [] return 235; }
    [enterVectorEdit] enterVectorEdit();
    [saveORA,url,vectorReset,loadORA,vectorCount,msg1,signedData,svgEncode] if (!saveORA(url) ||
        !vectorReset() || !loadORA(url) || vectorCount()!=4 ||
        !msg1(signedData,"isEqualToData:",svgEncode(4,0))) { [] return 236; }
    [vectorSelect] vectorSelect(0);
    [vectorMove,vectorGet,vectorUndo] if (!vectorMove(2,0) || vectorGet(0,1)!= -8 || vectorGet(0,2)!= -7 ||
        vectorGet(0,3)!=62 || !vectorUndo()) { [] return 237; }
    [state] state[4] = 100;
    [vectorPress,vectorDrag,vectorGet,vectorUndo] if (!vectorPress(60,29) || !vectorDrag(64,31,1) ||
        vectorGet(0,1)!= -10 || vectorGet(0,2)!= -7 || vectorGet(0,3)!=64 || vectorGet(0,4)!=31 ||
        !vectorUndo()) { [] return 238; }
    [state] state[10] = 0;
    [vectorRasterize,load32,layerPointer,rasterOffset] if (!vectorRasterize() ||
        load32(layerPointer(1),rasterOffset(4,17))!=4294901760 || load32(layerPointer(1),rasterOffset(79,0))) { [] return 239; }
    [canvasVectors] if (!canvasVectors(128,96,0,(8192+20)*16384+8192+15,1)) { [] return 240; }
    [setExtent] setExtent(128,96);
    [msg1,origin,svgEncode] if (!msg1(origin,"isEqualToData:",svgEncode(4,0))) { [] return 241; }
    [] return 0;
}

unverified proc checkSheetLimits() uses [newCanvas,vectorReset,vectorAdd,vectorSet,vectorGet,vectorHit,vectorInside,vectorRasterize,svgEncode,svgStage,canvasVectors,enterVectorEdit,vectorWriteStyle,state,layerPointer,load32,vectorStatusText,msg1,ns] {
    [vectorReset] vectorReset();
    [newCanvas] if (newCanvas(65,67)!=1) { [] return 242; }
    [] var i = 0;
    [i] while (i<128) {
        [vectorAdd,vectorSet,i] if (!vectorAdd(7,0,0,1,1,1,0,100) ||
            !vectorSet(i==127 ? 7 : 9,-16384,-16384,16383,16383,4096,16777215,100)) { [] return 243; }
        [i] i = i+1;
    }
    [vectorSet,canvasVectors,svgStage,svgEncode,vectorInside,vectorHit] if (vectorSet(7,-16385,0,0,0,1,0,100) ||
        vectorSet(7,0,0,16384,0,1,0,100) || canvasVectors(65,67,6,0,1) ||
        svgStage(svgEncode(128,0))!=129 || vectorInside(9,40964,40964,40964,40964) ||
        vectorHit(0,0)!=127 || vectorHit(64,66)!=127) { [] return 244; }
    [enterVectorEdit] enterVectorEdit();
    [state] state[1] = 255;
    [state,vectorWriteStyle,vectorGet,vectorStatusText,msg1,ns] if (state[0]!=100 || !vectorWriteStyle() ||
        !msg1(ns(vectorStatusText()),"isEqualToString:",ns("8192 px 線寬")) ||
        vectorGet(127,5)!=4096 || vectorGet(127,6)!=255) { [] return 245; }
    [vectorRasterize,load32,layerPointer] if (!vectorRasterize() || load32(layerPointer(1),0)!=4278190335) { [] return 246; }
    [] return 0;
}

unverified proc checkCanvasVectors(url) uses [checkSheetGeometry,checkSheetCrop,checkSheetLimits,vectorReset,leaveVectorMode,newCanvas] {
    [checkSheetGeometry] var result = checkSheetGeometry();
    [result] if (!result) { [checkSheetCrop,url] result = checkSheetCrop(url); }
    [result] if (!result) { [checkSheetLimits] result = checkSheetLimits(); }
    [vectorReset] vectorReset();
    [leaveVectorMode] leaveVectorMode();
    [newCanvas] newCanvas(1200,800);
    [result] return result;
}
