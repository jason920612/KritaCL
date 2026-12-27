// Shared view state. [0..4] brush radius, RGB, opacity, tool, zoom percent.
// [5..9] canvas rectangle in window points (top left origin), image pointer.
// [10..14] drag (1 stroke, 2 pan, 3 slider, 4 palette, 5 guide), pan anchor x/y,
// previous tool + 1 during Space, canvas-only. [15] closed shape fill.
// [16..18] layer list offset, last active + 1 and last count.
// [19] vector workspace, tool 10 edits objects, drag 6 edits a shape box.
// [20] horizontal mirror of the view. All stored pixels and geometry stay
// in document space. The viewport rectangle always runs left to right.
// [21] signed clockwise view angle. [22..24] size drag anchor and starting
// radius. [25] Shift held when Space was pressed. Drag 7 adjusts diameter,
// drag 8 rotates the view. These gestures never touch the document.
// [26] preset page (0 basic, 1 advanced, 2 effects).
// Drag 10 lays out a Bézier tangent, drag 11 edits an existing path.
// Drag 9 repositions a panel. It never sends pointer samples to paint.
// Event results: 0 idle, 1 refresh, 2 pixels only, 3 PNG, 4 close,
// 5 import, 6 JPEG, 7 ORA, 14 SVG.
buffer state[64];

unverified proc mirroredView() uses [state] { [state] return state[20]; }
unverified proc toggleMirrorView() uses [state,dismissPickers] {
    // A held stroke must never jump across the canvas mid-drag.
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [dismissPickers] dismissPickers();
    [state] state[20] = !state[20];
    [] return 1;
}

// The same reflection converts a document pixel to a displayed column
// and back. Reflect before zoom on output and after inverse zoom on input.
unverified proc viewColumn(col) uses [mirroredView,docWidth] {
    [mirroredView,docWidth,col] return mirroredView() ? docWidth()-1-col : col;
}
unverified proc canvasColumn(x) uses [state,viewColumn] {
    [state,viewColumn,x] return viewColumn((x-state[5])*100/state[4]);
}

// Positive marker plus twice the style, smoothing, seven bits each for radius
// and opacity, then a 24-bit foreground color. Reject stale or corrupt
// values before touching any setting.
unverified proc encodeBrushProfile() uses [brushStyle,smoothing,state] {
    [brushStyle,smoothing] var header = 8+2*(brushStyle()==11 ? 0 : brushStyle())+smoothing();
    [header,state] return ((header*128+state[0])*128+state[2])*16777216+state[1];
}
unverified proc decodeBrushProfile(saved) uses [state,setBrushStyle,smoothing,toggleSmooth] {
    [saved] if (saved<=0) { [] return 0; }
    [saved] var settings = saved/16777216;
    [settings] var header = settings/16384;
    [settings] var opacity = settings%128;
    [settings] var radius = settings/128%128;
    [header,opacity,radius] if (header<8 || header>29 || header==16 || header==17 || opacity>100 || radius<1 || radius>100) { [] return 0; }
    [setBrushStyle,header] setBrushStyle((header-8)/2);
    [state,header] state[26] = header>=24 ? 2 : header>=18;
    [smoothing,header] if (smoothing()!=header%2) { [toggleSmooth] toggleSmooth(); }
    [state,radius] state[0] = radius;
    [state,saved] state[1] = saved%16777216;
    [state,opacity] state[2] = opacity;
    [] return 1;
}

