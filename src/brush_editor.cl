// Codelang tip editor. The preview renders the staged mask; only Apply
// publishes it to the brush. Neither preview nor editing touches a layer.
unverified proc brushPicture(view,staged) uses [memAlloc,customPending,customPreview,store32,snapshot,memFree,msg,msgV,msg1,classOf,vec,releaseImage] {
    [memAlloc] var bytes = memAlloc(161604);
    [bytes] if (!bytes) { [] return 0; }
    [] var i = 0;
    [i] while (i<40401) {
        [staged,customPending,i,customPreview] var value = staged ? customPending[i] : customPreview(i%201-100,i/201-100);
        [store32,bytes,i,value] store32(bytes,i*4,4278190080+(28+value*74/255)*65536+(34+value*163/255)*256+43+value*203/255);
        [i] i = i+1;
    }
    [snapshot,bytes] var tipImageRef = snapshot(bytes,201,201);
    [tipImageRef] if (!tipImageRef) { [memFree,bytes] memFree(bytes); [] return 0; }
    [msgV,msg,classOf,tipImageRef,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",tipImageRef,0,0,0,vec(136,136,0,0));
    [msg1,view,image] msg1(view,"setImage:",image);
    [msg,image] msg(image,"release");
    [releaseImage,tipImageRef] releaseImage(tipImageRef);
    [memFree,bytes] memFree(bytes);
    [image] return image!=0;
}
unverified proc brushError() uses [tr,brushScan,capture,put,num,finish] {
    [brushScan] if (brushScan[3]==2) { [tr] return tr("公式過長或巢狀太深。上限為 4000 字元、256 條指令、32 層運算。","Use at most 4,000 characters, 256 instructions and 32 levels of nesting."); }
    [brushScan] if (brushScan[3]==4) { [tr] return tr("契約與筆尖函數的運算內容不同。請檢查 ensures 與 return。","The brush tip differs from its contract. Check that ensures and return use the same expression."); }
    [brushScan] if (brushScan[3]==6) { [tr] return tr("整數常數超出 32 位元有號整數範圍。","A constant exceeds the signed 32-bit integer range."); }
    [brushScan] if (brushScan[3]==5) { [tr] return tr("筆尖完全透明。至少有一點的輸出必須大於 0。","The tip is transparent. At least one point must return a value greater than 0."); }
    [capture] capture();
    [brushScan] if (brushScan[3]==3) {
        [tr,put] put(tr("請檢查整數溢位、除以 0 或超出 0–255 的輸出。出錯座標（","Check for overflow, division by zero or output outside 0–255 at ("));
        [brushScan] if (brushScan[7]<0) { [put] put("-"); }
        [num,brushScan] num(brushScan[7]<0 ? -brushScan[7] : brushScan[7]);
        [put] put(", ");
        [brushScan] if (brushScan[8]<0) { [put] put("-"); }
        [num,brushScan] num(brushScan[8]<0 ? -brushScan[8] : brushScan[8]);
        [tr,put] put(tr("）。",")."));
    } else {
        [tr,put] put(tr("無法讀取第 ","Syntax error near character "));
        [num,brushScan] num(brushScan[0]+1);
        [tr,put] put(tr(" 個字元附近的語法。請使用 x、y、整數和運算子。",". Use x, y, integers and operators."));
    }
    [finish] return finish();
}

unverified proc brushEditorView(panel,editor,preview) uses [tr,msg,msg1,msgV,classOf,vec,ns,brushFormula,brushPicture] {
    [msg,msgV,classOf,vec] var scroll = msg(msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,2,394,166)),"autorelease");
    [panel,editor,preview,scroll] if (!panel || !editor || !preview || !scroll) { [] return 0; }
    [msg1,scroll] msg1(scroll,"setBorderType:",2);
    [msg1,scroll] msg1(scroll,"setHasVerticalScroller:",1);
    [msg1,scroll] msg1(scroll,"setAutohidesScrollers:",1);
    [msg1,editor] msg1(editor,"setRichText:",0);
    [msg1,editor] msg1(editor,"setImportsGraphics:",0);
    [msg1,editor] msg1(editor,"setAllowsUndo:",1);
    [msg1,editor] msg1(editor,"setVerticallyResizable:",1);
    [msg1,editor] msg1(editor,"setHorizontallyResizable:",0);
    [msg1,editor] msg1(editor,"setAutoresizingMask:",2);
    [msg1,editor] msg1(editor,"setAutomaticQuoteSubstitutionEnabled:",0);
    [msg1,editor] msg1(editor,"setAutomaticDashSubstitutionEnabled:",0);
    [msg1,editor] msg1(editor,"setAutomaticTextReplacementEnabled:",0);
    [msg1,editor] msg1(editor,"setAutomaticSpellingCorrectionEnabled:",0);
    [tr,msg1,editor,ns] msg1(editor,"setAccessibilityLabel:",ns(tr("筆尖公式","Brush tip formula")));
    [msg1,editor,msgV,classOf,vec] msg1(editor,"setFont:",msgV(classOf("NSFont"),"userFixedPitchFontOfSize:",0,0,0,0,vec(13,0,0,0)));
    [msgV,editor,vec] msgV(editor,"setTextContainerInset:",0,0,0,0,vec(6,7,0,0));
    [msg1,msg,editor] msg1(msg(editor,"textContainer"),"setWidthTracksTextView:",1);
    [msg1,editor,brushFormula] msg1(editor,"setString:",brushFormula());
    [msg1,scroll,editor] msg1(scroll,"setDocumentView:",editor);
    [msg1,panel,scroll] msg1(panel,"addSubview:",scroll);
    [msg1,panel,preview] msg1(panel,"addSubview:",preview);
    [tr,msg1,preview,ns] msg1(preview,"setAccessibilityLabel:",ns(tr("筆尖預覽","Brush tip preview")));
    [brushPicture,preview] return brushPicture(preview,0);
}
unverified proc brushEditor() uses [tr,paintUp,dismissPickers,state,cursorHide,msg,msg1,msgV,classOf,vec,ns,brushEditorView,brushCompile,brushPicture,installBrushProgram,brushError,useEnginePreset,resetBrushProgram,host] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,546,170)),"autorelease");
    [msg,msgV,classOf,vec] var editor = msg(msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,378,164)),"autorelease");
    [msg,msgV,classOf,vec] var preview = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(408,17,136,136)),"autorelease");
    [alert,brushEditorView,panel,editor,preview] if (!alert || !brushEditorView(panel,editor,preview)) { [] return 1; }
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("自訂筆  ·  Codelang","Custom Brush  ·  Codelang")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("輸入筆尖公式。x 與 y 從 −100 到 100，中心為 (0, 0)，向下為正。輸出 0 代表透明，255 代表完全著色。按「預覽」檢查筆尖。","Enter a brush tip formula. Both x and y range from −100 to 100. The center is (0, 0) and y increases downward. Return 0 for transparent or 255 for opaque. Choose Preview to inspect the tip.")));
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("預覽","Preview")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("恢復五瓣花","Reset to Blossom")));
    [msg1,msg,alert,editor] msg1(msg(alert,"window"),"setInitialFirstResponder:",editor);
    [] var running = 1;
    [running] while (running) {
        [msg,alert] var choice = msg(alert,"runModal");
        [] running = 0;
        [choice] if (choice==1003) { [resetBrushProgram] resetBrushProgram(); [useEnginePreset] useEnginePreset(10); }
        [choice] if (choice==1000 || choice==1002) {
            [msg,editor] var text = msg(editor,"string");
            [choice,brushCompile,installBrushProgram,text] var valid = choice==1002 ? brushCompile(text,0) : installBrushProgram(text,0);
            [valid,choice] if (valid && choice==1000) { [useEnginePreset] useEnginePreset(10); } else {
                [] running = 1;
                [valid] if (valid) {
                    [brushPicture,preview] brushPicture(preview,1);
                    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("40,401 個取樣點都在 0–255 範圍內。按「套用」使用這支筆，或繼續調整公式。","All 40,401 samples are within 0–255. Choose Apply to use this brush, or continue editing.")));
                } else { [msg1,alert,ns,brushError] msg1(alert,"setInformativeText:",ns(brushError())); }
            }
        }
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}

