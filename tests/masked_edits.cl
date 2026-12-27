// A 7 x 7 selection within a red canvas. The center hole splits three
// rows into two runs. A completely excluded row separates the last run.
unverified proc maskedFixture(rgb) uses [createCanvas,bucket,selectBox,selectCombine,selection,clearSelected,shapeDraw] {
    [createCanvas,bucket,selectBox,selectCombine,selection] if (createCanvas(11,11,1)!=1 ||
        !bucket(0,0,16711680,100) || !selectBox(2,2,8,8) ||
        !selectCombine(4,4,6,6,0,2) || !selectCombine(2,7,8,7,0,2) || selection[5]!=2) { [] return 0; }
    [rgb,clearSelected,shapeDraw] return rgb<0 ? clearSelected() : shapeDraw(8,0,0,10,10,0,rgb,100);
}

unverified proc maskedAt(i,x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,i,rasterOffset,x,y] return load32(layerPointer(i),rasterOffset(x,y));
}

unverified proc maskedFilters() uses [maskedFixture,maskedAt,shapeDraw,filterLayer,paintUndo,paintRedo,createCanvas,selectBox,selectCombine,layerToggleLock] {
    [] var red = 4294901760;
    [] var black = 4278190080;
    [maskedFixture,maskedAt,red,black] if (!maskedFixture(0) || maskedAt(0,3,5)!=black ||
        maskedAt(0,5,5)!=red || maskedAt(0,5,7)!=red || maskedAt(0,5,8)!=black) { [] return 1170; }
    [shapeDraw,maskedAt,red,paintUndo] if (!shapeDraw(9,0,0,10,10,0,255,100) ||
        maskedAt(0,3,5)!=4278190335 || maskedAt(0,5,5)!=red || !paintUndo()) { [] return 1171; }
    // No red from inside or outside the mask can affect uniform black.
    [filterLayer,maskedAt,red,paintUndo] if (filterLayer(5) || filterLayer(6) || !filterLayer(0) ||
        maskedAt(0,7,5)!=4294967295 || maskedAt(0,5,5)!=red || !paintUndo()) { [] return 1172; }
    // Beside the hole, the three missing taps have weight 1+2+1. The
    // center therefore contributes 8/16 rather than 4/16 of its gray.
    [shapeDraw,filterLayer,maskedAt,black,red] if (!shapeDraw(8,3,5,3,5,0,6579300,100) ||
        !filterLayer(5) || maskedAt(0,3,5)!=black+50*65793 || maskedAt(0,2,5)!=black+13*65793 ||
        maskedAt(0,4,5)!=red || maskedAt(0,7,5)!=black || maskedAt(0,5,8)!=black) { [] return 1173; }
    [paintUndo,filterLayer,maskedAt,black,red,paintRedo] if (!paintUndo() || !filterLayer(6) ||
        maskedAt(0,3,5)!=black+150*65793 || maskedAt(0,4,5)!=red ||
        !paintUndo() || !paintRedo() || maskedAt(0,3,5)!=black+150*65793) { [] return 1174; }
    // Reach both ends of a maximum-width rolling row. Even a full kernel
    // of opaque white must not carry into its weight or adjacent channels.
    [createCanvas,selectBox,selectCombine,shapeDraw,filterLayer] if (createCanvas(4096,3,1)!=1 ||
        !selectBox(0,0,4095,2) || !selectCombine(2048,1,2048,1,0,2) ||
        !shapeDraw(8,0,0,4095,2,0,16777215,100) || filterLayer(5) || filterLayer(6)) { [] return 1191; }
    // On transparent pixels a locked blur must preserve the old alpha.
    [maskedFixture,shapeDraw,layerToggleLock,filterLayer,maskedAt,red] if (!maskedFixture(-1) ||
        !shapeDraw(8,3,5,3,5,0,255,100) || !layerToggleLock(0) || filterLayer(5) ||
        !layerToggleLock(0) || !filterLayer(5) || maskedAt(0,3,5)!=128*16777217 ||
        maskedAt(0,4,5)!=red) { [] return 1192; }
    [] return 0;
}

unverified proc maskedTransforms() uses [maskedFixture,maskedAt,moveLayer,rotateLayer,affineLayer,paintUndo] {
    [] var green = 4278255360;
    [] var red = 4294901760;
    [maskedFixture,moveLayer,maskedAt,green,red,paintUndo] if (!maskedFixture(65280) || !moveLayer(1,0) ||
        maskedAt(0,2,5) || maskedAt(0,3,5)!=green || maskedAt(0,4,5)!=red ||
        maskedAt(0,7,5) || maskedAt(0,8,5)!=green || !paintUndo()) { [] return 1175; }
    // Rotating the empty row onto a populated column clears that column
    // but leaves every excluded destination pixel in its original state.
    [rotateLayer,maskedAt,red,paintUndo] if (!rotateLayer(1) || maskedAt(0,3,5) ||
        maskedAt(0,5,7)!=red || maskedAt(0,5,5)!=red || !paintUndo()) { [] return 1176; }
    [affineLayer,maskedAt,green,red,paintUndo] if (!affineLayer(100,100,90,0) ||
        maskedAt(0,3,5) || maskedAt(0,7,5)!=green || maskedAt(0,5,7)!=red ||
        maskedAt(0,5,5)!=red || !paintUndo()) { [] return 1177; }
    // A bilinear sample exactly halfway across either edge of the hole
    // receives half-transparent green, with no red contribution.
    [affineLayer,maskedAt,red] if (!affineLayer(200,100,0,1) ||
        maskedAt(0,2,5)!=128*16777472 || maskedAt(0,8,5)!=128*16777472 ||
        maskedAt(0,4,5)!=red || maskedAt(0,6,5)!=red || maskedAt(0,7,5)) { [] return 1178; }
    [] return 0;
}

