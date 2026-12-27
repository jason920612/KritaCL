// MyPaint v3 presets are data. Inspect every setting and input, including
// unknown ones, without installing anything in the live brush.
unverified proc mybKey(index) uses [ns] {
    [index] if (index<0 || index>=20) { [] return 0; }
    [ns,index] return ns(index==0 ? "radius_logarithmic" : index==1 ? "opaque" : index==2 ? "opaque_multiply" :
        index==3 ? "hardness" : index==4 ? "dabs_per_actual_radius" : index==5 ? "dabs_per_basic_radius" :
        index==6 ? "opaque_linearize" : index==7 ? "smudge" : index==8 ? "smudge_length" :
        index==9 ? "smudge_radius_log" : index==10 ? "eraser" : index==11 ? "lock_alpha" :
        index==12 ? "elliptical_dab_ratio" : index==13 ? "elliptical_dab_angle" :
        index==14 ? "speed1_slowness" : index==15 ? "speed2_slowness" : index==16 ? "speed1_gamma" :
        index==17 ? "speed2_gamma" : index==18 ? "stroke_threshold" : "dabs_per_second");
}

unverified proc mybSupport(key) uses [msg1,classOf,mybKey] {
    [key,msg1,classOf] if (!key || !msg1(key,"isKindOfClass:",classOf("NSString"))) { [] return -1; }
    [] var i = 0;
    [i] while (i<20) {
        [msg1,key,mybKey,i] if (msg1(key,"isEqualToString:",mybKey(i))) { [i] return i; }
        [i] i = i+1;
    }
    [] return -1;
}

unverified proc mybAxis(key) uses [msg1,ns] {
    [msg1,key,ns] return msg1(key,"isEqualToString:",ns("pressure")) ? 0 :
        msg1(key,"isEqualToString:",ns("speed1")) ? 1 : msg1(key,"isEqualToString:",ns("speed2")) ? 2 : -1;
}

unverified proc mybDictCount(obj) uses [msg1,classOf,msg] {
    [obj,msg1,classOf] if (!obj || !msg1(obj,"isKindOfClass:",classOf("NSDictionary"))) { [] return -1; }
    [msg,obj] return msg(obj,"count");
}

unverified proc mybIdentifier(key) uses [msg1,msg,classOf] {
    [msg1,key,classOf] if (!msg1(key,"isKindOfClass:",classOf("NSString"))) { [] return 0; }
    [msg,key] var n = msg(key,"length");
    [n] if (!n || n>128) { [] return 0; }
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,key,i] var c = msg1(key,"characterAtIndex:",i);
        [c] if (c<33 || (c>=127 && c<=159) || c==8232 || c==8233) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// JSON booleans also satisfy isKindOfClass:NSNumber. Compare the two
// singleton objects by identity before the scaled floating-point read.
buffer mybBoolean[2];
unverified proc mybScalar(obj) uses [msg1,classOf,mybBoolean,load64,symbol,abiScaled0,cocoa,sel] {
    [obj,msg1,classOf] if (!obj || !msg1(obj,"isKindOfClass:",classOf("NSNumber"))) { [] return -2147483648; }
    [mybBoolean] if (!mybBoolean[0]) {
        [mybBoolean,load64,symbol] mybBoolean[0] = load64(symbol("kCFBooleanFalse"));
        [mybBoolean,load64,symbol] mybBoolean[1] = load64(symbol("kCFBooleanTrue"));
    }
    [obj,mybBoolean] if (obj==mybBoolean[0] || obj==mybBoolean[1]) { [] return -2147483648; }
    [abiScaled0,cocoa,obj,sel] var q = abiScaled0(cocoa[0],obj,sel("doubleValue"),65536);
    [q] return q< -1073741824 || q>1073741824 ? -2147483648 : q;
}

// Compilation gets a single scratch bank. A rejected candidate cannot
// partially replace an earlier brush. Decode and inspection skip the bank.
buffer mybProposed[7760];
unverified proc mybCheckCurve(points,row) uses [msg,msg1,classOf,mybScalar,mybProposed] {
    [msg1,points,classOf] if (!msg1(points,"isKindOfClass:",classOf("NSArray"))) { [] return 0; }
    [msg,points] var n = msg(points,"count");
    [n] if (n<2 || n>64) { [] return 0; }
    [] var i = 0;
    [] var previous = -1073741824;
    [i,n] while (i<n) {
        [msg1,points,i] var pair = msg1(points,"objectAtIndex:",i);
        [msg1,pair,classOf,msg] if (!msg1(pair,"isKindOfClass:",classOf("NSArray")) || msg(pair,"count")!=2) { [] return 0; }
        [mybScalar,msg1,pair] var x = mybScalar(msg1(pair,"objectAtIndex:",0));
        [mybScalar,msg1,pair] var y = mybScalar(msg1(pair,"objectAtIndex:",1));
        [x,previous,y] if (x<previous || y== -2147483648) { [] return 0; }
        [x] previous = x;
        [row] if (row) {
            [mybProposed,row,i,x] mybProposed[row+1+i*2] = x;
            [mybProposed,row,i,y] mybProposed[row+2+i*2] = y;
        }
        [i] i = i+1;
    }
    [row] if (row) { [mybProposed,row,n] mybProposed[row] = n; }
    [] return 1;
}

