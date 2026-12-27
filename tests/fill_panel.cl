// Inspect real AppKit controls without displaying a window.
unverified proc fillTestSet(root,tag,value) uses [msg1,fillWidget] {
    [msg1,fillWidget,root,tag,value] msg1(fillWidget(root,tag),"setIntegerValue:",value);
    [] return 1;
}
unverified proc fillTestType(root,kind) uses [msg1,fillWidget,fillRespond,fillUI] {
    [msg1,fillWidget,root,kind] msg1(fillWidget(root,1),"setSelectedSegment:",kind-1);
    [fillRespond,root,fillUI,kind] return fillRespond(root,1)==1 && fillUI[0]==kind;
}
unverified proc fillTestSolid(root) uses [fillUI,msg,fillWidget,sel,msg1,ns,tr,fillRespond,load32,fillTestSet,fillTestType] {
    [fillUI] var s = fillUI[1];
    [s,msg,fillWidget,root,sel,msg1,ns,tr] if (!s || !msg(fillWidget(root,30),"image") || !msg(fillWidget(root,47),"image") || msg(msg(root,"window"),"isVisible") || msg(fillWidget(root,-30),"isEnabled") ||
        msg(fillWidget(root,1),"segmentCount")!=3 || msg(fillWidget(root,1),"selectedSegment") ||
        msg(fillWidget(root,-70),"isHidden") || !msg(fillWidget(root,-2),"isHidden") ||
        !msg(fillWidget(root,7),"target") || msg(fillWidget(root,7),"action")!=sel("invoke") ||
        !msg1(msg(fillWidget(root,7),"title"),"isEqualToString:",ns(tr("套用","Apply")))) { [] return 6001; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-20),"setStringValue:",ns("#ZZ8888"));
    [fillRespond,root,fillUI,load32,s] if (fillRespond(root,7)!=1 || fillUI[16] || load32(s,68)!=1193046) { [] return 6002; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-20),"setStringValue:",ns("#FF8844"));
    [fillTestSet,root] fillTestSet(root,-21,42);
    [fillRespond,root,load32,s] if (!fillRespond(root,12) || load32(s,68)!=16746564 || load32(s,72)!=42) { [] return 6003; }
    [fillTestSet,root] fillTestSet(root,-70,80);
    [fillRespond,root,load32,s] if (!fillRespond(root,-70) || load32(s,68)/65536!=80 || !fillRespond(root,-61) || load32(s,68)!=7829367) { [] return 6004; }
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",0);
    [fillRespond,root,msg,fillWidget,load32,s] if (!fillRespond(root,3) || !msg(fillWidget(root,-30),"isEnabled") ||
        load32(s,16)!=400 || load32(s,20)!=276) { [] return 6005; }
    [fillTestSet,root] fillTestSet(root,-30,-27);
    [fillTestSet,root] fillTestSet(root,-31,55);
    [fillTestSet,root] fillTestSet(root,-32,300);
    [fillTestSet,root] fillTestSet(root,-33,7681);
    [fillRespond,root,fillUI,load32,s] if (!fillRespond(root,7) || fillUI[16] || load32(s,8)!=16384 || load32(s,16)!=400) { [] return 6006; }
    [fillTestSet,root] fillTestSet(root,-33,186);
    [fillRespond,root,load32,s] if (!fillRespond(root,12) || load32(s,8)!=16357 || load32(s,12)!=16439 ||
        load32(s,16)!=300 || load32(s,20)!=186) { [] return 6007; }
    [fillTestType,root,load32,fillUI] if (!fillTestType(root,2) || load32(fillUI[2],8)!=16357 || load32(fillUI[2],20)!=186) { [] return 6008; }
    [] return 0;
}
unverified proc fillTestGradient(root) uses [fillUI,msg,fillWidget,fillTestSet,fillRespond,load32,msg1,ramp,fillRead,rampAt,rampRGB,rampAlpha,memFree,fillValid,fillTestType] {
    [fillUI] var s = fillUI[2];
    [msg,fillWidget,root] if (msg(fillWidget(root,8),"numberOfItems")!=10 || msg(fillWidget(root,9),"numberOfItems")!=6 ||
        msg(fillWidget(root,-2),"isHidden") || !msg(fillWidget(root,-70),"isHidden")) { [] return 6010; }
    [fillTestSet,root] fillTestSet(root,-42,0);
    [fillRespond,root,fillUI,load32,s] if (fillRespond(root,7)!=1 || fillUI[16] || load32(s,32)!=16783) { [] return 6011; }
    [fillTestSet,root] fillTestSet(root,-42,380);
    [fillTestSet,root] fillTestSet(root,-43,162);
    [msg1,fillWidget,root] msg1(fillWidget(root,8),"selectItemAtIndex:",9);
    [fillRespond,root,load32,s,ramp] if (!fillRespond(root,8) || load32(s,52)!=ramp[0] || load32(s,40)!=3 ||
        load32(s,44)!=2 || load32(s,48)!=1 || load32(s,32)!=16764 || load32(s,36)!=16546) { [] return 6012; }
    [fillRead,s] var saved = fillRead(s,208);
    [msg1,fillWidget,root] msg1(fillWidget(root,8),"selectItemAtIndex:",3);
    [saved,fillRespond,root,load32,s,ramp,rampAt,rampRGB,rampAlpha] if (!saved || !fillRespond(root,8) || load32(s,52)!=6 || load32(s,68)!=1054782 ||
        ramp[0]!=5 || ramp[1]!=2 || ramp[2]!=3 || ramp[3]!=2 || ramp[4]!=1 || ramp[5]!=4 ||
        rampAt[11]!=777 || rampRGB[11]!=333 || rampAlpha[11]!=49) { [] return 6013; }
    [] var i = 0;
    [i] while (i<5) {
        [rampAt,i,load32,saved,rampRGB,rampAlpha] if (rampAt[i]!=load32(saved,64+12*i) || rampRGB[i]!=load32(saved,68+12*i) || rampAlpha[i]!=load32(saved,72+12*i)) { [] return 6014; }
        [i] i = i+1;
    }
    [memFree,saved] memFree(saved);
    [fillRespond,root,fillUI,load32,s] if (!fillRespond(root,-2) || fillUI[5]!=1 || load32(s,52)!=7 || load32(s,76)!=165) { [] return 6015; }
    [fillTestSet,root] fillTestSet(root,-22,330);
    [fillRespond,root,load32,s,fillUI] if (fillRespond(root,7)!=1 || load32(s,76)!=165 || fillUI[16]) { [] return 6016; }
    [fillTestSet,root] fillTestSet(root,-22,139);
    [msg1,fillWidget,root] msg1(fillWidget(root,9),"selectItemAtIndex:",5);
    [msg1,fillWidget,root] msg1(fillWidget(root,10),"selectItemAtIndex:",1);
    [msg1,fillWidget,root] msg1(fillWidget(root,11),"setState:",0);
    [fillRespond,root,load32,s,fillUI,fillValid] if (!fillRespond(root,12) || load32(s,76)!=139 || load32(s,40)!=5 ||
        load32(s,44)!=1 || load32(s,48) || !fillRespond(root,-3) || load32(s,52)!=6 ||
        fillUI[5] || !fillValid(s,208)) { [] return 6017; }
    [] i = 0;
    [i] while (i<6) {
        [fillRespond,root,fillValid,s] if (!fillRespond(root,-2) || !fillValid(s,208)) { [] return 6018; }
        [i] i = i+1;
    }
    [load32,s,msg,fillWidget,root,fillRespond,fillTestType,fillUI] if (load32(s,52)!=12 || msg(fillWidget(root,-2),"isEnabled") ||
        fillRespond(root,-2)!=1 || load32(s,52)!=12 || !fillTestType(root,1) ||
        load32(fillUI[1],68)!=7829367 || !fillTestType(root,2) || load32(s,52)!=12) { [] return 6019; }
    [] return 0;
}
unverified proc fillTestPattern(root) uses [fillTestType,msg,fillWidget,fillUI,fillTestSet,fillRespond,load32,msg1,fillValid] {
    [fillTestType,root,msg,fillWidget] if (!fillTestType(root,3) || msg(fillWidget(root,9),"numberOfItems")!=5 ||
        msg(fillWidget(root,-44),"isHidden") || !msg(fillWidget(root,11),"isHidden")) { [] return 6020; }
    [fillUI] var s = fillUI[3];
    [fillTestSet,root] fillTestSet(root,-40,-33);
    [fillTestSet,root] fillTestSet(root,-41,47);
    [fillTestSet,root] fillTestSet(root,-42,51);
    [fillTestSet,root] fillTestSet(root,-43,77);
    [fillTestSet,root] fillTestSet(root,-44,360);
    [fillTestSet,root] fillTestSet(root,-45,45);
    [fillRespond,root,load32,s,fillUI] if (fillRespond(root,7)!=1 || load32(s,24)!=16384 || load32(s,44)!=0 || fillUI[16]) { [] return 6021; }
    [fillTestSet,root] fillTestSet(root,-44,318);
    [msg1,fillWidget,root] msg1(fillWidget(root,9),"selectItemAtIndex:",4);
    [msg1,fillWidget,root] msg1(fillWidget(root,4),"selectItemAtIndex:",1);
    [fillRespond,root,fillUI,load32,s] if (!fillRespond(root,4) || fillUI[6]!=1 || load32(s,24)!=16351 ||
        load32(s,28)!=16431 || load32(s,32)!=51 || load32(s,36)!=77 || load32(s,40)!=4 ||
        load32(s,44)!=318 || load32(s,48)!=45 || !fillRespond(root,-69)) { [] return 6022; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setSelectedSegment:",1);
    [fillRespond,root,fillUI,msg,fillWidget] if (!fillRespond(root,2) || !fillUI[7] || !msg(fillWidget(root,30),"image")) { [] return 6023; }
    [fillTestSet,root] fillTestSet(root,-32,312);
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",1);
    [fillRespond,root,load32,s] if (!fillRespond(root,3) || load32(s,16)) { [] return 6024; }
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",0);
    [fillRespond,root,load32,s] if (!fillRespond(root,3) || load32(s,8)!=16357 || load32(s,16)!=312) { [] return 6025; }
    [fillTestSet,root] fillTestSet(root,-21,7);
    [fillRespond,root,fillValid,fillUI,s,load32] if (fillRespond(root,7)!=2 || !fillValid(fillUI[16],208) || fillUI[16]==s ||
        load32(fillUI[16],80)!=16777215 || load32(fillUI[16],84)!=7) { [] return 6026; }
    [] return 0;
}
unverified proc fillTestReopen(record) uses [fillRead,fillWindow,msg,fillUI,fillWidget,msg1,ns,tr,fillRespond,load32,fillTestType,fillPanelEnd,abiCall,symbol,memFree] {
    [fillRead,record] var copy = fillRead(record,208);
    [fillWindow,record] var window = fillWindow(record,0,0,0);
    [msg,window] var root = msg(window,"contentView");
    [root,fillUI,copy,fillWindow,msg,fillWidget,msg1,ns,tr,fillRespond,load32,fillTestType,fillPanelEnd] if (!root || fillUI[0]!=3 || !copy || fillWindow(0,1,0,0) || msg(fillWidget(root,-44),"integerValue")!=318 ||
        !msg1(msg(fillWidget(root,6),"title"),"isEqualToString:",ns(tr("取消","Cancel"))) ||
        !fillRespond(root,13) || load32(fillUI[3],44) || !fillTestType(root,1) ||
        fillRespond(root,6) || fillPanelEnd(0)) { [] return 6030; }
    [msg,window] msg(window,"close");
    [abiCall,symbol,record,copy] if (abiCall(symbol("memcmp"),record,copy,208,0,0,0,0)) { [] return 6031; }
    [memFree,copy] memFree(copy);
    [fillWindow,record] window = fillWindow(record,0,1,2);
    [msg,window] root = msg(window,"contentView");
    [root,fillRespond] if (!root || fillRespond(root,7)!=2) { [] return 6032; }
    [fillPanelEnd] var applied = fillPanelEnd(1);
    [msg,window] msg(window,"close");
    [applied,record,abiCall,symbol] if (!applied || applied==record || abiCall(symbol("memcmp"),record,applied,208,0,0,0,0)) { [] return 6033; }
    [memFree,applied] memFree(applied);
    [] return 0;
}
unverified proc fillTestSession() uses [uiLanguage,setExtent,rampPreset,ramp,rampWrite,fillWindow,fillUI,msg,fillTestSolid,fillTestGradient,fillTestPattern,fillPanelEnd,fillTestReopen,memFree,restoreExtent] {
    [uiLanguage] var old = uiLanguage[0];
    [setExtent] var token = setExtent(400,276);
    [token,rampPreset] if (!token || !rampPreset(4,0,0)) { [] return 6040; }
    [ramp] ramp[1] = 2;
    [ramp] ramp[2] = 3;
    [ramp] ramp[3] = 2;
    [ramp] ramp[4] = 1;
    [rampWrite] rampWrite(11,777,333,49);
    [uiLanguage] uiLanguage[0] = 0;
    [fillWindow,fillUI] if (fillWindow(0,4,0,0) || fillUI[0]) { [] return 6041; }
    [fillWindow] var window = fillWindow(0,1,1193046,7829367);
    [window] if (!window) { [] return 6042; }
    [msg,window] var root = msg(window,"contentView");
    [fillTestSolid,root] var status = fillTestSolid(root);
    [status] if (!status) { [fillTestGradient,root] status = fillTestGradient(root); }
    [status] if (!status) { [fillTestPattern,root] status = fillTestPattern(root); }
    [fillPanelEnd,status] var record = fillPanelEnd(!status);
    [msg,window] msg(window,"close");
    [uiLanguage] uiLanguage[0] = 1;
    [status] if (!status) { [fillTestReopen,record] status = fillTestReopen(record); }
    [record] if (record) { [memFree,record] memFree(record); }
    [uiLanguage,old] uiLanguage[0] = old;
    [restoreExtent,token] restoreExtent(token);
    [status] return status;
}

unverified proc fillTestLarge() uses [setExtent,fillWindow,msg,fillTestSet,fillRespond,fillWidget,fillPrepare,fillUI,fillMini,memFree,msg1,restoreExtent,fillPanelEnd,fillNew,store32,matteParseNumber,fillTestType,load32,ns] {
    [setExtent] var token = setExtent(7680,4320);
    [fillWindow] var window = fillWindow(0,3,16777215,0);
    [msg,window] var root = msg(window,"contentView");
    [token,root,msg,window] if (!token || !root || msg(window,"isVisible")) { [] return 6050; }
    [matteParseNumber,fillWidget,root] if (matteParseNumber(fillWidget(root,-32))!=7680 || matteParseNumber(fillWidget(root,-33))!=4320) { [] return 6061; }
    [fillTestType,root,matteParseNumber,fillWidget] if (!fillTestType(root,2) || matteParseNumber(fillWidget(root,-42))!=7679 ||
        !fillTestType(root,3)) { [] return 6062; }
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",0);
    [fillRespond,root,load32,fillUI] if (fillRespond(root,3)!=1 || !load32(fillUI[3],16)) { [] return 6063; }
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-30),"setStringValue:",ns("-16384"));
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-31),"setStringValue:",ns("16383"));
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-40),"setStringValue:",ns("16383"));
    [msg1,fillWidget,root,ns] msg1(fillWidget(root,-41),"setStringValue:",ns("-16384"));
    [fillRespond,root,matteParseNumber,fillWidget] if (fillRespond(root,12)!=1 || matteParseNumber(fillWidget(root,-30))!= -16384 || matteParseNumber(fillWidget(root,-31))!=16383 ||
        matteParseNumber(fillWidget(root,-40))!=16383 || matteParseNumber(fillWidget(root,-41))!= -16384) { [] return 6064; }
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",1);
    [fillRespond,root,load32,fillUI] if (fillRespond(root,3)!=1 || load32(fillUI[3],16) || fillRespond(root,13)!=1) { [] return 6065; }
    [fillTestSet,root] fillTestSet(root,-42,2);
    [fillTestSet,root] fillTestSet(root,-43,2);
    [fillRespond,root,msg,fillWidget] if (fillRespond(root,12)!=1 || !msg(fillWidget(root,30),"image") || !msg(fillWidget(root,47),"image")) { [] return 6051; }
    [fillPrepare,fillUI] var plan = fillPrepare(fillUI[3]);
    [plan] if (!plan) { [] return 6052; }
    [fillMini,plan] var p = fillMini(plan,100,100,3840,2160,2);
    [memFree,plan] memFree(plan);
    [p] if (p!=4286611584) { [] return 6053; }
    [msg1,fillWidget,root] msg1(fillWidget(root,2),"setSelectedSegment:",1);
    [fillRespond,root,fillUI] if (fillRespond(root,2)!=1 || !fillUI[7]) { [] return 6054; }
    [restoreExtent,token] restoreExtent(token);
    [fillRespond,root,fillPanelEnd] if (fillRespond(root,7) || fillPanelEnd(0)) { [] return 6055; }
    [msg,window] msg(window,"close");
    [fillNew] var bad = fillNew(1,0,0);
    [bad] if (!bad) { [] return 6056; }
    [store32,bad] store32(bad,4,99);
    [fillWindow,bad] var failed = fillWindow(bad,1,0,0);
    [memFree,bad] memFree(bad);
    [failed,fillUI] if (failed || fillUI[0]) { [] return 6057; }
    [] return 0;
}
// Editing an unscaled source after resizing the document must never
// expose that source extent to other AppKit events.
unverified proc fillTestPrivate() uses [docWidth,docHeight,revision,fillWindowAt,fillUI,msg,matteParseNumber,fillWidget,msg1,fillRespond,fillPanelEnd,fillValid,load32,fillTestType,memFree] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [revision] var version = revision[0];
    [w] var sourceW = w==7680 ? 4320 : 7680;
    [sourceW] var sourceH = sourceW==7680 ? 4320 : 7680;
    [fillWindowAt,fillUI] if (fillWindowAt(0,2,0,0,7680,7680) || fillUI[0]) { [] return 6070; }
    [fillWindowAt,sourceW,sourceH] var window = fillWindowAt(0,2,255,0,sourceW,sourceH);
    [msg,window] var root = msg(window,"contentView");
    [root,docWidth,w,docHeight,h,fillUI,sourceW,sourceH,matteParseNumber,fillWidget,msg] if (!root || docWidth()!=w || docHeight()!=h || fillUI[10]!=sourceW || fillUI[11]!=sourceH ||
        matteParseNumber(fillWidget(root,-42))!=sourceW-1 || !msg(fillWidget(root,30),"image")) { [] return 6071; }
    [msg1,fillWidget,root] msg1(fillWidget(root,3),"setState:",0);
    [fillRespond,root,docWidth,w,docHeight,h,revision,version] if (fillRespond(root,3)!=1 || fillRespond(root,13)!=1 || fillRespond(root,7)!=2 ||
        docWidth()!=w || docHeight()!=h || revision[0]!=version) { [] return 6072; }
    [fillPanelEnd] var copy = fillPanelEnd(1);
    [msg,window] msg(window,"close");
    [fillValid,copy,load32,sourceW,sourceH] if (!fillValid(copy,208) || load32(copy,16)!=sourceW || load32(copy,20)!=sourceH ||
        load32(copy,32)!=16384+sourceW-1) { [] return 6073; }
    [fillWindowAt,copy,sourceW,sourceH] window = fillWindowAt(copy,0,0,0,sourceW,sourceH);
    [msg,window] root = msg(window,"contentView");
    [root,fillTestType,docWidth,w,docHeight,h,fillRespond,fillPanelEnd,revision,version,load32,copy] if (!root || !fillTestType(root,3) || docWidth()!=w || docHeight()!=h ||
        fillRespond(root,6) || fillPanelEnd(0) || revision[0]!=version || load32(copy,4)!=2) { [] return 6074; }
    [msg,window] msg(window,"close");
    [memFree,copy] memFree(copy);
    [] return 0;
}
// Run with Cocoa and graphics initialized. No application menu or
// active document required. Always restore shared tool arrays.
buffer fillTestSaved[42];
unverified proc checkFillPanel() uses [uiLanguage,docWidth,docHeight,fillTestSaved,ramp,rampAt,rampRGB,rampAlpha,fillTestSession,fillTestLarge,fillUI,fillPanelEnd,setExtent,rampWrite,fillTestPrivate] {
    [uiLanguage] var old = uiLanguage[0];
    [docWidth] var width = docWidth();
    [docHeight] var height = docHeight();
    [] var i = 0;
    [i] while (i<12) {
        [i] if (i<6) { [fillTestSaved,i,ramp] fillTestSaved[i] = ramp[i]; }
        [fillTestSaved,i,rampAt] fillTestSaved[6+i] = rampAt[i];
        [fillTestSaved,i,rampRGB] fillTestSaved[18+i] = rampRGB[i];
        [fillTestSaved,i,rampAlpha] fillTestSaved[30+i] = rampAlpha[i];
        [i] i = i+1;
    }
    [fillTestSession] var result = fillTestSession();
    [result] if (!result) { [fillTestLarge] result = fillTestLarge(); }
    [result] if (!result) { [fillTestPrivate] result = fillTestPrivate(); }
    [fillUI] if (fillUI[0]) { [fillPanelEnd] fillPanelEnd(0); }
    [uiLanguage,old] uiLanguage[0] = old;
    [setExtent,width,height] setExtent(width,height);
    [] i = 0;
    [i] while (i<12) {
        [i] if (i<6) { [ramp,i,fillTestSaved] ramp[i] = fillTestSaved[i]; }
        [rampWrite,i,fillTestSaved] rampWrite(i,fillTestSaved[6+i],fillTestSaved[18+i],fillTestSaved[30+i]);
        [i] i = i+1;
    }
    [result] return result;
}
