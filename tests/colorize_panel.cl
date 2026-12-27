// Native targets and display buffers are exercised offscreen. No file
// dialogs, modal loops, document events or input from the user required.
unverified proc tintTestClick(root,code) uses [msg1,msg,sel,tintPending] {
    [msg1,root,code] var control = msg1(root,"viewWithTag:",code);
    [msg1,root] var sink = msg1(root,"viewWithTag:",99);
    [control,msg,sel] if (!control || msg(control,"action")!=sel("invoke") || !msg(control,"target")) { [] return 0; }
    [msg1,control] msg1(control,"performClick:",0);
    [msg,sink] var fired = msg(sink,"integerValue");
    [fired,code,tintPending,root,msg,sink] return fired==code && tintPending(root) && !msg(sink,"integerValue");
}
unverified proc tintTestStroke(root,tool,x,y) uses [msg1,tintRespond,tintPointer] {
    [msg1,root,tool] msg1(msg1(root,"viewWithTag:",1),"setSelectedSegment:",tool);
    [tintRespond,root,tintPointer,x,y] if (!tintRespond(root,1) || !tintPointer(root,1,x,y,0,0)) { [] return 0; }
    [tool,tintPointer,root,x,y] if (tool==0 && !tintPointer(root,6,x+18,y,0,0)) { [] return 0; }
    [tintPointer,root,tool,x,y] return tintPointer(root,2,tool==0 ? x+18 : x,y,0,0);
}
unverified proc tintTestHints(root,p) uses [tintUI,msg1,tintWindow,msg,ns,tr,tintRespond,matteCount,tintLive,tintTestClick,tintSwatch,tintTestStroke,load32,tintHints,load64,tintPointer,tintWhite,matteTint,matteList] {
    [tintUI] var d = tintUI[0];
    [msg1,root] var source = msg1(root,"viewWithTag:",2);
    [d,tintWindow,p,msg,msg1,root,source,ns,tr] if (!d || tintWindow(p) || !msg(msg1(root,"viewWithTag:",30),"image") ||
        msg(msg1(root,"viewWithTag:",5),"isEnabled") || msg(source,"segmentCount")!=2 ||
        msg(msg1(root,"viewWithTag:",1),"segmentCount")!=4 || !msg1(msg(msg1(root,"viewWithTag:",7),"title"),"isEqualToString:",ns(tr("套用","Apply")))) { [] return 4501; }
    [tintRespond,root,matteCount,p,tintLive] if (tintRespond(root,7)!=1 || matteCount(p) || !tintLive()) { [] return 4502; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-20),"setIntegerValue:",3);
    [tintRespond,root,tintUI,tintTestClick,tintSwatch] if (!tintRespond(root,-20) || tintUI[3]!=3 || !tintTestClick(root,-42) || tintUI[2]!=tintSwatch(2)) { [] return 4503; }
    [tintUI] var first = 4278190080+tintUI[2];
    [tintTestStroke,root,load32,tintHints,d,first] if (!tintTestStroke(root,0,80,90) || !tintTestStroke(root,0,300,210) ||
        load32(tintHints(d),4*(90*526+91))!=first || load32(tintHints(d),4*(210*526+300))!=first) { [] return 4504; }
    [tintTestClick,root,tintTestStroke,load32,tintHints,d,tintSwatch,first] if (!tintTestClick(root,-51) || !tintTestStroke(root,3,80,90) ||
        load32(tintHints(d),4*(90*526+91))!=4278190080+tintSwatch(11) ||
        load32(tintHints(d),4*(210*526+300))!=first) { [] return 4505; }
    [tintTestStroke,root,load32,tintHints,d] if (!tintTestStroke(root,1,212,144) || load32(tintHints(d),4*(144*526+212))!=1 ||
        !tintTestStroke(root,2,212,144) || load32(tintHints(d),4*(144*526+212))) { [] return 4506; }
    [tintRespond,root,load32,tintHints,d,tintUI] if (!tintRespond(root,5) || load32(tintHints(d),4*(144*526+212))!=1 || !tintUI[7] ||
        !tintRespond(root,5) || load32(tintHints(d),4*(144*526+212)) || tintUI[7] || !tintRespond(root,5)) { [] return 4507; }
    [msg1,root] var redo = msg1(root,"viewWithTag:",5);
    [msg1,msg,redo,ns,tr] if (!msg1(msg(redo,"title"),"isEqualToString:",ns(tr("重做上筆","Redo stroke"))) ||
        !msg1(msg(redo,"accessibilityLabel"),"isEqualToString:",msg(redo,"title"))) { [] return 4518; }
    [tintRespond,root,load64,d,tintUI,msg,source,load32,first] if (!tintRespond(root,8) || !load64(d+56) || !tintUI[6] || msg(source,"selectedSegment")!=1 ||
        load32(load64(d+48),4*(210*526+300))!=first || load32(load64(d+48),4*(144*526+212))) { [] return 4508; }
    [tintTestClick,root,tintUI,tintPointer,tintSwatch] if (!tintTestClick(root,3) || tintUI[5] || !tintPointer(root,1,300,210,0,1) || tintUI[2]!=tintSwatch(2)) { [] return 4509; }
    [msg1,source] msg1(source,"setSelectedSegment:",0);
    [tintRespond,root,tintUI,tintPointer] if (!tintRespond(root,2) || tintUI[6] || !tintRespond(root,11) || tintUI[8]!=2 ||
        !tintPointer(root,3,160,160,0,0) || !tintPointer(root,7,320,298,0,0) || !tintPointer(root,4,320,298,0,0) ||
        tintUI[9]!=160 || tintUI[10]!=138 || !tintRespond(root,12) || tintUI[9] || tintUI[10] || tintUI[8]!=1) { [] return 4510; }
    // A new down after a lost up cancels that unfinished stroke.
    [tintPointer,root,load32,tintHints,d] if (!tintPointer(root,1,200,20,0,0) || !tintPointer(root,1,250,20,0,0) ||
        !tintPointer(root,2,250,20,0,0) || load32(tintHints(d),4*(20*526+200)) ||
        !load32(tintHints(d),4*(20*526+250))) { [] return 4519; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-21),"setIntegerValue:",128);
    [tintRespond,root,tintUI] if (!tintRespond(root,-21) || tintUI[2]/65536!=128) { [] return 4516; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-24),"setIntegerValue:",120);
    [tintRespond,root,load64,d] if (!tintRespond(root,-24) || load64(d+24)!=120) { [] return 4517; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-25),"setIntegerValue:",4);
    [tintRespond,root,load64,d,tintTestClick,tintWhite] if (!tintRespond(root,-25) ||
        load64(d+24)!=120 || load64(d+32)!=4 || load64(d+56) || !tintTestClick(root,4) || !tintWhite(d)) { [] return 4511; }
    [tintRespond,root,tintUI,matteCount,p,matteTint,matteList] if (tintRespond(root,7)!=2 || tintUI[0] || matteCount(p)!=1 || !matteTint(matteList(p))) { [] return 4512; }
    [] return 0;
}
unverified proc checkTintPanel() uses [createCanvas,layerSlot,layerActive,tintWindow,tintTestHints,msg,tintEndPanel,uiLanguage,tintUI,revision,matteTint,matteList,tintWhite,load64,msg1,ns,tr,tintTestStroke,load32,tintHints,matteTintHints,tintRespond] {
    [createCanvas] if (!createCanvas(526,432,1)) { [] return 4500; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [tintWindow,p] var window = tintWindow(p);
    [window] if (!window) { [] return 4513; }
    [tintTestHints,msg,window,p] var rc = tintTestHints(msg(window,"contentView"),p);
    [tintEndPanel] tintEndPanel();
    [msg,window] msg(window,"close");
    [rc] if (rc) { [rc] return rc; }
    [uiLanguage] var old = uiLanguage[0];
    [uiLanguage,old] uiLanguage[0] = !old;
    [tintWindow,p] window = tintWindow(p);
    [msg,window] var root = msg(window,"contentView");
    [tintUI] var draft = tintUI[0];
    [revision] var stamp = revision[0];
    [matteTint,matteList,p] var row = matteTint(matteList(p));
    [root,draft,row,tintWhite,load64,msg1,msg,ns,tr,tintTestStroke,load32,tintHints,matteTintHints,tintRespond] if (!root || !draft || !row || !tintWhite(draft) || load64(draft+24)!=120 || load64(draft+32)!=4 ||
        !load64(draft+56) || !msg1(msg(msg1(root,"viewWithTag:",7),"title"),"isEqualToString:",ns(tr("套用","Apply"))) ||
        !tintTestStroke(root,2,212,144) || load32(tintHints(draft),4*(144*526+212)) ||
        load32(matteTintHints(row),4*(144*526+212))!=1 || tintRespond(root,6)) { [] rc = 4514; }
    [tintEndPanel] tintEndPanel();
    [msg,window] msg(window,"close");
    [uiLanguage,old] uiLanguage[0] = old;
    [revision,stamp,matteTint,matteList,p,row,tintUI] if (revision[0]!=stamp || matteTint(matteList(p))!=row || tintUI[0] || tintUI[19]) { [] return 4515; }
    [rc] return rc;
}
