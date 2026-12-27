// Original presets. Two share a PNG tip and repeating cloth pattern.
// The single preset has linear size and opacity curves for measurement.
unverified proc kpSampleXML(which) uses [] {
    [which] if (which==0) { [] return "<Preset name='Tide Ink' paintopid='paintbrush'><param name='paintop' type='string'><![CDATA[paintbrush]]></param><param name='CompositeOp' type='string'><![CDATA[normal]]></param><param name='OpacityValue' type='string'><![CDATA[0.8]]></param><param name='FlowValue' type='string'><![CDATA[1]]></param><param name='SizeValue' type='string'><![CDATA[1]]></param><param name='PaintOpAction' type='string'><![CDATA[2]]></param><param name='PressureSize' type='string'><![CDATA[true]]></param><param name='SizeUseCurve' type='string'><![CDATA[true]]></param><param name='SizeSensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureOpacity' type='string'><![CDATA[true]]></param><param name='OpacityUseCurve' type='string'><![CDATA[true]]></param><param name='OpacitySensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureFlow' type='string'><![CDATA[false]]></param><param name='FlowUseCurve' type='string'><![CDATA[false]]></param><param name='brush_definition' type='string'><![CDATA[<Brush useAutoSpacing='0' angle='0' spacing='0.25' density='1' BrushVersion='2' type='auto_brush' randomness='0'><MaskGenerator spikes='2' hfade='1' ratio='1' diameter='40' id='default' type='circle' antialiasEdges='0' vfade='1'/></Brush>]]></param></Preset>"; }
    [which] if (which==1) { [] return "<Preset name='Cove Weave' paintopid='paintbrush'><param name='paintop' type='string'><![CDATA[paintbrush]]></param><param name='CompositeOp' type='string'><![CDATA[normal]]></param><param name='OpacityValue' type='string'><![CDATA[1]]></param><param name='FlowValue' type='string'><![CDATA[1]]></param><param name='SizeValue' type='string'><![CDATA[1]]></param><param name='PaintOpAction' type='string'><![CDATA[2]]></param><param name='PressureSize' type='string'><![CDATA[true]]></param><param name='SizeUseCurve' type='string'><![CDATA[true]]></param><param name='SizeSensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureOpacity' type='string'><![CDATA[false]]></param><param name='OpacityUseCurve' type='string'><![CDATA[false]]></param><param name='OpacitySensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureFlow' type='string'><![CDATA[false]]></param><param name='FlowUseCurve' type='string'><![CDATA[false]]></param><param name='brush_definition' type='string'><![CDATA[<Brush type='png_brush' filename='cove.png' scale='1' spacing='0.28' useAutoSpacing='0' angle='0' BrushVersion='2' ColorAsMask='1'/>]]></param><param name='Texture/Pattern/Enabled' type='string'><![CDATA[true]]></param><param name='Texture/Pattern/PatternFileName' type='string'><![CDATA[weave.png]]></param><param name='Texture/Pattern/Name' type='string'><![CDATA[weave]]></param><param name='Texture/Pattern/Scale' type='string'><![CDATA[1]]></param><param name='Texture/Pattern/TexturingMode' type='string'><![CDATA[0]]></param><param name='Texture/Strength/Value' type='string'><![CDATA[0.7]]></param><param name='Texture/Strength/UseCurve' type='string'><![CDATA[false]]></param></Preset>"; }
    [] return "<Preset name='Cove Trail' paintopid='paintbrush'><param name='paintop' type='string'><![CDATA[paintbrush]]></param><param name='CompositeOp' type='string'><![CDATA[normal]]></param><param name='OpacityValue' type='string'><![CDATA[1]]></param><param name='FlowValue' type='string'><![CDATA[1]]></param><param name='SizeValue' type='string'><![CDATA[1]]></param><param name='PaintOpAction' type='string'><![CDATA[2]]></param><param name='PressureSize' type='string'><![CDATA[false]]></param><param name='SizeUseCurve' type='string'><![CDATA[false]]></param><param name='SizeSensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureOpacity' type='string'><![CDATA[true]]></param><param name='OpacityUseCurve' type='string'><![CDATA[true]]></param><param name='OpacitySensor' type='string'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,0;1,1;</curve></params>]]></param><param name='PressureFlow' type='string'><![CDATA[false]]></param><param name='FlowUseCurve' type='string'><![CDATA[false]]></param><param name='brush_definition' type='string'><![CDATA[<Brush type='png_brush' filename='cove.png' scale='0.75' spacing='1.25' useAutoSpacing='0' angle='0' BrushVersion='2' ColorAsMask='1'/>]]></param><param name='Texture/Pattern/Enabled' type='string'><![CDATA[true]]></param><param name='Texture/Pattern/PatternFileName' type='string'><![CDATA[weave.png]]></param><param name='Texture/Pattern/Name' type='string'><![CDATA[weave]]></param><param name='Texture/Pattern/Scale' type='string'><![CDATA[2]]></param><param name='Texture/Pattern/TexturingMode' type='string'><![CDATA[0]]></param><param name='Texture/Strength/Value' type='string'><![CDATA[0.5]]></param><param name='Texture/Strength/UseCurve' type='string'><![CDATA[false]]></param></Preset>";
}

