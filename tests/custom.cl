// Compare the built-in mask with the independent, finite-domain compiler.
unverified proc customNativeAgreement() uses [brushCompile,brushFormula,brushSourceText,customPending,brushTip,ns,importBrushProgram,msg1,classOf,customPreview,resetBrushProgram] {
    [resetBrushProgram] resetBrushProgram();
    [brushCompile,brushFormula] if (!brushCompile(brushFormula(),0)) { [] return 730; }
    [brushCompile,brushSourceText] if (!brushCompile(brushSourceText(),1)) { [] return 731; }
    [] var y = -100;
    [y] while (y<=100) {
        [] var x = -100;
        [x] while (x<=100) {
            [customPending,x,y,brushTip,customPreview] if (customPending[(y+100)*201+x+100]!=brushTip(x,y) ||
                customPreview(x,y)!=brushTip(x,y)) { [] return 732; }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [importBrushProgram,msg1,classOf,ns,customPreview] if (!importBrushProgram(msg1(classOf("NSURL"),"fileURLWithPath:",ns("brushes/rings.cl"))) ||
        customPreview(0,0)!=255 || customPreview(30,0)) { [] return 733; }
    [importBrushProgram,msg1,classOf,ns,customPreview] if (!importBrushProgram(msg1(classOf("NSURL"),"fileURLWithPath:",ns("brushes/weave.cl"))) ||
        customPreview(0,0) || customPreview(10,0)!=255 || customPreview(0,25)!=130) { [] return 734; }
    [] return 0;
}

unverified proc customInvalid() uses [brushSourceText,brushScan,ns,installBrushProgram,brushCompile,customPreview,msg1,brushError] {
    [brushSourceText] var saved = brushSourceText();
    [installBrushProgram,ns,brushScan] if (installBrushProgram(ns("x==100 && y==100 ? 256 : 222"),0) ||
        brushScan[3]!=3 || brushScan[7]!=100 || brushScan[8]!=100) { [] return 735; }
    [installBrushProgram,ns,brushScan] if (installBrushProgram(ns("x*100000000"),0) ||
        installBrushProgram(ns("x==0 ? 1/x : 1"),0) || installBrushProgram(ns("2147483648"),0) ||
        brushScan[3]!=6 || installBrushProgram(ns("x-x"),0) || brushScan[3]!=5) { [] return 736; }
    [installBrushProgram,ns] if (installBrushProgram(ns("1; return [x] = x"),0) ||
        installBrushProgram(ns("foo(x)"),0) || installBrushProgram(ns("x[0]"),0) ||
        installBrushProgram(ns("x ? 123"),0) || installBrushProgram(ns("(x"),0) ||
        installBrushProgram(ns("unverified proc brushTip() uses [] { [] return 1; }"),1)) { [] return 737; }
    [installBrushProgram,ns,brushScan] if (installBrushProgram(ns("intent BrushTip(x:-100..100,y:-100..100)->0..255{uses[];ensures result==(101);}fn brushTip implements BrushTip{return[]=102;}"),1) ||
        brushScan[3]!=4 || installBrushProgram(ns("intent BrushTip(x:-100..100,y:-100..100)->0..255{uses[];ensures result==(101);}fn brushTip implements BrushTip{return[x]=101;}"),1)) { [] return 738; }
    [installBrushProgram,ns,brushScan] if (installBrushProgram(ns("1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1+1"),0) ||
        brushScan[3]!=2 || installBrushProgram(ns("(((((((((((((((((((((((((((((((((1)))))))))))))))))))))))))))))))))"),0) || brushScan[3]!=2) { [] return 739; }
    [brushCompile,ns] if (!brushCompile(ns("-2147483648 < 0 ? 100 : 0"),0) ||
        !brushCompile(ns("x!=0 && 4/x>0 || y==0 ? 100 : 255"),0) ||
        !brushCompile(ns("x ? 100+x/2 : y ? 90+y%10 : 255"),0)) { [] return 740; }
    [msg1,brushSourceText,saved,customPreview,brushError] if (!msg1(brushSourceText(),"isEqualToString:",saved) ||
        !brushError() || customPreview(10,0)!=255 || customPreview(0,25)!=130) { [] return 741; }
    [] return 0;
}

unverified proc customPixel(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y));
}
unverified proc customStrokes() uses [ns,installBrushProgram,createCanvas,useEnginePreset,setBrushSpacing,setBrushSymmetry,setCustomStrength,setPenPressure,paintDown,paintMove,paintUp,paintUndo,paintRedo,paintDirty,customPixel,layerToggleLock,selectEllipse,deselect,customPreview,customCoverage,brushStyle,state] {
    [createCanvas,useEnginePreset,installBrushProgram,ns,setBrushSpacing,setBrushSymmetry,setCustomStrength,setPenPressure] if (
        createCanvas(101,65,1)!=1 || !useEnginePreset(10) || !installBrushProgram(ns("x<0 ? 255 : 0"),0) ||
        !setBrushSpacing(0) || !setBrushSymmetry(3) || !setCustomStrength(50) || !setPenPressure(256)) { [] return 742; }
    [brushStyle,state,paintDirty,customCoverage,customPreview] if (brushStyle()!=10 || state[26]!=2 || paintDirty() ||
        customPreview(-1,0)!=255 || customPreview(0,0) || customCoverage(0,0,201)!=255 ||
        customCoverage(200,0,201) || customCoverage(1,1,3)<123 || customCoverage(1,1,3)>128) { [] return 743; }
    [paintDown,customPixel,setCustomStrength,paintMove,paintUp] if (!paintDown(10,12,5,16711680,100,0) ||
        customPixel(6,12)!=128*16842752 || customPixel(14,12) || customPixel(94,52)!=128*16842752 ||
        !setCustomStrength(100) || !paintMove(36,12) || !paintUp() || customPixel(18,12)!=128*16842752) { [] return 744; }
    [paintUndo,paintRedo,paintDirty,customPixel] if (!paintUndo() || paintDirty() || customPixel(6,12) ||
        !paintRedo() || customPixel(6,12)!=128*16842752) { [] return 745; }
    [layerToggleLock,setBrushSymmetry,paintDown,paintUp,customPixel] if (!layerToggleLock(0) || !setBrushSymmetry(0) ||
        !paintDown(10,12,10,255,100,0) || !paintUp() || customPixel(6,12)!=128*16777217 || customPixel(2,12)) { [] return 746; }
    [layerToggleLock,selectEllipse,paintDown,paintUp,customPixel,deselect] if (!layerToggleLock(0) || !selectEllipse(10,25,30,45) ||
        !paintDown(30,35,20,255,100,0) || !paintUp() || customPixel(10,25) || customPixel(20,35)!=4278190335 || !deselect()) { [] return 747; }
    [setPenPressure,paintDown,paintUp] if (!setPenPressure(0) || paintDown(50,32,100,0,100,0) || paintUp()) { [] return 748; }
    [setPenPressure,setBrushSpacing,paintDown,paintMove,paintUp,customPixel] if (!setPenPressure(128) ||
        !setBrushSpacing(300) || !paintDown(45,30,5,0,100,0) || !paintMove(82,30) || !paintUp() ||
        customPixel(43,30)!=128*16777216 || customPixel(73,30)!=128*16777216 || customPixel(58,30)) { [] return 749; }
    [setPenPressure] setPenPressure(256);
    [setBrushSpacing] setBrushSpacing(0);
    [] return 0;
}

