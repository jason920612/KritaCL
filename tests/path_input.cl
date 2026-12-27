// Exercise the same shortcuts, menu tags and pointer capture used by the
// window. A centered 160 x 120 image at 200% keeps all hit targets distinct.
unverified proc pathInputFixture(w,h,left) uses [dockReset,dockMove,createCanvas,paintInit,controlInit,afterOpen,controlZoom,state] {
    [dockReset] dockReset();
    [left,dockMove] if (left && !dockMove(1,1,-1)) { [] return 0; }
    [createCanvas] if (createCanvas(160,120,1)!=1) { [] return 0; }
    [controlInit,paintInit,w,h] controlInit(paintInit(),w,h);
    [afterOpen,w,h] afterOpen(9,w,h);
    [controlZoom,w,h] controlZoom(w,h,200);
    [state] return state[4]==200 && !state[10];
}
unverified proc pathInputPointer(kind,mods,x,y,w,h) uses [workspacePointer,state] {
    [workspacePointer,kind,mods,state,x,y,w,h] return workspacePointer(kind,mods,state[5]+x*2,state[6]+y*2,w,h,256);
}
unverified proc pathInputDrag(x,y,u,v,mods,w,h) uses [pathInputPointer] {
    [pathInputPointer,x,y,u,v,mods,w,h] return pathInputPointer(1,mods,x,y,w,h) &&
        pathInputPointer(6,mods,u,v,w,h) && pathInputPointer(2,mods,u,v,w,h);
}
unverified proc pathInputClick(x,y,w,h) uses [workspacePointer] {
    [workspacePointer,x,y,w,h] var down = workspacePointer(1,0,x,y,w,h,256);
    [workspacePointer,x,y,w,h] workspacePointer(2,0,x,y,w,h,256);
    [down] return down;
}

// The first anchor is a guide. Preview pixels exist only in the overlay,
// and canceling a captured drag consumes the subsequent mouse-up.
unverified proc pathInputDraft() uses [pathInputFixture,keyEvent,curveDrawing,pathInputDrag,curveSize,curvePending,curveHover,curveNode,projectDirty,historyCursor,vectorCount,vectorComposite,load32,paper,pathInputPointer,state,vectorState,pathWork,pathPoint,vectorEditing,vectorSelected] {
    [pathInputFixture,keyEvent,curveDrawing] if (!pathInputFixture(900,580,0) ||
        !keyEvent(38,0,900,580) || !curveDrawing() || keyEvent(1,1048576,900,580)!=14) { [] return 2801; }
    [pathInputDrag,curveSize,curveNode,vectorCount,projectDirty] if (!pathInputDrag(20,30,30,20,0,900,580) ||
        curveSize()!=1 || curveNode()!= -1 || vectorCount() || projectDirty()) { [] return 2802; }
    [curveHover,curvePending,vectorComposite,paper,load32,projectDirty] if (!curveHover(80,24) || !curvePending() ||
        !load32(vectorComposite(paper[0]),4*(30*160+20)) || load32(paper[0],4*(30*160+20)) ||
        projectDirty() || !curveHover(-1,0) || curvePending()) { [] return 2803; }
    [pathInputPointer,state,pathWork,pathPoint,curvePending] if (!pathInputPointer(1,0,80,24,900,580) ||
        state[10]!=10 || !pathInputPointer(6,0,90,34,900,580) || !curvePending() ||
        pathWork[0]!=2 || pathWork[5]!=pathPoint(70,14) || pathWork[6]!=pathPoint(90,34)) { [] return 2804; }
    [keyEvent,pathInputPointer,curveSize,curvePending,vectorState,vectorCount,historyCursor] if (
        !keyEvent(53,0,900,580) || pathInputPointer(2,0,90,34,900,580) || curveSize()!=1 ||
        curvePending() || vectorCount() || vectorState[6] || historyCursor[1]) { [] return 2805; }
    [keyEvent,curveSize,pathInputDrag,vectorEditing,vectorSelected,projectDirty] if (!keyEvent(6,1048576,900,580) ||
        curveSize() || !pathInputDrag(40,40,40,40,0,900,580) || !keyEvent(51,0,900,580) ||
        curveSize() || !pathInputDrag(30,10,30,10,0,900,580) || !keyEvent(53,0,900,580) ||
        !vectorEditing() || vectorSelected()!= -1 || projectDirty()) { [] return 2806; }
    [] return 0;
}

