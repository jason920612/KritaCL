// Normalized pixel brush records. Only property-list values cross the
// app boundary. Native objects stay out of the paint loop.
buffer kpLibrary[3]; // retained NSArray, selected index + 1, failed restore

unverified proc kpObj(record,key) uses [msg1,ns] {
    [msg1,record,ns,key] return msg1(record,"objectForKey:",ns(key));
}
unverified proc kpInt(record,key) uses [kpObj,msg1,classOf,msg] {
    [kpObj,record,key] var value = kpObj(record,key);
    [msg1,value,classOf,msg] return msg1(value,"isKindOfClass:",classOf("NSNumber")) ? msg(value,"integerValue") : 0;
}
unverified proc kpSet(record,key,value) uses [msg2,ns] {
    [record,value] if (!record || !value) { [] return 0; }
    [msg2,record,value,ns,key] msg2(record,"setObject:forKey:",value,ns(key));
    [] return 1;
}
unverified proc kpNum(record,key,n) uses [kpSet,msg1,classOf] {
    [kpSet,record,key,msg1,classOf,n] return kpSet(record,key,msg1(classOf("NSNumber"),"numberWithInteger:",n));
}
unverified proc kpText(record,key) uses [kpObj,msg1,classOf] {
    [kpObj,record,key] var s = kpObj(record,key);
    [msg1,s,classOf] return msg1(s,"isKindOfClass:",classOf("NSString")) ? s : 0;
}
unverified proc kpData(record,key) uses [kpObj,msg1,classOf] {
    [kpObj,record,key] var value = kpObj(record,key);
    [msg1,value,classOf] return msg1(value,"isKindOfClass:",classOf("NSData")) ? value : 0;
}
unverified proc kpRange(record,key,lo,hi) uses [kpObj,kpInt,msg1,classOf] {
    [kpObj,record,key] var value = kpObj(record,key);
    [value] if (!value) { [lo] return !lo; }
    [kpInt,record,key] var n = kpInt(record,key);
    [msg1,value,classOf,n,lo,hi] return msg1(value,"isKindOfClass:",classOf("NSNumber")) && n>=lo && n<=hi;
}

// One byte per sample, plus an eight-byte little-endian size header
// and three bytes of padding for unaligned word reads at the last byte.
unverified proc kpValidMask(data) uses [msg,load32] {
    [msg,data] var size = msg(data,"length");
    [size] if (size<12 || size>262155) { [] return 0; }
    [msg,data] var raw = msg(data,"bytes");
    [load32,raw] var w = load32(raw,0);
    [load32,raw] var h = load32(raw,4);
    [w,h,size] return w>=1 && h>=1 && w<=512 && h<=512 && size==11+w*h;
}
unverified proc kpValidCurve(record,key) uses [kpObj,msg,kpData] {
    [kpObj,record,key,msg,kpData] return !kpObj(record,key) || msg(kpData(record,key),"length")==257;
}
unverified proc kpValid(record) uses [msg1,classOf,kpText,msg,ns,kpInt,kpObj,kpValidMask,kpData,kpRange,kpValidCurve] {
    [msg1,record,classOf] if (!msg1(record,"isKindOfClass:",classOf("NSDictionary"))) { [] return 0; }
    [kpText,record] var name = kpText(record,"name");
    [name,msg,msg1,kpText,record,ns,kpInt] if (!name || !msg(name,"length") || msg(name,"length")>160 ||
        !msg1(kpText(record,"engine"),"isEqualToString:",ns("paintbrush")) || kpInt(record,"error")) { [] return 0; }
    [kpObj,record,kpValidMask,kpData] if ((kpObj(record,"tipMask") && !kpValidMask(kpData(record,"tipMask"))) ||
        (kpObj(record,"patternMask") && !kpValidMask(kpData(record,"patternMask"))) ||
        (kpObj(record,"tip") && !kpObj(record,"tipMask")) ||
        (kpObj(record,"pattern") && !kpObj(record,"patternMask"))) { [] return 0; }
    [kpRange,record,kpValidCurve] return kpRange(record,"diameter",1,200) && kpRange(record,"opacity",0,100) &&
        kpRange(record,"spacing",0,300) && kpRange(record,"flow",0,100) &&
        kpRange(record,"soft",0,100) && kpRange(record,"shape",0,1) &&
        kpRange(record,"patternAmount",0,100) && kpRange(record,"patternScale",0,10000) &&
        kpValidCurve(record,"sizeCurve") && kpValidCurve(record,"opacityCurve") && kpValidCurve(record,"flowCurve");
}