// Taking the available span explicitly lets us evaluate Fit both before
// and after a layout change, without temporarily mutating the dock model.
unverified proc fitSpan(span,h,border) uses [uiClamp,docWidth,docHeight,viewAngle,rotatedFit] {
    [viewAngle] if (viewAngle()) { [rotatedFit,span,h,border] return rotatedFit(span,h,border); }
    [span,docWidth] var zx = (span-24)*100/docWidth();
    [h,border,docHeight] var zy = (h-24-border*82)*100/docHeight();
    [uiClamp,zx,zy] return uiClamp(zx<zy ? zx : zy,1,800);
}
unverified proc fitPercent(w,h,border) uses [fitSpan,dockSpan] {
    [fitSpan,dockSpan,w,h,border] return fitSpan(dockSpan(w,border),h,border);
}
// Round the visible box outward. The pixel conversion still uses nominal
// zoom, so the final clickable point always maps inside the document.
unverified proc setCanvasZoom(percent) uses [state,docWidth,docHeight] {
    [state,percent] state[4] = percent;
    [state,docWidth,percent] state[7] = (docWidth()*percent+99)/100;
    [state,docHeight,percent] state[8] = (docHeight()*percent+99)/100;
    [] return 1;
}
unverified proc controlResize(w,h) uses [bezier,state,fitPercent,paintUp,dismissPickers,setCanvasZoom,dockPivot] {
    [dismissPickers] dismissPickers();
    [paintUp] paintUp();
    [state] state[10] = 0;
    [state] state[17] = 0;
    [bezier] bezier[9] = 0;
    // Always allow a pasteboard margin of at least twelve points.
    [state] var border = 1-state[14];
    [setCanvasZoom,fitPercent,w,h,border] setCanvasZoom(fitPercent(w,h,border));
    [state,dockPivot,w,border] state[5] = (dockPivot(w,border)-state[7])/2;
    [state,h,border] state[6] = (h+30*border-state[8])/2;
    [] return 1;
}

unverified proc controlInit(canvas,w,h) uses [curveReset,state,controlResize,uiBackdrop,turnOrigin,brushStyle] {
    [curveReset] curveReset();
    [uiBackdrop] uiBackdrop[0] = 0;
    [state] state[0] = 6;
    [state] state[1] = 1777707;
    [state] state[2] = 100;
    [state] state[3] = 0;
    [state,canvas] state[9] = canvas;
    [state] state[13] = 0;
    [state] state[14] = 0;
    [state] state[15] = 0;
    [state] state[19] = 0;
    [state] state[20] = 0;
    [state] state[21] = 0;
    [state] state[25] = 0;
    [state,brushStyle] state[26] = brushStyle()>=8 ? 2 : brushStyle()>=5;
    [turnOrigin] turnOrigin[11] = 0;
    [controlResize,w,h] return controlResize(w,h);
}

unverified proc positionCanvas(w,h,x,y) uses [uiClamp,state,rotatedPan,viewAngle,dockLeft,dockRight] {
    [viewAngle] if (viewAngle()) { [rotatedPan,w,h,x,y] return rotatedPan(w,h,x,y); }
    [state] var border = 1-state[14];
    [state] var gripX = state[7]<32 ? state[7] : 32;
    [state] var gripY = state[8]<32 ? state[8] : 32;
    [state,uiClamp,x,w,border,gripX,dockLeft,dockRight] state[5] = uiClamp(x,gripX+dockLeft()*border-state[7],w-gripX-dockRight()*border);
    [state,uiClamp,y,h,border,gripY] state[6] = uiClamp(y,gripY+56*border-state[8],h-gripY-26*border);
    [] return 1;
}

// Preserve the same document point at the center while rearranging
// panels. A centered Fit view instead follows the available space.
unverified proc reframeView(w,h,oldBorder,oldLeft,oldRight) uses [state,paintUp,fitSpan,controlResize,positionCanvas,dockPivot,dockSpan,dismissPickers,turnOrigin] {
    [dismissPickers] dismissPickers();
    [paintUp] paintUp();
    [state] state[10] = 0;
    [state] state[17] = 0;
    [state] var border = 1-state[14];
    [w,oldLeft,oldRight,oldBorder] var span = w-(oldLeft+oldRight)*oldBorder;
    [w,oldLeft,oldRight,oldBorder] var pivot = w+(oldLeft-oldRight)*oldBorder;
    [dockPivot,w,border,pivot] var dx = (dockPivot(w,border)-pivot)/2;
    [border,oldBorder] var dy = (border-oldBorder)*15;
    [dx,dy,dockSpan,w,border,span] if (!dx && !dy && dockSpan(w,border)==span) { [] return 1; }
    [turnOrigin] turnOrigin[11] = 0;
    [state,fitSpan,span,h,oldBorder,pivot] if (state[4]==fitSpan(span,h,oldBorder) &&
        state[5]==(pivot-state[7])/2 && state[6]==(h+30*oldBorder-state[8])/2) {
        [controlResize,w,h] return controlResize(w,h);
    }
    [positionCanvas,w,h,state,dx,dy] return positionCanvas(w,h,state[5]+dx,state[6]+dy);
}
unverified proc dockReframe(w,h,oldLeft,oldRight) uses [state,reframeView] {
    [reframeView,w,h,state,oldLeft,oldRight] return reframeView(w,h,1-state[14],oldLeft,oldRight);
}
unverified proc togglePanels(w,h) uses [state,reframeView,dockLeft,dockRight] {
    [state] state[14] = 1-state[14];
    [reframeView,w,h,state,dockLeft,dockRight] return reframeView(w,h,state[14],dockLeft(),dockRight());
}

