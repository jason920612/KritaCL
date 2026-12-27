// Self-contained, original fixtures. The tests don't require Krita,
// a brush library, or a writable preference store.
unverified proc mybJsonTest(text) uses [msg1,msg2,ns,mybDecode] {
    [msg2,ns,text] var json = msg2(ns(text),"stringByReplacingOccurrencesOfString:withString:",ns("'"),ns("\""));
    [mybDecode,msg1,json] return mybDecode(msg1(json,"dataUsingEncoding:",4));
}

unverified proc mybTestInvalid() uses [mybJsonTest,mybDecode,ns,msg1,classOf] {
    [mybDecode,ns,msg1,classOf] if (mybDecode(0) || mybDecode(ns("bad")) ||
        mybDecode(msg1(classOf("NSMutableData"),"dataWithLength:",1048577))) { [] return 4201; }
    [mybJsonTest] if (mybJsonTest("{") || mybJsonTest("[]") || mybJsonTest("{'version':3,'settings':{}}") ||
        mybJsonTest("{'version':3,'settings':[]}") || mybJsonTest("{'version':3,'settings':{'a':null}}") ||
        mybJsonTest("{'version':'3','settings':{'opaque':{'base_value':1,'inputs':{}}}}") ||
        mybJsonTest("{'version':2,'settings':{'opaque':{'base_value':1,'inputs':{}}}}") ||
        mybJsonTest("{'version':4,'settings':{'opaque':{'base_value':1,'inputs':{}}}}")) { [] return 4202; }
    [mybJsonTest] if (mybJsonTest("{'version':3,'settings':{'':{'base_value':1,'inputs':{}}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'base_value':1}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'inputs':{}}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'base_value':'0.3','inputs':{}}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'base_value':false,'inputs':{}}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'base_value':1e60,'inputs':{}}}}") ||
        mybJsonTest("{'version':3,'settings':{'a':{'base_value':0,'inputs':[]}}}")) { [] return 4203; }
    [mybJsonTest] if (mybJsonTest("{'version':3,'settings':{'opaque':{'base_value':1,'inputs':{'pressure':[[0,1]]}}}}") ||
        mybJsonTest("{'version':3,'settings':{'opaque':{'base_value':1,'inputs':{'speed2':[[0,0],[1,true]]}}}}") ||
        mybJsonTest("{'version':3,'settings':{'unknown':{'base_value':0,'inputs':{'tilt':[[0,0],[1]]}}}}") ||
        mybJsonTest("{'version':3,'settings':{'unknown':{'base_value':0,'inputs':{'tilt':[[1,1],[0,0]]}}}}") ||
        mybJsonTest("{'version':3,'settings':{'unknown':{'base_value':0,'inputs':{'tilt':[[0,0],[1,2,3]]}}}}") ||
        mybJsonTest("{'version':3,'settings':{'unknown':{'base_value':0,'inputs':{'tilt':[[0,0],[1,-16385]]}}}}")) { [] return 4204; }
    [] return 0;
}