unverified proc pathInputBuild() uses [pathInputFixture,menuCommand,keyEvent,curveItem,curveNode,curvePending,curveDrawing,pathInputDrag,pathGet,pathPoint,pathCount,vectorGet,vectorEditing,vectorState,vectorCount,vectorSelected,historyCursor,curveHover,pathWork,vectorComposite,paper,load32] {
    [pathInputFixture,menuCommand,pathInputDrag,pathGet,pathPoint,pathCount,vectorGet,vectorState] if (
        !pathInputFixture(900,580,0) || !menuCommand(450,900,580) ||
        !pathInputDrag(20,30,30,20,0,900,580) || !pathInputDrag(80,24,90,34,0,900,580) ||
        pathCount(0)!=2 || vectorGet(0,0)!=20 || vectorState[6]!=1 ||
        pathGet(0,0,1)!=pathPoint(10,40) || pathGet(0,0,2)!=pathPoint(30,20) ||
        pathGet(0,1,1)!=pathPoint(70,14) || pathGet(0,1,2)!=pathPoint(90,34)) { [] return 2807; }
    [curveHover,curvePending,pathWork,pathCount,vectorComposite,paper,load32] if (!curveHover(128,92) ||
        !curvePending() || pathWork[0]!=3 || pathCount(0)!=2 ||
        !load32(vectorComposite(paper[0]),4*(92*160+128))) { [] return 2808; }
    [pathInputDrag,keyEvent,curveItem,curveNode,pathCount,vectorState] if (!pathInputDrag(128,92,128,92,0,900,580) ||
        vectorState[6]!=2 || curveItem()!=0 || curveNode()!=2 || !keyEvent(6,1048576,900,580) ||
        pathCount(0)!=2 || curveNode()!=1 || !keyEvent(6,1179648,900,580) ||
        pathCount(0)!=3 || curveNode()!=2) { [] return 2809; }
    // Y requests a fill. Closing on the first point must not duplicate it.
    [keyEvent,pathInputDrag,vectorEditing,curveItem,vectorGet,pathCount,vectorState] if (!keyEvent(16,0,900,580) ||
        !pathInputDrag(21,31,21,31,0,900,580) || !vectorEditing() || curveItem()!=0 ||
        vectorGet(0,0)!=21 || vectorGet(0,5) || pathCount(0)!=3 || vectorState[6]!=3) { [] return 2810; }
    [menuCommand,curveNode,pathCount,pathGet,pathPoint] if (!menuCommand(459,900,580) || curveNode() ||
        !menuCommand(458,900,580) || curveNode()!=2 || !menuCommand(454,900,580) ||
        pathCount(0)!=4 || curveNode()!=3 || pathGet(0,0,1)!=pathPoint(15,35) ||
        pathGet(0,2,2)!=pathPoint(128,92)) { [] return 2811; }
    [keyEvent,pathCount,vectorCount,pathGet,pathPoint] if (!keyEvent(51,0,900,580) || pathCount(0)!=3 ||
        vectorCount()!=1 || !keyEvent(6,1048576,900,580) || pathCount(0)!=4 ||
        !keyEvent(6,1048576,900,580) || pathCount(0)!=3 || pathGet(0,0,1)!=pathPoint(10,40)) { [] return 2812; }
    [menuCommand,vectorGet,curveDrawing,pathInputDrag,keyEvent,vectorEditing,pathCount,curveNode] if (
        !menuCommand(452,900,580) || vectorGet(0,0)!=20 || !vectorGet(0,5) ||
        !menuCommand(453,900,580) || !curveDrawing() || !pathInputDrag(64,97,64,97,0,900,580) ||
        !keyEvent(36,0,900,580) || !vectorEditing() || pathCount(0)!=4 || curveNode()!=3) { [] return 2813; }
    [keyEvent,vectorCount,vectorSelected,pathCount,historyCursor] if (!keyEvent(51,131072,900,580) ||
        vectorCount() || !keyEvent(6,1048576,900,580) || vectorSelected()!=0 || pathCount(0)!=4 ||
        historyCursor[1]) { [] return 2814; }
    [] return 0;
}