unverified proc zoomAround(w,h,requested,cx,cy) uses [bezier,uiClamp,state,positionCanvas,setCanvasZoom,dockPivot] {
    [bezier] bezier[9] = 0;
    // Fit can reach 3–4% on a small screen. A zoom-out must stay below Fit.
    [uiClamp,requested] var zoom = uiClamp(requested,1,800);
    [state] var previous = state[4];
    [zoom,previous] if (zoom==previous) { [] return 0; }
    // Anchor to the requested point, keeping a grab area visible after zoom.
    [state] var border = 1-state[14];
    [w,border,dockPivot] var pivot = dockPivot(w,border);
    [cx,pivot,state] var centerX = cx==pivot/2 && state[5]==(pivot-state[7])/2;
    [cy,h,border,state] var centerY = cy==h/2+15*border && state[6]==(h+30*border-state[8])/2;
    [setCanvasZoom,zoom] setCanvasZoom(zoom);
    [positionCanvas,w,h,state,cx,cy,zoom,previous,border,centerX,centerY,pivot] return positionCanvas(w,h,
        centerX ? (pivot-state[7])/2 : cx-(cx-state[5])*zoom/previous,
        centerY ? (h+30*border-state[8])/2 : cy-(cy-state[6])*zoom/previous);
}

unverified proc controlZoom(w,h,requested) uses [zoomAround,state,dockPivot] {
    [state] var border = 1-state[14];
    [zoomAround,w,h,requested,border,dockPivot] return zoomAround(w,h,requested,dockPivot(w,border)/2,h/2+15*border);
}

// Wheel zoom is relative to the pixel under the cursor. Ignore momentum
// while the brush owns a stroke, or the controls own a slider.
unverified proc scrollZoom(delta,x,y,w,h) uses [objectScroll,state,uiClamp,zoomAround,popupOpen,blendPopup,uiLayerY,uiScrollLayers,dockAt,dockFolded,dockLeft,dockRight] {
    [popupOpen,blendPopup] if (popupOpen() || blendPopup[0]) { [] return 0; }
    [state,delta] if (!delta || state[10]) { [] return 0; }
    [state,x,w,y,uiLayerY,h,dockAt,dockFolded] if (!state[14] && dockAt(x,y,w,h)==2 &&
        !dockFolded(2) && y>=uiLayerY(h)+(state[19] ? 32 : 60)) {
        [state] if (state[19]) { [objectScroll,delta,h] return objectScroll(delta,h); }
        [uiScrollLayers,delta,h] return uiScrollLayers(delta,h);
    }
    [state,x,y,w,h,dockLeft,dockRight] if (!state[14] && (x<dockLeft() || x>=w-dockRight() || y<56 || y>=h-26)) {
        [] return 0;
    }
    [state] var z = state[4];
    [delta,uiClamp] var strength = uiClamp(delta<0 ? -delta : delta,1,25);
    [z,strength] var step = 1+z*strength/100;
    [zoomAround,w,h,z,delta,step,x,y] return zoomAround(w,h,z+(delta>0 ? step : -step),x,y);
}