unverified proc mybTestCurves() uses [mybJsonTest,mybKey,mybSupport,mybCompile,mybBase,mybValue,mybDetails,msg,msg1,classOf,ns] {
    [] var i = 0;
    [i] while (i<20) {
        [mybKey,mybSupport,i] if (mybSupport(mybKey(i))!=i) { [] return 4205; }
        [i] i = i+1;
    }
    [mybKey,mybSupport,ns,mybBase,mybValue] if (mybKey(-1) || mybKey(20) || mybSupport(0)!= -1 ||
        mybSupport(ns("tracking_noise"))!= -1 || mybSupport(ns("stroke_threshold"))!=18 ||
        mybSupport(ns("dabs_per_second"))!=19 || mybBase(20) || mybValue(-1,0,0,0)) { [] return 4206; }
    [mybJsonTest] var s = mybJsonTest("{'version':3,'settings':{'radius_logarithmic':{'base_value':2,'inputs':{'pressure':[[0,-1],[1,0]],'speed1':[[0,0],[4,-0.5]],'speed2':[[0,0],[2,0.25]]}},'opaque_multiply':{'base_value':0,'inputs':{'pressure':[[0,0],[0.015,0],[0.015,1],[1,1]]}},'hardness':{'base_value':0.5,'inputs':{'speed1':[[0,0],[0,1],[1,2],[1,3]]}}}}");
    [s,msg1,classOf,mybCompile] if (!s || msg1(s,"isKindOfClass:",classOf("NSMutableDictionary")) || !mybCompile(s)) { [] return 4207; }
    [mybBase,mybValue] if (mybBase(0)!=131072 || mybValue(0,32768,131072,65536)!=90112 ||
        mybValue(0,0,0,0)!=65536 || mybValue(0,65536,524288,0)!=65536 ||
        mybValue(0,65536,-65536,0)!=139264) { [] return 4208; }
    // The input X=0.015 rounds to 983. The right-hand value starts
    // one Q16 step later, also when a jump starts or ends a curve.
    [mybValue] if (mybValue(2,983,0,0) || mybValue(2,984,0,0)!=65536 ||
        mybValue(3,0,0,0)!=32768 || mybValue(3,0,1,0)!=98305 || mybValue(3,0,131072,0)!=163840) { [] return 4209; }
    [mybDetails,s] var info = mybDetails(s,0);
    [info,mybDetails,s,msg,msg1,ns] if (!info || !mybDetails(s,1) || msg(mybDetails(s,1),"length") ||
        !msg1(info,"containsString:",ns("hardness = 0.5")) || !msg1(info,"containsString:",ns("pressure")) ||
        !msg1(info,"containsString:",ns("speed1")) || !msg1(info,"containsString:",ns("speed2"))) { [] return 4210; }
    [mybJsonTest] var other = mybJsonTest("{'version':3,'settings':{'opaque':{'base_value':0.75,'inputs':{'direction':[[0,0],[180,1]],'tilt':[[0,0],[1,1]]}},'tracking_noise':{'base_value':1,'inputs':{'pressure':[[0,0],[1,1]],'random':[[0,0],[1,1]]}},'color_h':{'base_value':0.25,'inputs':{}}}}");
    [mybDetails,other] var missing = mybDetails(other,1);
    [mybDetails,other] info = mybDetails(other,0);
    [msg1,missing,info,ns] if (!msg1(missing,"containsString:",ns("direction")) ||
        !msg1(missing,"containsString:",ns("tilt")) || !msg1(missing,"containsString:",ns("pressure")) ||
        !msg1(missing,"containsString:",ns("random")) || !msg1(missing,"containsString:",ns("tracking_noise")) ||
        !msg1(missing,"containsString:",ns("color_h")) || !msg1(info,"containsString:",ns("opaque = 0.75")) ||
        msg1(info,"containsString:",ns("direction")) || msg1(info,"containsString:",ns("tracking_noise"))) { [] return 4211; }
    // Decode, inspection and failed compilation leave all mappings intact.
    [mybCompile,ns,mybValue] if (mybCompile(ns("invalid")) || mybCompile(0) ||
        mybValue(0,32768,131072,65536)!=90112 || mybValue(2,983,0,0)) { [] return 4212; }
    [mybCompile,other,mybValue,mybBase] if (!mybCompile(other) || mybValue(0,0,65536,0)!=131072 ||
        mybValue(1,65536,0,0)!=49152 || mybValue(2,32768,0,0)!=32768 || mybBase(3)!=52429 ||
        mybBase(4)!=131072 || mybBase(13)!=5898240 || mybBase(18) || mybBase(19)) { [] return 4213; }
    [] return 0;
}

unverified proc mybTestLimits() uses [msg1,classOf,ns,mybDecode,mybCompile,mybValue] {
    [msg1,classOf,ns] var text = msg1(classOf("NSMutableString"),"stringWithString:",ns("{\"version\":3,\"settings\":{\"dabs_per_second\":{\"base_value\":0,\"inputs\":{\"speed2\":["));
    [] var i = 0;
    [i] while (i<63) {
        [msg1,text,ns] msg1(text,"appendString:",ns("[-16384,-16384],"));
        [i] i = i+1;
    }
    [ns] var end = ns("[16384,16384]]}}}}");
    [mybDecode,msg1,text,end] var valid = mybDecode(msg1(msg1(text,"stringByAppendingString:",end),"dataUsingEncoding:",4));
    [mybCompile,valid,mybValue] if (!mybCompile(valid) || mybValue(19,0,0,1073741824)!=1073741824 ||
        mybValue(19,0,0,0)) { [] return 4214; }
    [msg1,text,ns] msg1(text,"appendString:",ns("[0,0],"));
    [mybDecode,msg1,text,end] if (mybDecode(msg1(msg1(text,"stringByAppendingString:",end),"dataUsingEncoding:",4))) { [] return 4215; }
    [] return 0;
}

unverified proc checkMybParse() uses [msg,msg1,classOf,mybTestInvalid,mybTestCurves,mybTestLimits,mybTable,load64,store64] {
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [msg,msg1,classOf] var saved = msg(msg1(classOf("NSMutableData"),"dataWithLength:",62080),"mutableBytes");
    [saved] if (!saved) { [msg,pool] msg(pool,"drain"); [] return 4216; }
    [] var i = 0;
    [i] while (i<7760) {
        [store64,saved,i,mybTable] store64(saved+8*i,mybTable[i]);
        [i] i = i+1;
    }
    [mybTestInvalid] var status = mybTestInvalid();
    [status] if (!status) { [mybTestCurves] status = mybTestCurves(); }
    [status] if (!status) { [mybTestLimits] status = mybTestLimits(); }
    [i] while (i>0) {
        [i] i = i-1;
        [mybTable,i,load64,saved] mybTable[i] = load64(saved+8*i);
    }
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