unverified proc kpTestBegin() uses [host,msg,classOf,graphicsInit,paintInit,controlInit] {
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 0; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [] return 1;
}

unverified proc kpWriteFixture(name,data) uses [msg2,ns] {
    [msg2,data,ns,name] return msg2(data,"writeToFile:atomically:",ns(name),1);
}

unverified proc testKpp() uses [cocoaInit,msg,classOf,kpTestBegin,checkKppContainer,checkKppParse,put,num,msg1,msg4,kpCheckLibrary,msg2,kpCheckMaps] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [kpTestBegin] if (!kpTestBegin()) { [] return 2; }
    [checkKppContainer] var status = checkKppContainer();
    [status] if (!status) { [checkKppParse] status = checkKppParse(); }
    [status] if (!status) { [kpCheckMaps] status = kpCheckMaps(); }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg4,manager,base] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",base,0,0,0)) { [] return 3; }
    [msg1,msg,classOf,token] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",token);
    [status] if (!status) { [kpCheckLibrary,base,defaults] status = kpCheckLibrary(base,defaults); }
    [msg1,defaults,token] msg1(defaults,"removePersistentDomainForName:",token);
    [msg,defaults] msg(defaults,"release");
    [msg2,manager,base] msg2(manager,"removeItemAtURL:error:",base,0);
    [msg,pool] msg(pool,"drain");
    [status] if (status) { [put] put("KPP failure "); [num,status] num(status); [put] put("\n"); [] return 1; }
    [put] put("KPP 2.2/5.0, bundle validation, masks, pressure, preview, restore and failure handling OK\n");
    [] return 0;
}

// A paired-leaf silhouette with a negative vein, plus a separate
// seamless two-thread twill. Generate every pixel in Codelang.
unverified proc kpDemoMap(pattern) uses [msg1,classOf,msg,store32,oraPNG,snapshot] {
    [pattern] var side = pattern ? 12 : 48;
    [msg1,classOf,side] var data = msg1(classOf("NSMutableData"),"dataWithLength:",side*side*4);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [] var i = 0;
    [i,side] while (i<side*side) {
        [i,side] var x = i%side;
        [i,side] var y = i/side;
        [x,y] var a = x-y;
        [x,y] var b = x+y-47;
        [a,b] var inside = a*a+2*b*b+45*(b<0 ? -b : b)<1770;
        [inside,b,a] var ink = inside && (b>1 || b< -1 || a>12 || a< -24);
        [x,y] var thread = (x/3+y/3)%2 ? x%3 : y%3;
        [pattern,thread,ink] var gray = pattern ? (thread==0 ? 24 : thread==1 ? 151 : 255) : ink ? 0 : 255;
        [store32,p,i,gray] store32(p,i*4,4278190080+gray*65793);
        [i] i = i+1;
    }
    [oraPNG,snapshot,p,side] return oraPNG(snapshot(p,side,side));
}

unverified proc kpDemoRecord(which,files) uses [kppParse,ns,kpSampleXML,msg,classOf,kpResolve,kpValid] {
    [kppParse,ns,kpSampleXML,which] var record = kppParse(ns(kpSampleXML(which)));
    [msg,classOf] var cache = msg(classOf("NSMutableDictionary"),"dictionary");
    [record,kpResolve,files,cache,kpValid] if (!record || kpResolve(record,files,cache,0) || kpResolve(record,files,cache,1) || !kpValid(record)) { [] return 0; }
    [record] return record;
}

unverified proc kpDemoCover(record,which) uses [msg1,classOf,msg,kpSwatch,load32,brushMix,store32,oraPNG,snapshot] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",160000);
    [msg,data] var pixels = msg(data,"mutableBytes");
    [kpSwatch,record] var stroke = kpSwatch(record,204,66);
    [msg,stroke] var band = msg(stroke,"bytes");
    [pixels,band] if (!pixels || !band) { [] return 0; }
    [which] var accent = which==0 ? 4285129183 : which==1 ? 4294283359 : 4294212251;
    [] var i = 0;
    [i] while (i<40000) {
        [i] var x = i%200-100;
        [i] var y = i/200-100;
        [x,y] var u = 102+(x*4-y*3)/5;
        [y,x] var v = 33+(y*4+x*3)/5;
        [u,v,load32,band] var alpha = u>=0 && u<204 && v>=0 && v<66 ? load32(band,4*(v*204+u)) : 0;
        [brushMix,y] var base = brushMix(4279510060,4280962920,100-y);
        [x,y] var d = x*x+y*y;
        [d] if (d>7920 && d<=8150) { [brushMix,base,accent] base = brushMix(base,accent,86); }
        [x,y] if ((x-61)*(x-61)+(y-60)*(y-60)<74) { [accent] base = accent; }
        [brushMix,base,accent,alpha] var value = brushMix(base,accent,alpha);
        [store32,pixels,i,value] store32(pixels,i*4,value);
        [i] i = i+1;
    }
    [oraPNG,snapshot,pixels] return oraPNG(snapshot(pixels,200,200));
}