unverified proc controlAction(action,w,h) uses [curveDrawing,bezier,enginePanel,viewAnglePanel,canvasHistoryAction,state,paintUndo,paintRedo,clearSelected,controlZoom,controlResize,vectorHistoryCommand,vectorPanelChange,colorDialog,toggleMirrorView,opacityEditing,opacityUI,selection,mattePivot,matteList,layerSlot,layerActive,projectedSelectionWarning] {
    [action,curveDrawing,bezier] if ((action==2 || action==3) && curveDrawing() && bezier[0]) {
        [action,vectorHistoryCommand] return action==2 ? vectorHistoryCommand(0) : 1;
    }
    [action,canvasHistoryAction,w,h] if ((action==2 || action==3) && canvasHistoryAction(action,w,h)) { [] return 1; }
    [state,action] if (state[19] && (action==2 || action==3)) {
        [vectorHistoryCommand,action] return vectorHistoryCommand(action==3);
    }
    [action] if (action==1) { [vectorPanelChange] vectorPanelChange(); }
    [action] if (action==2) { [paintUndo] return paintUndo(); }
    [action] if (action==3) { [paintRedo] return paintRedo(); }
    [action,opacityEditing,selection,mattePivot,matteList,layerSlot,layerActive] if (action==4 && !opacityEditing() && selection[0] && mattePivot(matteList(layerSlot(layerActive())))) {
        [projectedSelectionWarning] return projectedSelectionWarning();
    }
    [action] if (action==4) { [opacityEditing,opacityUI,clearSelected] return opacityEditing() ? opacityUI(10) : clearSelected()*2; }
    [action] if (action==5) { [] return 3; }
    [action] if (action==6) { [controlZoom,w,h,state] return controlZoom(w,h,state[4]*4/5); }
    [action] if (action==7) { [controlResize,w,h] return controlResize(w,h); }
    [action] if (action==8) { [controlZoom,w,h,state] return controlZoom(w,h,(state[4]*5+3)/4); }
    [action] if (action==9) { [state] state[10] = 3; }
    [action] if (action==12) { [state] return state[19] ? 14 : 7; }
    [action] if (action==13) { [colorDialog] return colorDialog(); }
    [action] if (action==14) { [toggleMirrorView] return toggleMirrorView(); }
    [action] if (action==17) { [] return 54; }
    [action] if (action==16) { [enginePanel] return enginePanel(); }
    [action] if (action==15) { [viewAnglePanel,w,h] return viewAnglePanel(w,h); }
    [action] if (action==10 || action==11) { [action] return action-5; }
    [] return 1;
}

unverified proc activateTextTool() uses [state,paintUp,leaveVectorMode] {
    [paintUp] paintUp();
    [leaveVectorMode] leaveVectorMode();
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] state[3] = 11;
    [] return 1;
}

