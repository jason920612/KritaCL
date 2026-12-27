unverified proc enginePanel() uses [state,advancedPanel,effectPanel] {
    [state,effectPanel,advancedPanel] return state[26]==2 ? effectPanel() : advancedPanel();
}

unverified proc advancedPanel() uses [state,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,ns,vec,transformField,uiValue,sprayFlow,smudgeLoad,pencilGrain,applyEngineSettings,transformNumber,host,tr] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("進階筆刷設定","Advanced Brush Settings")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("噴槍按住可持續上色。混色筆帶色設為 0% 時只推移現有顏色。鉛筆顆粒越高，紙紋越明顯。","Hold to keep spraying. Set smudge load to 0% to move existing paint without adding color. Increase pencil grain for more paper texture.")));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,108)),"autorelease");
    [transformField,panel,uiValue,sprayFlow,tr] var spray = transformField(panel,76,tr("噴槍流量（1–100%）","Airbrush flow (1–100%)"),uiValue(sprayFlow(),""));
    [transformField,panel,uiValue,smudgeLoad,tr] var blend = transformField(panel,41,tr("混色筆帶色（0–100%）","Smudge load (0–100%)"),uiValue(smudgeLoad(),""));
    [transformField,panel,uiValue,pencilGrain,tr] var grain = transformField(panel,6,tr("鉛筆顆粒（0–100%）","Pencil grain (0–100%)"),uiValue(pencilGrain(),""));
    [alert,panel,spray,blend,grain] if (!alert || !panel || !spray || !blend || !grain) { [] return 1; }
    [msg1,spray,ns,tr] msg1(spray,"setAccessibilityLabel:",ns(tr("噴槍流量","Airbrush flow")));
    [msg1,blend,ns,tr] msg1(blend,"setAccessibilityLabel:",ns(tr("混色筆帶色","Smudge load")));
    [msg1,grain,ns,tr] msg1(grain,"setAccessibilityLabel:",ns(tr("鉛筆顆粒","Pencil grain")));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("恢復預設值","Restore Defaults")));
    [msg1,msg,alert,spray] msg1(msg(alert,"window"),"setInitialFirstResponder:",spray);
    [] var running = 1;
    [running] while (running) {
        [msg,alert] var choice = msg(alert,"runModal");
        [choice] if (choice==1002) { [applyEngineSettings] applyEngineSettings(35,0,65); }
        [choice,applyEngineSettings,transformNumber,spray,blend,grain] if (choice!=1000 || applyEngineSettings(
            transformNumber(spray,1,100),transformNumber(blend,0,100),transformNumber(grain,0,100))) {
            [] running = 0;
        } else {
            [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("請輸入範圍內的整數。流量最小為 1%，帶色和顆粒可設為 0%。","Enter whole numbers in the ranges shown. Flow starts at 1%. Load and grain can be 0%.")));
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}

unverified proc effectPanel() uses [state,paintUp,dismissPickers,cursorHide,msg,msg1,msgV,classOf,ns,vec,transformField,uiValue,waterWetness,particleCount,customStrength,applyEffectSettings,transformNumber,host,brushEditor,tr] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("特效筆刷設定","Brush Effect Settings")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("水量越高，顏料越淡、邊緣積色越明顯。粒子數控制筆絲的數量。自訂筆強度控制每次印出的深淺。","More water makes each stroke lighter with darker edges. Particle count sets the number of strands. Custom brush strength controls how dark each dab is.")));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,108)),"autorelease");
    [transformField,panel,uiValue,waterWetness,tr] var water = transformField(panel,76,tr("水彩筆水量（0–100%）","Watercolor wetness (0–100%)"),uiValue(waterWetness(),""));
    [transformField,panel,uiValue,particleCount,tr] var particleField = transformField(panel,41,tr("粒子筆粒子數（1–64）","Particle count (1–64)"),uiValue(particleCount(),""));
    [transformField,panel,uiValue,customStrength,tr] var strength = transformField(panel,6,tr("自訂筆強度（1–100%）","Custom brush strength (1–100%)"),uiValue(customStrength(),""));
    [alert,panel,water,particleField,strength] if (!alert || !panel || !water || !particleField || !strength) { [] return 1; }
    [msg1,water,ns,tr] msg1(water,"setAccessibilityLabel:",ns(tr("水彩筆水量","Watercolor wetness")));
    [msg1,particleField,ns,tr] msg1(particleField,"setAccessibilityLabel:",ns(tr("粒子筆粒子數","Particle count")));
    [msg1,strength,ns,tr] msg1(strength,"setAccessibilityLabel:",ns(tr("自訂筆強度","Custom brush strength")));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("恢復預設值","Restore Defaults")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("編輯自訂筆…","Edit Custom Brush…")));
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
            [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("請輸入範圍內的整數。水量 0–100，粒子數 1–64，強度 1–100。","Enter whole numbers from 0 to 100 for wetness, 1 to 64 for particles, and 1 to 100 for strength.")));
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