unverified proc kpDemoPreset(which,files) uses [kpDemoRecord,kppFixturePreview,kpSampleXML,kpDemoCover] {
    [kpDemoRecord,which,files] var record = kpDemoRecord(which,files);
    [record] if (!record) { [] return 0; }
    [kppFixturePreview,kpSampleXML,which,kpDemoCover,record] return kppFixturePreview(kpSampleXML(which),1,kpDemoCover(record,which));
}

// The manifest carries the standard resource identifier used by Krita.
unverified proc kpManifestEntry(xml,category,name,data) uses [symbol,msg1,classOf,msg,abiCall,capture,put,load32,num,finish,ns] {
    [symbol] var fnPtr = symbol("CC_MD5");
    [msg1,classOf] var digest = msg1(classOf("NSMutableData"),"dataWithLength:",19);
    [msg,digest] var p = msg(digest,"mutableBytes");
    [data,fnPtr,p,abiCall,msg] if (!data || !fnPtr || !p || !abiCall(fnPtr,msg(data,"bytes"),msg(data,"length"),p,0,0,0,0)) { [] return 0; }
    [capture] capture();
    [put] put("<manifest:file-entry manifest:media-type='");
    [put,category] put(category);
    [put] put("' manifest:full-path='");
    [put,name] put(name);
    [put] put("' manifest:md5sum='");
    [] var i = 0;
    [i] while (i<32) {
        [load32,p,i] var octet = load32(p,i/2)%256;
        [i,octet] var digit = i%2 ? octet%16 : octet/16;
        [digit] if (digit<10) { [num,digit] num(digit); }
        else { [put,digit] put(digit==10 ? "a" : digit==11 ? "b" : digit==12 ? "c" : digit==13 ? "d" : digit==14 ? "e" : "f"); }
        [i] i = i+1;
    }
    [put] put("'/>");
    [msg1,xml,finish,ns] msg1(xml,"appendString:",ns(finish()));
    [] return 1;
}

unverified proc kpDemoBundle(mixed) uses [msg,classOf,kpDemoMap,kpSet,kpDemoPreset,kpDemoCover,kpDemoRecord,msg1,ns,kpManifestEntry,zipEntry,kppFixture,zipFinish] {
    [msg,classOf] var files = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpDemoMap] var tip = kpDemoMap(0);
    [kpDemoMap] var texture = kpDemoMap(1);
    [kpSet,files,tip] kpSet(files,"brushes/cove.png",tip);
    [kpSet,files,texture] kpSet(files,"patterns/weave.png",texture);
    [kpDemoPreset,files] var first = kpDemoPreset(1,files);
    [kpDemoPreset,files] var second = kpDemoPreset(2,files);
    [kpDemoCover,kpDemoRecord,files] var preview = kpDemoCover(kpDemoRecord(1,files),1);
    [msg1,classOf,ns] var xml = msg1(classOf("NSMutableString"),"stringWithString:",ns("<manifest:manifest xmlns:manifest='urn:oasis:names:tc:opendocument:xmlns:manifest:1.0' manifest:version='1.2'><manifest:file-entry manifest:full-path='/' manifest:media-type='application/x-krita-resourcebundle'/>"));
    [kpManifestEntry,xml,tip,texture,first,second] if (!kpManifestEntry(xml,"brushes","brushes/cove.png",tip) ||
        !kpManifestEntry(xml,"patterns","patterns/weave.png",texture) ||
        !kpManifestEntry(xml,"paintoppresets","paintoppresets/Cove_Weave.kpp",first) ||
        !kpManifestEntry(xml,"paintoppresets","paintoppresets/Cove_Trail.kpp",second)) { [] return 0; }
    [mixed,kpDemoPreset] var tide = mixed==2 ? kpDemoPreset(0,0) : 0;
    [mixed,kpManifestEntry,xml,tide] if (mixed==2 && !kpManifestEntry(xml,"paintoppresets","paintoppresets/Tide_Ink.kpp",tide)) { [] return 0; }
    [msg1,xml,ns] msg1(xml,"appendString:",ns("</manifest:manifest>"));
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("application/x-krita-resourcebundle"),"dataUsingEncoding:",4);
    [msg1,ns] var info = msg1(ns("<meta:meta xmlns:meta='urn:oasis:names:tc:opendocument:xmlns:meta:1.0' xmlns:dc='http://purl.org/dc/elements/1.1/'><meta:generator>KritaCL</meta:generator><meta:bundle-version>1</meta:bundle-version><dc:author>KritaCL</dc:author><dc:title>Cove</dc:title><dc:description>Two pixel brushes sharing a leaf and a woven texture</dc:description></meta:meta>"),"dataUsingEncoding:",4);
    [zipEntry,archive,dir,mime,msg1,xml,info,preview,tip,texture,first,second] if (!zipEntry(archive,dir,"mimetype",mime) || !zipEntry(archive,dir,"META-INF/manifest.xml",msg1(xml,"dataUsingEncoding:",4)) ||
        !zipEntry(archive,dir,"meta.xml",info) || !zipEntry(archive,dir,"preview.png",preview) ||
        !zipEntry(archive,dir,"brushes/cove.png",tip) || !zipEntry(archive,dir,"patterns/weave.png",texture) ||
        !zipEntry(archive,dir,"paintoppresets/Cove_Weave.kpp",first) || !zipEntry(archive,dir,"paintoppresets/Cove_Trail.kpp",second)) { [] return 0; }
    [mixed] if (mixed==1) {
        [kppFixture] var bad = kppFixture("<Preset name='Unknown' paintopid='unavailable'/>",1);
        [zipEntry,archive,dir,mime,bad] if (!zipEntry(archive,dir,"paintoppresets/bad.kpp",mime) || !zipEntry(archive,dir,"paintoppresets/unknown.kpp",bad)) { [] return 0; }
    }
    [mixed,zipEntry,archive,dir,tide] if (mixed==2 && !zipEntry(archive,dir,"paintoppresets/Tide_Ink.kpp",tide)) { [] return 0; }
    [zipFinish,archive,dir,mixed] return zipFinish(archive,dir,mixed==2 ? 9 : 8+2*mixed) ? archive : 0;
}

