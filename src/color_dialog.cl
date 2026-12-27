// The most recent ten distinct sRGB colors, in this session only.
// Store the count separately so black (zero) is a regular swatch.
buffer recentColors[11];

unverified proc rememberColor(rgb) uses [recentColors] {
    [rgb] if (rgb<0 || rgb>16777215) { [] return 0; }
    [] var i = 1;
    [i,recentColors,rgb] while (i<=recentColors[0] && recentColors[i]!=rgb) { [i] i = i+1; }
    [i,recentColors] if (i>recentColors[0] && i<=10) { [recentColors,i] recentColors[0] = i; }
    [i] if (i>10) { [] i = 10; }
    [i] while (i>1) {
        [recentColors,i] recentColors[i] = recentColors[i-1];
        [i] i = i-1;
    }
    [recentColors,rgb] recentColors[1] = rgb;
    [] return 1;
}

unverified proc colorHex(rgb) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("#");
    [] var shift = 1048576;
    [shift] while (shift) {
        [rgb,shift] var digit = rgb/shift%16;
        [digit] if (digit<10) { [num,digit] num(digit); }
        else {
            [put,digit] put(digit==10 ? "A" : digit==11 ? "B" : digit==12 ? "C" :
                digit==13 ? "D" : digit==14 ? "E" : "F");
        }
        [shift] shift = shift/16;
    }
    [finish] return finish();
}

unverified proc colorNumbers(rgb) uses [capture,put,num,finish] {
    [capture] capture();
    [put] put("R  ");
    [num,rgb] num(rgb/65536);
    [put] put("       G  ");
    [num,rgb] num(rgb/256%256);
    [put] put("       B  ");
    [num,rgb] num(rgb%256);
    [finish] return finish();
}

