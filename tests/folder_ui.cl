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

unverified proc checkFolderUI() uses [checkFolderMenuLimits,checkDeepFolderUI,checkLargeFolderUI,controlInit,paintInit,layerAdd,clickFolderTest,folderCount,folderOf,layerActive,layerSelect,folderRows,folderList,folderRowAt,uiLayerRows,uiLayerOffset,uiLayerHit,folderFolded,folderVisible,paintUndo,paintRedo,folderMask,folderFirst,uiScrollLayers,folderCommand,state,uiLayerJump,createCanvas,dockReset,beginUI,drawUI,finishUI,historyCursor,refreshFolderMenu,folderMenus,msg] {
    [dockReset] dockReset();
    [createCanvas] if (createCanvas(64,48,0)!=1) { [] return 1103; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus] if (msg(folderMenus[5],"isEnabled") || !msg(folderMenus[0],"isEnabled")) { [] return 1101; }
    // Three leaves and two nested groups overflow the four-row dock.
    [layerAdd,clickFolderTest,folderCount,folderOf] if (!layerAdd() || !layerAdd() || !clickFolderTest(340) || folderCount()!=1 || folderOf(2)!=1) { [] return 1111; }
    [layerSelect,clickFolderTest,folderOf] if (!layerSelect(1) || !clickFolderTest(341) || folderOf(1)!=1) { [] return 1112; }
    [folderRows,folderList,folderRowAt] if (folderRows()!=4 || folderRowAt(0)!= -1 || folderRowAt(1)!=2 || folderRowAt(2)!=1 ||
        folderRowAt(3) || folderList[1]!=2) { [] return 1113; }
    [clickFolderTest,folderOf,layerActive] if (!clickFolderTest(340) || folderOf(layerActive())!=2) { [] return 1114; }
    [folderRows,folderList,folderRowAt] if (folderRows()!=5 || folderRowAt(2)!= -2 || folderList[1]!=3) { [] return 1115; }
    [historyCursor] var prior = historyCursor[1];
    [uiLayerRows,uiLayerOffset,uiLayerHit,folderFolded,folderRows,folderList] if (uiLayerRows(580)!=4 || uiLayerOffset(580)!=0 ||
        !uiLayerHit(55,465,580) || !folderFolded(1) || folderRows()!=2 || folderList[1]) { [] return 1116; }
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
    [folderCommand,folderFolded] if (!folderCommand(340) || !folderCommand(352) || !folderFolded(1) || !folderCommand(340) ||
        folderFolded(1) || folderFolded(2)) { [] return 1125; }
    [folderCount] while (folderCount()<12) {
        [folderCommand] if (!folderCommand(340)) { [] return 1126; }
    }
    [folderRows,folderRowAt] if (folderRows()!=15 || folderRowAt(12)!= -12 || folderRowAt(13)!=1) { [] return 1127; }
    [beginUI] if (!beginUI(900,580,2)) { [] return 1128; }
    [drawUI] drawUI(900,580);
    [finishUI] if (!finishUI()) { [] return 1129; }
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus] if (!msg(folderMenus[0],"isEnabled")) { [] return 1130; }
    [clickFolderTest,folderRows,folderList] if (!clickFolderTest(352) || folderRows()!=14 || folderList[1]!=12 ||
        !clickFolderTest(353) || folderRows()!=15) { [] return 1131; }
    [checkLargeFolderUI] var status = checkLargeFolderUI();
    [status] if (!status) { [checkDeepFolderUI] status = checkDeepFolderUI(); }
    [status] if (!status) { [checkFolderMenuLimits] status = checkFolderMenuLimits(); }
    [status] if (status) { [status] return status; }
    [createCanvas] if (createCanvas(1200,800,0)!=1) { [] return 1132; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [refreshFolderMenu] refreshFolderMenu();
    [] return 0;
}

