unverified proc clearTestRamps() uses [rampBank,ramp,rampPreset] {
    [] var i = 0;
    [i] while (i<164) {
        [rampBank,i] rampBank[i] = 0;
        [i] i = i+1;
    }
    [ramp] ramp[2] = 0;
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [rampPreset] return rampPreset(0,0,16777215);
}

unverified proc testSavedStops(defaults) uses [rampStore,rampRecall,rampStored,rampSwatch,rampPreset,ramp,rampAt,rampAlpha,rampRGB,rampWrite,rampValid,rampSample,storeBrushSettings,readBrushSettings,rampLoadBank] {
    [rampStored,rampRecall,rampStore,rampSwatch] if (rampStored(-1) || rampStored(4) || rampStore(-1) ||
        rampStore(4) || rampRecall(0) || rampRecall(-1) || rampRecall(4) || rampSwatch(1,250)) { [] return 2701; }
    // Shortening an existing slot must clear the former tail.
    [rampPreset,rampStore,rampStored,rampSwatch] if (!rampPreset(6,0,0) || !rampStore(0) ||
        !rampPreset(0,32767,16711755) || !rampStore(0) ||
        !rampStored(0) || rampSwatch(0,-1) || rampSwatch(0,1001) || rampSwatch(0,0)!=4278222847) { [] return 2702; }
    [rampAlpha] rampAlpha[1] = -1;
    [rampStore,rampRecall,rampAlpha,rampRGB,ramp] if (rampStore(0) || !rampRecall(0) || rampAlpha[1]!=100 ||
        rampRGB[1]!=16711755 || ramp[5]!=8) { [] return 2703; }
    [ramp] ramp[0] = 12;
    [ramp] ramp[1] = 11;
    [ramp] ramp[2] = 5;
    [ramp] ramp[3] = 2;
    [ramp] ramp[4] = 1;
    [] var i = 0;
    [i] while (i<12) {
        [rampWrite,i] rampWrite(i,i*1000/11,i*1525201,i ? 100-i : 0);
        [i] i = i+1;
    }
    [rampStore,storeBrushSettings,defaults,rampPreset] if (!rampStore(3) || !storeBrushSettings(defaults) ||
        !rampPreset(6,0,0) || !rampStore(3) || !rampStore(1) || !rampStore(2) || !rampStore(0)) { [] return 2704; }
    [readBrushSettings,defaults,rampStored,ramp,rampRGB] if (!readBrushSettings(defaults) || !rampStored(0) ||
        rampStored(1) || rampStored(2) || !rampStored(3) || ramp[5]!=6 || rampRGB[0]!=16725074) { [] return 2705; }
    [rampRecall,rampValid,ramp,rampRGB,rampAt,rampAlpha] if (!rampRecall(3) || !rampValid() || ramp[0]!=12 ||
        ramp[1]!=11 || ramp[2]!=5 || ramp[3]!=2 || ramp[4]!=1 || ramp[5]!=8 ||
        rampRGB[11]!=16777211 || rampAt[10]!=909 || rampAlpha[11]!=89) { [] return 2706; }
    [] i = 0;
    [i] while (i<=1000) {
        [rampSwatch,i,rampSample] if (rampSwatch(3,i)!=rampSample(1000-i)) { [] return 2707; }
        [i] i = i+1;
    }
    [rampRGB] rampRGB[0] = 5;
    [rampSwatch,rampRGB,rampRecall,ramp] if (rampSwatch(3,1000) || rampRGB[0]!=5 || !rampRecall(0) ||
        rampRGB[0]!=32767 || ramp[5]!=8 || ramp[2] || ramp[3] || ramp[4]) { [] return 2708; }
    [rampPreset,rampStore,storeBrushSettings,defaults,rampLoadBank] if (!rampPreset(1,658188,0) ||
        !rampStore(1) || !rampPreset(4,0,0) || !rampStore(2) || !storeBrushSettings(defaults) ||
        !rampPreset(0,0,0) || !rampStore(2) || !rampStore(1) || !rampLoadBank(defaults)) { [] return 2709; }
    [rampSwatch,rampRecall,rampAlpha,rampRGB,ramp] if (rampSwatch(1,1000)!=658188 || !rampRecall(1) ||
        ramp[5]!=8 || rampAlpha[1] || rampRGB[1]!=658188 || !rampRecall(2) || ramp[0]!=5 ||
        rampRGB[0]!=270144 || !rampRecall(3) || ramp[0]!=12) { [] return 2710; }
    [] return 0;
}