unverified proc pathInputHandles() uses [pathInputFixture,keyEvent,pathInputDrag,pathInputPointer,curveNode,pathGet,pathPoint,vectorState,menuCommand,curvePending,pathWork,nudge,vectorGet,vectorSelected] {
    [pathInputFixture,keyEvent,pathInputDrag,curveNode] if (!pathInputFixture(900,580,0) ||
        !keyEvent(38,0,900,580) || !pathInputDrag(20,50,20,50,0,900,580) ||
        !pathInputDrag(80,50,80,50,0,900,580) || !pathInputDrag(140,50,140,50,0,900,580) ||
        !keyEvent(46,0,900,580) || curveNode()!=2) { [] return 2815; }
    // Option at press pulls symmetric handles from a corner even if the
    // modifier is released before the button. A plain drag breaks the pair.
    [pathInputPointer,curveNode,pathGet,pathPoint,vectorState] if (!pathInputPointer(1,524288,80,50,900,580) ||
        !pathInputPointer(6,0,94,44,900,580) || !pathInputPointer(2,0,94,44,900,580) ||
        curveNode()!=1 || pathGet(0,1,1)!=pathPoint(66,56) || pathGet(0,1,2)!=pathPoint(94,44) ||
        vectorState[6]!=3) { [] return 2816; }
    [pathInputDrag,pathGet,pathPoint] if (!pathInputDrag(94,44,91,42,0,900,580) ||
        pathGet(0,1,1)!=pathPoint(66,56) || pathGet(0,1,2)!=pathPoint(91,42) ||
        !pathInputDrag(91,42,88,38,131072,900,580) || pathGet(0,1,1)!=pathPoint(72,62) ||
        pathGet(0,1,2)!=pathPoint(88,38)) { [] return 2817; }
    [vectorState] var version = vectorState[2];
    [pathInputPointer,curvePending,pathWork,pathGet,pathPoint,keyEvent,version,vectorState] if (
        !pathInputPointer(1,0,80,50,900,580) || !pathInputPointer(6,0,86,58,900,580) ||
        !curvePending() || pathWork[4]!=pathPoint(86,58) || pathWork[5]!=pathPoint(78,70) ||
        pathGet(0,1,0)!=pathPoint(80,50) || !keyEvent(53,0,900,580) ||
        pathInputPointer(2,0,86,58,900,580) || vectorState[2]!=version || curvePending()) { [] return 2818; }
    [pathInputDrag,pathGet,pathPoint,menuCommand,curveNode] if (!pathInputDrag(80,50,86,58,0,900,580) ||
        pathGet(0,1,1)!=pathPoint(78,70) || pathGet(0,1,2)!=pathPoint(94,46) || curveNode()!=1 ||
        !menuCommand(456,900,580) || pathGet(0,1,1)!=pathPoint(86,58) ||
        !menuCommand(455,900,580) || pathGet(0,1,2)!=pathPoint(106,58)) { [] return 2819; }
    // A stroke hit selects the entire path. A drag and an arrow nudge
    // translate all anchors and controls by exactly the same displacement.
    [pathInputDrag,curveNode,nudge,pathGet,pathPoint,vectorGet] if (!pathInputDrag(48,53,51,57,0,900,580) ||
        curveNode()!= -1 || !nudge(1,10) || pathGet(0,0,0)!=pathPoint(33,54) ||
        pathGet(0,1,1)!=pathPoint(79,62) || pathGet(0,2,0)!=pathPoint(153,54) ||
        vectorGet(0,1)!=33 || vectorGet(0,3)!=153) { [] return 2820; }
    [keyEvent,vectorSelected,pathInputDrag,curveNode] if (!keyEvent(53,0,900,580) ||
        vectorSelected()!= -1 || !pathInputDrag(57,56,57,56,0,900,580) ||
        vectorSelected()!=0 || curveNode()!= -1) { [] return 2821; }
    [] return 0;
}

