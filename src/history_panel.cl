// Store both limits in one preference so a partial profile cannot
// unexpectedly shorten a document's undo history. Only Apply writes it.
unverified proc readHistorySettings(defaults) uses [msg,msg1,classOf,ns,historyConfigure] {
    [msg1,defaults,ns] var stored = msg1(defaults,"objectForKey:",ns("KritaCL.Undo.v1"));
    [msg1,stored,classOf] if (!msg1(stored,"isKindOfClass:",classOf("NSNumber"))) { [] return 0; }
    [msg,stored] var value = msg(stored,"integerValue");
    [value,msg1,stored,classOf] if (value<=0 ||
        !msg1(stored,"isEqualToNumber:",msg1(classOf("NSNumber"),"numberWithInteger:",value))) { [] return 0; }
    [historyConfigure,value] return historyConfigure(value/8192,value%8192);
}

unverified proc applyHistorySettings(defaults,steps,mib) uses [msg1,msg2,classOf,ns,historyConfigure] {
    [defaults] if (!defaults) { [] return 0; }
    [msg1,classOf,steps,mib] var value = msg1(classOf("NSNumber"),"numberWithInteger:",steps*8192+mib);
    [value,historyConfigure,steps,mib] if (!value || !historyConfigure(steps,mib)) { [] return 0; }
    [msg2,defaults,value,ns] msg2(defaults,"setObject:forKey:",value,ns("KritaCL.Undo.v1"));
    [] return 1;
}

unverified proc putHistoryCounts(back,forward) uses [put,num,tr] {
    [put,tr] put(tr("可復原 ","Undo "));
    [num,back] num(back);
    [put,tr] put(tr("  ·  可重做 ","  ·  Redo "));
    [num,forward] num(forward);
    [] return 1;
}

// The total covers complete paint records, including their masks and
// canvas snapshots. It overlaps the tile report and is not added to it.
unverified proc putHistoryStatus() uses [historyCursor,putHistoryCounts,put,num,tr,historySteps,historyBytes,historyMiB] {
    [putHistoryCounts,historyCursor] putHistoryCounts(historyCursor[1],historyCursor[2]);
    [put,tr] put(tr("  ·  上限 ","  ·  Limit "));
    [num,historySteps] num(historySteps());
    [put,tr] put(tr(" 步\n復原預算   ","\nHistory budget   "));
    [historyBytes] var bytes = historyBytes();
    [bytes] var tenths = (bytes*10+524288)/1048576;
    [bytes,tenths] if (bytes && !tenths) { [put] put("<0.1"); }
    else {
        [num,tenths] num(tenths/10);
        [tenths] if (tenths%10) {
            [put] put(".");
            [num,tenths] num(tenths%10);
        }
    }
    [put] put(" / ");
    [num,historyMiB] num(historyMiB());
    [put] put(" MiB\n");
    [] return 1;
}

unverified proc historyIntro() uses [capture,putHistoryStatus,put,tr,finish] {
    [capture] capture();
    [putHistoryStatus] putHistoryStatus();
    [put,tr] put(tr("\n筆畫、圖層、遮罩和畫布變更共用此預算。超過上限會先移除最舊的復原紀錄。單次變更若超出預算，會清空繪圖紀錄，無法復原。\n\n選區與向量編輯另保留 12 步與 24 步。設定會沿用至其他文件。",
        "\nStrokes, layers, masks and canvas changes share these limits. Oldest undo steps expire first. A change larger than the budget clears paint history and cannot be undone.\n\nSelections and vectors keep separate histories of 12 and 24 steps. Limits apply to all documents."));
    [finish] return finish();
}

unverified proc historyTrimText(keep) uses [capture,putHistoryCounts,historyCursor,put,tr,finish] {
    [capture] capture();
    [put,tr] put(tr("目前   ","Now   "));
    [putHistoryCounts,historyCursor] putHistoryCounts(historyCursor[1],historyCursor[2]);
    [put,tr] put(tr("\n套用後   ","\nAfter applying   "));
    [putHistoryCounts,keep] putHistoryCounts(keep/1000,keep%1000);
    [put,tr] put(tr("\n\n畫面會保留原狀。移除的紀錄無法取回。","\n\nYour artwork stays unchanged. Removed steps cannot be recovered."));
    [finish] return finish();
}