unverified proc makeKppDemo() uses [cocoaInit,msg,classOf,kpTestBegin,kpDemoPreset,kpDemoBundle,kppXML,kppBundle,kpWriteFixture,put,msg1,kpProof,msg2] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [kpTestBegin] if (!kpTestBegin()) { [] return 2; }
    [kpDemoPreset] var single = kpDemoPreset(0,0);
    [kpDemoBundle] var bundle = kpDemoBundle(0);
    [kppXML,single,kppBundle,bundle] if (!kppXML(single) || !kppBundle(bundle)) { [] return 3; }
    [kpWriteFixture,single,bundle,kpDemoBundle] if (!kpWriteFixture("build/tide.kpp",single) || !kpWriteFixture("build/cove.bundle",bundle) ||
        !kpWriteFixture("build/Studio.bundle",kpDemoBundle(2))) { [] return 4; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var sheet = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [kpProof,sheet,single,bundle] var ok = kpProof(sheet,single,bundle);
    [msg2,manager,sheet] msg2(manager,"removeItemAtURL:error:",sheet,0);
    [ok] if (!ok) { [] return 5; }
    [msg,pool] msg(pool,"drain");
    [put] put("Wrote build/tide.kpp, build/cove.bundle, build/Studio.bundle and build/kpp.png\n");
    [] return 0;
}

unverified proc kpSampleAlpha(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y))/16777216;
}

unverified proc kpCheckPressure() uses [newCanvas,kpUse,brushStyle,state,brushSpacing,setSmoothLevel,setBrushSymmetry,setPressureCurve,setPenPressure,paintDown,pen,kpDiameter,paintMove,paintUp,kpSampleAlpha,paintUndo,paintRedo] {
    [newCanvas,kpUse] if (newCanvas(320,300)!=1 || !kpUse(0,0)) { [] return 7210; }
    [brushStyle,state,brushSpacing] if (brushStyle()!=11 || state[0]!=20 || state[2]!=80 || brushSpacing()!=25 || state[3]) { [] return 7211; }
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPressureCurve] setPressureCurve(0);
    [] var i = 1;
    [i] while (i<=4) {
        [i] var y = i*70-30;
        [setPenPressure,i] setPenPressure(i*64);
        [paintDown,y,pen,i,kpDiameter] if (!paintDown(40,y,20,0,80,0) || pen[14]!=i*640 || kpDiameter(0,20,i*64)!=i*10) { [] return 7212; }
        [paintMove,y] paintMove(280,y);
        [paintUp,kpSampleAlpha,y,i] if (!paintUp() || kpSampleAlpha(160,y)!=51*i || kpSampleAlpha(160,y+5*i)!=51*i ||
            kpSampleAlpha(160,y-5*i) || kpSampleAlpha(160,y+5*i+1)) { [] return 7213; }
        [i] i = i+1;
    }
    [paintUndo,kpSampleAlpha,paintRedo] if (!paintUndo() || kpSampleAlpha(160,250) || !paintRedo() || kpSampleAlpha(160,250)!=204) { [] return 7214; }
    [paintDown,paintUp,kpSampleAlpha,paintUndo] if (!paintDown(160,250,20,0,100,1) || !paintUp() || kpSampleAlpha(160,250) || !paintUndo()) { [] return 7215; }
    [setPenPressure] setPenPressure(0);
    [paintDown] paintDown(40,75,20,0,80,0);
    [setPenPressure] setPenPressure(256);
    [paintMove] paintMove(280,75);
    [paintUp,kpSampleAlpha] if (!paintUp() || kpSampleAlpha(40,75) || kpSampleAlpha(100,75)>=kpSampleAlpha(200,75)) { [] return 7216; }
    [] return 0;
}

