// A cancelled edit never enters the runtime or the preferences backup.
unverified proc dynTestBuiltin(defaults) uses [dynLoad,dynSave,setBrushStyle,dynEditBegin,dynEditGet,dynEditSet,dynEditCurve,dynEditReset,dynEditCommit,dynGet,dynReset] {
    [defaults,dynLoad,dynSave,setBrushStyle,dynEditBegin] if (dynLoad(0) || dynSave(0) || !dynLoad(defaults) ||
        !setBrushStyle(3) || !dynEditBegin()) { [] return 7401; }
    [] var i = 0;
    [i] while (i<24) {
        [dynEditGet,i] if (dynEditGet(i/6,i%6)!=(i%6 ? (i%6-1)*64 : 0)) { [] return 7402; }
        [i] i = i+1;
    }
    [dynEditSet,dynEditReset,dynEditCurve] if (dynEditSet(-1,1,41) || dynEditSet(4,0,1) || dynEditSet(3,6,0) ||
        dynEditSet(0,0,7) || dynEditSet(0,2,257) || dynEditSet(0,3,-1) || dynEditReset(-2) ||
        dynEditReset(4) || dynEditCurve(3,257) || dynEditCurve(-1,20)) { [] return 7403; }
    [dynEditSet,dynEditCurve,dynEditReset,dynEditGet,dynGet] if (!dynEditSet(0,0,1) || !dynEditSet(0,2,33) ||
        !dynEditSet(0,3,77) || dynEditCurve(0,96)!=55 || !dynEditSet(2,5,0) || dynEditCurve(2,256) ||
        !dynEditReset(2) || dynEditGet(2,5)!=256 || dynEditGet(0,2)!=33 ||
        dynGet(3,0,0) || dynGet(3,0,2)!=64) { [] return 7404; }
    [dynSave,defaults,dynEditBegin,dynEditGet,dynEditSet,setBrushStyle,dynEditCommit,dynGet] if (!dynSave(defaults) ||
        !dynEditBegin() || dynEditGet(0,0) || dynEditGet(0,2)!=64 || !dynEditSet(0,0,3) ||
        !setBrushStyle(8) || dynEditCommit() || dynGet(8,0,0)) { [] return 7405; }
    [dynEditBegin,dynEditSet,dynEditCommit,dynGet,defaults,dynLoad] if (!dynEditBegin() ||
        !dynEditSet(3,0,6) || !dynEditSet(3,5,29) || !dynEditCommit() || dynEditCommit() ||
        dynGet(8,3,5)!=29 || !dynLoad(defaults) || dynGet(8,3,5)!=256) { [] return 7406; }
    [dynEditBegin,dynEditSet,dynEditCommit,setBrushStyle,dynSave,defaults] if (!dynEditBegin() ||
        !dynEditSet(3,0,6) || !dynEditSet(3,5,29) || !dynEditCommit() || !setBrushStyle(3) ||
        !dynEditBegin() || !dynEditSet(1,0,4) || !dynEditSet(1,1,256) || !dynEditCommit() ||
        !dynSave(defaults)) { [] return 7407; }
    [dynReset,dynLoad,defaults,dynGet] if (!dynReset(3,-1) || !dynReset(8,-1) || !dynLoad(defaults) ||
        dynGet(8,3,0)!=6 || dynGet(8,3,5)!=29 || dynGet(3,1,0)!=4 || dynGet(3,1,1)!=256 ||
        dynGet(3,3,0) || dynGet(8,1,0)) { [] return 7408; }
    [] return 0;
}

