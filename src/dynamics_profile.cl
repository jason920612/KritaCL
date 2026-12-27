// Live slots 0..10 belong to built-in styles, 11 follows the selected
// KPP name, and 12 belongs to the editor. Never save slot 12 on Cancel.
// Retain the named records and selected name across autorelease pools.
buffer dynProfile[3]; // NSMutableDictionary, NSString, editing style + 1

unverified proc dynNameValid(name) uses [msg,msg1,classOf,abiCall,symbol] {
    [name,msg1,classOf,msg] if (!name || !msg1(name,"isKindOfClass:",classOf("NSString")) ||
        !msg(name,"length") || msg(name,"length")>160) { [] return 0; }
    [msg,name] var text = msg(name,"UTF8String");
    [text,abiCall,symbol,msg1,name] return text && abiCall(symbol("strlen"),text,0,0,0,0,0,0)==msg1(name,"lengthOfBytesUsingEncoding:",4);
}

// Follow the same name comparison as kpFind, independent of shelf order.
unverified proc dynNamedKey(records,name) uses [msg,msg1] {
    [name] if (!name) { [] return 0; }
    [msg,records] var keys = msg(records,"keyEnumerator");
    [msg,keys] var key = msg(keys,"nextObject");
    [key] while (key) {
        [msg1,key,name] if (!msg1(key,"caseInsensitiveCompare:",name)) { [key] return key; }
        [msg,keys] key = msg(keys,"nextObject");
    }
    [] return 0;
}