unverified proc badRampWord(defaults,data,offset,value) uses [msg1,classOf,msg,store32,msg2,ns,rampLoadBank,rampSwatch] {
    [msg1,classOf,data] var bad = msg1(classOf("NSMutableData"),"dataWithData:",data);
    [msg,bad] var p = msg(bad,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store32,p,offset,value] store32(p,offset,value);
    [msg2,defaults,bad,ns] msg2(defaults,"setObject:forKey:",bad,ns("KritaCL.Ramps.v1"));
    [rampLoadBank,defaults,rampSwatch] return !rampLoadBank(defaults) &&
        rampSwatch(0,0)==4278190081 && rampSwatch(3,1000)==4278190082;
}

unverified proc testCorruptRamps(defaults) uses [msg1,ns,msg,rampPreset,rampStore,ramp,badRampWord,msg2,classOf,rampLoadBank,readBrushSettings,rampSwatch,store32] {
    [msg1,defaults,ns] var data = msg1(defaults,"objectForKey:",ns("KritaCL.Ramps.v1"));
    [data,msg] if (!data || msg(data,"length")!=660) { [] return 2711; }
    // Choose different first and last slots so a partial load is visible.
    [ramp] ramp[4] = 0;
    [rampPreset,rampStore] if (!rampPreset(0,1,2) || !rampStore(0) || !rampStore(3)) { [] return 2712; }
    [badRampWord,defaults,data] if (!badRampWord(defaults,data,0,0) || !badRampWord(defaults,data,4,1) ||
        !badRampWord(defaults,data,48,55)) { [] return 2713; }
    // Malformed count, selection, mode, repetition and reversal in slot 4.
    [badRampWord,defaults,data] if (!badRampWord(defaults,data,496,13) || !badRampWord(defaults,data,500,12) ||
        !badRampWord(defaults,data,504,6) || !badRampWord(defaults,data,508,3) ||
        !badRampWord(defaults,data,512,2)) { [] return 2714; }
    [badRampWord,defaults,data] if (!badRampWord(defaults,data,516,1) || !badRampWord(defaults,data,528,0) ||
        !badRampWord(defaults,data,648,999) || !badRampWord(defaults,data,652,16777216) ||
        !badRampWord(defaults,data,656,101)) { [] return 2715; }
    [ns] var key = ns("KritaCL.Ramps.v1");
    [msg2,defaults,ns,key] msg2(defaults,"setObject:forKey:",ns("wrong class"),key);
    [rampLoadBank,defaults,readBrushSettings,rampSwatch] if (rampLoadBank(defaults) ||
        !readBrushSettings(defaults) || rampSwatch(0,0)!=4278190081) { [] return 2716; }
    [msg2,defaults,msg1,classOf,key] msg2(defaults,"setObject:forKey:",msg1(classOf("NSMutableData"),"dataWithLength:",659),key);
    [rampLoadBank,defaults,rampSwatch] if (rampLoadBank(defaults) || rampSwatch(3,1000)!=4278190082) { [] return 2717; }
    [msg1,classOf] var empty = msg1(classOf("NSMutableData"),"dataWithLength:",660);
    [msg,empty] var p = msg(empty,"mutableBytes");
    [p] if (!p) { [] return 2721; }
    [store32,p] store32(p,0,827346258);
    [msg2,defaults,empty,key] msg2(defaults,"setObject:forKey:",empty,key);
    [rampLoadBank,defaults,rampSwatch] if (rampLoadBank(defaults) || rampSwatch(0,0)!=4278190081) { [] return 2722; }
    [msg2,defaults,data,key] msg2(defaults,"setObject:forKey:",data,key);
    [msg1,defaults,ns] msg1(defaults,"removeObjectForKey:",ns("KritaCL.Brush.v1"));
    [readBrushSettings,defaults,rampSwatch,ramp] if (readBrushSettings(defaults) ||
        rampSwatch(0,0)!=4278222847 || ramp[5]) { [] return 2718; }
    [] return 0;
}

unverified proc testRampBank() uses [msg,classOf,msg1,clearTestRamps,testSavedStops,testCorruptRamps] {
    [msg,classOf] var name = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [name] if (!name) { [] return 2719; }
    [msg1,msg,classOf,name] var defaults = msg1(msg(classOf("NSUserDefaults"),"alloc"),"initWithSuiteName:",name);
    [defaults] if (!defaults) { [] return 2720; }
    [clearTestRamps] clearTestRamps();
    [testSavedStops,defaults] var status = testSavedStops(defaults);
    [status] if (!status) { [testCorruptRamps,defaults] status = testCorruptRamps(defaults); }
    [clearTestRamps] clearTestRamps();
    [msg1,defaults,name] msg1(defaults,"removePersistentDomainForName:",name);
    [msg,defaults] msg(defaults,"release");
    [status] return status;
}