unverified proc customSettings(defaults,url) uses [newCanvas,installBrushProgram,ns,applyEffectSettings,restoreEffectProfile,effectProfile,storeBrushSettings,readBrushSettings,resetBrushProgram,useEnginePreset,choosePreset,customPreview,exportBrushProgram,importBrushProgram,brushStyle,state,paintDirty,setCustomStrength,brushSourceText,msg1] {
    [newCanvas,installBrushProgram,ns,applyEffectSettings,useEnginePreset] if (newCanvas(128,64)!=1 ||
        !useEnginePreset(10) || !installBrushProgram(ns("y>=0 ? 231 : 1"),0) || !applyEffectSettings(0,64,33)) { [] return 750; }
    [effectProfile] var settings = effectProfile();
    [settings,setCustomStrength,restoreEffectProfile,effectProfile,applyEffectSettings] if (setCustomStrength(0) ||
        setCustomStrength(101) || restoreEffectProfile(settings+128) || restoreEffectProfile(0) ||
        applyEffectSettings(66,42,0) || effectProfile()!=settings) { [] return 751; }
    [storeBrushSettings,defaults,exportBrushProgram,url] if (!storeBrushSettings(defaults) || !exportBrushProgram(url)) { [] return 752; }
    [brushSourceText] var text = brushSourceText();
    [resetBrushProgram,choosePreset,applyEffectSettings,readBrushSettings,defaults] if (!resetBrushProgram() || !choosePreset(1) ||
        !applyEffectSettings(100,1,100) || !readBrushSettings(defaults)) { [] return 753; }
    [brushStyle,state,settings,effectProfile,customPreview] if (brushStyle()!=10 || state[26]!=2 ||
        effectProfile()!=settings || customPreview(0,-1)!=1 || customPreview(1,0)!=231) { [] return 754; }
    [resetBrushProgram,importBrushProgram,url,msg1,brushSourceText,text,paintDirty] if (!resetBrushProgram() ||
        !importBrushProgram(url) || !msg1(text,"isEqualToString:",brushSourceText()) || paintDirty()) { [] return 755; }
    [] return 0;
}

unverified proc checkCustom() uses [customNativeAgreement,customInvalid,customStrokes,customSettings,msg,msg1,msg2,classOf,ns] {
    [customNativeAgreement] var status = customNativeAgreement();
    [status] if (!status) { [customInvalid] status = customInvalid(); }
    [status] if (!status) { [customStrokes] status = customStrokes(); }
    [status] if (status) { [status] return status; }
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [name] if (!name) { [] return 756; }
    [msg,msg1,classOf,name] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",name);
    [msg1,classOf,ns] var root = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build"));
    [msg1,root,name] var url = msg1(root,"URLByAppendingPathComponent:",name);
    [defaults,url,customSettings] status = defaults && url ? customSettings(defaults,url) : 757;
    [msg2,msg,classOf,url] msg2(msg(classOf("NSFileManager"),"defaultManager"),"removeItemAtURL:error:",url,0);
    [msg1,defaults,name] msg1(defaults,"removePersistentDomainForName:",name);
    [msg,defaults] msg(defaults,"release");
    [status] return status;
}