unverified proc kpCheckLibrary(base,defaults) uses [msg1,ns,msg,classOf,kpShelfLoad,kpCount,store32,installTip,tipReady,kpDemoPreset,msg2,kpImportURL,oraIs,kpText,kpAt,brushStyle,kpCheckPressure,kpDemoBundle,kpLibrary,kpResult,kpData,kpInt,kpUse,state,brushSpacing,kpPreview,kpNib,msgV,vec,kpPicker,kpLogView,useSavedTip,kpSwatch,setBrushSpacing,storeBrushSettings,setBrushStyle,readBrushSettings,kpTexture,newCanvas,paintDown,paintUp,kpSampleAlpha,kpShape,kpRemove,kpImport,kppFixture,kpSampleXML,kppParse,kpResolve,readBoundedFile,dynSet,dynGet,dynProfile,dynNamedKey] {
    [msg1,base,ns] var shelf = msg1(base,"URLByAppendingPathComponent:",ns("brushes.plist"));
    [msg1,base,ns] var src = msg1(base,"URLByAppendingPathComponent:",ns("tide.kpp"));
    [msg1,base,ns] var pack = msg1(base,"URLByAppendingPathComponent:",ns("cove.bundle"));
    [msg,classOf] var report = msg(classOf("NSMutableString"),"string");
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [kpShelfLoad,shelf,kpCount] if (!kpShelfLoad(shelf) || kpCount()) { [] return 7220; }
    [msg1,classOf] var bytes = msg1(classOf("NSMutableData"),"dataWithLength:",16);
    [msg,bytes] var p = msg(bytes,"mutableBytes");
    [store32,p] store32(p,0,4278190080);
    [installTip,p,tipReady] if (!installTip(p,2,2) || !tipReady()) { [] return 7221; }
    [kpDemoPreset] var single = kpDemoPreset(0,0);
    [msg2,single,src,kpImportURL,shelf,report,kpCount,oraIs,kpText,kpAt,brushStyle] if (!msg2(single,"writeToURL:atomically:",src,1) || kpImportURL(src,shelf,report)!=1 ||
        kpCount()!=1 || !oraIs(kpText(kpAt(0),"name"),"Tide Ink") || brushStyle()!=4) { [] return 7222; }
    [kpCheckPressure] var status = kpCheckPressure();
    [status] if (status) { [status] return status; }
    [kpDemoBundle] var bundle = kpDemoBundle(1);
    [msg2,bundle,pack,kpImportURL,shelf,report,kpCount,brushStyle,kpLibrary,msg1,ns] if (!msg2(bundle,"writeToURL:atomically:",pack,1) || kpImportURL(pack,shelf,report)!=2 ||
        kpCount()!=3 || brushStyle()!=11 || kpLibrary[1]!=1 || !msg1(report,"containsString:",ns("bad.kpp")) ||
        !msg1(report,"containsString:",ns("unavailable"))) { [] return 7223; }
    [kpImportURL,src,shelf,report,pack,kpCount,msg1,ns,kpResult] if (kpImportURL(src,shelf,report) || kpImportURL(pack,shelf,report) || kpCount()!=3 ||
        !msg1(report,"containsString:",ns(kpResult(6)))) { [] return 7224; }
    [kpAt] var a = kpAt(1);
    [kpAt] var b = kpAt(2);
    [oraIs,kpText,a,b,kpData,kpInt] if (!oraIs(kpText(a,"name"),"Cove Trail") || !oraIs(kpText(b,"name"),"Cove Weave") ||
        !kpData(a,"tipMask") || !kpData(a,"patternMask") ||
        kpData(a,"tipMask")!=kpData(b,"tipMask") || kpData(a,"patternMask")!=kpData(b,"patternMask") ||
        kpInt(a,"diameter")!=36 || kpInt(b,"diameter")!=48) { [] return 7225; }
    [kpUse,state,brushSpacing,kpPreview,b,kpNib] if (!kpUse(1,0) || state[0]!=18 || brushSpacing()!=125 || !kpPreview(b) ||
        kpNib[1]!=36 || kpNib[3]!=48 || kpNib[6]!=12 || kpNib[2]!=200) { [] return 7226; }
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,452,190)),"autorelease");
    [kpPicker,view] var picker = kpPicker(view,1,154);
    [kpLogView,view,report,msg,picker,msg1] if (!kpLogView(view,report) || msg(picker,"numberOfItems")!=3 || msg(picker,"indexOfSelectedItem")!=1 ||
        !msg(msg1(picker,"itemAtIndex:",2),"image")) { [] return 7227; }
    [dynSet] dynSet(11,1,0,4);
    [dynSet] dynSet(11,1,2,120);
    [kpUse,tipReady,useSavedTip,brushStyle] if (!kpUse(2,0) || !tipReady() || !useSavedTip() || brushStyle()!=4 || !kpUse(2,0)) { [] return 7228; }
    [dynGet] if (dynGet(11,1,0) || dynGet(11,1,2)!=64) { [] return 7250; }
    [dynSet] dynSet(11,3,0,1);
    [dynSet] dynSet(11,3,3,96);
    [kpSwatch,b] var before = kpSwatch(b,192,44);
    [state] state[0] = 15;
    [state] state[2] = 76;
    [setBrushSpacing] setBrushSpacing(72);
    [storeBrushSettings,defaults,msg2,manager,src,pack,kpShelfLoad,kpCount,brushStyle,setBrushStyle,shelf,readBrushSettings] if (!storeBrushSettings(defaults) || !msg2(manager,"removeItemAtURL:error:",src,0) ||
        !msg2(manager,"removeItemAtURL:error:",pack,0) || !kpShelfLoad(src) || kpCount() ||
        brushStyle()!=0 || setBrushStyle(11) || !kpShelfLoad(shelf) || !readBrushSettings(defaults)) { [] return 7229; }
    [brushStyle,state,brushSpacing,kpLibrary,dynGet,kpUse] if (brushStyle()!=11 || state[0]!=15 || state[2]!=76 || brushSpacing()!=72 || kpLibrary[1]!=3 ||
        dynGet(11,3,0)!=1 || dynGet(11,3,3)!=96 || dynGet(11,1,0) ||
        !kpUse(1,0) || dynGet(11,1,0)!=4 || dynGet(11,1,2)!=120 || dynGet(11,3,0) ||
        !kpUse(2,0) || dynGet(11,3,0)!=1 || dynGet(11,3,3)!=96) { [] return 7251; }
    [kpCount,msg1,before,kpSwatch,kpAt,tipReady] if (kpCount()!=3 || !msg1(before,"isEqualToData:",kpSwatch(kpAt(2),192,44)) || !tipReady()) { [] return 7230; }
    [kpUse,kpTexture] if (!kpUse(2,0) || kpTexture(0,1,1,255)==kpTexture(0,2,2,255) ||
        kpTexture(0,3,6,255)!=kpTexture(0,15,18,255)) { [] return 7231; }
    [] var x = 28;
    [] var y = 25;
    [newCanvas,paintDown,paintUp,kpSampleAlpha,x,y,kpTexture,kpShape] if (newCanvas(128,96)!=1 || !paintDown(24,24,24,0,100,0) || !paintUp() ||
        !kpSampleAlpha(x,y) || kpSampleAlpha(x,y)!=kpTexture(0,x,y,kpShape(0,48,x-24,y-24)) ||
        kpSampleAlpha(24,24)) { [] return 7232; }
    [kpRemove,kpCount,shelf,kpLibrary,kpNib,brushStyle] if (kpRemove(1,0) || kpCount()!=3 || !kpRemove(0,shelf) || kpLibrary[1]!=2 || kpCount()!=2 ||
        !kpNib[0] || !kpRemove(1,shelf) || brushStyle()!=0 || kpNib[0] || kpCount()!=1) { [] return 7233; }
    [dynProfile,dynGet,dynNamedKey,ns] if (dynProfile[1] || dynGet(11,3,0) || dynNamedKey(dynProfile[0],ns("Cove Weave")) ||
        !dynNamedKey(dynProfile[0],ns("Cove Trail"))) { [] return 7252; }
    [kpImport,single,report,kpCount,bytes,shelf] if (kpImport(single,0,0,report)!= -1 || kpCount()!=1 || kpImport(bytes,0,shelf,report) ||
        kpImport(bytes,1,shelf,report) || kpCount()!=1) { [] return 7234; }
    [kppFixture,kpSampleXML] var missing = kppFixture(kpSampleXML(1),1);
    [kpImport,missing,shelf,report,msg1,ns,kpResult] if (kpImport(missing,0,shelf,report) || !msg1(report,"containsString:",ns(kpResult(4)))) { [] return 7235; }
    [kppParse,ns,kpSampleXML] var rec = kppParse(ns(kpSampleXML(1)));
    [kpResolve,rec,kpCount] if (kpResolve(rec,0,0,1)!=5 || kpCount()!=1) { [] return 7236; }
    [msg2,bytes,shelf,kpShelfLoad,kpImport,single,report,kpRemove,kpCount,msg1,readBoundedFile] if (!msg2(bytes,"writeToURL:atomically:",shelf,1) || kpShelfLoad(shelf) ||
        kpImport(single,0,shelf,report)!= -1 || kpRemove(0,shelf) || kpCount()!=1 ||
        !msg1(bytes,"isEqualToData:",readBoundedFile(shelf,64))) { [] return 7237; }
    [] return 0;
}

