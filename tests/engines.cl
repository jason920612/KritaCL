// Synthetic monotonic deadlines exercise the production timer without
// sleeps, a window or access to the user's brush preferences.
unverified proc sprayAt(x,y) uses [layerPointer,load32,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y))/16777216;
}

unverified proc checkSprayPrecision() uses [sprayDeposit,createCanvas,setSmudgeLoad,setBrushStyle,setPenPressure,paintDown,paintMove,paintUp,paintDirty,sprayAt,setBrushSpacing,setSprayFlow] {
    [] var i = 0;
    [i] while (i<=65536) {
        [i] var spare = i==65536 ? 16711680 : (i*54173)%16711680;
        [i] var weight = i==65536 ? 25600 : (i*2317)%25601;
        [sprayDeposit,spare,weight] if (sprayDeposit(spare,weight)!=(spare*weight+32768)/65536) { [] return 630; }
        [i] i = i+1;
    }
    [createCanvas,setSmudgeLoad,setBrushStyle,setPenPressure,paintDown,paintMove,paintUp,paintDirty] if (
        createCanvas(96,64,1)!=1 || !setSmudgeLoad(100) || !setBrushStyle(6) || !setPenPressure(0) ||
        paintDown(10,10,5,0,100,0) || paintMove(50,10) || paintUp() || paintDirty()) { [] return 631; }
    [setPenPressure] setPenPressure(256);
    [setSmudgeLoad] setSmudgeLoad(0);
    // A 1.6 px step lands at x=12 after rounding. Releasing there
    // must not stamp the same pixel again just to flush a fraction.
    [setBrushStyle,setSprayFlow,setBrushSpacing,paintDown,paintMove] if (!setBrushStyle(5) ||
        !setSprayFlow(35) || !setBrushSpacing(0) || !paintDown(10,10,8,0,100,0) || !paintMove(12,10)) { [] return 632; }
    [sprayAt] var before = sprayAt(12,10);
    [before,paintUp,sprayAt] if (!before || !paintUp() || sprayAt(12,10)!=before) { [] return 633; }
    [] return 0;
}

unverified proc checkSprayTime() uses [sprayCapture,createCanvas,useEnginePreset,setSprayFlow,paintDown,sprayAt,sprayTick,sprayActive,paintDirty,paintUp,paintUndo,paintRedo,historyCursor,setPenPressure,paintMove,advanceSpray,state,paintInit,controlInit] {
    [createCanvas,useEnginePreset,setSprayFlow] if (createCanvas(97,81,1)!=1 || !useEnginePreset(5) ||
        setSprayFlow(0) || setSprayFlow(101) || !setSprayFlow(35)) { [] return 600; }
    [paintDown,sprayActive,paintDirty,sprayAt] if (!paintDown(48,40,12,16711680,60,0) ||
        !sprayActive() || !paintDirty() || sprayAt(48,40)!=21 || sprayAt(61,40) ||
        sprayAt(54,40)>=21 || sprayAt(54,40)<9) { [] return 601; }
    // With a hardware down, a timeout can detect a missed release.
    // AppKit-only input must continue through a timeout with no mask.
    [sprayCapture] if (!sprayCapture(1,1,1) || !sprayCapture(1,0,1) || sprayCapture(1,0,0) ||
        !sprayCapture(1,1,0) || !sprayCapture(1,0,0) || !sprayCapture(1,6,0) ||
        sprayCapture(0,0,0) || sprayCapture(1,5,0) || sprayCapture(1,2,0)) { [] return 634; }
    // Changing the preference applies to the next stroke. The center
    // keeps its old dose, even after the first scheduled tick.
    [setSprayFlow,sprayTick,sprayAt] if (!setSprayFlow(100) || sprayTick(0) || sprayTick(33333332) ||
        !sprayTick(33333333) || sprayAt(48,40)!=39 || sprayTick(33333333)) { [] return 602; }
    // A one-hour stall must cost at most three pulses.
    [] var now = 3600000000000;
    [now,sprayTick,sprayAt] if (!sprayTick(now) || sprayAt(48,40)!=80 || sprayTick(now)) { [] return 603; }
    [] var i = 0;
    [i] while (i<100) {
        [now] now = now+33333333;
        [sprayTick,now] sprayTick(now);
        [i] i = i+1;
    }
    [sprayAt,paintUp,historyCursor,sprayActive,sprayTick,now] if (sprayAt(48,40)!=153 || sprayAt(60,40)<4 ||
        sprayAt(60,40)>=sprayAt(54,40) || !paintUp() || historyCursor[1]!=1 || sprayActive() || sprayTick(now+999999999)) { [] return 604; }
    [paintUndo,paintDirty,sprayAt,paintRedo] if (!paintUndo() || paintDirty() || sprayAt(48,40) ||
        !paintRedo() || sprayAt(48,40)!=153 || !paintUndo()) { [] return 605; }
    [setPenPressure,paintDown,sprayTick,paintUp,paintDirty] if (!setPenPressure(0) ||
        paintDown(48,40,8,0,100,0) || sprayTick(1) || sprayTick(40000000) || paintUp() || paintDirty()) { [] return 606; }
    [controlInit,paintInit] controlInit(paintInit(),900,580);
    [state] state[10] = 1;
    [setPenPressure,paintDown,advanceSpray,sprayAt] if (!setPenPressure(128) || !paintDown(48,40,8,0,100,0) ||
        sprayAt(48,40)!=50 || advanceSpray(1,1) || advanceSpray(33333334,1)!=2) { [] return 607; }
    [paintMove,advanceSpray,sprayAt,state,sprayActive,paintUndo,paintDirty] if (!paintMove(70,40) || advanceSpray(100000000,1) ||
        advanceSpray(200000000,0)!=1 || !sprayAt(70,40) || state[10] || sprayActive() || !paintUndo() || paintDirty()) { [] return 608; }
    [setPenPressure] setPenPressure(256);
    [] return 0;
}