// At 2x zoom the mirrored picture turns 90 degrees about (352,305).
// Compute these pointer positions independently of the display helpers.
unverified proc pathInputTurned() uses [pathInputFixture,keyEvent,menuCommand,viewAngle,mirroredView,workspacePointer,pathGet,pathPoint,pathCount,curveNode,vectorEditing,nudge,keyReleased,vectorGet] {
    [pathInputFixture,menuCommand,keyEvent,viewAngle,mirroredView] if (!pathInputFixture(900,580,0) ||
        !menuCommand(195,900,580) || !keyEvent(38,0,900,580) || !mirroredView() || viewAngle()) { [] return 2822; }
    [] var k = 0;
    [k] while (k<6) {
        [keyEvent] if (!keyEvent(22,0,900,580)) { [] return 2823; }
        [k] k = k+1;
    }
    [viewAngle,workspacePointer,menuCommand] if (viewAngle()!=90 ||
        !workspacePointer(1,0,411,424,900,580,256) || !workspacePointer(6,0,401,404,900,580,256) ||
        menuCommand(195,900,580) || !workspacePointer(2,0,401,404,900,580,256) ||
        !workspacePointer(1,0,311,224,900,580,256) || !workspacePointer(2,0,311,224,900,580,256)) { [] return 2824; }
    [pathGet,pathPoint,pathCount,curveNode,keyEvent,keyReleased,menuCommand,vectorEditing,nudge] if (
        pathCount(0)!=2 || pathGet(0,0,0)!=pathPoint(20,30) || pathGet(0,0,2)!=pathPoint(30,35) ||
        pathGet(0,1,0)!=pathPoint(120,80) || nudge(1,1) || !keyEvent(49,0,900,580) ||
        !keyReleased(49) || !menuCommand(451,900,580) || !vectorEditing() || curveNode()!=1) { [] return 2825; }
    [menuCommand,nudge,pathGet,pathPoint,workspacePointer,curveNode] if (!nudge(1,10) ||
        !menuCommand(89,900,580) || pathGet(0,1,0)!=pathPoint(119,70) ||
        !workspacePointer(1,0,411,424,900,580,256) || !workspacePointer(2,0,419,398,900,580,256) ||
        curveNode() || pathGet(0,0,0)!=pathPoint(33,26) || pathGet(0,0,2)!=pathPoint(43,31)) { [] return 2826; }
    [menuCommand,viewAngle,mirroredView,vectorGet] if (!menuCommand(312,900,580) ||
        !menuCommand(195,900,580) || viewAngle() || mirroredView() ||
        vectorGet(0,1)!=23 || vectorGet(0,2)!=21 || vectorGet(0,3)!=119 || vectorGet(0,4)!=70) { [] return 2827; }
    [] return 0;
}

unverified proc pathInputPreview(w,h,scale) uses [beginUI,drawUI,drawToolOverlay,finishUI] {
    [beginUI,w,h,scale] if (!beginUI(w,h,scale)) { [] return 0; }
    [drawUI,w,h] drawUI(w,h);
    [drawToolOverlay,w,h] drawToolOverlay(w,h);
    [finishUI] return finishUI()!=0;
}