// Start with three leaves, with the middle one under twelve nested groups.
// Add a thirteenth group, then grow the stack around a collapsed subtree.
unverified proc checkLargeFolderUI() uses [clickFolderTest,folderRows,folderRowAt,folderFolded,folderList,folderDisclosure,layerCount,layerSelect,layerAdd,layerActive,uiLayerOffset,uiLayerRows,uiLayerJump,uiLayerY,uiLayerHeight,uiLayerHit,uiScrollLayers,uiLayerThumb,installLayerName,ns,beginUI,drawUI,finishUI,historyCursor,paintUndo,paintRedo,layerCapacity,stackBank,layerCommand,msg1,windowStatus] {
    [clickFolderTest,folderRows,folderRowAt,folderList] if (!clickFolderTest(340) || folderRows()!=16 ||
        folderRowAt(13)!= -13 || folderRowAt(14)!=1 || folderList[1]!=14) { [] return 1141; }
    [folderDisclosure,folderRows,folderList,layerSelect] if (!folderDisclosure(1) || folderRows()!=3 ||
        folderList[1]!=1 || !layerSelect(2)) { [] return 1142; }
    [layerCount] while (layerCount()<100) {
        // Failed growth from the menu must keep the current stack and
        // identify resource pressure in both interface languages.
        [layerCount,layerCapacity] if (layerCount()==layerCapacity()) {
            [historyCursor] var before = historyCursor[1];
            [stackBank] stackBank[8] = 1;
            [layerCommand,layerCount,layerCapacity,historyCursor,before,msg1,windowStatus,ns] if (!layerCommand(layerCount()==24 ? 0 : 1) || layerCount()!=layerCapacity() ||
                historyCursor[1]!=before || !msg1(windowStatus[0],"containsString:",ns("記憶體")) ||
                !msg1(windowStatus[1],"containsString:",ns("memory"))) { [] return 1155; }
        }
        [layerAdd] if (!layerAdd()) { [] return 1143; }
        [layerCount] var count = layerCount();
        [count] if (count==13 || count==32 || count==100) {
            [folderRows,count,folderFolded,folderRowAt,uiLayerOffset] if (folderRows()!=count ||
                !folderFolded(1) || folderRowAt(0)!=count-1 || folderRowAt(count-2)!= -1 ||
                folderRowAt(count-1) || uiLayerOffset(580)) { [] return 1144; }
        }
    }
    [folderRowAt,uiLayerRows,uiLayerThumb] if (folderRowAt(87)!=12 || uiLayerRows(580)!=4 ||
        uiLayerRows(1900)<=24 || uiLayerThumb(94,4,100)!=12) { [] return 1145; }
    [installLayerName,ns] if (!installLayerName(98,ns("雲間鶴影 · 高光 ✨ — 長圖層名稱 — Layer with a long name"))) { [] return 1146; }
    [beginUI] if (!beginUI(900,580,2)) { [] return 1147; }
    [drawUI] drawUI(900,580);
    [finishUI] if (!finishUI()) { [] return 1148; }
    [historyCursor] var cursor = historyCursor[1];
    [uiLayerY] var y = uiLayerY(580)+60;
    [uiLayerHeight] var pitch = uiLayerHeight(580);
    [uiLayerJump,y,pitch,uiLayerOffset,uiScrollLayers] if (!uiLayerJump(y+4*pitch-3,580) ||
        uiLayerOffset(580)!=96 || !uiScrollLayers(1,580) || uiLayerOffset(580)!=95 ||
        !uiScrollLayers(-1,580) || uiLayerOffset(580)!=96) { [] return 1149; }
    // A disclosure click while viewing a distant row must not jump back
    // to the selection. Group 13 and physical layer 13 are distinct.
    [uiLayerHit,y,pitch,uiLayerOffset,folderRows,folderRowAt,layerActive] if (!uiLayerHit(55,y+2*pitch+8,580) ||
        uiLayerOffset(580)!=96 || folderRows()!=113 || folderRowAt(110)!= -13 ||
        folderRowAt(111)!=1 || layerActive()!=99) { [] return 1150; }
    [layerSelect,uiLayerOffset,uiLayerHit,y,pitch,folderFolded,folderRows,folderList,layerActive] if (!layerSelect(1) ||
        uiLayerOffset(580)!=108 || !uiLayerHit(55,y+2*pitch+8,580) || !folderFolded(13) ||
        folderRows()!=112 || folderList[1]!=110 || layerActive()!=1) { [] return 1151; }
    [historyCursor,cursor,paintUndo,paintRedo,folderRows,layerCount] if (historyCursor[1]!=cursor ||
        !paintUndo() || layerCount()!=99 || folderRows()!=111 ||
        !paintRedo() || layerCount()!=100 || folderRows()!=112) { [] return 1152; }
    [layerSelect,uiLayerOffset,uiLayerHit,y,pitch,layerActive] if (!layerSelect(0) ||
        uiLayerOffset(580)!=108 || !uiLayerHit(100,y+3*pitch+8,580) || layerActive()!=0) { [] return 1153; }
    [layerSelect,uiLayerOffset,uiLayerHit,y,pitch,layerActive] if (!layerSelect(12) ||
        uiLayerOffset(580)!=87 || !uiLayerHit(100,y+pitch+8,580) || layerActive()!=11) { [] return 1154; }
    [] return 0;
}