unverified proc mybValidate(settings,compile) uses [mybDictCount,msg,msg1,ns,mybIdentifier,mybSupport,mybAxis,mybScalar,mybProposed,mybCheckCurve] {
    [mybDictCount,settings] var count = mybDictCount(settings);
    [count] if (count<1 || count>256) { [] return 0; }
    [msg,settings] var keys = msg(settings,"keyEnumerator");
    [] var i = 0;
    [i,count] while (i<count) {
        [msg,keys] var key = msg(keys,"nextObject");
        [msg1,settings,key] var record = msg1(settings,"objectForKey:",key);
        [mybIdentifier,key,mybDictCount,record] if (!mybIdentifier(key) || mybDictCount(record)<2) { [] return 0; }
        [mybScalar,msg1,record,ns] var base = mybScalar(msg1(record,"objectForKey:",ns("base_value")));
        [msg1,record,ns] var inputs = msg1(record,"objectForKey:",ns("inputs"));
        [mybDictCount,inputs] var n = mybDictCount(inputs);
        [base,n] if (base== -2147483648 || n<0 || n>32) { [] return 0; }
        [compile,mybSupport,key] var index = compile ? mybSupport(key) : -1;
        [index] if (index>=0) {
            [mybProposed,index,base] mybProposed[index*388] = base;
            [mybProposed,index] mybProposed[index*388+1] = 0;
        }
        [msg,inputs] var axes = msg(inputs,"keyEnumerator");
        [] var j = 0;
        [j,n] while (j<n) {
            [msg,axes] var name = msg(axes,"nextObject");
            [mybIdentifier,name] if (!mybIdentifier(name)) { [] return 0; }
            [index,mybAxis,name] var axis = index<0 ? -1 : mybAxis(name);
            [axis,index] var row = axis<0 ? 0 : 388*index+1+129*axis;
            [mybCheckCurve,msg1,inputs,name,row] if (!mybCheckCurve(msg1(inputs,"objectForKey:",name),row)) { [] return 0; }
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc mybDecode(data) uses [msg,msg1,msg3,classOf,ns,mybDictCount,mybValidate] {
    [data,msg1,classOf,msg] if (!data || !msg1(data,"isKindOfClass:",classOf("NSData")) ||
        !msg(data,"length") || msg(data,"length")>1048576) { [] return 0; }
    [msg3,classOf,data] var root = msg3(classOf("NSJSONSerialization"),"JSONObjectWithData:options:error:",data,0,0);
    [mybDictCount,root] if (mybDictCount(root)<2) { [] return 0; }
    [msg1,root,ns] var version = msg1(root,"objectForKey:",ns("version"));
    [msg1,version,classOf] if (!msg1(version,"isKindOfClass:",classOf("NSNumber")) ||
        !msg1(version,"isEqualToNumber:",msg1(classOf("NSNumber"),"numberWithInteger:",3))) { [] return 0; }
    [msg1,root,ns] var settings = msg1(root,"objectForKey:",ns("settings"));
    [mybValidate,settings] return mybValidate(settings,0) ? settings : 0;
}

unverified proc mybCompile(settings) uses [mybProposed,mybValidate,mybTable] {
    [] var i = 0;
    [i] while (i<20) {
        [mybProposed,i] mybProposed[388*i] = i==0 || i==4 ? 131072 : i==1 || i==12 ? 65536 :
            i==3 || i==15 ? 52429 : i==6 ? 58982 : i==8 ? 32768 : i==13 ? 5898240 :
            i==14 ? 2621 : i==16 || i==17 ? 262144 : 0;
        [mybProposed,i] mybProposed[388*i+1] = 0;
        [mybProposed,i] mybProposed[388*i+130] = 0;
        [mybProposed,i] mybProposed[388*i+259] = 0;
        [i] i = i+1;
    }
    // An omitted opaque_multiply uses MyPaint's default linear pressure.
    [mybProposed] mybProposed[777] = 2;
    [mybProposed] mybProposed[778] = 0;
    [mybProposed] mybProposed[779] = 0;
    [mybProposed] mybProposed[780] = 65536;
    [mybProposed] mybProposed[781] = 65536;
    [mybValidate,settings] if (!mybValidate(settings,1)) { [] return 0; }
    [] i = 0;
    [i] while (i<7760) {
        [mybTable,i,mybProposed] mybTable[i] = mybProposed[i];
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc mybSettingTitle(index) uses [tr] {
    [index,tr] return index==0 ? tr("對數半徑","Log radius") : index==1 ? tr("不透明度","Opacity") :
        index==2 ? tr("不透明度倍率","Opacity multiplier") : index==3 ? tr("硬度","Hardness") :
        index==4 ? tr("每實際半徑筆印數","Dabs per actual radius") :
        index==5 ? tr("每基準半徑筆印數","Dabs per basic radius") :
        index==6 ? tr("不透明度線性化","Opacity linearization") : index==7 ? tr("混色","Smudge") :
        index==8 ? tr("混色長度","Smudge length") : index==9 ? tr("混色對數半徑","Log smudge radius") :
        index==10 ? tr("擦除","Eraser") : index==11 ? tr("鎖定 Alpha","Alpha lock") :
        index==12 ? tr("橢圓筆印長寬比","Dab aspect ratio") : index==13 ? tr("橢圓筆印角度","Dab angle") :
        index==14 ? tr("速度 1 平滑度","Speed 1 slowness") : index==15 ? tr("速度 2 平滑度","Speed 2 slowness") :
        index==16 ? tr("速度 1 伽瑪","Speed 1 gamma") : index==17 ? tr("速度 2 伽瑪","Speed 2 gamma") :
        index==18 ? tr("起筆門檻","Stroke threshold") : tr("每秒筆印數","Dabs per second");
}

// For an unsupported setting, all of its mappings are ignored. For a
// supported setting split its mappings between the two reports.
unverified proc mybAxisList(inputs,index,mode) uses [msg,msg1,classOf,sel,mybAxis,ns,tr] {
    [msg1,msg,inputs,sel] var keys = msg1(msg(inputs,"allKeys"),"sortedArrayUsingSelector:",sel("compare:"));
    [msg,classOf] var list = msg(classOf("NSMutableArray"),"array");
    [msg,keys] var count = msg(keys,"count");
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,keys,i] var key = msg1(keys,"objectAtIndex:",i);
        [mybAxis,key] var axis = mybAxis(key);
        [mode,index,axis] if (mode==(index<0 || axis<0)) {
            [axis] if (axis>=0) {
                [ns,axis,tr] key = ns(!axis ? tr("筆壓 (pressure)","pressure") :
                    axis==1 ? tr("速度 1 (speed1)","speed1") : tr("速度 2 (speed2)","speed2"));
            }
            [msg1,list,key] msg1(list,"addObject:",key);
        }
        [i] i = i+1;
    }
    [msg1,list,ns,tr] return msg1(list,"componentsJoinedByString:",ns(tr("、",", ")));
}

unverified proc mybDetails(settings,mode) uses [mybValidate,msg,msg1,classOf,ns,tr,sel,mybSupport,mybSettingTitle,mybAxisList] {
    [mode,mybValidate,settings] if ((mode!=0 && mode!=1) || !mybValidate(settings,0)) { [] return 0; }
    [msg1,msg,settings,sel] var keys = msg1(msg(settings,"allKeys"),"sortedArrayUsingSelector:",sel("compare:"));
    [msg,classOf] var report = msg(classOf("NSMutableString"),"string");
    [msg,keys] var count = msg(keys,"count");
    [] var i = 0;
    [i,count] while (i<count) {
        [msg1,keys,i] var key = msg1(keys,"objectAtIndex:",i);
        [mybSupport,key] var index = mybSupport(key);
        [mode,index] if (mode || index>=0) {
            [msg1,settings,key] var record = msg1(settings,"objectForKey:",key);
            [mybAxisList,msg1,record,ns,index,mode] var axes = mybAxisList(msg1(record,"objectForKey:",ns("inputs")),index,mode);
            [mode,index,msg,axes] if (!mode || index<0 || msg(axes,"length")) {
                [msg,report] if (msg(report,"length")) { [msg1,report,ns] msg1(report,"appendString:",ns("\n")); }
                [msg1,report,ns,mode,index,tr,mybSettingTitle] msg1(report,"appendString:",ns(mode ?
                    (index<0 ? tr("未支援參數","Unsupported setting") : tr("未支援輸入","Unsupported input")) : mybSettingTitle(index)));
                [msg1,report,ns] msg1(report,"appendString:",ns(" · "));
                [msg1,report,key] msg1(report,"appendString:",key);
                [mode,index] if (!mode || index<0) {
                    [msg1,report,ns] msg1(report,"appendString:",ns(" = "));
                    [msg1,report,msg,record,ns] msg1(report,"appendString:",msg(msg1(record,"objectForKey:",ns("base_value")),"stringValue"));
                }
                [msg,axes] if (msg(axes,"length")) {
                    [msg1,report,ns] msg1(report,"appendString:",ns("  ←  "));
                    [msg1,report,axes] msg1(report,"appendString:",axes);
                }
            }
        }
        [i] i = i+1;
    }
    [msg1,classOf,report] return msg1(classOf("NSString"),"stringWithString:",report);
}