unverified proc historyTrimDialog(keep) uses [msg,msg1,classOf,tr,ns,historyTrimText] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,tr,ns] msg1(alert,"setMessageText:",ns(tr("要移除超出上限的紀錄嗎？","Remove steps beyond the new limits?")));
    [msg1,alert,ns,historyTrimText,keep] msg1(alert,"setInformativeText:",ns(historyTrimText(keep)));
    [msg1,alert,tr,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,tr,ns] var apply = msg1(alert,"addButtonWithTitle:",ns(tr("移除並套用","Remove and Apply")));
    [msg1,apply] msg1(apply,"setHasDestructiveAction:",1);
    [alert] return alert;
}

unverified proc historyDialog() uses [msg,msg1,msgV,classOf,tr,ns,historyIntro,vec,transformField,uiValue,historySteps,historyMiB] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("繪圖復原紀錄","Paint Undo History")));
    [msg1,alert,ns,historyIntro] msg1(alert,"setInformativeText:",ns(historyIntro()));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,72)),"autorelease");
    [tr] var stepsLabel = tr("步數上限（1–100）","Step limit (1–100)");
    [tr] var memoryLabel = tr("記憶體（MiB，1–4096）","Memory in MiB (1–4096)");
    [transformField,view,stepsLabel,uiValue,historySteps] var steps = transformField(view,39,stepsLabel,uiValue(historySteps(),""));
    [transformField,view,memoryLabel,uiValue,historyMiB] var memory = transformField(view,6,memoryLabel,uiValue(historyMiB(),""));
    [alert,view,steps,memory] if (!alert || !view || !steps || !memory) { [] return 0; }
    [msg1,steps] msg1(steps,"setTag:",1);
    [msg1,memory] msg1(memory,"setTag:",2);
    [msg1,steps,ns,stepsLabel] msg1(steps,"setAccessibilityLabel:",ns(stepsLabel));
    [msg1,memory,ns,memoryLabel] msg1(memory,"setAccessibilityLabel:",ns(memoryLabel));
    [msg1,steps,memory] msg1(steps,"setNextKeyView:",memory);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,msg,alert,steps] msg1(msg(alert,"window"),"setInitialFirstResponder:",steps);
    [alert] return alert;
}

unverified proc historyPanel() uses [paintUp,dismissPickers,state,cursorHide,historyDialog,msg,msg1,transformNumber,historyPreview,historyCursor,historyTrimDialog,applyHistorySettings,classOf,tr,ns] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [historyDialog] var alert = historyDialog();
    [alert] if (!alert) { [] return 1; }
    [msg,alert] var view = msg(alert,"accessoryView");
    [msg1,view] var countField = msg1(view,"viewWithTag:",1);
    [msg1,view] var budgetField = msg1(view,"viewWithTag:",2);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,countField] var steps = transformNumber(countField,1,100);
        [transformNumber,budgetField] var mib = transformNumber(budgetField,1,4096);
        [historyPreview,steps,mib] var keep = historyPreview(steps,mib);
        [keep] if (keep>=0) {
            [keep,historyCursor,msg,historyTrimDialog] var accept = keep==historyCursor[1]*1000+historyCursor[2] ||
                msg(historyTrimDialog(keep),"runModal")==1001;
            [accept] if (accept) {
                [applyHistorySettings,msg,classOf,steps,mib] applyHistorySettings(msg(classOf("NSUserDefaults"),"standardUserDefaults"),steps,mib);
            }
            [] return 1;
        }
        [msg1,alert,tr,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入整數。步數為 1 至 100，記憶體為 1 至 4096 MiB。",
            "Enter whole numbers from 1 to 100 steps and 1 to 4096 MiB.")));
        [msg1,msg,alert,steps,countField,budgetField] msg1(msg(alert,"window"),"setInitialFirstResponder:",steps>100 ? countField : budgetField);
    }
    [] return 1;
}
