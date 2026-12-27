// Exercise the actual editor routes in both the compact and full layouts.
unverified proc rampClickTest(kind,flags,x,y) uses [workspacePointer] {
    [workspacePointer,kind,flags,x,y] return workspacePointer(kind,flags,x,y,900,580,100);
}
unverified proc testRampInput() uses [createCanvas,rampChoose,menuCommand,rampLayout,rampEdit,ramp,rampAt,rampAlpha,rampKey,rampClickTest,rampBox,rampRow,rampStored,rampFinish,rampBegin,rampGuidePoint,rampHistory,selectBox,paintUndo,paintRedo,layerPointer,load32,clearTestRamps,state] {
    [createCanvas,rampChoose] if (createCanvas(131,73,1)!=1 || !rampChoose(0)) { [] return 2901; }
    [state] state[2] = 100;
    [menuCommand,rampLayout,rampEdit] if (!menuCommand(470,900,580) || !rampEdit[0] ||
        !rampLayout(900,580) || rampEdit[4]!=130 || rampEdit[5]!=36) { [] return 2902; }
    [rampBox] var left = rampBox[4];
    [rampRow] var y = rampRow(5)+27;
    [rampClickTest,left,y,ramp,rampAt] if (!rampClickTest(1,0,left+136,y) ||
        !rampClickTest(2,0,left+136,y) || ramp[0]!=3 || ramp[1]!=1 || rampAt[1]!=500) { [] return 2903; }
    [rampKey,ramp,rampAlpha] if (!rampKey(48,0,0) || ramp[1]!=2 ||
        !rampKey(125,131072,0) || rampAlpha[2]!=90) { [] return 2904; }
    [rampClickTest,rampEdit,rampKey,rampAlpha,ramp] if (!rampClickTest(1,0,315,22) || !rampEdit[25] ||
        !rampKey(6,1048576,0) || rampEdit[25] || rampAlpha[2]!=100 || ramp[1]!=2) { [] return 2905; }
    [rampClickTest,left,y,rampKey,rampAt,ramp,menuCommand,rampAlpha] if (!rampClickTest(1,0,left+136,y) ||
        !rampClickTest(6,0,left+100,y) || rampAt[1]>=500 || !rampKey(53,0,0) ||
        rampAt[1]!=500 || ramp[1]!=1 || !menuCommand(13,900,580) || rampAlpha[2]!=90) { [] return 2906; }
    [rampClickTest,rampRow,left,rampAlpha] if (!rampClickTest(1,0,left+88,rampRow(8)) ||
        !rampClickTest(2,0,left+150,rampRow(8)) || rampAlpha[2]!=50) { [] return 2907; }
    [rampRow] y = rampRow(11)+14;
    [rampClickTest,rampStored,rampKey,left,y,ramp,rampEdit] if (!rampClickTest(1,0,left+9,y) || !rampStored(0) ||
        !rampKey(7,0,0) || !ramp[4] || !rampClickTest(1,131072,left+9,y) || !rampEdit[24] ||
        !rampKey(53,0,0) || !rampEdit[0] || !rampClickTest(1,0,left+9,y) || ramp[4]) { [] return 2908; }
    [rampBox] var x = rampBox[0]+50;
    [rampBox] y = rampBox[1]+40;
    [rampClickTest,x,y,rampEdit] if (!rampClickTest(1,0,x,y) || rampEdit[1]!=8 ||
        !rampClickTest(2,0,x+121,y+111) || rampEdit[3]>=rampEdit[5]) { [] return 2909; }
    [] var i = 0;
    [i] while (i<36) { [rampKey] rampKey(7,0,0); [i] i = i+1; }
    [] i = 0;
    [rampHistory] while (rampHistory(0)) { [i] i = i+1; }
    [i,rampFinish,ramp,load32,layerPointer] if (i!=32 || !rampFinish(0) || ramp[0]!=2 || load32(layerPointer(0),0)) { [] return 2910; }
    [selectBox,rampBegin,rampEdit,rampFinish] if (!selectBox(130,72,130,72) || !rampBegin(0) ||
        rampEdit[4]!=129 || rampEdit[5]!=72 || !rampFinish(1)) { [] return 2911; }
    [createCanvas,rampBegin,rampLayout,rampGuidePoint,rampBox] if (createCanvas(1,1,1)!=1 ||
        !rampBegin(0) || !rampLayout(1440,848) || rampGuidePoint(1,1)>=rampBox[1]+rampBox[3]) { [] return 2912; }
    [rampKey,load32,layerPointer,paintUndo,paintRedo] if (!rampKey(36,0,0) || !load32(layerPointer(0),0) ||
        !paintUndo() || load32(layerPointer(0),0) || !paintRedo() || !load32(layerPointer(0),0)) { [] return 2913; }
    [clearTestRamps] clearTestRamps();
    [] return 0;
}
