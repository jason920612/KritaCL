unverified proc enginePanel() uses [state,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,ns,vec,transformField,uiValue,sprayFlow,smudgeLoad,pencilGrain,applyEngineSettings,transformNumber,host] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("進階筆刷設定"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("噴槍按住可持續上色。混色筆帶色設為 0% 時只推移現有顏色。鉛筆顆粒越高，紙紋越明顯。"));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,108)),"autorelease");
    [transformField,panel,uiValue,sprayFlow] var spray = transformField(panel,76,"噴槍流量（1–100%）",uiValue(sprayFlow(),""));
    [transformField,panel,uiValue,smudgeLoad] var blend = transformField(panel,41,"混色筆帶色（0–100%）",uiValue(smudgeLoad(),""));
    [transformField,panel,uiValue,pencilGrain] var grain = transformField(panel,6,"鉛筆顆粒（0–100%）",uiValue(pencilGrain(),""));
    [alert,panel,spray,blend,grain] if (!alert || !panel || !spray || !blend || !grain) { [] return 1; }
    [msg1,spray,ns] msg1(spray,"setAccessibilityLabel:",ns("噴槍流量"));
    [msg1,blend,ns] msg1(blend,"setAccessibilityLabel:",ns("混色筆帶色"));
    [msg1,grain,ns] msg1(grain,"setAccessibilityLabel:",ns("鉛筆顆粒"));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("套用"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("恢復預設值"));
    [msg1,msg,alert,spray] msg1(msg(alert,"window"),"setInitialFirstResponder:",spray);
    [] var running = 1;
    [running] while (running) {
        [msg,alert] var choice = msg(alert,"runModal");
        [choice] if (choice==1002) { [applyEngineSettings] applyEngineSettings(35,0,65); }
        [choice,applyEngineSettings,transformNumber,spray,blend,grain] if (choice!=1000 || applyEngineSettings(
            transformNumber(spray,1,100),transformNumber(blend,0,100),transformNumber(grain,0,100))) {
            [] running = 0;
        } else {
            [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("請輸入範圍內的整數。流量最小為 1%，帶色和顆粒可設為 0%。"));
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
