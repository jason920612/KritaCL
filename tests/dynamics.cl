// Exercise all 24 sensor/target pairs independently, including the
// distinction between a genuine zero and an unavailable axis.
unverified proc dynTestMatrix() uses [dynSet,dynReset,dynCurve,dynEvent,dynRead,dynInterval,dynEvaluate,dynStroke,dynDirection,dynWrap,dynDocumentAngle,dynPointer,dynInputs,dynSource,dynShift,dynSample,pen,dynSpeed,dynLength] {
    [dynSet] if (dynSet(13,0,0,1) || dynSet(0,4,0,1) || dynSet(0,0,6,1) ||
        dynSet(0,0,0,7) || dynSet(0,0,3,257) || dynSet(0,0,4,-1)) { [] return 3801; }
    [dynReset] dynReset(0,-1);
    [] var i = 0;
    [i] while (i<=256) {
        [dynCurve,i] if (dynCurve(0,0,i)!=i) { [] return 3802; }
        [i] i = i+1;
    }
    [dynSet,dynCurve] if (!dynSet(0,0,3,0) || dynCurve(0,0,96)!=32 || dynCurve(0,0,128) ||
        dynCurve(0,0,160)!=96 || dynCurve(0,0,256)!=256) { [] return 3803; }
    [dynEvent] dynEvent(64,0,128,270,1000000,7);
    [dynRead] dynRead(0,30,30,64);
    [dynEvent] dynEvent(64,0,128,270,1100000,7);
    [dynRead] dynRead(12,130,30,64);
    [dynInterval] dynInterval(-100,0);
    [] var channel = 0;
    [channel] while (channel<4) {
        [dynReset] dynReset(0,-1);
        [] var id = 1;
        [id] while (id<=6) {
            [dynSet,channel,id] dynSet(0,channel,0,id);
            [id] var expected = id==1 || id==3 ? 64 : id==4 ? 192 : 128;
            [dynEvaluate,dynStroke,channel,expected] if (dynEvaluate(0,1,2)!=64 || dynStroke[4+channel]!=expected ||
                dynStroke[4+(channel+1)%4]!= -1) { [] return 3804; }
            [id] id = id+1;
        }
        [channel] channel = channel+1;
    }
    [dynDirection,dynWrap,dynDocumentAngle] if (dynDirection(10,10)!=45 || dynDirection(-1,1)!=135 || dynDirection(-100,-100)!=225 ||
        dynDirection(0,-1)!=270 || dynWrap(350,10,1,2) || dynWrap(10,350,1,2) ||
        dynDocumentAngle(45,90,0)!=315 || dynDocumentAngle(45,90,1)!=225) { [] return 3805; }
    [dynEvent] dynEvent(256,128,0,90,1000000,7);
    [dynPointer] dynPointer(100,20,90,1,0);
    [dynRead] dynRead(0,120,24,256);
    [dynEvent] dynEvent(256,128,0,90,1100000,7);
    [dynPointer] dynPointer(200,20,90,1,0);
    [dynRead] dynRead(12,320,24,256);
    [dynInterval] dynInterval(200,0);
    [dynInputs] dynInputs(1,2);
    [dynSource] if (dynSource[3]!=192 || dynSource[4]!=128 || dynSource[5]!=128 || dynSource[6]!=192) { [] return 3806; }
    [dynEvent] dynEvent(256,0,0,0,0,0);
    [dynRead] dynRead(12,16,15,256);
    [dynShift] dynShift();
    [dynInputs] dynInputs(0,1);
    [dynSource] if (dynSource[1]!= -1 || dynSource[2]!= -1 || dynSource[3]!= -1 || dynSource[4]!= -1) { [] return 3807; }
    // Moving half a point in 500 microseconds is 1,000 points/s,
    // even if rounded canvas coordinates differ by several pixels.
    [dynEvent] dynEvent(256,0,0,0,1000000,0);
    [dynPointer] dynPointer(40,20,0,0,0);
    [dynRead] dynRead(0,40,20,256);
    [dynEvent] dynEvent(256,0,0,0,1000500,0);
    [dynPointer] dynPointer(40,20,0,0,0);
    [dynSample] dynSample[6] = dynSample[6]+128;
    [dynRead] dynRead(12,44,20,256);
    [dynInterval] dynInterval(4,0);
    [dynStroke] dynStroke[0] = 1;
    [dynStroke] dynStroke[13] = -1;
    [pen] pen[14] = 512;
    [dynSpeed,dynLength] if (dynSpeed()!=128 || dynLength(3,4)!=5) { [] return 3808; }
    [dynStroke] dynStroke[2] = 192;
    [dynSpeed] if (dynSpeed()!=135) { [] return 3809; }
    [dynStroke] dynStroke[0] = 0;
    [dynReset] dynReset(0,-1);
    [] return 0;
}