// Test the same Apply path used by the dialog with a private suite.
unverified proc dynTestNames(defaults) uses [ns,msg,msg1,msg2,classOf,kpLibrary,kpNib,setBrushStyle,dynChooseKpp,dynRemoveKpp,dynEditBegin,dynEditSet,dynEditGet,dynEditReset,dynEditCommit,dynAccept,dynSave,dynLoad,dynGet,dynReset] {
    [ns] var a = ns("海 🌙");
    [ns] var b = ns("Tide Ink");
    [kpNib] kpNib[0] = 1;
    [setBrushStyle,dynEditBegin,dynChooseKpp,ns,msg,classOf] if (!setBrushStyle(11) || dynEditBegin() ||
        dynChooseKpp(0) || dynChooseKpp(ns("")) || dynChooseKpp(msg(classOf("NSArray"),"array"))) { [] return 7411; }
    [dynChooseKpp,a,dynEditBegin,dynEditSet,dynEditCommit,b,dynGet] if (!dynChooseKpp(a) || !dynEditBegin() ||
        !dynEditSet(2,0,5) || !dynEditSet(2,3,23) || !dynEditCommit() || !dynChooseKpp(b) ||
        dynGet(11,2,0) || dynGet(11,2,3)!=128) { [] return 7412; }
    [dynEditBegin,dynEditSet,dynChooseKpp,a,dynEditCommit,dynGet,b] if (!dynEditBegin() || !dynEditSet(2,3,180) ||
        !dynChooseKpp(a) || dynEditCommit() || dynGet(11,2,3)!=23 || !dynChooseKpp(b) || dynGet(11,2,3)!=128) { [] return 7413; }
    [dynEditBegin,dynEditSet,dynAccept,defaults,dynReset,dynLoad,dynGet] if (!dynEditBegin() ||
        !dynEditSet(2,0,2) || !dynEditSet(2,3,47) || !dynAccept(defaults) || !dynReset(11,-1) ||
        !dynLoad(defaults) || dynGet(11,2,3)!=47 || dynGet(11,2,0)!=2) { [] return 7414; }
    // A failed shelf restore cannot invalidate any KPP profiles. A later
    // valid shelf missing one of those names can prune just that entry.
    [msg,classOf] var list = msg(classOf("NSMutableArray"),"array");
    [msg2,classOf,b,ns] var item = msg2(classOf("NSDictionary"),"dictionaryWithObject:forKey:",b,ns("name"));
    [msg1,list,item] msg1(list,"addObject:",item);
    [kpLibrary,list] kpLibrary[0] = list;
    [kpLibrary] kpLibrary[2] = 1;
    [dynLoad,defaults,dynChooseKpp,a,dynGet] if (!dynLoad(defaults) || !dynChooseKpp(a) || dynGet(11,2,3)!=23) { [] return 7415; }
    [kpLibrary] kpLibrary[2] = 0;
    [dynLoad,defaults,dynGet,dynChooseKpp,ns] if (!dynLoad(defaults) || dynGet(11,2,0) || dynGet(11,2,3)!=128 ||
        !dynChooseKpp(ns("TIDE INK")) || dynGet(11,2,3)!=47) { [] return 7416; }
    [kpLibrary] kpLibrary[0] = 0;
    [dynChooseKpp,a,dynRemoveKpp,b,dynGet,dynEditBegin,dynEditSet,dynSave,defaults] if (!dynChooseKpp(a) ||
        !dynRemoveKpp(b) || !dynSave(defaults) || !dynChooseKpp(b) || dynGet(11,2,0) ||
        !dynEditBegin() || !dynEditSet(0,0,1) || !dynRemoveKpp(b) || dynEditBegin()) { [] return 7417; }
    [dynChooseKpp,b,dynLoad,defaults,dynEditBegin,dynEditReset,dynEditGet,dynEditSet,dynAccept,dynGet] if (!dynChooseKpp(b) ||
        !dynLoad(defaults) || !dynEditBegin() || dynEditGet(0,0) || dynEditGet(2,0) ||
        !dynEditSet(0,0,2) || !dynEditReset(-1) || dynEditGet(0,0) ||
        !dynEditSet(1,0,3) || !dynEditSet(1,3,80) || !dynAccept(defaults) || dynGet(3,1,1)!=256) { [] return 7418; }
    [] return 0;
}

// Recompute the checksum after corrupting a field to test the structural
// validation independently of the checksum check.
unverified proc dynTestDamage(defaults,good,offset,value,repair) uses [msg,msg2,msg1,ns,store32,oraSelectionCRC,dynLoad,dynSave,dynGet] {
    [msg,good] var damaged = msg(msg(good,"mutableCopy"),"autorelease");
    [msg,damaged] var end = msg(damaged,"length")-4;
    [msg,damaged] var p = msg(damaged,"mutableBytes");
    [p,offset,end] if (!p || offset<0 || offset+4>end) { [] return 0; }
    [store32,p,offset,value] store32(p,offset,value);
    [repair] if (repair) { [store32,p,end,oraSelectionCRC] store32(p,end,oraSelectionCRC(p,end)); }
    [ns] var key = ns("KritaCL.Dynamics.v1");
    [msg2,defaults,damaged,key] msg2(defaults,"setObject:forKey:",damaged,key);
    [dynLoad,defaults,dynSave,dynGet,msg1,damaged,key] return !dynLoad(defaults) && !dynSave(defaults) &&
        dynGet(3,1,1)==134 && dynGet(11,1,3)==81 && msg1(damaged,"isEqualToData:",msg1(defaults,"objectForKey:",key));
}

