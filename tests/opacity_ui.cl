// Read a real layer row from the minimum-size dock. The left half of the
// current mask is white, the right half black. The color swatches and the
// image thumbnail must remain distinct even in a 22-point row.
unverified proc testMaskBadgePixels() uses [beginUI,drawUI,finishUI,abiCall,symbol,surface,load32,uiLayerY,uiLayerHeight,dockX] {
    [beginUI] if (!beginUI(900,580,1)) { [] return 0; }
    [drawUI] drawUI(900,580);
    [abiCall,symbol,surface] var pixels = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [uiLayerY,uiLayerHeight] var y = uiLayerY(580)+60+(uiLayerHeight(580)-2)/2;
    [y,dockX] var badge = y*900+dockX(2,900)+190;
    [pixels,load32,badge] var ok = pixels && load32(pixels,4*(badge+1))==4294967295 &&
        load32(pixels,4*(badge+8))==4278190080 && load32(pixels,4*(567*900+354))==4278190080 &&
        load32(pixels,4*(567*900+426))==4294967295;
    [finishUI,ok] return finishUI() && ok;
}

// The app harness supplies a native delegate. When this file is exercised
// in isolation, send the same command directly after checking its item.
unverified proc testMaskMenuAction(id) uses [refreshOpacityMenu,opacityItems,menuTarget,msg,msg1,menuCommand,eventAction] {
    [refreshOpacityMenu] refreshOpacityMenu();
    [opacityItems,id] var entry = opacityItems[id];
    [msg,entry] if (!msg(entry,"isEnabled")) { [] return 0; }
    [menuTarget] if (!menuTarget[0]) { [menuCommand,id] return menuCommand(390+id,900,580); }
    [msg,entry] var group = msg(entry,"menu");
    [msg1,group,entry] var index = msg1(group,"indexOfItem:",entry);
    [index] if (index<0) { [] return 0; }
    [msg1,group,index] msg1(group,"performActionForItemAtIndex:",index);
    [eventAction] return eventAction(900,580);
}