// Optional local compatibility run. No upstream art is copied into the
// repository. The temporary shelf is deleted by the Makefile target.
unverified proc checkLocalKpp() uses [nargs,cocoaInit,msg,classOf,kpTestBegin,msg1,ns,arg,kpShelfLoad,kpImportURL,msg2,kpCount,newCanvas,kpUse,kpPreview,kpAt,setPenPressure,paintDown,state,paintMove,paintUp,put,num] {
    [nargs,cocoaInit] if (nargs()<4 || !cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [kpTestBegin] if (!kpTestBegin()) { [] return 2; }
    [msg1,classOf,ns,arg] var shelf = msg1(classOf("NSURL"),"fileURLWithPath:",ns(arg(1)));
    [msg1,classOf,ns,arg] var log = msg1(classOf("NSURL"),"fileURLWithPath:",ns(arg(2)));
    [msg,classOf] var report = msg(classOf("NSMutableString"),"string");
    [kpShelfLoad,shelf] if (!kpShelfLoad(shelf)) { [] return 3; }
    [] var i = 3;
    [i,nargs] while (i<nargs()) {
        [msg,classOf] var chunk = msg(classOf("NSAutoreleasePool"),"new");
        [msg1,classOf,ns,arg,i] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(arg(i)));
        [kpImportURL,url,shelf,report] if (kpImportURL(url,shelf,report)<0) { [] return 4; }
        [msg,chunk] msg(chunk,"drain");
        [i] i = i+1;
    }
    [msg2,msg1,report,log] if (!msg2(msg1(report,"dataUsingEncoding:",4),"writeToURL:atomically:",log,1)) { [] return 5; }
    [kpCount] var total = kpCount();
    [total,kpShelfLoad,shelf,kpCount,newCanvas] if (!total || !kpShelfLoad(shelf) || kpCount()!=total || !newCanvas(320,300)) { [] return 6; }
    [] i = 0;
    [i,total] while (i<total) {
        [msg,classOf] var local = msg(classOf("NSAutoreleasePool"),"new");
        [kpUse,i,kpPreview,kpAt] if (!kpUse(i,0) || !kpPreview(kpAt(i))) { [] return 7; }
        [setPenPressure] setPenPressure(64);
        [paintDown,state] paintDown(40,150,state[0],0,state[2],state[3]);
        [setPenPressure] setPenPressure(256);
        [paintMove] paintMove(280,150);
        [paintUp] paintUp();
        [msg,local] msg(local,"drain");
        [i] i = i+1;
    }
    [put] put("Loaded, restored, previewed and exercised ");
    [num,total] num(total);
    [put] put(" pixel presets from ");
    [num,nargs] num(nargs()-3);
    [put] put(" resources. See build/kpp-results.txt\n");
    [msg,pool] msg(pool,"drain");
    [] return 0;
}

