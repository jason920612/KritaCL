unverified proc enginePanel() uses [state,advancedPanel,effectPanel] {
    [state,effectPanel,advancedPanel] return state[26]==2 ? effectPanel() : advancedPanel();
}

unverified proc advancedPanel() uses [state,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,ns,vec,transformField,uiValue,sprayFlow,smudgeLoad,pencilGrain,applyEngineSettings,transformNumber,host] {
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

unverified proc effectPanel() uses [state,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,ns,vec,transformField,uiValue,waterWetness,particleCount,customStrength,applyEffectSettings,transformNumber,host,brushEditor] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("特效筆刷設定"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("水量越高，顏料越淡、邊緣積色越明顯。粒子數控制筆絲的數量。自訂筆強度控制每次印出的深淺。"));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,108)),"autorelease");
    [transformField,panel,uiValue,waterWetness] var water = transformField(panel,76,"水彩筆水量（0–100%）",uiValue(waterWetness(),""));
    [transformField,panel,uiValue,particleCount] var particleField = transformField(panel,41,"粒子筆粒子數（1–64）",uiValue(particleCount(),""));
    [transformField,panel,uiValue,customStrength] var strength = transformField(panel,6,"自訂筆強度（1–100%）",uiValue(customStrength(),""));
    [alert,panel,water,particleField,strength] if (!alert || !panel || !water || !particleField || !strength) { [] return 1; }
    [msg1,water,ns] msg1(water,"setAccessibilityLabel:",ns("水彩筆水量"));
    [msg1,particleField,ns] msg1(particleField,"setAccessibilityLabel:",ns("粒子筆粒子數"));
    [msg1,strength,ns] msg1(strength,"setAccessibilityLabel:",ns("自訂筆強度"));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("套用"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("恢復預設值"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("編輯自訂筆…"));
    [msg1,msg,alert,water] msg1(msg(alert,"window"),"setInitialFirstResponder:",water);
    [] var running = 1;
    [running] while (running) {
        [msg,alert] var choice = msg(alert,"runModal");
        [choice] if (choice==1003) { [brushEditor] brushEditor(); }
        [choice] if (choice==1002) { [applyEffectSettings] applyEffectSettings(65,18,100); }
        [choice,applyEffectSettings,transformNumber,water,particleField,strength] if (choice!=1000 || applyEffectSettings(
            transformNumber(water,0,100),transformNumber(particleField,1,64),transformNumber(strength,1,100))) {
            [] running = 0;
        } else {
            [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("請輸入範圍內的整數。水量 0–100，粒子數 1–64，強度 1–100。"));
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