unverified proc dynTestCorrupt(defaults) uses [ns,msg,msg1,msg2,dynTestDamage,dynSet,dynGet,dynLoad,dynEditBegin,dynEditSet,dynAccept] {
    [ns] var key = ns("KritaCL.Dynamics.v1");
    [msg1,defaults,key] var good = msg1(defaults,"objectForKey:",key);
    [msg,good] var n = msg(good,"length");
    [n,dynSet] if (n!=1176 || !dynSet(3,1,1,134) || !dynSet(11,1,3,81)) { [] return 7421; }
    [dynTestDamage,defaults,good,n] if (!dynTestDamage(defaults,good,12,1,0) ||
        !dynTestDamage(defaults,good,0,0,1) || !dynTestDamage(defaults,good,4,257,1) ||
        !dynTestDamage(defaults,good,8,7,1) || !dynTestDamage(defaults,good,1064,641,1) ||
        !dynTestDamage(defaults,good,1068,4294967295,1) || !dynTestDamage(defaults,good,n-8,257,1)) { [] return 7422; }
    [msg2,defaults,ns,key] msg2(defaults,"setObject:forKey:",ns("not data"),key);
    [dynLoad,defaults,dynGet] if (dynLoad(defaults) || dynGet(3,1,1)!=134) { [] return 7423; }
    [msg2,defaults,good,n,key] msg2(defaults,"setObject:forKey:",msg2(good,"subdataWithRange:",0,n-1),key);
    [dynLoad,defaults,dynGet,dynEditBegin,dynEditSet,dynAccept] if (dynLoad(defaults) || dynGet(11,1,3)!=81 ||
        !dynEditBegin() || !dynEditSet(1,3,112) || !dynAccept(defaults) || !dynLoad(defaults) ||
        dynGet(3,1,1)!=134 || dynGet(11,1,3)!=112) { [] return 7424; }
    [] return 0;
}

unverified proc checkDynamicsProfile() uses [msg,msg1,classOf,brushSettings,kpLibrary,kpNib,dynProfile,dynMap,dynReady,store32,load32,dynTestBuiltin,dynTestNames,dynTestCorrupt] {
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,classOf,name] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",name);
    [msg,msg1,classOf] var backup = msg(msg1(classOf("NSMutableData"),"dataWithLength:",1300),"mutableBytes");
    [defaults,backup] if (!defaults || !backup) { [msg,defaults] msg(defaults,"release"); [] return 7430; }
    [brushSettings] var style = brushSettings[0];
    [kpNib] var nib = kpNib[0];
    [kpLibrary] var shelf = kpLibrary[0];
    [kpLibrary] var damaged = kpLibrary[2];
    [kpLibrary] kpLibrary[0] = 0;
    [kpLibrary] kpLibrary[2] = 0;
    [dynProfile] var records = dynProfile[0];
    [dynProfile] var selected = dynProfile[1];
    [dynProfile] var editing = dynProfile[2];
    [dynProfile] dynProfile[0] = 0;
    [dynProfile] dynProfile[1] = 0;
    [dynProfile] dynProfile[2] = 0;
    [] var i = 0;
    [i] while (i<325) {
        [store32,backup,i,dynMap,dynReady] store32(backup,4*i,i<312 ? dynMap[i] : dynReady[i-312]);
        [i] i = i+1;
    }
    [dynTestBuiltin,defaults] var status = dynTestBuiltin(defaults);
    [status] if (!status) { [dynTestNames,defaults] status = dynTestNames(defaults); }
    [status] if (!status) { [dynTestCorrupt,defaults] status = dynTestCorrupt(defaults); }
    [i] while (i>0) {
        [i] i = i-1;
        [i] if (i<312) { [dynMap,i,load32,backup] dynMap[i] = load32(backup,4*i); }
        else { [dynReady,i,load32,backup] dynReady[i-312] = load32(backup,4*i); }
    }
    [msg,dynProfile] msg(dynProfile[0],"release");
    [msg,dynProfile] msg(dynProfile[1],"release");
    [dynProfile,records] dynProfile[0] = records;
    [dynProfile,selected] dynProfile[1] = selected;
    [dynProfile,editing] dynProfile[2] = editing;
    [brushSettings,style] brushSettings[0] = style;
    [kpNib,nib] kpNib[0] = nib;
    [kpLibrary,shelf] kpLibrary[0] = shelf;
    [kpLibrary,damaged] kpLibrary[2] = damaged;
    [msg1,defaults,name] msg1(defaults,"removePersistentDomainForName:",name);
    [msg,defaults] msg(defaults,"release");
    [status] return status;
}