unverified proc checkSprayMasks() uses [createCanvas,setBrushSymmetry,paintDown,paintUp,sprayAt,paintUndo,selectEllipse,deselect,layerToggleLock,layerPointer,load32,rasterOffset,paintDirty,layerSlot,stackInfo,state,paintMove,setBrushSpacing,setSprayFlow,setBrushStyle] {
    [createCanvas,setBrushSymmetry,setBrushStyle,setSprayFlow] if (createCanvas(65,65,1)!=1 ||
        !setBrushStyle(5) || !setSprayFlow(100) || !setBrushSymmetry(3)) { [] return 609; }
    [paintDown,paintUp,sprayAt,paintUndo] if (!paintDown(32,32,8,255,100,0) || !paintUp() ||
        sprayAt(32,32)!=100 || sprayAt(31,31)!=sprayAt(33,33) || sprayAt(31,31)>=100 || !paintUndo()) { [] return 610; }
    [selectEllipse,paintDown,paintUp,sprayAt] if (!selectEllipse(3,3,17,17) ||
        !paintDown(54,54,15,255,100,0) || !paintUp() || sprayAt(10,10)!=100 || sprayAt(54,54) ||
        sprayAt(3,3) || sprayAt(17,17) || sprayAt(54,10) || sprayAt(10,54)) { [] return 611; }
    [deselect] deselect();
    [layerToggleLock,paintDown,paintUp,sprayAt,load32,layerPointer,rasterOffset] if (!layerToggleLock(0) ||
        !paintDown(10,10,14,16711680,100,0) || !paintUp() || sprayAt(10,10)!=100 ||
        load32(layerPointer(0),rasterOffset(10,10))/65536%256!=39 || sprayAt(54,10)) { [] return 612; }
    [paintUndo,paintDirty] if (!paintUndo() || !paintUndo() || !paintUndo() || paintDirty()) { [] return 613; }
    [layerSlot,stackInfo] stackInfo[1202] = layerSlot(0)+1;
    [] var style = 5;
    [style] while (style<=10) {
        [setBrushStyle,style,paintDown,paintMove,paintUp,paintDirty] if (!setBrushStyle(style) ||
            paintDown(10,10,8,0,100,0) || paintMove(16,10) || paintUp() || paintDirty()) { [] return 614; }
        [style] style = style+1;
    }
    [stackInfo] stackInfo[1202] = 0;
    [setBrushStyle,setBrushSymmetry,setBrushSpacing,paintDown,paintMove,paintUp,sprayAt] if (!setBrushStyle(5) ||
        !setBrushSymmetry(0) || !setBrushSpacing(200) || !paintDown(4,5,3,0,100,0) ||
        !paintMove(21,5) || !paintUp() || sprayAt(10,5) || sprayAt(16,5)!=100 || sprayAt(21,5)) { [] return 615; }
    [setBrushSpacing] setBrushSpacing(0);
    [state] state[10] = 0;
    [] return 0;
}