// Paint all three imported presets through the normal tablet path.
// Use the same pressure and pointer coordinates for each sample.
unverified proc kpProof(sheet,single,bundle) uses [kpShelfLoad,kpImport,newCanvas,bucket,setPressureCurve,setSmoothLevel,kpUse,setPenPressure,paintDown,state,paintMove,paintUp,beginUI,snapshot,paper,abiVec,gfx,surface,vec,releaseImage,rect,label,abiCall,finishUI,msg1,classOf,ns,savePNG] {
    [kpShelfLoad,sheet,kpImport,single,bundle,newCanvas,bucket] if (!kpShelfLoad(sheet) || kpImport(single,0,sheet,0)!=1 || kpImport(bundle,1,sheet,0)!=2 ||
        !kpShelfLoad(sheet) || newCanvas(1440,510)!=1 || !bucket(0,0,16578548,100)) { [] return 0; }
    [setPressureCurve] setPressureCurve(0);
    [setSmoothLevel] setSmoothLevel(0);
    [] var i = 0;
    [i] while (i<3) {
        [kpUse,i] if (!kpUse(i==0 ? 0 : 3-i,0)) { [] return 0; }
        [i] var color = i==0 ? 934520 : i==1 ? 6119321 : 13257269;
        [] var t = -128;
        [t] while (t<=128) {
            [t] var x = 860+t*31/8;
            [i,t] var y = 85+170*i+t*(16384-t*t)/24700;
            [setPenPressure,t] setPenPressure(256-t*t*219/16384);
            [t] if (t== -128) { [paintDown,x,y,state,color] paintDown(x,y,state[0],color,state[2],0); }
            else { [paintMove,x,y] paintMove(x,y); }
            [t] t = t+1;
        }
        [paintUp] if (!paintUp()) { [] return 0; }
        [i] i = i+1;
    }
    [beginUI] if (!beginUI(1440,510,1)) { [] return 0; }
    [snapshot,paper] var img = snapshot(paper[0],1440,510);
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1440,510));
    [releaseImage,img] releaseImage(img);
    [] i = 0;
    [i] while (i<3) {
        [i] var top = i*170;
        [i] if (i) { [rect,top] rect(54,top,1332,1,14276822); }
        [label,top,i] label(58,top+48,31,1779251,i==0 ? "Tide Ink" : i==1 ? "Cove Weave" : "Cove Trail");
        [label,top,i] label(59,top+94,19,5595243,i==0 ? "40 px   /   25%" : i==1 ? "48 px   /   28%" : "36 px   /   125%");
        [i] i = i+1;
    }
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/kpp.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [ok] return ok;
}