unverified proc controlPress(x,y,w,h) uses [curveSample,curvePress,curveGrip,curveEditPress,curveItem,bezier,state,finishStroke,uiHit,controlAction,load32,rasterOffset,paintDown,beginTool,vectorPress,vectorComposite,framePixels,vectorWriteStyle,textPanel,viewContains,viewSample,opacityToolAllowed,opacitySolo,opacityPixels] {
    // Finalize a stroke on a fresh press even if the previous release was lost.
    [finishStroke] if (!finishStroke()) { [] return 1; }
    [state] state[10] = 0;
    [bezier] bezier[9] = 0;
    [uiHit,x,y,w,h,state] var hit = state[14] ? 0 : uiHit(x,y,w,h);
    [hit] if (hit) { [controlAction,hit,w,h] return controlAction(hit,w,h); }
    [opacityToolAllowed,state] if (!opacityToolAllowed(state[3])) { [] return 0; }
    [state] if (state[3]==3) {
        [state] state[10] = 2;
        [state,x] state[11] = x-state[5];
        [state,y] state[12] = y-state[6];
        [] return 0;
    }
    [viewSample,x,y] var col = viewSample(x,y,0);
    [viewSample,x,y] var row = viewSample(x,y,1);
    [viewContains,x,y] if (!viewContains(x,y)) {
        [curveItem] var item = curveItem();
        [state,item] if (state[3]==10 && item>=0) {
            [curveSample,x,y] col = curveSample(x,y,0);
            [curveSample,x,y] row = curveSample(x,y,1);
            [curveGrip,item,col,row] var grip = curveGrip(item,col,row);
            [grip] if (grip) { [curveEditPress,item,grip,col,row] return curveEditPress(item,grip,col,row); }
        }
        [] return 0;
    }
    [state] if (state[3]==12) { [curvePress,col,row] return curvePress(col,row); }
    [state] if (state[3]==11) {
        // A modal text insertion owns only this press, never a paint drag.
        [textPanel,col,row,state] return textPanel(col,row,state[1],state[2])==1;
    }
    [state] if (state[3]==10) { [vectorPress,col,row] return vectorPress(col,row); }
    [state] if (state[3]>=4) { [beginTool,col,row] return beginTool(col,row); }
    [state] if (state[3]==2) {
        [opacitySolo,opacityPixels,vectorComposite,framePixels] var pixels = opacitySolo() ?
            opacityPixels() : vectorComposite(framePixels());
        [pixels] if (!pixels) { [] return 0; }
        // The frame stores premultiplied channels. A clear pixel has no
        // color to pick, so keep the foreground and the eyedropper active.
        [load32,pixels,rasterOffset,col,row] var sample = load32(pixels,rasterOffset(col,row));
        [sample] var alpha = sample/16777216;
        [alpha] if (!alpha) { [] return 0; }
        [state,sample,alpha] state[1] = ((sample/65536%256*255+alpha/2)/alpha)*65536+
            ((sample/256%256*255+alpha/2)/alpha)*256+(sample%256*255+alpha/2)/alpha;
        [state] state[3] = state[19] ? 10 : 0;
        [vectorWriteStyle] vectorWriteStyle();
        [] return 1;
    }
    [state] state[10] = 1;
    [paintDown,col,row,state] return 2*paintDown(col,row,state[0],state[1],state[2],state[3]==1);
}

// Track only the endpoints of a picker drag. Intermediate wheel samples
// would otherwise evict every previously selected color in one gesture.
unverified proc pointerEvent(kind,x,y,w,h) uses [state,uiPicker,pointerInput,rememberColor] {
    [state] var previous = state[1];
    [state,uiPicker] var picking = state[10]==3 && (uiPicker[4]==3 || uiPicker[4]==4);
    [pointerInput,kind,x,y,w,h] var result = pointerInput(kind,x,y,w,h);
    [state,uiPicker] var active = state[10]==3 && (uiPicker[4]==3 || uiPicker[4]==4);
    [picking,active,previous,state] if (!picking && (active || previous!=state[1])) {
        [rememberColor,previous] rememberColor(previous);
    }
    [active,picking,previous,state] if (!active && (picking || previous!=state[1])) {
        [rememberColor,state] rememberColor(state[1]);
    }
    [result] return result;
}

