// Exercise native controls without launching a modal loop or accessing
// the system clipboard. Application event callbacks are replaced by spies.
buffer state[64];
buffer styleChanges[1];
unverified proc drawUI(w,h) uses [] { [] return 0; }
unverified proc paintUp() uses [] { [] return 0; }
unverified proc dismissPickers() uses [] { [] return 0; }
unverified proc vectorWriteStyle() uses [styleChanges] {
    [styleChanges] styleChanges[0] = styleChanges[0]+1;
    [] return 1;
}

unverified proc colorInputTests() uses [parseColor,ns,colorHex,msg1,colorNumbers] {
    [parseColor,ns] if (parseColor(ns("#000000"))!=0 || parseColor(ns("FFFFFF"))!=16777215 ||
        parseColor(ns("  #Abc123  "))!=11256099 || parseColor(ns("00000a"))!=10) { [] return 11; }
    [parseColor,ns] if (parseColor(ns(""))>=0 || parseColor(ns("#aa00fg"))>=0 ||
        parseColor(ns("#fff"))>=0 || parseColor(ns("##012345"))>=0 || parseColor(ns("fff000ff"))>=0 ||
        parseColor(ns("＃ff0000"))>=0 || parseColor(ns("12 345"))>=0 || parseColor(0)>=0) { [] return 12; }
    [msg1,ns,colorHex,colorNumbers] if (!msg1(ns(colorHex(782594)),"isEqualToString:",ns("#0BF102")) ||
        !msg1(ns(colorNumbers(782594)),"isEqualToString:",ns("R  11       G  241       B  2"))) { [] return 13; }
    [] var i = 0;
    [i] while (i<16777216) {
        [parseColor,ns,colorHex,i] if (parseColor(ns(colorHex(i)))!=i) { [] return 14; }
        [i] i = i+65093;
    }
    [] return 0;
}

unverified proc recentTests() uses [state,styleChanges,colorApply,recentColors,rememberColor] {
    [state] state[1] = 0;
    [colorApply,styleChanges,state,recentColors] if (colorApply(-1) || colorApply(16777216) ||
        styleChanges[0] || state[1] || recentColors[0]) { [] return 21; }
    [colorApply,styleChanges,state,recentColors] if (!colorApply(16777215) || styleChanges[0]!=1 ||
        state[1]!=16777215 || recentColors[0]!=2 || recentColors[1]!=16777215 || recentColors[2]) { [] return 22; }
    [] var i = 1;
    [i] while (i<=12) {
        [rememberColor,i] rememberColor(i*65093);
        [i] i = i+1;
    }
    [recentColors] if (recentColors[0]!=10 || recentColors[10]!=3*65093) { [] return 23; }
    [rememberColor] rememberColor(8*65093);
    [recentColors] if (recentColors[0]!=10 || recentColors[1]!=8*65093 ||
        recentColors[2]!=12*65093 || recentColors[6]!=7*65093) { [] return 24; }
    [] return 0;
}

unverified proc colorControlTests() uses [msg,msg1,classOf,ns,colorAccessory,parseColor,recentColors,state] {
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns("#010203"));
    [colorAccessory,alert,field,msg] if (!colorAccessory(alert,field,66051) ||
        !msg(alert,"accessoryView") || msg(msg(alert,"window"),"isVisible") ||
        msg(msg(alert,"window"),"initialFirstResponder")!=field) { [] return 31; }
    [msg,alert] var views = msg(msg(alert,"accessoryView"),"subviews");
    [msg,views] var chip = msg(views,"lastObject");
    [msg,chip] if (!msg(chip,"action") || !msg(chip,"target")) { [] return 32; }
    [msg1,chip] msg1(chip,"performClick:",0);
    [parseColor,msg,field,recentColors,state] if (parseColor(msg(field,"stringValue"))!=recentColors[10] ||
        state[1]!=16777215) { [] return 33; }
    [] return 0;
}

unverified proc main() uses [cocoaInit,msg,classOf,colorInputTests,recentTests,colorControlTests,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [colorInputTests] var failed = colorInputTests();
    [failed] if (!failed) { [recentTests] failed = recentTests(); }
    [failed] if (!failed) { [colorControlTests] failed = colorControlTests(); }
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("color test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("color tests passed\n");
    [] return 0;
}
