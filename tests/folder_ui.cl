// Exercise the actual AppKit menu and the same top-down rows used to draw
// the dock. The parent suite supplies a native menu and graphics context.
unverified proc clickFolderTest(tag) uses [msg,msg1,folderMenus,eventAction,refreshFolderMenu] {
    [refreshFolderMenu] refreshFolderMenu();
    [folderMenus,tag] var sender = folderMenus[tag-340];
    [msg,sender] var group = msg(sender,"menu");
    [msg1,group,tag] var index = msg1(group,"indexOfItemWithTag:",tag);
    [group,index,msg,sender] if (!group || index<0 || !msg(sender,"isEnabled")) { [] return 0; }
    [msg1,group,index] msg1(group,"performActionForItemAtIndex:",index);
    [eventAction] return eventAction(900,580);
}

unverified proc checkFolderUI() uses [controlInit,paintInit,layerAdd,clickFolderTest,folderCount,folderOf,layerActive,layerSelect,folderRows,folderList,uiLayerRows,uiLayerOffset,uiLayerHit,folderFolded,folderVisible,paintUndo,paintRedo,folderMask,folderFirst,uiScrollLayers,folderCommand,state,uiLayerJump,createCanvas,dockReset,beginUI,drawUI,finishUI,historyCursor,refreshFolderMenu,folderMenus,msg] {
    [dockReset] dockReset();
    [createCanvas] if (createCanvas(64,48,0)!=1) { [] return 1103; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus] if (msg(folderMenus[5],"isEnabled") || !msg(folderMenus[0],"isEnabled")) { [] return 1101; }
    // Three leaves and two nested groups overflow the four-row dock.
    [layerAdd,clickFolderTest,folderCount,folderOf] if (!layerAdd() || !layerAdd() || !clickFolderTest(340) || folderCount()!=1 || folderOf(2)!=1) { [] return 1111; }
    [layerSelect,clickFolderTest,folderOf] if (!layerSelect(1) || !clickFolderTest(341) || folderOf(1)!=1) { [] return 1112; }
    [folderRows,folderList] if (folderRows()!=4 || folderList[0]!= -1 || folderList[1]!=2 || folderList[2]!=1 ||
        folderList[3] || folderList[25]!=2) { [] return 1113; }
    [clickFolderTest,folderOf,layerActive] if (!clickFolderTest(340) || folderOf(layerActive())!=2) { [] return 1114; }
    [folderRows,folderList] if (folderRows()!=5 || folderList[2]!= -2 || folderList[25]!=3) { [] return 1115; }
    [historyCursor] var prior = historyCursor[1];
    [uiLayerRows,uiLayerOffset,uiLayerHit,folderFolded,folderRows,folderList] if (uiLayerRows(580)!=4 || uiLayerOffset(580)!=0 ||
        !uiLayerHit(55,465,580) || !folderFolded[1] || folderRows()!=2 || folderList[25]) { [] return 1116; }
    [historyCursor,prior] if (historyCursor[1]!=prior) { [] return 1102; }
    [folderVisible,uiLayerHit] if (!uiLayerHit(33,465,580) || folderVisible(1) || !folderVisible(2) || !uiLayerHit(55,465,580)) { [] return 1117; }
    [paintUndo,paintRedo,folderVisible] if (!paintUndo() || !folderVisible(1) || !paintRedo() || folderVisible(1)) { [] return 1118; }
    [clickFolderTest,folderMask,folderFirst] if (!clickFolderTest(350) || folderMask(2)!=folderFirst(2) || !clickFolderTest(351) || folderMask(2)) { [] return 1119; }
    [clickFolderTest,folderFirst] if (!clickFolderTest(348) || folderFirst(2)!=2 || !clickFolderTest(349) || folderFirst(2)!=1) { [] return 1120; }
    [uiScrollLayers,uiLayerOffset] if (!uiScrollLayers(-1,580) || uiLayerOffset(580)!=1) { [] return 1121; }
    [uiLayerHit,layerActive] if (!uiLayerHit(100,537,580) || layerActive()) { [] return 1122; }
    [state,uiLayerJump] if (!uiLayerJump(459,580) || state[16]) { [] return 1123; }
    [layerSelect,clickFolderTest,folderOf,folderCount] if (!layerSelect(1) || !clickFolderTest(344) ||
        folderOf(2)!=1 || folderCount()!=1 || !clickFolderTest(345) || folderCount()) { [] return 1124; }
    [folderCommand,folderFolded] if (!folderCommand(340) || !folderCommand(352) || !folderFolded[1] || !folderCommand(340) ||
        folderFolded[1] || folderFolded[2]) { [] return 1125; }
    [folderCount] while (folderCount()<12) {
        [folderCommand] if (!folderCommand(340)) { [] return 1126; }
    }
    [folderCommand,folderRows,folderList] if (folderCommand(340) || folderRows()!=15 || folderList[12]!= -12 || folderList[13]!=1) { [] return 1127; }
    [beginUI] if (!beginUI(900,580,2)) { [] return 1128; }
    [drawUI] drawUI(900,580);
    [finishUI] if (!finishUI()) { [] return 1129; }
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus] if (msg(folderMenus[0],"isEnabled")) { [] return 1130; }
    [clickFolderTest,folderRows,folderList] if (!clickFolderTest(352) || folderRows()!=14 || folderList[25]!=12 ||
        !clickFolderTest(353) || folderRows()!=15) { [] return 1131; }
    [createCanvas] if (createCanvas(1200,800,0)!=1) { [] return 1132; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [refreshFolderMenu] refreshFolderMenu();
    [] return 0;
}