unverified proc pointerInput(kind,x,y,w,h) uses [curveSample,curveEditDrag,curveDrawDrag,controlPress,state,paintMove,paintUp,uiDrag,uiDrop,uiClamp,positionCanvas,popupOpen,popupEvent,moveTool,vectorDrag,vectorPanelChange,viewSample,dockLeft,dockRight,opacityEditing] {
    [kind,popupOpen] if (kind==3 || popupOpen()) {
        [popupEvent,kind,x,y,w,h] var result = popupEvent(kind,x,y,w,h);
        [popupOpen] if (!popupOpen()) { [vectorPanelChange] vectorPanelChange(); }
        [result] return result;
    }
    [kind] if (kind==1) { [controlPress,x,y,w,h] return controlPress(x,y,w,h); }
    [kind] if (kind!=2 && kind!=6) { [] return 0; }
    [state] var drag = state[10];
    [kind] if (kind==2) { [state] state[10] = 0; }
    [drag] if (drag==3) {
        [uiDrag,x,y,w,h] uiDrag(x,y,w,h);
        [kind] if (kind==2) { [uiDrop] uiDrop(); [vectorPanelChange] vectorPanelChange(); }
        [] return 1;
    }
    [drag] if (drag==2) {
        [positionCanvas,w,h,state,x,y] return positionCanvas(w,h,x-state[11],y-state[12]);
    }
    [drag] if (drag!=1 && drag!=5 && drag!=6 && drag!=10 && drag!=11) { [] return 0; }
    // Capture remains with the brush through mouse-up. Crossing the toolbar
    // must not activate its controls, nor paint underneath a hidden panel.
    [state] var border = 1-state[14];
    [uiClamp,x,w,border,dockLeft,dockRight] var px = uiClamp(x,dockLeft()*border,w-1-dockRight()*border);
    [uiClamp,y,h,border] var py = uiClamp(y,56*border,h-1-26*border);
    [viewSample,curveSample,drag,px,py] var col = drag>=10 ? curveSample(px,py,0) : viewSample(px,py,0);
    [viewSample,curveSample,drag,px,py] var row = drag>=10 ? curveSample(px,py,1) : viewSample(px,py,1);
    [drag] if (drag==10) { [curveDrawDrag,col,row,kind] return curveDrawDrag(col,row,kind==2); }
    [drag] if (drag==11) { [curveEditDrag,col,row,kind] return curveEditDrag(col,row,kind==2); }
    [drag] if (drag==5) { [moveTool,col,row,kind] return moveTool(col,row,kind==2); }
    [drag] if (drag==6) { [vectorDrag,col,row,kind] return vectorDrag(col,row,kind==2); }
    [paintMove,col,row] var changed = paintMove(col,row);
    // Refresh a mask's row thumbnail once when the stroke commits.
    [kind,paintUp] if (kind==2 && paintUp()) { [opacityEditing] return opacityEditing() ? 1 : 2; }
    [changed] return 2*changed;
}

unverified proc keyReleased(keyCode) uses [state] {
    [keyCode,state] if (keyCode!=49 || !state[13]) { [] return 0; }
    [state] if (state[3]==3) { [state] state[3] = state[13]-1; }
    [state] state[25] = 0;
    [state] state[13] = 0;
    [] return 1;
}

unverified proc keyEvent(keyCode,modifierFlags,w,h) uses [keyDispatch,vectorPanelChange,state,rememberColor] {
    [state] var previous = state[1];
    [keyDispatch,keyCode,modifierFlags,w,h] var changed = keyDispatch(keyCode,modifierFlags,w,h);
    [previous,state] if (previous!=state[1]) {
        [rememberColor,previous] rememberColor(previous);
        [rememberColor,state] rememberColor(state[1]);
    }
    [changed,modifierFlags,keyCode] if (changed==1 && !(modifierFlags/1048576%2) &&
        (keyCode==11 || keyCode==14 || keyCode==3 || keyCode==5 || keyCode==15 || keyCode==0 || keyCode==13 ||
        keyCode==16 || keyCode==2 || keyCode==7 || keyCode==30 || keyCode==33)) {
        [vectorPanelChange] vectorPanelChange();
    }
    [changed] return changed;
}

unverified proc cycleBlend(delta) uses [state,dismissPickers,layerSetMode,layerMode,layerActive] {
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [dismissPickers] dismissPickers();
    [layerSetMode,layerMode,layerActive,delta] return layerSetMode((layerMode(layerActive())+(delta<0 ? 11 : 1))%12);
}