unverified proc checkMaskControls() uses [state,opacityItems,opacityBadge,opacityEditing,opacitySolo,refreshOpacityMenu,msg,menuCommand,testMaskMenuAction,keyEvent,uiLayerHit,uiLayerY,uiLayerHeight,uiPitch,pointerEvent,load32,stackInfo,selectBox,deselect,selectionWeight,testMaskBadgePixels,nudge,boardEvent,shapeDraw,layerPointer,rasterOffset,layerAdd,layerActive,paintUndo,paintRedo] {
    [refreshOpacityMenu] refreshOpacityMenu();
    [msg,opacityItems] if (!msg(opacityItems[0],"isEnabled") || msg(opacityItems[2],"isEnabled") ||
        msg(opacityItems[3],"isEnabled") || msg(opacityItems[7],"isEnabled")) { [] return 1801; }
    [shapeDraw] if (!shapeDraw(8,0,0,63,47,0,15765432,100)) { [] return 1802; }
    [load32,layerPointer,rasterOffset] var originalColor = load32(layerPointer(0),rasterOffset(32,24));
    [state] var ink = state[1];
    [keyEvent,testMaskMenuAction,opacityEditing,opacityBadge,state,ink] if (!keyEvent(3,0,900,580) ||
        !testMaskMenuAction(0) || !opacityEditing() || opacityBadge(0)!=1 || state[3] || state[1]!=ink) { [] return 1803; }
    [refreshOpacityMenu] refreshOpacityMenu();
    [msg,opacityItems] if (msg(opacityItems[0],"isEnabled") || !msg(opacityItems[3],"state") ||
        !msg(opacityItems[7],"isEnabled") || !msg(opacityItems[10],"isEnabled")) { [] return 1804; }
    // A hotkey, rail click, clipboard command or filter must not silently
    // turn the brush back into a raster operation on the original artwork.
    [keyEvent,nudge,boardEvent,menuCommand] if (keyEvent(3,0,900,580) || keyEvent(6,0,900,580) ||
        keyEvent(40,0,900,580) || nudge(1,1) || boardEvent(1) || menuCommand(100,900,580)) { [] return 1805; }
    [pointerEvent,uiPitch] pointerEvent(1,26,62+uiPitch(580)*8+6,900,580);
    [state,opacityEditing] if (state[3] || state[19] || !opacityEditing()) { [] return 1806; }
    [pointerEvent,state] if (!pointerEvent(1,365,567,900,580) || state[1]) { [] return 1807; }
    [state] var x = state[5]+32*state[4]/100+1;
    [state] var y = state[6]+24*state[4]/100+1;
    [pointerEvent,x,y,load32,stackInfo] if (!pointerEvent(1,x,y,900,580) || pointerEvent(2,x,y,900,580)!=1 ||
        load32(stackInfo[2468],24*64+32)%256) { [] return 1808; }
    [pointerEvent,state,x,y,load32,stackInfo] if (!pointerEvent(1,435,567,900,580) || state[1]!=16777215 ||
        !pointerEvent(1,x,y,900,580) || pointerEvent(2,x,y,900,580)!=1 ||
        load32(stackInfo[2468],24*64+32)%256!=255) { [] return 1809; }
    [selectBox,keyEvent,load32,stackInfo] if (!selectBox(0,0,31,47) || !keyEvent(51,0,900,580) ||
        load32(stackInfo[2468],6)%256 || load32(stackInfo[2468],47)%256!=255 ||
        !keyEvent(51,131072,900,580) || load32(stackInfo[2468],6)%256!=255) { [] return 1810; }
    [menuCommand,testMaskBadgePixels] if (!menuCommand(399,900,580) || !testMaskBadgePixels()) { [] return 1811; }
    // In solo view the eyedropper reads the visible grayscale mask
    // instead of sampling the artwork beneath its transparent half.
    [pointerEvent,opacitySolo] if (!pointerEvent(1,282,567,900,580) || !opacitySolo()) { [] return 1824; }
    [refreshOpacityMenu] refreshOpacityMenu();
    [msg,opacityItems,keyEvent,pointerEvent,x,y,state] if (!msg(opacityItems[12],"state") ||
        !keyEvent(34,0,900,580) || !pointerEvent(1,x,y,900,580) || state[1] || state[3]) { [] return 1825; }
    [testMaskMenuAction,opacitySolo] if (!testMaskMenuAction(12) || opacitySolo()) { [] return 1826; }
    [deselect,menuCommand,selectionWeight] if (!deselect() || !menuCommand(396,900,580) ||
        selectionWeight(23,10)!=255 || selectionWeight(32,10)) { [] return 1812; }
    [load32,layerPointer,rasterOffset,originalColor] if (load32(layerPointer(0),rasterOffset(32,24))!=originalColor) { [] return 1813; }
    [pointerEvent,opacityEditing,keyEvent] if (!pointerEvent(1,510,568,900,580) || opacityEditing() ||
        !keyEvent(46,1179648,900,580) || !opacityEditing() || !keyEvent(53,0,900,580) || opacityEditing()) { [] return 1814; }
    [uiLayerY,uiLayerHeight] var row = uiLayerY(580)+60+uiLayerHeight(580)/2;
    [uiLayerHit,row,opacityEditing] if (!uiLayerHit(205,row,580) || !opacityEditing() ||
        !uiLayerHit(90,row,580) || opacityEditing()) { [] return 1815; }
    [menuCommand,opacityEditing,opacityBadge] if (!menuCommand(393,900,580) || !menuCommand(394,900,580) ||
        opacityEditing() || opacityBadge(0)!=2) { [] return 1816; }
    [refreshOpacityMenu] refreshOpacityMenu();
    [msg,opacityItems] if (msg(opacityItems[3],"isEnabled") || msg(opacityItems[7],"isEnabled")) { [] return 1817; }
    [uiLayerHit,row,opacityEditing,opacityBadge] if (!uiLayerHit(205,row,580) || opacityBadge(0)!=1 ||
        opacityEditing() || !uiLayerHit(205,row,580) || !opacityEditing()) { [] return 1818; }
    [uiLayerHit,row] uiLayerHit(58,row,580);
    [refreshOpacityMenu] refreshOpacityMenu();
    [msg,opacityItems] if (msg(opacityItems[7],"isEnabled") || !msg(opacityItems[3],"isEnabled")) { [] return 1819; }
    [uiLayerHit,row] uiLayerHit(58,row,580);
    [menuCommand,opacityBadge,opacityEditing,paintUndo,paintRedo] if (!menuCommand(398,900,580) ||
        opacityBadge(0) || opacityEditing() || !paintUndo() || !opacityBadge(0) || !paintRedo() ||
        opacityBadge(0) || !menuCommand(392,900,580) || !opacityEditing()) { [] return 1820; }
    // Badges target their own logical row, even from a different layer.
    [layerAdd,layerActive,uiLayerHit,row,uiLayerHeight,opacityEditing] if (!layerAdd() || layerActive()!=1 ||
        !uiLayerHit(205,row+uiLayerHeight(580),580) || layerActive() || !opacityEditing()) { [] return 1821; }
    [uiLayerHit,row,opacityEditing,layerActive] if (!uiLayerHit(90,row,580) || opacityEditing() || layerActive()!=1) { [] return 1822; }
    [] return 0;
}

unverified proc testOpacityUI() uses [msg,classOf,installOpacityMenu,opacityItems,docWidth,docHeight,createCanvas,controlInit,paintInit,dockReset,brushStyle,setBrushStyle,setPenPressure,checkMaskControls] {
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [docWidth] var oldW = docWidth();
    [docHeight] var oldH = docHeight();
    [brushStyle] var oldStyle = brushStyle();
    [createCanvas] if (createCanvas(64,48,0)!=1) { [] return 1800; }
    [dockReset] dockReset();
    [setBrushStyle] setBrushStyle(0);
    [setPenPressure] setPenPressure(256);
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [] var local = 0;
    [opacityItems] if (!opacityItems[0]) {
        [msg,classOf] local = msg(classOf("NSMenu"),"new");
        [installOpacityMenu,local] installOpacityMenu(local);
    }
    [checkMaskControls] var status = checkMaskControls();
    [local] if (local) {
        [] var i = 0;
        [i] while (i<13) { [opacityItems,i] opacityItems[i] = 0; [i] i = i+1; }
        [msg,local] msg(local,"release");
    }
    [setBrushStyle,oldStyle] setBrushStyle(oldStyle);
    [createCanvas,oldW,oldH] if (createCanvas(oldW,oldH,0)!=1) { [] return 1823; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [status] return status;
}
