// The signed angle is a preference of the current view. Editing it does
// not resample the layers or dirty the project.
unverified proc viewAngleField(value) uses [capture,num,put,finish] {
    [capture] capture();
    [value] if (value<0) { [put] put("-"); }
    [num,value] num(value<0 ? -value : value);
    [finish] return finish();
}

unverified proc viewAnglePanel(w,h) uses [tr,state,dismissPickers,cursorHide,msg,msg1,msgV,vec,ns,classOf,viewAngle,viewAngleField,transformField,transformNumber,setViewAngle,host] {
    [state] if (state[10] && state[10]!=4) { [] return 0; }
    [dismissPickers] dismissPickers();
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("設定檢視角度","Rotate View")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("正值順時針，負值逆時針。按住 Shift 和空白鍵拖曳也可旋轉檢視。原稿與匯出方向維持不變。","Positive angles rotate clockwise. You can also drag with Shift and Space held down. The canvas and exported files keep their original orientation.")));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,38)),"autorelease");
    [tr,transformField,panel,viewAngleField,viewAngle] var field = transformField(panel,6,tr("角度（-180° 至 180°）","Angle (−180° to 180°)"),viewAngleField(viewAngle()));
    [alert,panel,field] if (!alert || !panel || !field) { [] return 1; }
    [tr,msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns(tr("檢視角度","View angle")));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("重設為 0°","Reset to 0°")));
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
                [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入 -180 到 180 之間的整數，單位為度。","Enter a whole number from −180 to 180 degrees.")));
            }
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
