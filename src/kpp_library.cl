// The shelf contains self-contained records. Never follow a path stored
// in a preset, and never overwrite a shelf which failed validation.
unverified proc kpShelfURL(create) uses [msg,classOf,msg2,msg1,ns,msg4] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,msg2,manager] var root = msg(msg2(manager,"URLsForDirectory:inDomains:",14,1),"firstObject");
    [msg1,root,ns] var dir = msg1(root,"URLByAppendingPathComponent:",ns("KritaCL"));
    [create,msg4,manager,dir] if (create && !msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,1,0,0)) { [] return 0; }
    [msg1,dir,ns] return msg1(dir,"URLByAppendingPathComponent:",ns("Brushes-v1.plist"));
}

unverified proc kpShelfRead(url) uses [msg1,msg,classOf,readBoundedFile,msg4,kpInt,kpObj,kpValid,kpFind,kpText] {
    [url] if (!url) { [] return 0; }
    [msg1,msg,classOf,url] if (!msg1(msg(classOf("NSFileManager"),"defaultManager"),"fileExistsAtPath:",msg(url,"path"))) {
        [msg,classOf] return msg(classOf("NSArray"),"array");
    }
    [readBoundedFile,url] var data = readBoundedFile(url,33554432);
    [data] if (!data) { [] return 0; }
    [msg4,classOf,data] var root = msg4(classOf("NSPropertyListSerialization"),"propertyListWithData:options:format:error:",data,0,0,0);
    [msg1,root,classOf,kpInt] if (!msg1(root,"isKindOfClass:",classOf("NSDictionary")) || kpInt(root,"version")!=1) { [] return 0; }
    [kpObj,root] var list = kpObj(root,"presets");
    [msg1,list,classOf,msg] if (!msg1(list,"isKindOfClass:",classOf("NSArray")) || msg(list,"count")>256) { [] return 0; }
    [] var i = 0;
    [i,msg,list] while (i<msg(list,"count")) {
        [msg1,list,i] var record = msg1(list,"objectAtIndex:",i);
        [kpValid,record,kpFind,list,kpText,i] if (!kpValid(record) || kpFind(list,kpText(record,"name"))!=i) { [] return 0; }
        [i] i = i+1;
    }
    [list] return list;
}

unverified proc kpShelfLoad(url) uses [kpShelfRead,kpLibrary,finishStroke,brushStyle,setBrushStyle,kpNib,msg] {
    [kpShelfRead,url] var list = kpShelfRead(url);
    [kpLibrary,list] kpLibrary[2] = !list;
    [list,finishStroke] if (!list || !finishStroke()) { [] return 0; }
    [brushStyle] if (brushStyle()==11) { [setBrushStyle] setBrushStyle(0); }
    [kpNib] kpNib[0] = 0;
    [kpNib] kpNib[32] = 0;
    [kpLibrary] kpLibrary[1] = 0;
    [msg,kpLibrary] msg(kpLibrary[0],"release");
    [kpLibrary,msg,list] kpLibrary[0] = msg(list,"retain");
    [] return 1;
}

// Entries shared with the previous list stay alive across the atomic
// write. On deletion invalidate the active bank before dropping its data.
unverified proc kpCommit(list,url) uses [kpLibrary,msg,classOf,kpNum,kpSet,msg4,finishStroke,msg2,kpAt,kpFind,kpText,msg1,brushStyle,setBrushStyle,kpNib] {
    [list,url,kpLibrary,msg] if (!list || !url || kpLibrary[2] || msg(list,"count")>256) { [] return 0; }
    [msg,classOf] var root = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpNum,root] kpNum(root,"version",1);
    [kpSet,root,list] kpSet(root,"presets",list);
    [msg4,classOf,root] var data = msg4(classOf("NSPropertyListSerialization"),"dataWithPropertyList:format:options:error:",root,200,0,0);
    [data,msg,finishStroke,msg2,url] if (!data || msg(data,"length")>33554432 || !finishStroke() || !msg2(data,"writeToURL:atomically:",url,1)) { [] return 0; }
    [kpAt,kpLibrary] var active = kpAt(kpLibrary[1]-1);
    [active,kpFind,list,kpText] var index = active ? kpFind(list,kpText(active,"name")) : -1;
    [index,msg1,list,active] if (index<0 || msg1(list,"objectAtIndex:",index)!=active) {
        [brushStyle] if (brushStyle()==11) { [setBrushStyle] setBrushStyle(0); }
        [kpNib] kpNib[0] = 0;
        [] index = -1;
    }
    [kpLibrary,index] kpLibrary[1] = index+1;
    [kpNib] kpNib[32] = 0;
    [kpLibrary] var prior = kpLibrary[0];
    [kpLibrary,msg,list] kpLibrary[0] = msg(list,"copy");
    [msg,prior] msg(prior,"release");
    [] return 1;
}

unverified proc kpRemove(index,url) uses [kpAt,msg1,classOf,kpLibrary,kpCommit,msg,kpText,dynRemoveKpp] {
    [kpAt,index] if (!kpAt(index)) { [] return 0; }
    [msg1,classOf,kpLibrary] var list = msg1(classOf("NSMutableArray"),"arrayWithArray:",kpLibrary[0]);
    [msg1,list,index] msg1(list,"removeObjectAtIndex:",index);
    [msg,kpText,kpAt,index] var name = msg(kpText(kpAt(index),"name"),"retain");
    [kpCommit,list,url] var removed = kpCommit(list,url);
    [removed] if (removed) { [dynRemoveKpp,name] dynRemoveKpp(name); }
    [msg,name] msg(name,"release");
    [removed] return removed;
}

unverified proc kpSaveChoice(defaults) uses [ns,brushStyle,kpText,kpAt,kpLibrary,msg2,msg1] {
    [ns] var key = ns("KritaCL.KPP.Selected.v1");
    [brushStyle,kpText,kpAt,kpLibrary] var name = brushStyle()==11 ? kpText(kpAt(kpLibrary[1]-1),"name") : 0;
    [name] if (name) { [msg2,defaults,name,key] msg2(defaults,"setObject:forKey:",name,key); }
    else { [msg1,defaults,key] msg1(defaults,"removeObjectForKey:",key); }
    [] return 1;
}

unverified proc kpRestoreChoice(defaults) uses [msg1,ns,kpUse,kpFind,kpLibrary] {
    [msg1,defaults,ns] var name = msg1(defaults,"stringForKey:",ns("KritaCL.KPP.Selected.v1"));
    [name,kpUse,kpFind,kpLibrary] return name && kpUse(kpFind(kpLibrary[0],name),1);
}
