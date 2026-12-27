// Synthetic preset XML only. Both base64 strings below encode the same
// two-pixel black/white PNG, once and twice as seen in 2.2 presets.
unverified proc kppParseFixture(brush,rest) uses [msg1,ns,kppParse] {
    [ns] var xml = ns("<Preset name='毛筆 &amp; Ink' paintopid='paintbrush'><param name='brush_definition' type='string'><![CDATA[");
    [msg1,xml,ns,brush] xml = msg1(xml,"stringByAppendingString:",ns(brush));
    [msg1,xml,ns] xml = msg1(xml,"stringByAppendingString:",ns("]]></param>"));
    [msg1,xml,ns,rest] xml = msg1(xml,"stringByAppendingString:",ns(rest));
    [kppParse,msg1,xml,ns] return kppParse(msg1(xml,"stringByAppendingString:",ns("</Preset>")));
}

unverified proc kppParseCases() uses [kppParseFixture,kppParse,kpObj,kpInt,msg,load32,oraIs,ns,msg1] {
    [] var tip = "<Brush type='auto_brush' spacing='0.25'><MaskGenerator type='rect' diameter='20' hfade='0.7' vfade='0.7' antialiasEdges='0'/></Brush>";
    [kppParseFixture,tip] var r = kppParseFixture(tip,
        "<param name='OpacityValue'>0.6</param><param name='FlowValue'>0.375</param><param name='CompositeOp'>erase</param><param name='PressureSize'>false</param><param name='OpacityUseCurve'>true</param><param name='PaintOpAction'>1</param><param name='OpacitySensor'><![CDATA[<!DOCTYPE params><params id='pressure'><curve>0,1;1,0;</curve></params>]]></param>");
    [r,kpInt,kpObj,oraIs] if (!r || kpInt(r,"error") || !oraIs(kpObj(r,"name"),"毛筆 & Ink") ||
        !oraIs(kpObj(r,"engine"),"paintbrush") || kpInt(r,"diameter")!=20 || kpInt(r,"spacing")!=25 ||
        kpInt(r,"opacity")!=60 || kpInt(r,"flow")!=38 || kpInt(r,"erase")!=1 || kpInt(r,"shape")!=1 ||
        kpInt(r,"soft")!=30 || kpInt(r,"pressureSize") || !kpInt(r,"pressureOpacity") || kpInt(r,"pressureFlow") ||
        kpInt(r,"paintOpAction")!=1 || kpInt(r,"antialias")) { [] return 7101; }
    [kpObj,r] var curve = kpObj(r,"opacityCurve");
    [msg,curve,load32] if (msg(curve,"length")!=257 || load32(msg(curve,"bytes"),0)%256!=255 ||
        load32(msg(curve,"bytes"),128)%256!=128 || load32(msg(curve,"bytes"),253)/16777216!=0) { [] return 7102; }
    // A symmetric arch has y=11/16 at each quarter under the
    // natural boundary conditions. Linear interpolation would give 1/2.
    [kppParseFixture,tip] r = kppParseFixture(tip,
        "<param name='SizeUseCurve'>true</param><param name='SizeSensor'><![CDATA[<params id='pressure'><curve>0,0;0.5,1;1,0;</curve></params>]]></param>");
    [kpObj,r] curve = kpObj(r,"sizeCurve");
    [msg,curve,kpInt,r,load32] if (msg(curve,"length")!=257 || !kpInt(r,"approx") ||
        load32(msg(curve,"bytes"),64)%256!=175 || load32(msg(curve,"bytes"),128)%256!=255 ||
        load32(msg(curve,"bytes"),192)%256!=175 || load32(msg(curve,"bytes"),253)/16777216) { [] return 7111; }
    [kppParseFixture] r = kppParseFixture("<Brush type='png_brush' filename='brushes/leaf.png' scale='0.75'/>",
        "<param name='Texture/Pattern/Enabled'>true</param><param name='Texture/Pattern/PatternFileName'>bundle://other:patterns/tile.png</param><param name='Texture/Strength/Value'>0.36</param><param name='Texture/Pattern/TexturingMode'>1</param><param name='Texture/Pattern/Scale'>1.35</param><param name='Texture/Pattern/Invert'>1</param><param name='Texture/Pattern/Pattern'>aVZCT1J3MEtHZ29BQUFBTlNVaEVVZ0FBQUFJQUFBQUJDQUFBQUFEUlNTQldBQUFBQzBsRVFWUjRuR05nK0E4QUFRSUJBRUsrdkdnQUFBQUFTVVZPUks1Q1lJST0=</param><resources><resource type='brushes' filename='leaf.png'><![CDATA[iVBORw0KGgoAAAANSUhEUgAAAAIAAAABCAAAAADRSSBWAAAAC0lEQVR4nGNg+A8AAQIBAEK+vGgAAAAASUVORK5CYII=]]></resource></resources>");
    [r,kpInt,kpObj,oraIs,msg,msg1] if (!r || kpInt(r,"error") || !oraIs(kpObj(r,"tip"),"leaf.png") ||
        !oraIs(kpObj(r,"pattern"),"tile.png") || kpInt(r,"tipScale")!=75 || kpInt(r,"patternScale")!=135 ||
        kpInt(r,"patternMode")!=1 || !kpInt(r,"patternInvert") || kpInt(r,"patternAmount")!=36 ||
        !kpInt(r,"approx") || msg(kpObj(r,"patternData"),"length")!=68 ||
        !msg1(kpObj(r,"tipData"),"isEqualToData:",kpObj(r,"patternData"))) { [] return 7103; }
    [kppParseFixture] r = kppParseFixture("<Brush type='gbr_brush' filename='ink.gbr'/>","");
    [kpInt,r,oraIs,kpObj] if (kpInt(r,"error") || !oraIs(kpObj(r,"tip"),"ink.gbr") || kpInt(r,"tipScale")!=100) { [] return 7104; }
    [kppParse,ns] r = kppParse(ns("<Preset name='Wash' paintopid='colorsmudge'/>"));
    [kpInt,r,oraIs,kpObj] if (kpInt(r,"error")!=2 || !oraIs(kpObj(r,"name"),"Wash") ||
        !oraIs(kpObj(r,"engine"),"colorsmudge")) { [] return 7105; }
    [kpInt,kppParseFixture,tip] if (kpInt(kppParseFixture("<Brush type='gbr_brush' filename='anim.gih'/>",""),"error")!=3 ||
        kpInt(kppParseFixture("<Brush type='png_brush'/>",""),"error")!=4 ||
        kpInt(kppParseFixture(tip,"<param name='Texture/Pattern/Enabled'>true</param>"),"error")!=5) { [] return 7106; }
    [kpInt,kppParseFixture,tip] if (kpInt(kppParseFixture(tip,"<param name='FlowValue'>NaN</param>"),"error")!=3 ||
        kpInt(kppParseFixture(tip,"<param name='PressureSize'>true</param><param name='SizeSensor'><![CDATA[<params id='pressure'><curve>0,0;0.5,1;0.5,0;</curve></params>]]></param>"),"error")!=1) { [] return 7107; }
    [kppParse,ns,kppParseFixture,tip] if (kppParse(ns("<!DOCTYPE Preset [<!ENTITY outside SYSTEM 'file:///missing.kpp'>]><Preset name='&outside;' paintopid='test'/>")) ||
        kppParseFixture(tip,"<param name='SizeSensor'><![CDATA[<!DOCTYPE params SYSTEM 'file:///missing.kpp'><params id='pressure'/>]]></param>") ||
        kppParseFixture(tip,"<param name='FlowValue'>1</param><param name='FlowValue'>0</param>")) { [] return 7108; }
    [] return 0;
}