// Curve bytes are copied into owned, padded storage during normalization.
unverified proc kpCurve(bank,i,record,key) uses [kpData,msg,kpNib,load32,kpResponse] {
    [kpData,record,key] var data = kpData(record,key);
    [msg,data] var n = msg(data,"length");
    [msg,data] var p = msg(data,"bytes");
    [kpNib,bank,i] kpNib[bank+16+i] = 0;
    [n,p] if (n!=257 || !p) { [] return 0; }
    [] var j = 0;
    [j] while (j<257) {
        [j] var k = j<254 ? j : 253;
        [load32,p,k] var v = load32(p,k);
        [k,j] while (k<j) { [v] v = v/256; [k] k = k+1; }
        [kpResponse,bank,i,j,v] kpResponse[bank*25+i*257+j] = v%256;
        [j] j = j+1;
    }
    [kpNib,bank,i] kpNib[bank+16+i] = 1;
    [] return 1;
}
unverified proc kpBank(bank,record) uses [kpValid,msg,kpData,kpInt,kpNib,load32,kpCurve] {
    [bank,kpValid,record] if ((bank!=0 && bank!=32) || !kpValid(record)) { [] return 0; }
    [msg,kpData,record] var tip = msg(kpData(record,"tipMask"),"bytes");
    [msg,kpData,record] var tex = msg(kpData(record,"patternMask"),"bytes");
    [kpInt,record] var zoom = kpInt(record,"patternScale");
    [kpNib,bank] kpNib[bank] = 1;
    [kpNib,bank,kpInt,record] kpNib[bank+1] = kpInt(record,"diameter");
    [kpNib,bank,zoom] kpNib[bank+2] = zoom>0 ? zoom : 100;
    [kpNib,bank,tip,load32] kpNib[bank+3] = tip ? load32(tip,0) : 0;
    [kpNib,bank,tip,load32] kpNib[bank+4] = tip ? load32(tip,4) : 0;
    [kpNib,bank,tip] kpNib[bank+5] = tip ? tip+8 : 0;
    [kpNib,bank,tex,load32] kpNib[bank+6] = tex ? load32(tex,0) : 0;
    [kpNib,bank,tex,load32] kpNib[bank+7] = tex ? load32(tex,4) : 0;
    [kpNib,bank,tex] kpNib[bank+8] = tex ? tex+8 : 0;
    [kpNib,bank,kpInt,record] kpNib[bank+9] = kpInt(record,"patternAmount");
    [kpNib,bank,kpInt,record] kpNib[bank+10] = kpInt(record,"soft");
    [kpNib,bank,kpInt,record] kpNib[bank+11] = kpInt(record,"shape");
    [kpNib,bank,kpInt,record] kpNib[bank+12] = kpInt(record,"flow");
    [kpNib,bank,kpInt,record] kpNib[bank+13] = kpInt(record,"pressureSize");
    [kpNib,bank,kpInt,record] kpNib[bank+14] = kpInt(record,"pressureOpacity");
    [kpNib,bank,kpInt,record] kpNib[bank+15] = kpInt(record,"pressureFlow");
    [kpCurve,bank,record] kpCurve(bank,0,record,"sizeCurve");
    [kpCurve,bank,record] kpCurve(bank,1,record,"opacityCurve");
    [kpCurve,bank,record] kpCurve(bank,2,record,"flowCurve");
    [kpNib,bank,kpInt,record] kpNib[bank+19] = kpInt(record,"paintOpAction")==1;
    [kpNib,bank,kpInt,record] kpNib[bank+20] = kpInt(record,"antialias");
    [kpNib,bank,kpInt,record] kpNib[bank+21] = kpInt(record,"patternInvert");
    [] return 1;
}
unverified proc kpCount() uses [msg,kpLibrary] { [msg,kpLibrary] return msg(kpLibrary[0],"count"); }
unverified proc kpAt(i) uses [kpCount,msg1,kpLibrary] {
    [i,kpCount,msg1,kpLibrary] return i>=0 && i<kpCount() ? msg1(kpLibrary[0],"objectAtIndex:",i) : 0;
}
unverified proc kpFind(list,name) uses [msg,msg1,kpText] {
    [name] if (!name) { [] return -1; }
    [] var i = 0;
    [i,msg,list] while (i<msg(list,"count")) {
        [msg1,list,i] var entry = msg1(list,"objectAtIndex:",i);
        [msg1,kpText,entry,name] if (!msg1(kpText(entry,"name"),"caseInsensitiveCompare:",name)) { [i] return i; }
        [i] i = i+1;
    }
    [] return -1;
}

unverified proc kpUse(index,restore) uses [kpAt,finishStroke,kpBank,leaveVectorMode,dismissPickers,state,kpInt,kpNib,setBrushSpacing,kpLibrary,setBrushStyle,kpValid,dynChooseKpp,kpText] {
    [kpAt,index] var record = kpAt(index);
    [record,finishStroke,kpBank,kpValid,dynChooseKpp,kpText] if (!record || !finishStroke() || !kpValid(record) || !dynChooseKpp(kpText(record,"name")) || !kpBank(0,record)) { [] return 0; }
    [leaveVectorMode] leaveVectorMode();
    [dismissPickers] dismissPickers();
    [state,kpInt,record] state[3] = kpInt(record,"erase")!=0;
    [state] state[10] = 0;
    [state] state[26] = 0;
    [restore] if (!restore) {
        [state,kpNib] state[0] = (kpNib[1]+1)/2;
        [state,kpInt,record] state[2] = kpInt(record,"opacity");
        [setBrushSpacing,kpInt,record] setBrushSpacing(kpInt(record,"spacing"));
    }
    [kpLibrary,index] kpLibrary[1] = index+1;
    [setBrushStyle] return setBrushStyle(11);
}