// Use actual button centers in the compact right dock and in the large
// layout with the brush panel moved to the left. Test gaps and disabled
// buttons too, so a successful click cannot just be a swallowed event.
unverified proc pathInputPanel(w,h,left) uses [pathInputFixture,keyEvent,pathInputClick,pathInputDrag,curveDrawing,curveSize,curveNode,curveItem,vectorEditing,vectorGet,pathGet,pathPoint,pathCount,vectorState,pathInputPreview,vectorCount] {
    [left] var x = left ? 99 : 699;
    [left] var y = left ? 111 : 351;
    [left,y] var bottom = y+(left ? 47 : 27);
    [pathInputFixture,w,h,left,keyEvent,pathInputClick,curveDrawing,curveSize,x,y,vectorState] if (
        !pathInputFixture(w,h,left) || !keyEvent(40,0,w,h) || !pathInputClick(26,left ? 614 : 418,w,h) ||
        !curveDrawing() || !pathInputClick(x+76,y,w,h) || !curveDrawing() ||
        curveSize() || vectorState[6]) { [] return 2828; }
    [pathInputDrag,w,h,pathInputPreview,left,pathInputClick,x,y,curveDrawing,vectorEditing,curveNode] if (
        !pathInputDrag(24,70,24,70,0,w,h) || !pathInputDrag(136,70,136,70,0,w,h) ||
        !pathInputPreview(w,h,left+1) || !pathInputClick(x+113,y,w,h) || !curveDrawing() ||
        !pathInputClick(x+152,y,w,h) || !vectorEditing() || curveNode()!=1) { [] return 2829; }
    [pathInputClick,x,y,w,h,pathCount,pathGet,pathPoint,curveNode] if (
        !pathInputClick(x+152,y,w,h) || pathCount(0)!=3 || curveNode()!=1 ||
        pathGet(0,1,0)!=pathPoint(80,70) || pathGet(0,1,2)!=pathPoint(108,70) ||
        !pathInputClick(x+76,y,w,h) || pathGet(0,1,2)!=pathPoint(80,70) ||
        !pathInputClick(x,y,w,h) || pathGet(0,1,2)!=pathPoint(98,70)) { [] return 2830; }
    [pathInputClick,x,bottom,w,h,pathCount,vectorState] if (!pathInputClick(x+152,bottom,w,h) ||
        pathCount(0)!=2 || !pathInputClick(x+152,bottom,w,h) || pathCount(0)!=2 || vectorState[6]!=5) { [] return 2831; }
    [pathInputClick,x,bottom,w,h,vectorGet,curveDrawing,pathInputDrag] if (
        !pathInputClick(x,bottom,w,h) || vectorGet(0,0)!=21 ||
        !pathInputClick(202,30,w,h) || vectorGet(0,5) ||
        !pathInputClick(x,bottom,w,h) || vectorGet(0,0)!=20 || !vectorGet(0,5) ||
        !pathInputClick(x+76,bottom,w,h) || !curveDrawing() ||
        !pathInputDrag(94,105,98,106,0,w,h)) { [] return 2832; }
    [pathInputClick,x,bottom,w,h,y,pathGet,pathPoint,vectorGet,pathInputPreview,left,curveItem,curveSize,curveDrawing,vectorCount] if (
        !pathInputClick(x+76,bottom,w,h) || pathGet(0,2,2)!=pathPoint(94,105) ||
        !pathInputClick(x,bottom,w,h) || pathGet(0,2,2)==pathPoint(94,105) ||
        !pathInputClick(x+76,y,w,h) || vectorGet(0,0)!=21 || curveItem()!=0 ||
        !pathInputPreview(w,h,left+1) || !pathInputClick(x+76,bottom,w,h) ||
        !curveDrawing() || curveSize() || vectorCount()!=1) { [] return 2833; }
    [] return 0;
}

// The center of the outgoing handle at x = -5 is nine points to the
// left of the canvas at 2x zoom. Crossing the left edge must not lose a
// document pixel through truncation of a negative pointer coordinate.
unverified proc pathInputMargin() uses [pathInputFixture,menuCommand,pathInputDrag,curveNode,pathGet,pathPoint,state,workspacePointer] {
    [pathInputFixture,menuCommand,pathInputDrag,curveNode,pathGet,pathPoint] if (
        !pathInputFixture(900,580,0) || !menuCommand(450,900,580) ||
        !pathInputDrag(20,30,-5,30,0,900,580) || !pathInputDrag(120,80,120,80,0,900,580) ||
        !menuCommand(451,900,580) || !menuCommand(458,900,580) || curveNode() ||
        pathGet(0,0,2)!=pathPoint(-5,30)) { [] return 2834; }
    [workspacePointer,state,pathGet,pathPoint] if (!workspacePointer(1,0,state[5]-9,state[6]+61,900,580,256) ||
        !workspacePointer(2,0,state[5]+9,state[6]+61,900,580,256) ||
        pathGet(0,0,2)!=pathPoint(4,30)) { [] return 2835; }
    [workspacePointer,state,pathGet,pathPoint] if (!workspacePointer(1,0,state[5]+9,state[6]+61,900,580,256) ||
        !workspacePointer(2,0,state[5]+9,state[6]-15,900,580,256) ||
        pathGet(0,0,2)!=pathPoint(4,-8) || !workspacePointer(1,0,state[5]+9,state[6]-15,900,580,256) ||
        !workspacePointer(2,0,state[5]+9,state[6]+1,900,580,256) ||
        pathGet(0,0,2)!=pathPoint(4,0)) { [] return 2839; }
    [] return 0;
}