// Alpha-only dots on transparent PNGs must remain distinguishable
// from solid black. Exercise both GIMP header variants and truncation.
unverified proc kpCheckMaps() uses [msg1,classOf,msg,store32,oraPNG,snapshot,kpDecodeMask,kpValidMask,load32,kpSet,kpNum,kpResolve,kpInt,kpData] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",36);
    [msg,data] var p = msg(data,"mutableBytes");
    [store32,p] store32(p,0,4278190080);
    [oraPNG,snapshot,p] var png = oraPNG(snapshot(p,2,1));
    [kpDecodeMask,png] var pngMask = kpDecodeMask(png,1);
    [kpValidMask,pngMask,load32,msg] if (!kpValidMask(pngMask) || load32(msg(pngMask,"bytes"),8)%65536!=65280) { [] return 7240; }
    [store32,p] store32(p,0,32*16777216);
    [store32,p] store32(p,4,2*16777216);
    [store32,p] store32(p,8,2*16777216);
    [store32,p] store32(p,12,2*16777216);
    [store32,p] store32(p,16,16777216);
    [store32,p] store32(p,20,1347242311);
    [store32,p] store32(p,24,10*16777216);
    [store32,p] store32(p,28,6513249);
    [store32,p] store32(p,32,4278255360);
    [kpDecodeMask,data] var tip = kpDecodeMask(data,0);
    [kpValidMask,tip,load32,msg,kpDecodeMask,data] if (!kpValidMask(tip) || load32(msg(tip,"bytes"),8)!=4278255360 || kpDecodeMask(data,1)) { [] return 7241; }
    [store32,p] store32(p,4,16777216);
    [store32,p] store32(p,20,1413566535);
    [kpDecodeMask,data] var pat = kpDecodeMask(data,1);
    [kpValidMask,pat,load32,msg] if (!kpValidMask(pat) || load32(msg(pat,"bytes"),8)!=4278255360) { [] return 7242; }
    [msg1,data] msg1(data,"setLength:",35);
    [kpDecodeMask,data] if (kpDecodeMask(data,1)) { [] return 7243; }
    [msg1,classOf] var large = msg1(classOf("NSMutableData"),"dataWithLength:",1056);
    [msg,large] p = msg(large,"mutableBytes");
    [store32,p] store32(p,0,32*16777216);
    [store32,p] store32(p,4,2*16777216);
    [store32,p] store32(p,8,4*65536);
    [store32,p] store32(p,12,16777216);
    [store32,p] store32(p,16,16777216);
    [store32,p] store32(p,20,1347242311);
    [store32,p] store32(p,24,10*16777216);
    [store32,p] store32(p,28,6513249);
    [store32,p] store32(p,32,4294967295);
    [msg,classOf] var r = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpSet,r,large] kpSet(r,"tipData",large);
    [kpNum,r] kpNum(r,"tipScale",10);
    [kpResolve,r,kpInt,kpData,load32,msg] if (kpResolve(r,0,0,0) || kpInt(r,"diameter")!=102 || kpData(r,"tipData") ||
        load32(msg(kpData(r,"tipMask"),"bytes"),0)!=512) { [] return 7244; }
    [] return 0;
}
