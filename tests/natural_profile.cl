// Invalid, truncated and corrupted records must leave all 24 controls
// untouched. Only deliberate Apply may replace a bad preference.
unverified proc artProfileRoundTrip(defaults) uses [artLoad,artSet,artReset,artUse,artSave,artMin,artMax,artParam,setBrushStyle,artActive,brushStyle,ns,msg1,artDecode,classOf,msg,artApply,store32,msg2,oraSelectionCRC,specialSet,special,readBrushSettings] {
    [artLoad,defaults,artSet,artReset,artUse,artSave] if (artLoad(defaults) || artSet(0,0,1) || artSet(9,1,2) || artSet(1,3,1) ||
        artReset(0) || artReset(9) || artUse(-1) || artUse(9) || artSave(0)) { [] return 4010; }
    [] var kind = 1;
    [kind] while (kind<=8) {
        [] var i = 0;
        [i] while (i<3) {
            [artMin,kind,i] var low = artMin(kind,i);
            [artMax,kind,i] var high = artMax(kind,i);
            [artSet,kind,i,low,high,artParam] if (artSet(kind,i,low-1) || artSet(kind,i,high+1) || !artSet(kind,i,low) ||
                artParam(kind,i)!=low || !artSet(kind,i,high) || artParam(kind,i)!=high) { [] return 4011; }
            [i] i = i+1;
        }
        [kind] kind = kind+1;
    }
    [artUse,artSave,defaults,setBrushStyle,artActive] if (!artUse(4) || !artSave(defaults) || !setBrushStyle(5) || artActive()) { [] return 4012; }
    [] kind = 1;
    [kind] while (kind<=8) { [artReset,kind] artReset(kind); [kind] kind = kind+1; }
    [artLoad,defaults,artActive,brushStyle] if (!artLoad(defaults) || artActive()!=4 || brushStyle()!=0) { [] return 4013; }
    [] kind = 1;
    [kind] while (kind<=8) {
        [] var field = 0;
        [field] while (field<3) {
            [artParam,kind,field,artMax] if (artParam(kind,field)!=artMax(kind,field)) { [] return 4014; }
            [field] field = field+1;
        }
        [kind] kind = kind+1;
    }
    [ns] var key = ns("KritaCL.Natural.v1");
    [msg1,defaults,key] var data = msg1(defaults,"objectForKey:",key);
    [artDecode,data,key,msg1,classOf,msg,artApply,defaults,artActive] if (!artDecode(data) || artDecode(key) || artDecode(msg1(classOf("NSData"),"dataWithData:",msg(classOf("NSData"),"data"))) ||
        artApply(defaults,5,5,99,30) || artActive()!=4) { [] return 4015; }
    [msg1,classOf,data] var wrong = msg1(classOf("NSMutableData"),"dataWithData:",data);
    [msg,wrong] var p = msg(wrong,"mutableBytes");
    [store32,p] store32(p,8,12);
    [msg2,defaults,wrong,key] msg2(defaults,"setObject:forKey:",wrong,key);
    [artLoad,defaults,artSave,artParam,msg1,wrong,key] if (artLoad(defaults) || artSave(defaults) || artParam(1,0)!=24 ||
        !msg1(wrong,"isEqual:",msg1(defaults,"objectForKey:",key))) { [] return 4016; }
    [store32,p] store32(p,12,200);
    [store32,p,oraSelectionCRC] store32(p,104,oraSelectionCRC(p,104));
    [artDecode,wrong,artApply,defaults,artActive,artParam,artReset,artLoad] if (artDecode(wrong) || !artApply(defaults,6,25,33,17) || artActive()!=6 ||
        artParam(6,2)!=17 || artParam(1,0)!=24 || !artReset(6) || !artLoad(defaults) ||
        artParam(6,1)!=33) { [] return 4017; }
    [artReset,artUse,readBrushSettings,defaults,artActive,artParam] if (!artReset(6) || !artUse(0) || !readBrushSettings(defaults) ||
        artActive()!=6 || artParam(6,2)!=17) { [] return 4020; }
    [specialSet,artActive,artUse,special,setBrushStyle,artSave,defaults,artLoad] if (!specialSet(5,100,0,90) || artActive() || !artUse(8) || special[0] ||
        !setBrushStyle(0) || artActive() || !artSave(defaults) || !artUse(1) ||
        !artLoad(defaults) || artActive()) { [] return 4018; }
    [] return 0;
}
unverified proc checkNaturalProfile() uses [msg,classOf,msg1,artProfileRoundTrip,artReset] {
    [msg,classOf] var domain = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,classOf,domain] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",domain);
    [defaults] if (!defaults) { [] return 4019; }
    [artProfileRoundTrip,defaults] var status = artProfileRoundTrip(defaults);
    [msg1,defaults,domain] msg1(defaults,"removePersistentDomainForName:",domain);
    [msg,defaults] msg(defaults,"release");
    [] var kind = 1;
    [kind] while (kind<=8) { [artReset,kind] artReset(kind); [kind] kind = kind+1; }
    [status] return status;
}