// A single guide owns the next Undo, even at a boundary where the
// preceding undo step rotates the entire document. Redo cannot commit
// or silently discard a guide.
unverified proc pathInputGuideHistory() uses [pathInputFixture,canvasTransform,controlResize,controlZoom,keyEvent,pathInputDrag,curveSize,historyCursor,docWidth,vectorCount,curveDrawing] {
    [pathInputFixture,canvasTransform] if (!pathInputFixture(900,580,0) || !canvasTransform(3)) { [] return 2836; }
    [controlResize] controlResize(900,580);
    [controlZoom] controlZoom(900,580,200);
    [keyEvent,pathInputDrag,curveSize,historyCursor,docWidth,vectorCount] if (!keyEvent(38,0,900,580) ||
        !pathInputDrag(20,30,24,20,0,900,580) || curveSize()!=1 || historyCursor[1]!=1 ||
        !keyEvent(6,1048576,900,580) || docWidth()!=120 || curveSize() || vectorCount() ||
        historyCursor[1]!=1 || !keyEvent(6,1048576,900,580) || docWidth()!=160) { [] return 2837; }
    [pathInputFixture,keyEvent,pathInputDrag,curveSize,vectorCount] if (
        !pathInputFixture(900,580,0) || !keyEvent(38,0,900,580) ||
        !pathInputDrag(20,30,24,20,0,900,580) || curveSize()!=1 || vectorCount()) { [] return 2838; }
    [keyEvent] keyEvent(6,1179648,900,580);
    [curveSize,curveDrawing,vectorCount] return curveSize()==1 && curveDrawing() && !vectorCount() ? 0 : 2838;
}

// The 64th node fills the path. An extra press must leave no capture
// behind and a click on the first node must still close the contour.
unverified proc pathInputLimit() uses [pathInputFixture,menuCommand,opacityEditing,keyEvent,vectorMode,pathInputDrag,pathInputPointer,pathCount,vectorState,state,vectorGet,vectorEditing,curveHover,curvePending,curveNode] {
    [pathInputFixture,menuCommand,keyEvent,opacityEditing,vectorMode] if (
        !pathInputFixture(900,580,0) || !menuCommand(390,900,580) || !opacityEditing() ||
        keyEvent(38,0,900,580) || menuCommand(450,900,580) || vectorMode() ||
        !menuCommand(393,900,580) || !menuCommand(450,900,580)) { [] return 2840; }
    [] var j = 0;
    [j] while (j<64) {
        [j] var x = 16+16*(j%8);
        [j] var y = 10+14*(j/8);
        [pathInputDrag,x,y] if (!pathInputDrag(x,y,x,y,0,900,580)) { [] return 2841; }
        [j] j = j+1;
    }
    [vectorState] var version = vectorState[2];
    [pathCount,curveHover,curvePending,pathInputPointer,state,version,vectorState,menuCommand] if (
        pathCount(0)!=64 || curveHover(150,96) || curvePending() ||
        !pathInputPointer(1,0,150,96,900,580) || state[10] ||
        pathInputPointer(2,0,150,96,900,580) || menuCommand(454,900,580) ||
        menuCommand(453,900,580) || vectorState[2]!=version) { [] return 2842; }
    [pathInputDrag,vectorEditing,pathCount,vectorGet,curveNode,keyEvent] if (!pathInputDrag(16,10,16,10,0,900,580) ||
        !vectorEditing() || pathCount(0)!=64 || vectorGet(0,0)!=21 || curveNode()!=63 ||
        !keyEvent(6,1048576,900,580) || vectorGet(0,0)!=20 || pathCount(0)!=64) { [] return 2843; }
    [] return 0;
}

