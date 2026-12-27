// AppKit boundary for the layer stack. Only UTF-8 bytes enter history.
// Generated names use physical IDs so reordering a layer does not rename it.
unverified proc defaultLayerName(slot) uses [tr,msg,msg1,classOf,ns] {
    [msg,msg1,classOf,slot] var indexLabel = msg(msg1(classOf("NSNumber"),"numberWithInteger:",slot+1),"stringValue");
    [tr,msg1,ns,indexLabel] return msg1(ns(tr("圖層 ","Layer ")),"stringByAppendingString:",indexLabel);
}

unverified proc layerName(i) uses [adjustKind,fxName,ns,layerSlot,layerNameLength,memAlloc,readLayerNameBytes,msg1,classOf,memFree,defaultLayerName] {
    [layerSlot,i] var slot = layerSlot(i);
    [slot] if (slot<0) { [] return 0; }
    [layerNameLength,slot] if (layerNameLength(slot)) {
        [memAlloc] var raw = memAlloc(100);
        [raw] if (raw) {
            [readLayerNameBytes,slot,raw] readLayerNameBytes(slot,raw);
            [msg1,classOf,raw] var title = msg1(classOf("NSString"),"stringWithUTF8String:",raw);
            [memFree,raw] memFree(raw);
            [title] if (title) { [title] return title; }
        }
    }
    [adjustKind,i] if (adjustKind(i)) { [ns,fxName,adjustKind,i] return ns(fxName(adjustKind(i))); }
    [defaultLayerName,slot] return defaultLayerName(slot);
}