unverified proc maskedFloating() uses [maskedAt,layerCount] {
    [layerCount] if (layerCount()!=2) { [] return 0; }
    [] var i = 0;
    [i] while (i<121) {
        [i] var x = i%11;
        [i] var y = i/11;
        [x,y] var inside = x>=2 && x<=8 && y>=2 && y<=8 && y!=7 && (x<4 || x>6 || y<4 || y>6);
        [maskedAt,x,y,inside] if (maskedAt(1,x,y)!=(inside ? 4278255360 : 0)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc maskedCopies(board) uses [maskedFixture,clipInstall,layerPointer,rasterOffset,clipboardOn,maskedAt,clipLocal,load32,maskedFloating,paintUndo,exportRender,clipRender,releaseImage] {
    // The center of a pasted 1 x 1 patch lies entirely inside the hole.
    [maskedFixture,clipInstall,layerPointer,rasterOffset] if (!maskedFixture(65280) ||
        clipInstall(layerPointer(0)+rasterOffset(2,2),1,1,0,0,0)) { [] return 1180; }
    [clipboardOn,board,maskedAt,clipLocal,load32] if (!clipboardOn(board,1) ||
        maskedAt(0,3,5) || maskedAt(0,5,5)!=4294901760 || maskedAt(0,5,7)!=4294901760 ||
        clipLocal[3]!=7 || clipLocal[4]!=7 || load32(clipLocal[0],4*24) ||
        load32(clipLocal[0],4*35) || load32(clipLocal[0],4*48)!=4278255360) { [] return 1181; }
    [clipboardOn,board,maskedFloating,paintUndo] if (!clipboardOn(board,2) || !maskedFloating() || !paintUndo()) { [] return 1182; }
    // Force the PNG decoding path on the same private pasteboard.
    [clipLocal] clipLocal[5] = 0;
    [clipboardOn,board,maskedFloating] if (!clipboardOn(board,2) || !maskedFloating()) { [] return 1183; }
    [maskedFixture] if (!maskedFixture(65280)) { [] return 1184; }
    [exportRender] var image = exportRender(4,100);
    [image] if (!image) { [] return 1185; }
    [clipRender,image] var pasted = clipRender(image,1);
    [releaseImage,image] releaseImage(image);
    [pasted,maskedFloating] return pasted && maskedFloating() ? 0 : 1186;
}

unverified proc maskedWetBrushes() uses [maskedFixture,setBrushStyle,setSmudgeLoad,setWaterWetness,paintDown,paintMove,paintUp,maskedAt,paintUndo] {
    // The only pigment is red and outside the selection. A dry smudge
    // cannot pick it up as the bristles move from the hole into the mask.
    [maskedFixture,setBrushStyle,setSmudgeLoad,paintDown,paintMove,paintUp] if (!maskedFixture(-1) ||
        !setBrushStyle(6) || !setSmudgeLoad(0) || paintDown(5,5,5,255,100,0) ||
        paintMove(8,5) || paintUp()) { [] return 1187; }
    [setSmudgeLoad,paintDown,paintUp,maskedAt,paintUndo] if (!setSmudgeLoad(100) ||
        !paintDown(5,5,5,255,100,0) || !paintUp() || !maskedAt(0,3,5) ||
        maskedAt(0,5,5)!=4294901760 || maskedAt(0,5,7)!=4294901760 || !paintUndo()) { [] return 1188; }
    [setBrushStyle,setWaterWetness,paintDown,paintUp,maskedAt] if (!setBrushStyle(8) ||
        !setWaterWetness(100) || !paintDown(5,5,5,255,100,0) || !paintUp() ||
        maskedAt(0,5,5)!=4294901760 || maskedAt(0,5,7)!=4294901760) { [] return 1189; }
    [maskedAt] var blue = maskedAt(0,3,5);
    [blue] return blue && blue==blue/16777216*16777217 ? 0 : 1190;
}

unverified proc checkMaskedEdits() uses [maskedFilters,maskedTransforms,msg,classOf,maskedCopies,clipLocal,memFree,maskedWetBrushes,setBrushStyle,setSmudgeLoad,setWaterWetness] {
    [maskedFilters] var status = maskedFilters();
    [status] if (!status) { [maskedTransforms] status = maskedTransforms(); }
    [status] if (status) { [status] return status; }
    [msg,classOf] var board = msg(classOf("NSPasteboard"),"pasteboardWithUniqueName");
    [board] if (!board) { [] return 1179; }
    [maskedCopies,board] status = maskedCopies(board);
    [msg,board] msg(board,"releaseGlobally");
    [clipLocal] if (clipLocal[0]) {
        [memFree,clipLocal] memFree(clipLocal[0]);
        [clipLocal] clipLocal[0] = 0;
    }
    [status] if (!status) { [maskedWetBrushes] status = maskedWetBrushes(); }
    [setBrushStyle] setBrushStyle(0);
    [setSmudgeLoad] setSmudgeLoad(0);
    [setWaterWetness] setWaterWetness(65);
    [status] return status;
}