unverified proc dynTestInit(style) uses [newCanvas,setBrushStyle,dynReset,setPressureCurve,setPenPressure,setSmoothLevel,setBrushSpacing,setBrushSymmetry,dynSample] {
    [newCanvas,setBrushStyle,style] if (newCanvas(320,192)!=1 || !setBrushStyle(style)) { [] return 0; }
    [dynReset,style] dynReset(style,-1);
    [setPressureCurve] setPressureCurve(0);
    [setPenPressure] setPenPressure(256);
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [dynSample] dynSample[11] = 0;
    [] return 1;
}
unverified proc dynAlpha(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y))/16777216;
}
unverified proc dynCopy() uses [msg2,classOf,layerPointer,docBytes] {
    [msg2,classOf,layerPointer,docBytes] return msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(0),docBytes());
}
unverified proc dynTestReplay(stride) uses [dynTestInit,dynSet,setBrushSpacing,dynEvent,paintDown,paintMove,paintUp,pen,dynStroke,dynAlpha,dynCopy] {
    [dynTestInit] if (!dynTestInit(1)) { [] return 0; }
    [dynSet] dynSet(1,0,0,1);
    [dynSet] dynSet(1,1,0,4);
    [dynSet] dynSet(1,2,0,5);
    [dynSet] dynSet(1,3,0,2);
    [setBrushSpacing] setBrushSpacing(17);
    [] var i = 0;
    [i] while (i<=256) {
        [dynEvent,i] dynEvent(i,128,0,(348+i*3/4)%360,1000000+i*1000,7);
        [i] if (!i) { [paintDown] paintDown(32,60,24,0,100,0); }
        else { [paintMove,i] paintMove(32+i,60); }
        [i,stride] i = i+stride;
    }
    // A fast reversal then a second corner, without lifting the pen.
    [stride] i = stride;
    [i] while (i<=128) {
        [dynEvent,i] dynEvent(256,128,0,180,1256000+i*500,7);
        [paintMove,i] paintMove(288-i,60);
        [i,stride] i = i+stride;
    }
    [stride] i = stride;
    [i] while (i<=64) {
        [dynEvent,i] dynEvent(256,128,0,180,1320000+i*2000,7);
        [paintMove,i] paintMove(160,60+i);
        [i,stride] i = i+stride;
    }
    // The one-pixel footprint of the first nonzero dab can graze
    // the zero-pressure endpoint, but it must not leave a full dot.
    [paintUp,pen,dynStroke,dynAlpha] if (!paintUp() || pen[0] || dynStroke[0] || dynAlpha(32,60)>40 || !dynAlpha(64,60) ||
        !dynAlpha(274,60) || !dynAlpha(160,111)) { [] return 0; }
    [dynCopy] return dynCopy();
}

unverified proc dynTestPixels() uses [dynTestReplay,msg1,paintUndo,dynAlpha,paintRedo,dynCopy,dynTestInit,setPencilGrain,dynSet,dynEvent,paintDown,paintUp,dynStroke,paintMove] {
    [dynTestReplay] var dense = dynTestReplay(4);
    [dense] if (!dense) { [] return 3810; }
    [dynTestReplay] var sparse = dynTestReplay(64);
    [sparse,msg1,dense] if (!sparse || !msg1(sparse,"isEqualToData:",dense)) { [] return 3811; }
    [paintUndo,dynAlpha,paintRedo,msg1,dense,dynCopy] if (!paintUndo() || dynAlpha(160,111) || !paintRedo() || !msg1(dense,"isEqualToData:",dynCopy())) { [] return 3812; }
    [dynTestInit] if (!dynTestInit(7)) { [] return 3813; }
    [setPencilGrain] setPencilGrain(0);
    [dynSet] dynSet(7,0,0,2);
    [dynSet] dynSet(7,1,0,3);
    [dynEvent] dynEvent(256,256,0,0,1000,3);
    [paintDown] paintDown(48,50,24,0,100,0);
    [paintUp,dynAlpha] if (!paintUp() || !dynAlpha(62,50) || dynAlpha(48,64)) { [] return 3814; }
    [dynEvent] dynEvent(256,0,256,0,2000,3);
    [paintDown] paintDown(124,50,24,0,100,0);
    [paintUp,dynAlpha] if (!paintUp() || !dynAlpha(124,64) || dynAlpha(138,50)) { [] return 3815; }
    // A mouse has no stylus axes. The normal circular pencil remains.
    [dynEvent] dynEvent(256,0,0,0,3000,0);
    [paintDown] paintDown(200,50,24,0,100,0);
    [dynStroke,paintUp,dynAlpha] if (dynStroke[0] || !paintUp() || !dynAlpha(214,50) || !dynAlpha(200,64)) { [] return 3816; }
    [dynTestInit] if (!dynTestInit(0)) { [] return 3817; }
    [dynSet] dynSet(0,3,0,5);
    [dynSet] dynSet(0,3,1,256);
    [dynSet] dynSet(0,3,2,192);
    [dynSet] dynSet(0,3,4,64);
    [dynSet] dynSet(0,3,5,0);
    [dynEvent] dynEvent(256,0,0,0,1000000,0);
    [paintDown] paintDown(20,20,4,0,100,0);
    [dynEvent] dynEvent(256,0,0,0,1200000,0);
    [paintMove] paintMove(120,20);
    [paintUp,dynAlpha] if (!paintUp() || dynAlpha(20,20)!=191 || dynAlpha(72,20)!=191) { [] return 3818; }
    [dynEvent] dynEvent(256,0,0,0,2000000,0);
    [paintDown] paintDown(20,44,4,0,100,0);
    [dynEvent] dynEvent(256,0,0,0,2100000,0);
    [paintMove] paintMove(120,44);
    [paintUp,dynAlpha] if (!paintUp() || dynAlpha(20,44)!=128 || dynAlpha(72,44)!=128) { [] return 3819; }
    [dynEvent] dynEvent(256,0,0,0,3000000,0);
    [paintDown] paintDown(160,66,4,0,100,0);
    [paintUp,dynAlpha] if (!paintUp() || dynAlpha(160,66)!=255) { [] return 3820; }
    [] return 0;
}

