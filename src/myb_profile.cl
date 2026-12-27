// Negative indices refer only to bundled samples. An imported brush may
// have the same filename without hiding or replacing a built-in example.
unverified proc mybName(id) uses [ns,mybTitle] {
    [id,ns,mybTitle] return id== -1 ? ns("Reeds") : id== -2 ? ns("ReedsWet") : mybTitle(id);
}
unverified proc mybDataFor(id,preview) uses [mybPicture,mybSource,mybName,msg1,ns,msg2,msg,classOf] {
    [id] if (id>0) { [preview,mybPicture,id,mybSource] return preview ? mybPicture(id) : mybSource(id); }
    [id] if (id!= -1 && id!= -2) { [] return 0; }
    [mybName,id] var name = mybName(id);
    [preview] if (preview) { [msg1,name,ns] name = msg1(name,"stringByAppendingString:",ns("_prev")); }
    [msg2,msg,classOf,name,ns,preview] var url = msg2(msg(classOf("NSBundle"),"mainBundle"),"URLForResource:withExtension:",name,ns(preview ? "png" : "myb"));
    [url,msg1,classOf] return url ? msg1(classOf("NSData"),"dataWithContentsOfURL:",url) : 0;
}
// The display name alone is not a brush identity. Verify both the
// original bytes and the name before restoring a selection on launch.
unverified proc mybUse(id,restore) uses [mybDecode,finishStroke,mybCompile,setBrushStyle,myb,leaveVectorMode,dismissPickers,state,mybNominal,mybDataFor] {
    [mybDecode,id,mybDataFor] var settings = mybDecode(mybDataFor(id,0));
    [settings,finishStroke,mybCompile,setBrushStyle] if (!settings || !finishStroke() || !mybCompile(settings) || !setBrushStyle(0)) { [] return 0; }
    [myb,id] myb[0] = id;
    [restore] if (!restore) {
        [leaveVectorMode] leaveVectorMode();
        [dismissPickers] dismissPickers();
        [state] state[3] = 0;
        [state] state[10] = 0;
        [state] state[26] = 0;
        [state,mybNominal] state[0] = mybNominal();
        [state] state[2] = 100;
    }
    [] return 1;
}
unverified proc mybSaveChoice(defaults) uses [mybActive,ns,msg1,classOf,msg2,mybName,mybDataFor] {
    [defaults] if (!defaults) { [] return 0; }
    [mybActive] var id = mybActive();
    [ns] var key = ns("KritaCL.MyPaint.v1");
    [id] if (!id) { [msg1,defaults,key] msg1(defaults,"removeObjectForKey:",key); [] return 1; }
    [id,mybName] var title = mybName(id);
    [id,mybDataFor] var source = mybDataFor(id,0);
    [source,title] if (!source || !title) { [] return 0; }
    [msg1,classOf,title] var pair = msg1(classOf("NSMutableArray"),"arrayWithObject:",title);
    [msg1,pair,source] msg1(pair,"addObject:",source);
    [msg1,pair,ns,id] msg1(pair,"addObject:",ns(id<0 ? "builtin" : "import"));
    [msg2,defaults,pair,key] msg2(defaults,"setObject:forKey:",pair,key);
    [msg1,pair,defaults,key] return msg1(pair,"isEqual:",msg1(defaults,"objectForKey:",key));
}
unverified proc mybRestoreChoice(defaults) uses [msg1,ns,classOf,msg,mybCount,mybUse,mybName,mybDataFor] {
    [msg1,defaults,ns] var pair = msg1(defaults,"objectForKey:",ns("KritaCL.MyPaint.v1"));
    [msg1,pair,classOf,msg] if (!msg1(pair,"isKindOfClass:",classOf("NSArray")) || msg(pair,"count")!=3) { [] return 0; }
    [msg1,pair] var kind = msg1(pair,"objectAtIndex:",2);
    [msg1,ns,kind] var builtin = msg1(ns("builtin"),"isEqual:",kind);
    [builtin,msg1,ns,kind] if (!builtin && !msg1(ns("import"),"isEqual:",kind)) { [] return 0; }
    [builtin] var id = builtin ? -2 : 1;
    [builtin,mybCount] var limit = builtin ? -1 : mybCount();
    [id,limit] while (id<=limit) {
        [msg1,id,pair,mybName,mybDataFor] if (id && msg1(mybName(id),"isEqual:",msg1(pair,"objectAtIndex:",0)) &&
            msg1(mybDataFor(id,0),"isEqual:",msg1(pair,"objectAtIndex:",1))) { [mybUse,id] return mybUse(id,1); }
        [id] id = id+1;
    }
    [] return 0;
}
unverified proc mybForget(id,shelf) uses [finishStroke,mybRemove,mybActive,setBrushStyle,myb] {
    [finishStroke,mybRemove,id,shelf] if (!finishStroke() || !mybRemove(id,shelf)) { [] return 0; }
    [id,mybActive] if (id==mybActive()) { [setBrushStyle] setBrushStyle(0); }
    else { [id,mybActive] if (id<mybActive()) { [myb] myb[0] = myb[0]-1; } }
    [] return 1;
}