// The 900 x 580 layout has four visible rows. Draw eight rectangles on
// top of a path, then reach the covered path solely through the object
// list. None of the controls in this area may edit the paint stack.
unverified proc pathInputObjects() uses [pathInputFixture,keyEvent,pathInputDrag,pathInputClick,menuCommand,workspacePointer,scrollZoom,vectorSelected,vectorCount,vectorGet,vectorEditing,vectorState,layerCount,historyCursor,pathGet,pathPoint,pathCount,curveNode,objectOffset,objectRows,pathInputPreview,state] {
    [pathInputFixture,keyEvent,pathInputDrag] if (!pathInputFixture(900,580,0) ||
        !keyEvent(38,0,900,580) || !pathInputDrag(20,30,30,20,0,900,580) ||
        !pathInputDrag(120,80,120,80,0,900,580) || !keyEvent(36,0,900,580) ||
        !keyEvent(32,0,900,580) || !keyEvent(16,0,900,580)) { [] return 2844; }
    [] var i = 0;
    [i] while (i<8) {
        [pathInputDrag,i] if (!pathInputDrag(4+i,4+i,154-i,114-i,0,900,580)) { [] return 2845; }
        [i] i = i+1;
    }
    [vectorCount,vectorSelected,vectorGet,objectRows,objectOffset,pathInputPreview] if (
        vectorCount()!=9 || vectorSelected()!=8 || vectorGet(8,0)!=8 || vectorGet(8,5) ||
        objectRows(580)!=4 || objectOffset(580) || !pathInputPreview(900,580,1)) { [] return 2846; }
    [vectorState] var version = vectorState[2];
    [scrollZoom,objectOffset,state] if (scrollZoom(1,720,441,900,580) || !scrollZoom(-1,720,441,900,580) ||
        objectOffset(580)!=1 || !scrollZoom(1,720,441,900,580) || objectOffset(580) || state[4]!=200) { [] return 2847; }
    [workspacePointer,state,objectOffset,vectorState,version] if (!workspacePointer(1,0,888,540,900,580,256) ||
        state[10]!=3 || objectOffset(580)!=5 || !workspacePointer(6,0,888,425,900,580,256) ||
        objectOffset(580) || !workspacePointer(2,0,888,546,900,580,256) ||
        objectOffset(580)!=5 || state[10] || vectorState[2]!=version) { [] return 2848; }
    [pathInputClick,vectorSelected,vectorEditing,pathCount,pathInputDrag,curveNode,pathGet,pathPoint] if (
        !pathInputClick(718,534,900,580) || vectorSelected()!=0 || !vectorEditing() || pathCount(0)!=2 ||
        !pathInputDrag(20,30,24,34,0,900,580) || curveNode() || pathGet(0,0,2)!=pathPoint(34,24)) { [] return 2849; }
    [pathInputClick,vectorSelected,vectorCount,pathInputDrag,pathGet,pathPoint] if (
        !pathInputClick(769,411,900,580) || vectorSelected()!=1 || vectorCount()!=10 ||
        !pathInputDrag(24,34,28,34,0,900,580) || pathGet(0,0,2)!=pathPoint(34,24) ||
        pathGet(1,0,2)!=pathPoint(38,24)) { [] return 2850; }
    [pathInputClick,vectorSelected,pathGet,pathPoint,menuCommand,objectOffset] if (
        !pathInputClick(803,411,900,580) || vectorSelected()!=2 || pathGet(2,0,2)!=pathPoint(38,24) ||
        !pathInputClick(837,411,900,580) || vectorSelected()!=1 ||
        !menuCommand(464,900,580) || vectorSelected()!=9 || objectOffset(580) ||
        !menuCommand(465,900,580) || vectorSelected()!=0 || objectOffset(580)!=6 ||
        pathGet(0,0,2)!=pathPoint(38,24)) { [] return 2851; }
    [pathInputClick,vectorCount,vectorSelected,pathGet,pathPoint,keyEvent,menuCommand] if (
        !pathInputClick(871,411,900,580) || vectorCount()!=9 || vectorSelected()!=0 ||
        pathGet(0,0,2)!=pathPoint(34,24) || !keyEvent(6,1048576,900,580) ||
        pathGet(0,0,2)!=pathPoint(38,24) || !keyEvent(6,1179648,900,580) ||
        !menuCommand(460,900,580) || !menuCommand(461,900,580) ||
        !menuCommand(462,900,580) || !menuCommand(463,900,580) || vectorCount()!=9) { [] return 2852; }
    [keyEvent,menuCommand,vectorCount,historyCursor,layerCount,state] if (
        !keyEvent(11,0,900,580) || state[19] || menuCommand(463,900,580) ||
        vectorCount()!=9 || historyCursor[1] || layerCount()!=1) { [] return 2853; }
    [] return 0;
}