// Compare a 100-pixel stroke with the exact same path in 100 events.
unverified proc checkSprayPath() uses [createCanvas,paintDown,paintMove,paintUp,layerPointer,load32,rasterOffset,setBrushStyle,setSprayFlow,setBrushSymmetry,setBrushSpacing] {
    [createCanvas,setBrushStyle,setSprayFlow,setBrushSymmetry,setBrushSpacing] if (createCanvas(127,64,1)!=1 ||
        !setBrushStyle(5) || !setSprayFlow(35) || !setBrushSymmetry(0) || !setBrushSpacing(0)) { [] return 616; }
    [paintDown,paintMove,paintUp] if (!paintDown(12,16,10,8067205,78,0) || !paintMove(112,16) ||
        !paintUp() || !paintDown(12,48,10,8067205,78,0)) { [] return 617; }
    [] var x = 13;
    [x] while (x<=112) { [paintMove,x] paintMove(x,48); [x] x = x+1; }
    [paintUp] if (!paintUp()) { [] return 618; }
    [layerPointer] var ptr = layerPointer(0);
    [] var y = 0;
    [y] while (y<32) {
        [] x = 0;
        [x] while (x<127) {
            [load32,ptr,rasterOffset,x,y] if (load32(ptr,rasterOffset(x,y))!=load32(ptr,rasterOffset(x,y+32))) { [] return 619; }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 0;
}

unverified proc engineProfileRoundTrip(defaults) uses [useEnginePreset,applyEngineSettings,encodeBrushProfile,engineProfile,restoreEngineProfile,setPressureCurve,setSmoothLevel,setBrushSpacing,setBrushSymmetry,storeBrushSettings,readBrushSettings,choosePreset,state,brushStyle,decodeBrushProfile,paintDirty,projectDirty,setBrushStyle] {
    [defaults,applyEngineSettings,setPressureCurve,setSmoothLevel,setBrushSpacing,setBrushSymmetry] if (!defaults ||
        !applyEngineSettings(1,100,0) || !setPressureCurve(2) || !setSmoothLevel(2) ||
        !setBrushSpacing(300) || !setBrushSymmetry(3)) { [] return 620; }
    [engineProfile] var packed = engineProfile();
    [restoreEngineProfile,packed,engineProfile,applyEngineSettings] if (restoreEngineProfile(-1) || restoreEngineProfile(packed+4) ||
        restoreEngineProfile(packed+2048) || restoreEngineProfile(packed+8192) || restoreEngineProfile(packed+32768*101) ||
        restoreEngineProfile(packed*2) || applyEngineSettings(50,70,-1) || applyEngineSettings(100,101,60) ||
        engineProfile()!=packed) { [] return 621; }
    [] var style = 5;
    [style] while (style<=10) {
        [useEnginePreset,style] if (!useEnginePreset(style)) { [] return 622; }
        [state] state[1] = 15668754;
        [encodeBrushProfile] var saved = encodeBrushProfile();
        [storeBrushSettings,defaults,choosePreset,applyEngineSettings,setBrushSymmetry,setBrushSpacing,setSmoothLevel,setPressureCurve] if (
            !storeBrushSettings(defaults) || !choosePreset(2) || !applyEngineSettings(100,10,100) || !setBrushSymmetry(0) ||
            !setBrushSpacing(0) || !setSmoothLevel(0) || !setPressureCurve(0)) { [] return 623; }
        [readBrushSettings,defaults,engineProfile,packed,encodeBrushProfile,saved,style,brushStyle,state] if (
            !readBrushSettings(defaults) || engineProfile()!=packed || encodeBrushProfile()!=saved ||
            brushStyle()!=style || state[26]!=(style>=8 ? 2 : 1)) { [] return 624; }
        [style] style = style+1;
    }
    [setBrushStyle,useEnginePreset,brushStyle,decodeBrushProfile] if (setBrushStyle(11) || useEnginePreset(4) ||
        useEnginePreset(11) || decodeBrushProfile((30*16384+129)*16777216) || brushStyle()!=10) { [] return 625; }
    // Legacy style 2 had a soft edge. It must not activate the timer.
    [decodeBrushProfile,brushStyle,state] if (!decodeBrushProfile((12*16384+10*128+55)*16777216+65535) ||
        brushStyle()!=2 || state[26] || state[0]!=10 || state[1]!=65535 || state[2]!=55) { [] return 626; }
    [paintDirty,projectDirty] if (paintDirty() || projectDirty()) { [] return 627; }
    [] return 0;
}

unverified proc checkEngineProfile() uses [newCanvas,msg,msg1,classOf,engineProfileRoundTrip] {
    [newCanvas] if (newCanvas(64,48)!=1) { [] return 628; }
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [name] if (!name) { [] return 629; }
    [msg,msg1,classOf,name] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",name);
    [engineProfileRoundTrip,defaults] var status = engineProfileRoundTrip(defaults);
    [msg1,defaults,name] msg1(defaults,"removePersistentDomainForName:",name);
    [msg,defaults] msg(defaults,"release");
    [status] return status;
}

unverified proc testEngines() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,checkBrushUI,checkPencil,checkSmudge,checkSprayPrecision,checkSprayTime,checkSprayMasks,checkSprayPath,checkEngineProfile,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [checkBrushUI] var status = checkBrushUI();
    [status] if (!status) { [checkPencil] status = checkPencil(); }
    [status] if (!status) { [checkSmudge] status = checkSmudge(); }
    [status] if (!status) { [checkSprayPrecision] status = checkSprayPrecision(); }
    [status] if (!status) { [checkSprayTime] status = checkSprayTime(); }
    [status] if (!status) { [checkSprayMasks] status = checkSprayMasks(); }
    [status] if (!status) { [checkSprayPath] status = checkSprayPath(); }
    [status] if (!status) { [checkEngineProfile] status = checkEngineProfile(); }
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Airbrush timing, color smudge, pencil pressure, presets, settings and dock OK\n"); }
    else { [put] put("Brush test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