unverified proc testDynamics() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,checkStylusMac,dynTestMatrix,dynTestPixels,put,num,checkDynamicsProfile,dynTestLift,dynTestBrushes,dynTestTip,checkDynamicsPanel] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkStylusMac] var status = checkStylusMac();
    [status] if (!status) { [dynTestMatrix] status = dynTestMatrix(); }
    [status] if (!status) { [dynTestPixels] status = dynTestPixels(); }
    [status] if (!status) { [dynTestLift] status = dynTestLift(); }
    [status] if (!status) { [dynTestBrushes] status = dynTestBrushes(); }
    [status] if (!status) { [dynTestTip] status = dynTestTip(); }
    [status] if (!status) { [checkDynamicsProfile] status = checkDynamicsProfile(); }
    [status] if (!status) { [checkDynamicsPanel] status = checkDynamicsPanel(); }
    [msg,pool] msg(pool,"drain");
    [status] if (status) { [put] put("Dynamics failure "); [num,status] num(status); [put] put("\n"); [] return 1; }
    [put] put("Stylus events, six sensors, four mappings, pressure, reversal, replay and lift OK\n");
    [] return 0;
}

unverified proc dynTestLift() uses [dynTestInit,dynSet,dynEvent,paintDown,paintUp,dynAlpha,paintMove,dynPointer,stylusTestEvent,stylusInput,dynSample,stylusContact,dynStroke,dynReset] {
    [dynTestInit] if (!dynTestInit(0)) { [] return 3821; }
    [dynSet] dynSet(0,0,0,1);
    [dynSet] dynSet(0,3,0,1);
    [dynEvent] dynEvent(0,0,0,0,1000,1);
    [paintDown,paintUp,dynAlpha] if (paintDown(60,60,18,0,100,0) || paintUp() || dynAlpha(60,60)) { [] return 3822; }
    [dynEvent] dynEvent(8,0,0,0,1500,1);
    [paintDown,dynAlpha] if (!paintDown(60,60,18,0,100,0) || dynAlpha(60,60)!=8 || dynAlpha(62,60)) { [] return 3823; }
    [dynEvent] dynEvent(128,0,0,0,2500,1);
    [paintMove,dynAlpha] if (!paintMove(60,60) || dynAlpha(60,60)!=128 || !dynAlpha(68,60) || dynAlpha(71,60)) { [] return 3824; }
    [dynEvent] dynEvent(128,0,0,0,3500,1);
    [dynPointer] dynPointer(60,60,0,0,1);
    [paintMove,paintUp,dynAlpha] if (paintMove(60,60) || !paintUp() || paintMove(110,60) || dynAlpha(98,60)) { [] return 3825; }
    [stylusTestEvent] var e = stylusTestEvent(1,1,27,56,16,-32,49);
    [stylusInput,e] var pressure = stylusInput(e,1);
    [stylusTestEvent] e = stylusTestEvent(2,0,0,0,0,0,0);
    [stylusInput,e,pressure,dynSample,stylusContact] if (stylusInput(e,2)!=pressure || dynSample[3]!=49 || stylusContact[0]) { [] return 3826; }
    [dynSample] dynSample[11] = 0;
    [dynTestInit] if (!dynTestInit(1)) { [] return 3827; }
    [dynSet] dynSet(1,1,0,4);
    [dynEvent] dynEvent(256,0,0,0,1000,0);
    [paintDown] paintDown(60,96,12,0,100,0);
    [dynEvent] dynEvent(256,0,0,90,2000,4);
    [paintMove] paintMove(120,96);
    [dynStroke,paintUp,dynAlpha] if (dynStroke[5]!=64 || !paintUp() || !dynAlpha(95,105)) { [] return 3828; }
    [dynReset] dynReset(1,-1);
    [] return 0;
}

