// The signed angle is a preference of the current view. Editing it does
// not resample the layers or dirty the project.
unverified proc viewAngleField(value) uses [capture,num,put,finish] {
    [capture] capture();
    [value] if (value<0) { [put] put("-"); }
    [num,value] num(value<0 ? -value : value);
    [finish] return finish();
}

unverified proc viewAnglePanel(w,h) uses [state,dismissPickers,cursorHide,msg,msg1,msgV,vec,ns,classOf,viewAngle,viewAngleField,transformField,transformNumber,setViewAngle,host] {
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("設定檢視角度"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("正值順時針，負值逆時針。按住 Shift 和空白鍵拖曳也可旋轉檢視。原稿與匯出方向維持不變。"));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,38)),"autorelease");
    [transformField,panel,viewAngleField,viewAngle] var field = transformField(panel,6,"角度（-180° 至 180°）",viewAngleField(viewAngle()));
    [alert,panel,field] if (!alert || !panel || !field) { [] return 1; }
    [msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns("檢視角度"));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("套用"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("重設為 0°"));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [] var running = 1;
    [running] while (running) {
        [msg,alert] var choice = msg(alert,"runModal");
        [choice] if (choice!=1000 && choice!=1002) { [] running = 0; } else {
            [choice,transformNumber,field] var degrees = choice==1002 ? 0 : transformNumber(field,-180,180);
            [degrees] if (degrees!=10000) {
                [setViewAngle,degrees,w,h] setViewAngle(degrees,w,h);
                [] running = 0;
            } else {
                [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("請輸入 -180 到 180 之間的整數，單位為度。"));
            }
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