// Parse exactly six ASCII hexadecimal digits. Leading and trailing
// whitespace and a single leading # are optional. -1 denotes invalid input.
unverified proc parseColor(value) uses [msg,msg1,classOf] {
    [value] if (!value) { [] return -1; }
    [msg1,value,msg,classOf] var text = msg1(value,"stringByTrimmingCharactersInSet:",
        msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet"));
    [msg,text] var count = msg(text,"length");
    [count,msg1,text] if (count!=6 && (count!=7 || msg1(text,"characterAtIndex:",0)!=35)) { [] return -1; }
    [count] var i = count-6;
    [] var rgb = 0;
    [i,count] while (i<count) {
        [msg1,text,i] var ch = msg1(text,"characterAtIndex:",i);
        [ch] var digit = ch>=48 && ch<=57 ? ch-48 : ch>=65 && ch<=70 ? ch-55 :
            ch>=97 && ch<=102 ? ch-87 : -1;
        [digit] if (digit<0) { [] return -1; }
        [rgb,digit] rgb = rgb*16+digit;
        [i] i = i+1;
    }
    [rgb] return rgb;
}

unverified proc colorBox(group,x,y,size,rgb) uses [msgV,msg,classOf,vec,msg1,rgba] {
    [msgV,msg,classOf,vec,x,y,size] var box = msgV(msg(classOf("NSBox"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(x,y,size,size));
    [msg,box] msg(box,"autorelease");
    [msg1,box] msg1(box,"setBoxType:",4);
    [msg1,box] msg1(box,"setBorderType:",1);
    [msg1,box,msg,classOf] msg1(box,"setBorderColor:",msg(classOf("NSColor"),"separatorColor"));
    [msg1,box,msgV,classOf,rgba,rgb] msg1(box,"setFillColor:",msgV(classOf("NSColor"),
        "colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb)));
    [msgV,box,vec,size] msgV(box,"setCornerRadius:",0,0,0,0,vec(size>40 ? 9 : 5,0,0,0));
    [msg1,group,box] msg1(group,"addSubview:",box);
    [box] return box;
}

// A swatch copies its hex value into the native text field. The alert's
// Apply button is the only operation that changes the document or history.
// NSInvocation and its arguments live in the surrounding modal event pool.
unverified proc colorChip(group,field,x,rgb) uses [colorBox,msgV,msg,classOf,vec,msg1,ns,colorHex,sel,msg2,qvec] {
    [colorBox,group,x,rgb] colorBox(group,x,4,30,rgb);
    [msgV,msg,classOf,vec,x] var button = msgV(msg(classOf("NSButton"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(x,4,30,30));
    [msg,button] msg(button,"autorelease");
    [msg1,button] msg1(button,"setBordered:",0);
    [msg1,button,ns] msg1(button,"setTitle:",ns(""));
    [ns,colorHex,rgb] var name = ns(colorHex(rgb));
    [msg1,button,name] msg1(button,"setAccessibilityLabel:",name);
    [msg1,button,name] msg1(button,"setToolTip:",name);
    [sel] var setter = sel("setStringValue:");
    [msg1,field,setter] var signature = msg1(field,"methodSignatureForSelector:",setter);
    [msg1,classOf,signature] var action = msg1(classOf("NSInvocation"),"invocationWithMethodSignature:",signature);
    [msg1,action,field] msg1(action,"setTarget:",field);
    [msg1,action,setter] msg1(action,"setSelector:",setter);
    [msg2,action,qvec,name] msg2(action,"setArgument:atIndex:",qvec(name,0,0,0),2);
    [msg,action] msg(action,"retainArguments");
    [msg1,button,action] msg1(button,"setTarget:",action);
    [msg1,button,sel] msg1(button,"setAction:",sel("invoke"));
    [msg1,group,button] msg1(group,"addSubview:",button);
    [button] return button;
}

unverified proc colorAccessory(alert,field,rgb) uses [tr,recentColors,msgV,msg,classOf,vec,colorBox,msg1,ns,colorNumbers,colorChip] {
    [recentColors] var base = recentColors[0] ? 82 : 8;
    [msgV,msg,classOf,vec,base] var group = msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,354,base+74));
    [msg,group] msg(group,"autorelease");
    [group,field,alert] if (!group || !field || !alert) { [] return 0; }
    [colorBox,group,base,rgb] colorBox(group,0,base,66,rgb);
    [msg1,classOf,ns,colorNumbers,rgb] var info = msg1(classOf("NSTextField"),"labelWithString:",ns(colorNumbers(rgb)));
    [msg1,classOf,ns] var title = msg1(classOf("NSTextField"),"labelWithString:",ns("HEX"));
    [msgV,info,vec,base] msgV(info,"setFrame:",0,0,0,0,vec(83,base+42,268,20));
    [msgV,title,vec,base] msgV(title,"setFrame:",0,0,0,0,vec(83,base+8,46,20));
    [msgV,field,vec,base] msgV(field,"setFrame:",0,0,0,0,vec(130,base+4,220,28));
    [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),
        "monospacedSystemFontOfSize:weight:",0,0,0,0,vec(16,0,0,0)));
    [msg1,field,ns] msg1(field,"setPlaceholderString:",ns("#RRGGBB"));
    [tr,msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns(tr("十六進位色碼","Hex color")));
    [msg1,group,info] msg1(group,"addSubview:",info);
    [msg1,group,title] msg1(group,"addSubview:",title);
    [msg1,group,field] msg1(group,"addSubview:",field);
    [recentColors] if (recentColors[0]) {
        [tr,msg1,classOf,ns] var history = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("最近使用","Recent Colors")));
        [msgV,history,vec] msgV(history,"setFrame:",0,0,0,0,vec(0,43,350,20));
        [msg1,group,history] msg1(group,"addSubview:",history);
        [] var i = 1;
        [i,recentColors] while (i<=recentColors[0]) {
            [colorChip,group,field,i,recentColors] colorChip(group,field,36*(i-1),recentColors[i]);
            [i] i = i+1;
        }
    }
    [msg1,alert,group] msg1(alert,"setAccessoryView:",group);
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [] return 1;
}

unverified proc colorApply(rgb) uses [state,rememberColor,vectorWriteStyle] {
    [rgb] if (rgb<0 || rgb>16777215) { [] return 0; }
    [rememberColor,state] rememberColor(state[1]);
    [state,rgb] state[1] = rgb;
    [rememberColor,rgb] rememberColor(rgb);
    [vectorWriteStyle] vectorWriteStyle();
    [] return 1;
}

unverified proc colorDialog() uses [state,paintUp,dismissPickers,colorApply,askColor,tr] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [colorApply,askColor,tr,state] return colorApply(askColor(tr("設定前景色","Set Foreground Color"),state[1]));
}

unverified proc askColor(title,initial) uses [tr,msg,classOf,msg1,ns,colorHex,colorAccessory,parseColor] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,classOf,ns,colorHex,initial] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(colorHex(initial)));
    [alert,field] if (!alert || !field) { [] return -1; }
    [msg1,alert,ns,title] msg1(alert,"setMessageText:",ns(title));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("輸入六位十六進位色碼，例如 #3B82F6。","Enter a six-digit hex color such as #3B82F6.")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [tr,msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [colorAccessory,alert,field,initial] if (!colorAccessory(alert,field,initial)) { [] return -1; }
    [msg,alert] var answer = msg(alert,"runModal");
    [answer] while (answer==1000) {
        [parseColor,msg,field] var rgb = parseColor(msg(field,"stringValue"));
        [rgb] if (rgb>=0) { [rgb] return rgb; }
        [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("色碼須有六位數，限用 0–9 和 A–F。","Enter six characters using 0–9 and A–F.")));
        [msg1,msg,alert,field] msg1(msg(alert,"window"),"makeFirstResponder:",field);
        [msg1,field] msg1(field,"selectText:",0);
        [msg,alert] answer = msg(alert,"runModal");
    }
    [] return -1;
}