unverified proc dynFieldsOK(p) uses [load32] {
    [p] if (!p) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [load32,p,i] if (load32(p,4*i)>(i%6 ? 256 : 6)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}
unverified proc dynRecord(style) uses [msg,msg1,classOf,dynGet,store32,dynFieldsOK] {
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",96);
    [msg,data] var p = msg(data,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [store32,p,i,dynGet,style] store32(p,4*i,dynGet(style,i/6,i%6));
        [i] i = i+1;
    }
    [dynFieldsOK,p,data] return dynFieldsOK(p) ? data : 0;
}

// Called only after the whole preference, including every KPP, passed
// validation. An absent record means four inactive linear responses.
unverified proc dynInstall(style,p) uses [dynReset,dynSet,load32] {
    [p] if (!p) { [dynReset,style] return dynReset(style,-1); }
    [] var i = 0;
    [i] while (i<24) {
        [dynSet,style,i,load32,p] dynSet(style,i/6,i%6,load32(p,4*i));
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc dynUseRecords(records) uses [dynProfile,msg] {
    [records] if (!records) { [] return 0; }
    [msg,records] msg(records,"retain");
    [msg,dynProfile] msg(dynProfile[0],"release");
    [dynProfile,records] dynProfile[0] = records;
    [] return 1;
}

// Stage the outgoing KPP or an explicit edit without mutating the live
// dictionary. Entirely default presets need no persistent entry.
unverified proc dynSnapshot(target) uses [dynProfile,msg,msg1,msg2,classOf,dynRecord,dynNamedKey,load32] {
    [dynProfile,msg,msg1,classOf] var records = dynProfile[0] ?
        msg1(classOf("NSMutableDictionary"),"dictionaryWithDictionary:",dynProfile[0]) :
        msg(classOf("NSMutableDictionary"),"dictionary");
    [dynProfile] var name = dynProfile[1];
    [records,name] if (!records || !name) { [records] return records; }
    [dynRecord,target] var data = dynRecord(target==11 ? 12 : 11);
    [data] if (!data) { [] return 0; }
    [dynNamedKey,records,name] var key = dynNamedKey(records,name);
    [key] if (key) { [msg1,records,key] msg1(records,"removeObjectForKey:",key); }
    [msg,data] var p = msg(data,"bytes");
    [] var i = 0;
    [i] while (i<24) {
        [load32,p,i] if (load32(p,4*i)!=(i%6 ? (i%6-1)*64 : 0)) {
            [msg,records] if (msg(records,"count")>=256) { [] return 0; }
            [msg2,records,data,name] msg2(records,"setObject:forKey:",data,name);
            [records] return records;
        }
        [i] i = i+1;
    }
    [records] return records;
}

unverified proc dynChooseKpp(name) uses [dynNameValid,dynSnapshot,dynProfile,dynNamedKey,dynUseRecords,dynInstall,msg,msg1] {
    [dynNameValid,name] if (!dynNameValid(name)) { [] return 0; }
    [dynSnapshot] var records = dynSnapshot(-1);
    [records] if (!records) { [] return 0; }
    [msg,name] var next = msg(name,"copy");
    [next] if (!next) { [] return 0; }
    [dynNamedKey,records,next] var key = dynNamedKey(records,next);
    [dynInstall,key,msg,msg1,records] dynInstall(11,key ? msg(msg1(records,"objectForKey:",key),"bytes") : 0);
    [dynUseRecords,records] dynUseRecords(records);
    [msg,dynProfile] msg(dynProfile[1],"release");
    [dynProfile,next] dynProfile[1] = next;
    [dynProfile] dynProfile[2] = 0;
    [] return 1;
}
unverified proc dynRemoveKpp(name) uses [dynNameValid,dynProfile,dynNamedKey,msg,msg1,dynReset] {
    [dynNameValid,name] if (!dynNameValid(name)) { [] return 0; }
    [dynNamedKey,dynProfile,name] var key = dynNamedKey(dynProfile[0],name);
    [dynProfile,msg1,name] if (dynProfile[1] && !msg1(dynProfile[1],"caseInsensitiveCompare:",name)) {
        [msg,dynProfile] msg(dynProfile[1],"release");
        [dynProfile] dynProfile[1] = 0;
        [dynProfile] if (dynProfile[2]==12) { [dynProfile] dynProfile[2] = 0; }
        [dynReset] dynReset(11,-1);
    }
    [key] if (key) { [msg1,dynProfile,key] msg1(dynProfile[0],"removeObjectForKey:",key); }
    [] return 1;
}

// DYN1: u32 magic, named count, 11 x 24 built-in u32 fields, then
// (UTF-8 byte count, name, 24 u32 fields) per KPP, and a trailing CRC32.
// At most 256 names of 160 UTF-16 units, conservatively 640 bytes each.
unverified proc dynDecode(data) uses [msg,msg1,msg2,msg3,classOf,load32,oraSelectionCRC,dynFieldsOK,dynNameValid,dynNamedKey,kpLibrary,kpFind] {
    [msg1,data,classOf] if (!msg1(data,"isKindOfClass:",classOf("NSData"))) { [] return 0; }
    [msg,data] var n = msg(data,"length");
    [n] if (n<1068 || n>190508) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [p,load32,n,oraSelectionCRC] if (!p || load32(p,0)!=827218244 || load32(p,4)>256 ||
        oraSelectionCRC(p,n-4)!=load32(p,n-4)) { [] return 0; }
    [] var pos = 8;
    [pos] while (pos<1064) {
        [dynFieldsOK,p,pos] if (!dynFieldsOK(p+pos)) { [] return 0; }
        [pos] pos = pos+96;
    }
    [msg,classOf] var records = msg(classOf("NSMutableDictionary"),"dictionary");
    [load32,p] var remaining = load32(p,4);
    [remaining] while (remaining>0) {
        [pos,n] if (pos+101>n-4) { [] return 0; }
        [load32,p,pos] var bytes = load32(p,pos);
        [pos] pos = pos+4;
        [bytes,pos,n] if (bytes<1 || bytes>640 || pos+bytes+96>n-4) { [] return 0; }
        [msg,msg3,classOf,p,pos,bytes] var name = msg(msg3(msg(classOf("NSString"),"alloc"),
            "initWithBytes:length:encoding:",p+pos,bytes,4),"autorelease");
        [dynNameValid,name,msg1,bytes,dynNamedKey,records] if (!dynNameValid(name) ||
            msg1(name,"lengthOfBytesUsingEncoding:",4)!=bytes || dynNamedKey(records,name)) { [] return 0; }
        [pos,bytes] pos = pos+bytes;
        [dynFieldsOK,p,pos] if (!dynFieldsOK(p+pos)) { [] return 0; }
        [msg2,classOf,p,pos] var record = msg2(classOf("NSData"),"dataWithBytes:length:",p+pos,96);
        [record] if (!record) { [] return 0; }
        [msg2,records,record,name] msg2(records,"setObject:forKey:",record,name);
        [pos] pos = pos+96;
        [remaining] remaining = remaining-1;
    }
    [pos,n] if (pos!=n-4) { [] return 0; }
    // Only a successfully loaded shelf can establish that a name was
    // removed. Preserve settings through a missing or unreadable shelf.
    [kpLibrary] if (kpLibrary[0] && !kpLibrary[2]) {
        [msg,records] var keys = msg(records,"allKeys");
        [msg,keys] var i = msg(keys,"count");
        [i] while (i>0) {
            [i] i = i-1;
            [msg1,keys,i] var key = msg1(keys,"objectAtIndex:",i);
            [kpFind,kpLibrary,key] if (kpFind(kpLibrary[0],key)<0) { [msg1,records,key] msg1(records,"removeObjectForKey:",key); }
        }
    }
    [records] return records;
}

unverified proc dynLoad(defaults) uses [dynProfile,dynDecode,dynNamedKey,dynInstall,dynUseRecords,msg,msg1,classOf,ns] {
    [defaults] if (!defaults) { [] return 0; }
    [msg1,defaults,ns] var data = msg1(defaults,"objectForKey:",ns("KritaCL.Dynamics.v1"));
    [data,dynDecode,msg,classOf] var records = data ? dynDecode(data) : msg(classOf("NSMutableDictionary"),"dictionary");
    [records] if (!records) { [] return 0; }
    [dynNamedKey,records,dynProfile] var key = dynNamedKey(records,dynProfile[1]);
    [msg,data] var p = msg(data,"bytes");
    [] var i = 0;
    [i] while (i<11) {
        [dynInstall,i,p] dynInstall(i,p ? p+8+i*96 : 0);
        [i] i = i+1;
    }
    [dynInstall,key,msg,msg1,records] dynInstall(11,key ? msg(msg1(records,"objectForKey:",key),"bytes") : 0);
    [dynProfile] dynProfile[2] = 0;
    [dynUseRecords,records] return dynUseRecords(records);
}

// A normal preferences save must not erase a damaged profile. An
// explicit Apply can replace it after previewing the recovered settings.
unverified proc dynWrite(defaults,records,target) uses [msg,msg1,msg2,classOf,ns,store32,oraSelectionCRC,dynRecord,dynDecode] {
    [defaults,records,msg] if (!defaults || !records || msg(records,"count")>256) { [] return 0; }
    [ns] var key = ns("KritaCL.Dynamics.v1");
    [msg1,defaults,key] var old = msg1(defaults,"objectForKey:",key);
    [target,old,dynDecode] if (target<0 && old && !dynDecode(old)) { [] return 0; }
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",8);
    [msg,data] var ptr = msg(data,"mutableBytes");
    [ptr] if (!ptr) { [] return 0; }
    [store32,ptr] store32(ptr,0,827218244);
    [store32,ptr,msg,records] store32(ptr,4,msg(records,"count"));
    [] var i = 0;
    [i] while (i<11) {
        [dynRecord,i,target] var record = dynRecord(target==i ? 12 : i);
        [record] if (!record) { [] return 0; }
        [msg1,data,record] msg1(data,"appendData:",record);
        [i] i = i+1;
    }
    [msg,records] var keys = msg(records,"keyEnumerator");
    [msg,keys] var name = msg(keys,"nextObject");
    [name] while (name) {
        [msg1,name] var encoded = msg1(name,"dataUsingEncoding:",4);
        [msg,encoded] var n = msg(encoded,"length");
        [n] if (n<1 || n>640) { [] return 0; }
        [msg,data] var offset = msg(data,"length");
        [msg1,data] msg1(data,"increaseLengthBy:",4);
        [store32,msg,data,offset,n] store32(msg(data,"mutableBytes"),offset,n);
        [msg1,data,encoded] msg1(data,"appendData:",encoded);
        [msg1,data,records,name] msg1(data,"appendData:",msg1(records,"objectForKey:",name));
        [msg,keys] name = msg(keys,"nextObject");
    }
    [msg,data] var end = msg(data,"length");
    [msg1,data] msg1(data,"increaseLengthBy:",4);
    [msg,data] ptr = msg(data,"mutableBytes");
    [oraSelectionCRC,ptr,end] var crc = oraSelectionCRC(ptr,end);
    [crc] if (crc<0) { [] return 0; }
    [store32,ptr,end,crc] store32(ptr,end,crc);
    [msg2,defaults,data,key] msg2(defaults,"setObject:forKey:",data,key);
    [msg1,data,defaults,key] return msg1(data,"isEqual:",msg1(defaults,"objectForKey:",key));
}
unverified proc dynSave(defaults) uses [dynWrite,dynSnapshot] {
    [dynWrite,defaults,dynSnapshot] return dynWrite(defaults,dynSnapshot(-1),-1);
}

unverified proc dynEditing() uses [dynProfile,brushStyle] {
    [dynProfile,brushStyle] return dynProfile[2] && dynProfile[2]==brushStyle()+1;
}
unverified proc dynEditBegin() uses [dynProfile,brushStyle,dynGet,dynSet] {
    [dynProfile] dynProfile[2] = 0;
    [brushStyle] var style = brushStyle();
    [style,dynProfile] if (style<0 || style>11 || (style==11 && !dynProfile[1])) { [] return 0; }
    [] var i = 0;
    [i] while (i<24) {
        [dynSet,i,dynGet,style] if (!dynSet(12,i/6,i%6,dynGet(style,i/6,i%6))) { [] return 0; }
        [i] i = i+1;
    }
    [dynProfile,style] dynProfile[2] = style+1;
    [] return 1;
}
unverified proc dynEditGet(channel,field) uses [dynEditing,dynGet] {
    [dynEditing,dynGet,channel,field] return dynEditing() ? dynGet(12,channel,field) : 0;
}
unverified proc dynEditSet(channel,field,value) uses [dynEditing,dynSet] {
    [dynEditing,dynSet,channel,field,value] return dynEditing() && dynSet(12,channel,field,value);
}
unverified proc dynEditReset(channel) uses [dynEditing,dynReset] {
    [dynEditing,dynReset,channel] return dynEditing() && dynReset(12,channel);
}
unverified proc dynEditCurve(channel,input) uses [dynEditing,dynCurve] {
    [dynEditing,dynCurve,channel,input] return dynEditing() && channel>=0 && channel<4 && input>=0 && input<=256 ? dynCurve(12,channel,input) : 0;
}

// Writing the proposed settings precedes publication. A failed Apply
// leaves both the active brush and the editable copy available for retry.
unverified proc dynAccept(defaults) uses [dynEditing,dynProfile,dynSnapshot,dynWrite,dynRecord,dynInstall,dynUseRecords,msg] {
    [dynEditing] if (!dynEditing()) { [] return 0; }
    [dynProfile] var target = dynProfile[2]-1;
    [dynSnapshot,target] var records = dynSnapshot(target);
    [dynRecord] var data = dynRecord(12);
    [records,data,defaults,dynWrite,target] if (!records || !data || (defaults && !dynWrite(defaults,records,target))) { [] return 0; }
    [dynInstall,target,msg,data] dynInstall(target,msg(data,"bytes"));
    [dynProfile] dynProfile[2] = 0;
    [dynUseRecords,records] return dynUseRecords(records);
}
unverified proc dynEditCommit() uses [dynAccept] { [dynAccept] return dynAccept(0); }
unverified proc dynEditApply() uses [dynAccept,msg,classOf] {
    [msg,classOf] var defaults = msg(classOf("NSUserDefaults"),"standardUserDefaults");
    [defaults,dynAccept] return defaults && dynAccept(defaults);
}

// Invalidate the editor without touching live slots or the preference store.
// The next Begin always populates all 24 fields from the selected brush.
unverified proc dynEditCancel() uses [dynProfile] {
    [dynProfile] dynProfile[2] = 0;
    [] return 1;
}