// Exercise a local Krita installation when present. The generated cases
// above run identically on machines without Krita or a resource bundle.
unverified proc checkKppParse() uses [kppParseCases,msg,msg1,classOf,ns,kppParse,kppXML,readLocalFile,kpInt,kpObj,load32] {
    [kppParseCases] var status = kppParseCases();
    [status] if (status) { [status] return status; }
    [ns] var path = ns("/Applications/Krita.app/Contents/Resources/krita/paintoppresets/b)_Basic-5_Size_default.kpp");
    [msg1,msg,classOf,path] if (!msg1(msg(classOf("NSFileManager"),"defaultManager"),"fileExistsAtPath:",path)) { [] return 0; }
    [msg1,classOf,path] var url = msg1(classOf("NSURL"),"fileURLWithPath:",path);
    [kppParse,kppXML,readLocalFile,url] var r = kppParse(kppXML(readLocalFile(url)));
    [r,kpInt,kpObj,msg] if (!r || kpInt(r,"error") || kpInt(r,"diameter")!=40 || kpInt(r,"spacing")!=10 ||
        kpInt(r,"opacity")!=100 || kpInt(r,"flow")!=100 || kpInt(r,"pressureSize")!=1 ||
        kpInt(r,"pressureOpacity") || kpInt(r,"pressureFlow")!=1 || !kpInt(r,"antialias") ||
        kpInt(r,"paintOpAction")!=2 || msg(kpObj(r,"sizeCurve"),"length")!=257 ||
        msg(kpObj(r,"flowCurve"),"length")!=257) { [] return 7109; }
    [msg,kpObj,r] var size = msg(kpObj(r,"sizeCurve"),"bytes");
    [msg,kpObj,r] var flow = msg(kpObj(r,"flowCurve"),"bytes");
    // Krita 5.3.5 KisCubicCurve::value at 25%, 50%, 75% and 100%
    // pressure returned 0.04788069, 0.23478445, 0.57776839 and 1.
    // Permit one 8-bit level of fixed-point and quantization error.
    [load32,size] var a = load32(size,64)%256;
    [load32,size] var b = load32(size,128)%256;
    [load32,size] var c = load32(size,192)%256;
    [load32,size] var d = load32(size,253)/16777216;
    [load32,size,flow,a,b,c,d] if (load32(size,0)%256 || a<11 || a>13 || b<59 || b>61 ||
        c<146 || c>148 || d<254 || load32(flow,18)%256<250) { [] return 7110; }
    [] return 0;
}