// Eliminate control characters and explicit line breaks before XML export.
// Keep printable Unicode, including combining marks and emoji joiners.
unverified proc cleanLayerName(value) uses [msg,msg1,msg2,classOf,ns] {
    [value,msg1,classOf] if (!value || !msg1(value,"isKindOfClass:",classOf("NSString"))) { [] return 0; }
    [msg,classOf] var excluded = msg(msg(classOf("NSMutableCharacterSet"),"new"),"autorelease");
    [msg2,excluded] msg2(excluded,"addCharactersInRange:",0,32);
    [msg2,excluded] msg2(excluded,"addCharactersInRange:",127,33);
    [msg2,excluded] msg2(excluded,"addCharactersInRange:",8232,2);
    [msg2,excluded] msg2(excluded,"addCharactersInRange:",65534,2);
    [msg1,value,excluded] var parts = msg1(value,"componentsSeparatedByCharactersInSet:",excluded);
    [msg1,parts,ns] var text = msg1(parts,"componentsJoinedByString:",ns(" "));
    [msg1,text,msg,classOf] return msg1(text,"stringByTrimmingCharactersInSet:",
        msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet"));
}

// Imported names may be longer than the inline budget. Keep the largest
// prefix that ends at a composed character boundary. For an NSRange the
// first integer return register is its location; the length is unused.
unverified proc fitLayerName(text) uses [msg,msg1,ns] {
    [msg,text] var count = msg(text,"length");
    [count] if (!count) { [ns] return ns(""); }
    [count] var end = count<96 ? count : 96;
    [end,count] if (end<count) {
        [msg1,text,end] end = msg1(text,"rangeOfComposedCharacterSequenceAtIndex:",end);
    }
    [end] while (end>0) {
        [msg1,text,end] var prefixText = msg1(text,"substringToIndex:",end);
        [msg1,prefixText] var bytes = msg1(prefixText,"lengthOfBytesUsingEncoding:",4);
        [bytes] if (bytes>0 && bytes<=96) { [prefixText] return prefixText; }
        [msg1,text,end] end = msg1(text,"rangeOfComposedCharacterSequenceAtIndex:",end-1);
    }
    [ns] return ns("");
}

unverified proc writeLayerName(slot,title,record) uses [msg,msg1,msg3,setLayerNameBytes,memAlloc,memFree,layerCapacity] {
    [slot,title,layerCapacity] if (slot<0 || slot>=layerCapacity() || !title) { [] return 0; }
    // An explicit name can look exactly like an automatically numbered
    // label. Keep its bytes, including across language changes and undo.
    [msg,title] if (!msg(title,"length")) {
        [setLayerNameBytes,slot,record] return setLayerNameBytes(slot,0,0,record);
    }
    [msg1,title] var count = msg1(title,"lengthOfBytesUsingEncoding:",4);
    [count] if (count<1 || count>96) { [] return 0; }
    [memAlloc] var raw = memAlloc(100);
    [raw] if (!raw) { [] return 0; }
    [msg3,title,raw,setLayerNameBytes,slot,count,record] var ok = msg3(title,"getCString:maxLength:encoding:",raw,100,4) &&
        setLayerNameBytes(slot,raw,count,record);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

unverified proc installLayerName(i,text) uses [layerSlot,cleanLayerName,fitLayerName,writeLayerName] {
    [cleanLayerName,text] var clean = cleanLayerName(text);
    [clean] if (!clean) { [] return 0; }
    [writeLayerName,layerSlot,i,fitLayerName,clean] return writeLayerName(layerSlot(i),fitLayerName(clean),0);
}
unverified proc renameLayer(text) uses [cleanLayerName,msg,layerSlot,layerActive,writeLayerName] {
    [cleanLayerName,text] var clean = cleanLayerName(text);
    [msg,clean] if (!clean || !msg(clean,"length")) { [] return 0; }
    [writeLayerName,layerSlot,layerActive,clean] return writeLayerName(layerSlot(layerActive()),clean,1);
}

unverified proc renameLayerPanel() uses [tr,paintUp,layerName,layerActive,msg,msg1,msgV,classOf,vec,ns,cleanLayerName,renameLayer] {
    [paintUp] paintUp();
    [layerName,layerActive] var current = layerName(layerActive());
    [current] if (!current) { [] return 0; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,classOf,current] var field = msg1(classOf("NSTextField"),"textFieldWithString:",current);
    [alert,field] if (!alert || !field) { [] return 0; }
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("重新命名圖層","Rename Layer")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("輸入圖層名稱，最多可容納 32 個常用中文字。","Enter a layer name up to 96 UTF-8 bytes long.")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("重新命名","Rename")));
    [tr,msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [tr,msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns(tr("圖層名稱","Layer name")));
    [msgV,field,vec] msgV(field,"setFrame:",0,0,0,0,vec(0,0,334,26));
    [msg1,alert,field] msg1(alert,"setAccessoryView:",field);
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [msg,alert] var response = msg(alert,"runModal");
    [response] while (response==1000) {
        [cleanLayerName,msg,field] var clean = cleanLayerName(msg(field,"stringValue"));
        [msg1,clean] var bytes = msg1(clean,"lengthOfBytesUsingEncoding:",4);
        [bytes] if (bytes && bytes<=96) { [renameLayer,clean] return renameLayer(clean); }
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("名稱不可空白，最多 96 個 UTF-8 位元組。","Enter a nonempty name up to 96 UTF-8 bytes long.")));
        [msg1,msg,alert,field] msg1(msg(alert,"window"),"makeFirstResponder:",field);
        [msg1,field] msg1(field,"selectText:",0);
        [msg,alert] response = msg(alert,"runModal");
    }
    [] return 0;
}

// Let AppKit measure and truncate the single line, including composed
// sequences, in the exact available width between the lock and blend menu.
unverified proc drawLayerName(i,x,y,width,rgb) uses [drawStackTitle,layerName] {
    [drawStackTitle,layerName,i,x,y,width,rgb] return drawStackTitle(layerName(i),x,y,width,rgb);
}
unverified proc drawStackTitle(title,x,y,width,rgb) uses [msg,msg1,msg2,msgV,classOf,vec,rgba,surface,gfx,load64,symbol] {
    [title,width] if (!title || width<1) { [] return 0; }
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var style = msg(msg(classOf("NSMutableParagraphStyle"),"new"),"autorelease");
    [msg1,style] msg1(style,"setLineBreakMode:",4);
    [msg2,attrs,style,load64,symbol] msg2(attrs,"setObject:forKey:",style,load64(symbol("NSParagraphStyleAttributeName")));
    [msgV,classOf,vec] var font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(13,0,0,0));
    [msgV,classOf,rgba,rgb] var ink = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb));
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,ink,gfx] msg2(attrs,"setObject:forKey:",ink,gfx[17]);
    [msgV,title,attrs,vec,x,y,width,surface] return msgV(title,"drawInRect:withAttributes:",attrs,0,0,0,vec(x,surface[1]-y-18,width,18));
}