unverified proc keyDispatch(keyCode,modifierFlags,w,h) uses [curveAction,curveStopDrag,curveDrawing,curveFinish,curveNode,curveActive,bezier,cancelTurn,cancelSizeGesture,cancelSelectionGesture,turnView,state,controlAction,controlZoom,uiClamp,paintUp,uiSwapColors,uiBackdrop,togglePanels,toggleSmooth,popupOpen,blendPopup,dismissPickers,selectBox,selection,deselect,clearSelected,vectorToggleMode,enterVectorEdit,vectorSelected,vectorSelect,vectorDelete,vectorReadStyle,vectorEditing,activateTextTool,colorDialog,docWidth,docHeight,marquee,cycleBlend,selectOpaque,selectInvert,opacityUI,opacityEditing,mattePivot,matteList,layerSlot,layerActive,projectedSelectionWarning] {
    [modifierFlags] var command = modifierFlags/1048576%2;
    [modifierFlags] var shift = modifierFlags/131072%2;
    [modifierFlags] var option = modifierFlags/524288%2;
    [keyCode] var k = keyCode;
    [bezier] bezier[9] = 0;
    [k,cancelTurn,cancelSizeGesture,cancelSelectionGesture] if (k==53 && (cancelTurn() || cancelSizeGesture() || cancelSelectionGesture())) { [] return 1; }
    [state,command] if ((state[10]==7 || state[10]==8) && !command) { [] return 0; }
    [modifierFlags,k] if (!(modifierFlags/131072%16) && (k==21 || k==22 || k==23 || k==86 || k==87 || k==88)) {
        [turnView,k,w,h] return turnView(k==21 || k==86 ? -15 : k==22 || k==88 ? 15 : 0,w,h);
    }
    [popupOpen,blendPopup] if (popupOpen() || blendPopup[0]) {
        [dismissPickers] dismissPickers();
        [k] if (k==53) { [] return 1; }
    }
    [command,k] if (command && (k==12 || k==13)) { [] return 4; }
    [command,k] if (command && k==1) { [shift,option,state] return option ? 3 : shift ? 6 : state[19] ? 14 : 7; }
    [command,k] if (command && k==31) { [option,shift] return option ? 17 : shift ? 8 : 16; }
    [k,state] if (k==53 && (state[10]==5 || state[10]==6)) { [state] state[10] = 0; [] return 1; }
    [command,shift,option,k] if (command && shift && !option && k==46) { [opacityUI] return opacityUI(3); }
    [command,opacityEditing] if (!command && opacityEditing()) {
        [k] if (k==53) { [opacityUI] return opacityUI(3); }
        [k] if (k==51 || k==117) { [opacityUI,shift] return opacityUI(10+shift); }
        // Keep the mask target until an explicit exit. Non-brush raster
        // tools and vector editing must never write through to the layer.
        [k] if (k==3 || k==5 || k==6 || k==16 || k==31 || k==32 || k==37 || k==40 || k==46) { [] return 0; }
    }
    [k,command,state,curveStopDrag] if (!command && k==53 && (state[10]==10 || state[10]==11) && curveStopDrag()) { [] return 1; }
    [k,state] if (k==53 && state[14]) { [togglePanels,w,h] return togglePanels(w,h); }
    [command,k] if (!command && k==38) { [curveAction] return curveAction(0); }
    [command,curveDrawing,k] if (!command && curveDrawing() && (k==36 || k==76 || k==53 || k==46)) {
        [curveFinish] return curveFinish();
    }
    [command,k,curveActive] if (!command && curveActive() && (k==51 || k==117)) {
        [curveDrawing,bezier] if (curveDrawing() && bezier[0]) { [curveAction] return curveAction(0); }
        [shift,curveNode] if (!shift && curveNode()>=0) { [curveAction] curveAction(7); [] return 1; }
    }
    [command,k] if (!command && k==40) { [vectorToggleMode] return vectorToggleMode(); }
    [command,k] if (!command && k==46) { [enterVectorEdit] return enterVectorEdit(); }
    [state] if (state[19]) {
        // A vector edit has a single object selection. Do not apply a hidden
        // raster selection while working on this sheet.
        [command,k] if (command && k==0) { [] return 0; }
        [command,k,vectorSelected] if ((command && k==2) || (k==53 && vectorSelected()>=0)) {
            [state] state[10] = 0;
            [vectorSelect] vectorSelect(-1);
            [] return 1;
        }
        [command,k] if (!command && (k==51 || k==117)) {
            [state] state[10] = 0;
            [vectorDelete] vectorDelete();
            [vectorEditing] if (vectorEditing()) { [vectorReadStyle] vectorReadStyle(); }
            [] return 1;
        }
    }
    [command,shift,k] if (command && shift && (k==0 || k==34)) {
        [state] if (state[19]) { [] return 0; }
        [paintUp] paintUp();
        [state] state[10] = 0;
        [k] if (k==0) { [selectOpaque,marquee] selectOpaque(marquee[1]); }
        else { [selectInvert] selectInvert(); }
        [] return 1;
    }
    [command,k,selection,state] if ((command && k==2) || (k==53 && selection[0] && !state[19])) {
        [state] state[10] = 0;
        [deselect] deselect();
        [] return 1;
    }
    [command,k] if (command && k==0) {
        [state] state[10] = 0;
        [selectBox,docWidth,docHeight] selectBox(0,0,docWidth()-1,docHeight()-1);
        [] return 1;
    }
    [command,k] if (command && k==6) {
        [state] state[10] = 0;
        [controlAction,shift,w,h] return controlAction(shift ? 3 : 2,w,h);
    }
    [k] if (k==24 || k==69 || k==27 || k==78 || k==29 || k==82 || k==18) {
        [paintUp] paintUp();
        [state] state[10] = 0;
        [k] if (k==18) { [controlZoom,w,h] return controlZoom(w,h,100); }
        [controlAction,k,w,h] return controlAction(k==29 || k==82 ? 7 : k==24 || k==69 ? 8 : 6,w,h);
    }
    [command] if (command) { [] return 0; }
    [k,shift,option] if (shift && !option && (k==30 || k==33)) { [cycleBlend,k] return cycleBlend(k==30 ? 1 : -1); }
    [k] if (k==8) { [colorDialog] return colorDialog(); }
    [k] if (k==6) { [activateTextTool] return activateTextTool(); }
    [k] if (k==51 || k==117) {
        [state] state[10] = 0;
        [selection,mattePivot,matteList,layerSlot,layerActive] if (selection[0] && mattePivot(matteList(layerSlot(layerActive())))) { [projectedSelectionWarning] return projectedSelectionWarning(); }
        [clearSelected] clearSelected();
        [] return 1;
    }
    [k] if (k==3 || k==5 || k==15 || k==0 || k==13) {
        [state] state[13] = 0;
        [k] if (k==15 || k==0 || k==13) { [marquee,shift,k] marquee[0] = k==15 ? shift : k==0 ? 2 : 3+shift; }
        [state,k] state[3] = k==3 ? 4 : k==5 ? 5 : 6;
        [] return 1;
    }
    [k] if (k==37 || k==32 || k==31) {
        [state] state[13] = 0;
        [state,k] state[3] = k==37 ? 7 : k==32 ? 8 : 9;
        [] return 1;
    }
    [k] if (k==16) { [state] state[15] = !state[15]; [] return 1; }
    [k] if (k==48) { [togglePanels,w,h] return togglePanels(w,h); }
    [k] if (k==9) { [toggleSmooth] toggleSmooth(); [] return 1; }
    [k] if (k==7) { [uiSwapColors] return uiSwapColors(); }
    [k] if (k==2) {
        [state] state[1] = 0;
        [uiBackdrop] uiBackdrop[0] = 0;
        [] return 1;
    }
    [k] if (k==49) {
        [state] if (state[13] || state[10]) { [] return 0; }
        [state,shift] state[25] = shift;
        [state] state[13] = state[3]+1;
        [state] state[3] = 3;
        [] return 1;
    }
    [k] if (k==11 || k==14 || k==34 || k==4) {
        [state] state[13] = 0;
        [state,k] state[3] = k==11 ? 0 : k==14 ? (state[3]==1 ? 0 : 1) : k==34 ? 2 : 3;
        [] return 1;
    }
    [k] if (k==30 || k==33) {
        [state] var step = 1+state[0]/8;
        [state,uiClamp,k,step] state[0] = uiClamp(state[0]+(k==30 ? step : -step),1,100);
        [] return 1;
    }
    [] return 0;
}