// With both banks at 100, every header and leaf has a matching ordinal.
// Fold a distant ancestor and its hidden descendant, then reveal and
// reselect every layer through the full 200-row projection.
unverified proc checkDeepFolderUI() uses [createCanvas,controlInit,paintInit,layerAdd,clickFolderTest,folderRows,folderList,folderDisclosure,folderRowAt,folderReveal,folderFolded,uiLayerOffset,beginUI,drawUI,finishUI,layerActive,layerSelect,paintUndo,paintRedo] {
    [createCanvas] if (createCanvas(23,19,1)!=1) { [] return 1161; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [] var n = 1;
    [n] while (n<=100) {
        [n,layerAdd] if (n>1 && !layerAdd()) { [] return 1162; }
        [n,clickFolderTest,folderRows,folderList] if (!clickFolderTest(340) || folderRows()!=2*n || folderList[1]!=n) { [] return 1163; }
        [n] n = n+1;
    }
    [folderDisclosure,folderRows,folderList,folderRowAt] if (!folderDisclosure(13) || folderRows()!=25 || folderList[1]!=12 || folderRowAt(13)!=11) { [] return 1164; }
    [folderDisclosure,folderRows,folderList] if (!folderDisclosure(100) || folderRows()!=25 || folderList[1]!=12) { [] return 1165; }
    [folderDisclosure,folderRows,folderList] if (!folderDisclosure(13) || folderRows()!=199 || folderList[1]!=99) { [] return 1166; }
    [folderReveal,folderFolded,folderRows,folderList,uiLayerOffset] if (!folderReveal(100) || folderFolded(100) ||
        folderRows()!=200 || folderList[1]!=100 || uiLayerOffset(580)!=97) { [] return 1167; }
    [beginUI] if (!beginUI(900,580,2)) { [] return 1168; }
    [drawUI] drawUI(900,580);
    [finishUI] if (!finishUI()) { [] return 1169; }
    [paintUndo,folderRows,paintRedo] if (!paintUndo() || folderRows()!=199 || !paintRedo() || folderRows()!=200) { [] return 1170; }
    [] n = 100;
    [n] while (n>0) {
        [n] n = n-1;
        [layerSelect,n] layerSelect(n);
        [layerActive,n,folderRows,folderList,folderRowAt] if (layerActive()!=n || folderRows()!=200 ||
            folderList[1]!=199-n || folderRowAt(199-n)!=n || folderRowAt(n)!= -1-n) { [] return 1171; }
    }
    [] return 0;
}

// The depth limit is per branch, independent of the number of folders.
unverified proc checkFolderMenuLimits() uses [createCanvas,controlInit,paintInit,layerAdd,layerSelect,layerActive,folderCount,folderOf,folderDepth,folderCommand,clickFolderTest,folderMenus,msg,msg1,refreshFolderMenu,uiLayerHit,uiLayerY,layerCommand,folderFolded,adjustAdd,folderRows,folderRowAt] {
    [createCanvas] if (createCanvas(9,11,1)!=1) { [] return 1180; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [] var i = 0;
    [i] while (i<15) {
        [msg,folderMenus,i] var menu = msg(folderMenus[i],"menu");
        [msg1,menu,i] var index = msg1(menu,"indexOfItemWithTag:",340+i);
        [index,msg1,menu,i,folderMenus] if (index<0 || msg1(menu,"itemAtIndex:",index)!=folderMenus[i]) { [] return 1181; }
        [i] i = i+1;
    }
    [layerAdd] if (!layerAdd()) { [] return 1182; }
    [folderCount] while (folderCount()<128) {
        [clickFolderTest] if (!clickFolderTest(340)) { [] return 1183; }
    }
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus,folderCommand,folderDepth,folderOf,folderRows,folderRowAt] if (msg(folderMenus[0],"isEnabled") ||
        folderCommand(340) || folderDepth(folderOf(1))!=128 || folderRows()!=130 || folderRowAt(127)!= -128) { [] return 1184; }
    [layerSelect,clickFolderTest,folderCount,folderDepth,folderOf] if (!layerSelect(0) || !clickFolderTest(340) ||
        folderCount()!=129 || folderDepth(folderOf(0))!=1 || !clickFolderTest(352)) { [] return 1185; }
    [uiLayerHit,uiLayerY,layerActive,folderFolded,clickFolderTest,layerCommand] if (!uiLayerHit(70,uiLayerY(580)+15,580) ||
        layerActive()!=1 || folderFolded(129) || !clickFolderTest(352) || !layerCommand(1) ||
        layerActive()!=2 || folderFolded(129)) { [] return 1186; }
    [adjustAdd,layerAdd,clickFolderTest] if (!adjustAdd(2,0,0,0) || !layerAdd() || !clickFolderTest(340)) { [] return 1187; }
    [refreshFolderMenu] refreshFolderMenu();
    [msg,folderMenus] if (msg(folderMenus[10],"isEnabled")) { [] return 1188; }
    [] return 0;
}