unverified proc dynTestBrushes() uses [dynTestInit,dynSet,dynEvent,paintDown,dynAlpha,paintMove,paintUp,setBrushSymmetry,pen,dynStroke,paintUndo,paintRedo,dynReset] {
    [dynTestInit] if (!dynTestInit(0)) { [] return 3830; }
    [dynSet] dynSet(0,2,0,1);
    [dynEvent] dynEvent(128,0,0,0,10000,1);
    [paintDown] paintDown(20,20,16,0,80,0);
    [dynAlpha] var initial = dynAlpha(20,20);
    [dynEvent] dynEvent(128,0,0,0,20000,1);
    [paintMove] paintMove(100,20);
    [paintUp,initial,dynAlpha] if (!paintUp() || initial!=102 || dynAlpha(20,20)<=initial || dynAlpha(60,20)>204) { [] return 3831; }
    [dynTestInit] if (!dynTestInit(0)) { [] return 3832; }
    [dynSet] dynSet(0,3,0,1);
    [setBrushSymmetry] setBrushSymmetry(3);
    [dynEvent] dynEvent(128,0,0,0,10000,1);
    [paintDown] paintDown(48,36,12,0,100,0);
    [paintUp,dynAlpha] if (!paintUp() || dynAlpha(48,36)!=128 || dynAlpha(271,36)!=128 ||
        dynAlpha(48,155)!=128 || dynAlpha(271,155)!=128) { [] return 3833; }
    [] var style = 0;
    [style] while (style<11) {
        [style] if (style!=4) {
            [dynTestInit,style] if (!dynTestInit(style)) { [] return 3834; }
            [dynSet,style] dynSet(style,0,0,1);
            [dynSet,style] dynSet(style,1,0,3);
            [dynSet,style] dynSet(style,2,0,2);
            [dynSet,style] dynSet(style,3,0,4);
            [dynEvent] dynEvent(192,128,128,270,1000000,7);
            [paintDown] paintDown(48,80,14,3426870,90,0);
            [dynEvent] dynEvent(256,96,128,180,1040000,7);
            [paintMove] paintMove(208,100);
            [pen,dynStroke] if (pen[6]!=90 || !dynStroke[0]) { [] return 3835; }
            [paintUp] var committed = paintUp();
            [style,committed,paintUndo,paintRedo] if (style!=6 && (!committed || !paintUndo() || !paintRedo())) { [style] return 3840+style; }
            [dynReset,style] dynReset(style,-1);
        }
        [style] style = style+1;
    }
    [] return 0;
}

// Verify an asymmetric alpha tip turns with the barrel, and the same
// tangent can come from the stroke itself when the device has no axes.
unverified proc dynTestTip() uses [dynTestInit,msg,msg1,classOf,store32,installTip,dynReset,dynSet,dynEvent,paintDown,paintUp,dynAlpha,paintUndo,paintRedo,setBrushSpacing,paintMove,setBrushStyle] {
    [dynTestInit] if (!dynTestInit(0)) { [] return 3851; }
    [msg,msg1,classOf] var p = msg(msg1(classOf("NSMutableData"),"dataWithLength:",36),"mutableBytes");
    [store32,p] store32(p,12,4278190080);
    [store32,p] store32(p,16,4278190080);
    [store32,p] store32(p,20,4278190080);
    [installTip,p] if (!installTip(p,3,3)) { [] return 3852; }
    [dynReset] dynReset(4,-1);
    [dynSet] dynSet(4,1,0,4);
    [dynEvent] dynEvent(256,0,0,90,1000000,4);
    [paintDown,paintUp,dynAlpha,paintUndo,paintRedo] if (!paintDown(32,42,12,0,100,0) || !paintUp() || !dynAlpha(32,51) ||
        dynAlpha(41,42) || !paintUndo() || !paintRedo()) { [] return 3853; }
    [dynSet] dynSet(4,1,0,6);
    [setBrushSpacing] setBrushSpacing(150);
    [dynEvent] dynEvent(256,0,0,0,2000000,0);
    [paintDown] paintDown(160,32,12,0,100,0);
    [dynEvent] dynEvent(256,0,0,0,2200000,0);
    [paintMove] paintMove(160,140);
    [paintUp,dynAlpha] if (!paintUp() || !dynAlpha(160,41) || dynAlpha(169,32)) { [] return 3854; }
    [dynReset] dynReset(4,-1);
    [setBrushStyle] setBrushStyle(0);
    [] return 0;
}