// The objects pane can precede the brushes in a moved column. Verify
// style restoration from each row and disabled actions at both ends.
unverified proc pathInputLeftObjects() uses [pathInputFixture,dockMove,objectRows,keyEvent,pathInputDrag,pathInputClick,pathInputPreview,vectorSelected,vectorCount,vectorState,vectorGet,menuCommand,scrollZoom,state,layerCount,historyCursor] {
    [pathInputFixture,dockMove,objectRows,keyEvent,pathInputDrag,pathInputClick,vectorGet] if (
        !pathInputFixture(1320,860,1) || !dockMove(2,1,1) || objectRows(860)!=19 ||
        !keyEvent(38,0,1320,860) || !pathInputDrag(20,30,30,20,0,1320,860) ||
        !pathInputDrag(120,80,100,100,0,1320,860) || !keyEvent(16,0,1320,860) ||
        !pathInputDrag(20,30,20,30,0,1320,860) || vectorGet(0,0)!=21 || vectorGet(0,5) ||
        !pathInputClick(169,72,1320,860)) { [] return 2854; }
    [menuCommand,vectorSelected,vectorGet,pathInputPreview] if (!menuCommand(452,1320,860) ||
        vectorSelected()!=1 || vectorGet(1,0)!=20 || !vectorGet(1,5) ||
        !pathInputPreview(1320,860,2)) { [] return 2855; }
    [vectorState] var version = vectorState[2];
    [pathInputClick,vectorSelected,state,scrollZoom,version,vectorState] if (
        !pathInputClick(203,72,1320,860) || !pathInputClick(118,164,1320,860) ||
        vectorSelected()!=1 || state[15] || !pathInputClick(118,134,1320,860) ||
        vectorSelected()!=0 || !state[15] || !pathInputClick(237,72,1320,860) ||
        scrollZoom(-1,118,132,1320,860) || state[4]!=200 || vectorState[2]!=version) { [] return 2856; }
    [pathInputClick,vectorSelected,vectorCount,state,pathInputPreview,layerCount,historyCursor] if (
        !pathInputClick(118,103,1320,860) || vectorSelected()!=1 || state[15] ||
        !pathInputClick(271,72,1320,860) || vectorSelected()!=0 || !state[15] ||
        !pathInputClick(271,72,1320,860) || vectorSelected()!= -1 || vectorCount() ||
        !pathInputClick(271,72,1320,860) || !pathInputPreview(1320,860,2) ||
        layerCount()!=1 || historyCursor[1]) { [] return 2857; }
    [] return 0;
}

unverified proc pathInputTest() uses [pathInputLeftObjects,pathInputObjects,pathInputGuideHistory,pathInputLimit,pathInputMargin,pathInputDraft,pathInputBuild,pathInputHandles,pathInputTurned,pathInputPanel,pathInputFixture] {
    [pathInputDraft] var error = pathInputDraft();
    [error] if (!error) { [pathInputBuild] error = pathInputBuild(); }
    [error] if (!error) { [pathInputHandles] error = pathInputHandles(); }
    [error] if (!error) { [pathInputTurned] error = pathInputTurned(); }
    [error] if (!error) { [pathInputPanel] error = pathInputPanel(900,580,0); }
    [error] if (!error) { [pathInputPanel] error = pathInputPanel(1320,860,1); }
    [error] if (!error) { [pathInputLimit] error = pathInputLimit(); }
    [error] if (!error) { [pathInputGuideHistory] error = pathInputGuideHistory(); }
    [error] if (!error) { [pathInputMargin] error = pathInputMargin(); }
    [error] if (!error) { [pathInputObjects] error = pathInputObjects(); }
    [error] if (!error) { [pathInputLeftObjects] error = pathInputLeftObjects(); }
    [pathInputFixture] pathInputFixture(900,580,0);
    [error] return error;
}