unverified proc brushFilePanel(saving) uses [tr,state,paintUp,dismissPickers,cursorHide,msg,msg1,classOf,ns,importBrushProgram,exportBrushProgram,useEnginePreset,host,statusTitle] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [msg,classOf,saving] var panel = saving ? msg(classOf("NSSavePanel"),"savePanel") : msg(classOf("NSOpenPanel"),"openPanel");
    [panel] if (!panel) { [] return 1; }
    [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("cl")));
    [saving] if (saving) {
        [msg1,panel,ns] msg1(panel,"setNameFieldStringValue:",ns("BrushTip.cl"));
        [tr,msg1,panel,ns] msg1(panel,"setPrompt:",ns(tr("匯出筆刷","Export Brush")));
    } else {
        [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
        [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
        [tr,msg1,panel,ns] msg1(panel,"setPrompt:",ns(tr("匯入筆刷","Import Brush")));
        [tr,msg1,panel,ns] msg1(panel,"setMessage:",ns(tr("選擇含有 BrushTip 契約和單一回傳公式的 .cl 檔案。","Choose a .cl file with the BrushTip contract and a single return expression.")));
    }
    [msg,panel] if (msg(panel,"runModal")==1) {
        [msg,panel] var url = msg(panel,"URL");
        [saving,exportBrushProgram,importBrushProgram,url] var ok = saving ? exportBrushProgram(url) : importBrushProgram(url);
        [ok,saving] if (ok && !saving) { [useEnginePreset] useEnginePreset(10); }
        [msg1,host,statusTitle,ok,saving] msg1(host[1],"setTitle:",ok ?
            (saving ? statusTitle("KritaCL   ·   已匯出 Codelang 筆刷","KritaCL   ·   Codelang brush exported") :
                statusTitle("KritaCL   ·   已匯入自訂筆","KritaCL   ·   Custom brush imported")) :
            (saving ? statusTitle("KritaCL   ·   匯出筆刷失敗","KritaCL   ·   Brush export failed") :
                statusTitle("KritaCL   ·   筆刷無效，已保留原有筆尖","KritaCL   ·   Invalid brush. The current tip was kept.")));
    }
    [msg1,host] msg1(host[1],"makeKeyAndOrderFront:",0);
    [] return 1;
}
