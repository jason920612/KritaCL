// At 100%, mapping all points of a non-square image under quarter turns
// must visit every original pixel exactly once, including reversed edges.
unverified proc viewPermutation(angle,mirror) uses [state,setViewAngle,viewContains,viewSample] {
    [state,mirror] state[20] = mirror;
    [setViewAngle,angle] setViewAngle(angle,900,580);
    [angle] var swap = angle==90 || angle== -90;
    [swap] var w = swap ? 32 : 64;
    [swap] var h = swap ? 64 : 32;
    [w] var left = 352-w/2;
    [h] var top = 305-h/2;
    [] var y = -1;
    [y,h] while (y<=h) {
        [] var x = -1;
        [x,w] while (x<=w) {
            [x,w,y,h] var valid = x>=0 && y>=0 && x<w && y<h;
            [viewContains,left,top,x,y,valid] if (viewContains(left+x,top+y)!=valid) { [] return 0; }
            [valid] if (valid) {
                [angle,x,y] var col = angle==0 ? x : angle==90 ? y : angle==180 ? 63-x : 63-y;
                [angle,x,y] var row = angle==0 ? y : angle==90 ? 31-x : angle==180 ? 31-y : x;
                [viewSample,left,x,top,y,col,mirror,row] if (viewSample(left+x,top+y,0)!=(mirror ? 63-col : col) ||
                    viewSample(left+x,top+y,1)!=row) { [] return 0; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc viewFixture(w,h) uses [createCanvas,controlInit,paintInit,afterOpen,controlZoom] {
    [createCanvas,w,h] if (createCanvas(w,h,1)!=1) { [] return 0; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [afterOpen] afterOpen(9,900,580);
    [controlZoom] controlZoom(900,580,100);
    [] return 1;
}

unverified proc checkViewInput() uses [viewFixture,viewPermutation,state,viewAngle,turnView,projectDirty,historyCursor,keyEvent,keyReleased,workspacePointer,cursorMove,cursorOpen,hoverPoint,viewSample,viewContains,paintUndo,load32,layerPointer,nudge,selection,selectEllipse,vectorGet,vectorCount,vectorMove,setViewAngle,vectorSelected] {
    [viewFixture] if (!viewFixture(64,32)) { [] return 380; }
    [] var mirror = 0;
    [mirror] while (mirror<2) {
        [viewPermutation,mirror] if (!viewPermutation(0,mirror) || !viewPermutation(90,mirror) ||
            !viewPermutation(180,mirror) || !viewPermutation(-90,mirror)) { [] return 381; }
        [mirror] mirror = mirror+1;
    }
    [state] state[20] = 0;
    [turnView,projectDirty,historyCursor] if (!turnView(0,900,580) || projectDirty() || historyCursor[1]) { [] return 382; }
    // Both key orders work. Let go of Space and Shift while still dragging.
    [keyEvent,keyReleased,workspacePointer,viewAngle,state] if (!keyEvent(49,131072,900,580) ||
        !workspacePointer(1,0,402,305,900,580,256) || state[10]!=8 || !keyReleased(49) ||
        !workspacePointer(6,0,352,355,900,580,256) || viewAngle()!=90 ||
        !workspacePointer(2,0,352,355,900,580,256) || state[10] || state[3]) { [] return 383; }
    [keyEvent,keyReleased,workspacePointer,viewAngle,state] if (!keyEvent(49,0,900,580) ||
        !workspacePointer(1,131072,352,305,900,580,256) || !workspacePointer(6,0,422,305,900,580,256) ||
        viewAngle()!=125 || !keyEvent(53,0,900,580) || viewAngle()!=90 || state[10] || !keyReleased(49)) { [] return 384; }
    [viewContains,workspacePointer,projectDirty] if (viewContains(325,305) ||
        workspacePointer(1,0,325,305,900,580,256) || projectDirty()) { [] return 385; }
    // Screen (360,283) is column 10, row 7 of the rotated document.
    [viewSample,cursorMove,cursorOpen,hoverPoint] if (viewSample(360,283,0)!=10 || viewSample(360,283,1)!=7 ||
        !cursorMove(360,283,900,580) || !cursorOpen(900,580) || hoverPoint[3]!=10 || hoverPoint[4]!=7) { [] return 386; }
    [workspacePointer,state,keyEvent,projectDirty,cursorMove,cursorOpen] if (!workspacePointer(1,131072,360,283,900,580,256) ||
        !workspacePointer(6,0,400,283,900,580,256) || state[0]!=26 || !cursorMove(400,283,900,580) ||
        !cursorOpen(900,580) || !keyEvent(53,0,900,580) || state[0]!=6 || projectDirty()) { [] return 387; }
    [state] state[0] = 1;
    [state] state[1] = 16711680;
    [workspacePointer,turnView,load32,layerPointer,viewAngle] if (!workspacePointer(1,0,360,283,900,580,256) ||
        turnView(15,900,580) || viewAngle()!=90 || !workspacePointer(2,0,360,283,900,580,256) ||
        load32(layerPointer(0),4*(7*64+10))!=4294901760) { [] return 388; }
    [nudge,load32,layerPointer,paintUndo] if (!nudge(1,10) || !paintUndo() ||
        load32(layerPointer(0),4*(7*64+10))!=4294901760) { [] return 389; }
    [state] state[1] = 0;
    [keyEvent,workspacePointer,state] if (!keyEvent(34,0,900,580) || !workspacePointer(1,0,360,283,900,580,256) ||
        state[1]!=16711680) { [] return 390; }
    [keyEvent,workspacePointer,selection,selectEllipse] if (!keyEvent(15,131072,900,580) ||
        !workspacePointer(1,0,360,283,900,580,256) || !workspacePointer(2,0,350,303,900,580,256) ||
        !selection[5] || selection[1]!=10 || selection[2]!=7 || selection[3]!=30 || selection[4]!=17 ||
        selectEllipse(10,7,30,17)) { [] return 391; }
    [keyEvent,workspacePointer,vectorCount,vectorGet] if (!keyEvent(40,0,900,580) || !keyEvent(32,0,900,580) ||
        !workspacePointer(1,0,360,283,900,580,256) || !workspacePointer(2,0,350,303,900,580,256) ||
        vectorCount()!=1 || vectorGet(0,1)!=10 || vectorGet(0,2)!=7 || vectorGet(0,3)!=30 || vectorGet(0,4)!=17) { [] return 392; }
    [keyEvent,vectorSelected,nudge,vectorGet,state] if (!keyEvent(46,0,900,580) || vectorSelected()!=0 ||
        !nudge(1,1) || vectorGet(0,2)!=6 || state[10]) { [] return 393; }
    [state] state[20] = 1;
    [nudge,vectorGet,vectorMove] if (!nudge(2,1) || vectorGet(0,1)!=9 || !vectorMove(1,0)) { [] return 394; }
    [setViewAngle,viewContains,workspacePointer,vectorGet] if (!setViewAngle(45,900,580) || viewContains(320,289) ||
        workspacePointer(1,0,320,289,900,580,256) || vectorGet(0,1)!=10) { [] return 395; }
    [] return 0;
}

unverified proc checkViewLimits() uses [viewFixture,viewBearing,viewAngle,wrappedAngle,state,keyEvent,viewSample,controlResize,setViewAngle,viewAbs,positionCanvas,projectDirty,paintUndo,zoomAround,fitPercent,viewNudge,historyCursor] {
    [viewBearing,wrappedAngle] if (viewBearing(10,10)!=45 || viewBearing(-10,10)!=135 ||
        viewBearing(-10,-10)!= -135 || viewBearing(10,-10)!= -45 || viewBearing(17,0) ||
        viewBearing(0,-1)!= -90 || wrappedAngle(-180)!=180 || wrappedAngle(360) || wrappedAngle(-181)!=179) { [] return 396; }
    [viewFixture,keyEvent,state,viewAngle] if (!viewFixture(1200,800) || !keyEvent(21,0,900,580) || viewAngle()!= -15 ||
        !keyEvent(22,0,900,580) || viewAngle() || keyEvent(22,1048576,900,580) || state[4]!=100) { [] return 397; }
    [positionCanvas] positionCanvas(900,580,-102,-60);
    [state] var x = state[5];
    [state] var y = state[6];
    [] var i = 0;
    [i] while (i<24) {
        [keyEvent] if (!keyEvent(22,0,900,580)) { [] return 398; }
        [viewSample,viewAbs] if (viewAbs(viewSample(352,305,0)-454)>2 || viewAbs(viewSample(352,305,1)-365)>2) { [] return 399; }
        [i] i = i+1;
    }
    [x,y,state,viewAngle] if (state[5]!=x || state[6]!=y || viewAngle()) { [] return 400; }
    [setViewAngle,controlResize,state,fitPercent] if (!setViewAngle(90,900,580) || !controlResize(900,580) ||
        state[4]!=39 || fitPercent(900,580,1)!=39 || !setViewAngle(-45,900,580) || fitPercent(900,580,1)!=33) { [] return 401; }
    [viewNudge] if (viewNudge(1,10,0)!=7 || viewNudge(1,10,1)!=7 || viewNudge(3,10,0)!=7 || viewNudge(3,10,1)!= -7) { [] return 402; }
    [controlResize] controlResize(900,580);
    [viewSample] var a = viewSample(311,220,0);
    [viewSample] var b = viewSample(311,220,1);
    [zoomAround,viewSample,viewAbs,a,b] if (!zoomAround(900,580,224,311,220) ||
        viewAbs(viewSample(311,220,0)-a)>3 || viewAbs(viewSample(311,220,1)-b)>3) { [] return 403; }
    [keyEvent,viewAngle,state] if (!keyEvent(48,0,900,580) || !state[14] || viewAngle()!= -45 ||
        !keyEvent(48,0,900,580) || !keyEvent(23,0,900,580) || viewAngle()) { [] return 404; }
    [paintUndo,projectDirty,historyCursor] if (projectDirty() || paintUndo() || historyCursor[1]) { [] return 405; }
    [] return 0;
}

unverified proc testView() uses [checkViewStrips,checkViewFeedback,cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,checkViewUI,checkBrushGesture,checkViewRender,checkViewInput,checkViewLimits,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkViewUI] var status = checkViewUI();
    [status] if (!status) { [checkViewFeedback] status = checkViewFeedback(); }
    [status] if (!status) { [checkViewRender] status = checkViewRender(); }
    [status] if (!status) { [checkBrushGesture] status = checkBrushGesture(); }
    [status] if (!status) { [checkViewInput] status = checkViewInput(); }
    [status] if (!status) { [checkViewLimits] status = checkViewLimits(); }
    [status] if (!status) { [checkViewStrips] status = checkViewStrips(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Rotated viewport, cursor projection, gestures and layer coordinates OK\n"); }
    else { [put] put("View test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}

// Even a single row or column fitted below one logical point must stay
// reachable. Test samples near the center and the edge of the pane.
unverified proc anyStripHit(cx,cy) uses [viewContains] {
    [] var dy = -2;
    [dy] while (dy<=2) {
        [] var dx = -2;
        [dx] while (dx<=2) {
            [viewContains,cx,cy,dx,dy] if (viewContains(cx+dx,cy+dy)) { [] return 1; }
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [] return 0;
}
unverified proc checkViewStrips() uses [viewFixture,setViewAngle,controlResize,anyStripHit,state,viewContains,positionCanvas] {
    [] var axis = 0;
    [axis] while (axis<2) {
        [axis,viewFixture] if (!viewFixture(axis ? 1 : 7680,axis ? 7680 : 1)) { [] return 406; }
        [] var angle = -179;
        [angle] while (angle<=180) {
            [setViewAngle,angle] setViewAngle(angle,900,580);
            [controlResize] controlResize(900,580);
            [anyStripHit,state] if (state[4]<1 || !anyStripHit(352,305)) { [] return 407; }
            [angle] angle = angle+1;
        }
        [axis] axis = axis+1;
    }
    [viewFixture,setViewAngle] if (!viewFixture(1000,600) || !setViewAngle(37,900,580)) { [] return 408; }
    [] var corner = 0;
    [corner] while (corner<4) {
        [positionCanvas,corner] positionCanvas(900,580,corner%2 ? -10000 : 10000,corner<2 ? -10000 : 10000);
        [] var y = 56;
        [] var found = 0;
        [y,found] while (!found && y<554) {
            [] var x = 52;
            [x,found] while (!found && x<652) {
                [viewContains,x,y] found = viewContains(x,y);
                [x] x = x+5;
            }
            [y] y = y+5;
        }
        [found] if (!found) { [] return 409; }
        [corner] corner = corner+1;
    }
    [] return 0;
}
