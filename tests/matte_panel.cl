// Exercise the same native controls as the modal panel without displaying
// a dialog. Rename, delete and saving a selection bypass only the prompt.
unverified proc mattePanelRows(root,p) uses [msg1,msg,matteOwner,matteRespond,matteCount,opacityAvailable,matteActive,sel,matteEnabled,ns,mattePerform,matteTitle,selectEllipse,selectFeather,matteRefresh,deselect,selectionWeight] {
    [msg1,root] var picker = msg1(root,"viewWithTag:",1);
    [msg,picker,matteOwner,root,p,msg1] if (msg(picker,"numberOfItems")!=4 || matteOwner(root)!=p ||
        msg(msg1(root,"viewWithTag:",4),"isEnabled") || msg(msg1(root,"viewWithTag:",7),"isEnabled")) { [] return 4302; }
    [matteRespond,root,matteCount,p,opacityAvailable,msg,msg1] if (!matteRespond(root,2) || matteCount(p)!=1 || !opacityAvailable(7) ||
        !msg(msg1(root,"viewWithTag:",25),"image") || !msg(msg1(root,"viewWithTag:",-200),"image")) { [] return 4303; }
    [matteRespond,root,matteCount,p,matteActive,opacityAvailable,msg,msg1] if (!matteRespond(root,3) || matteCount(p)!=2 || matteActive(p)!=1 || opacityAvailable(7) ||
        msg(msg1(root,"viewWithTag:",10),"isEnabled") || !msg(msg1(root,"viewWithTag:",11),"isEnabled")) { [] return 4304; }
    [msg1,root] var top = msg1(root,"viewWithTag:",-201);
    [msg,top,sel] if (msg(top,"isHidden") || !msg(top,"target") || msg(top,"action")!=sel("invoke")) { [] return 4305; }
    [matteRespond,root,matteActive,p,matteEnabled,msg,msg1] if (!matteRespond(root,-200) || matteActive(p) || !matteRespond(root,8) || matteEnabled(p,0) ||
        msg(msg1(root,"viewWithTag:",7),"isEnabled") || !matteRespond(root,8) || !matteEnabled(p,0)) { [] return 4306; }
    [ns] var name = ns("月光  ✦  Silver");
    [mattePerform,root,name,msg1,matteTitle,p,ns] if (!mattePerform(root,0,3,name) || !msg1(matteTitle(p,0),"isEqualToString:",name) ||
        mattePerform(root,0,3,ns("  ")) || mattePerform(root,0,3,ns("這個名字超過九十六個位元組，應該完整保留原本的名稱並且拒絕這一次改名"))) { [] return 4307; }
    [matteRespond,root,matteActive,p,msg1,matteTitle,name,matteCount,mattePerform] if (!matteRespond(root,10) || matteActive(p)!=1 || !msg1(matteTitle(p,1),"isEqualToString:",name) ||
        !matteRespond(root,11) || matteActive(p) || !matteRespond(root,9) || matteCount(p)!=3 ||
        !mattePerform(root,1,8,0) || matteCount(p)!=2) { [] return 4308; }
    [selectEllipse,selectFeather,matteRefresh,root,matteRespond,matteCount,p,deselect,selectionWeight] if (!selectEllipse(6,6,38,31) || !selectFeather(3) || !matteRefresh(root,1) ||
        !matteRespond(root,4) || matteCount(p)!=3 || !deselect() || !matteRespond(root,13) ||
        !selectionWeight(20,18) || selectionWeight(1,1)) { [] return 4309; }
    [] return 0;
}
unverified proc mattePanelOwners(root) uses [msg1,matteRespond,matteOwner,msg,mattePerform,ns,matteCount,deselect,selectionWeight,matteEditOwner,opacityEditing,opacityAvailable,opacityUI,opacitySolo] {
    [msg1,root] var picker = msg1(root,"viewWithTag:",1);
    [msg1,picker] msg1(picker,"selectItemAtIndex:",3);
    [matteRespond,root,matteOwner,msg,msg1] if (!matteRespond(root,1) || matteOwner(root)!= -1000000 || !msg(msg1(root,"viewWithTag:",2),"isHidden") ||
        !msg(msg1(root,"viewWithTag:",7),"isHidden") || !msg(msg1(root,"viewWithTag:",8),"isHidden") ||
        !msg(msg1(root,"viewWithTag:",4),"isEnabled")) { [] return 4310; }
    [mattePerform,root,ns,matteRespond,matteCount,deselect,selectionWeight] if (!mattePerform(root,-1,2,ns("Petal")) || !matteRespond(root,9) || matteCount(-1000000)!=2 ||
        !matteRespond(root,11) || !deselect() || !matteRespond(root,13) ||
        !selectionWeight(20,18) || selectionWeight(1,1)) { [] return 4311; }
    [msg1,picker] msg1(picker,"selectItemAtIndex:",2);
    [matteRespond,root,matteOwner,matteCount] if (!matteRespond(root,1) || matteOwner(root)!= -1 || !matteRespond(root,4) || matteCount(-1)!=1) { [] return 4312; }
    [msg1,picker] msg1(picker,"selectItemAtIndex:",1);
    [matteRespond,root,matteOwner,matteCount,matteEditOwner,opacityEditing] if (!matteRespond(root,1) || matteOwner(root)!= -2 || !matteRespond(root,2) ||
        matteCount(-2)!=1 || matteRespond(root,7) || matteEditOwner()!= -2 || !opacityEditing()) { [] return 4313; }
    [] var id = 0;
    [id] while (id<=12) {
        [opacityAvailable,id] if (opacityAvailable(id)!=(id>=3 && id!=7)) { [] return 4314; }
        [id] id = id+1;
    }
    [deselect,opacityAvailable,opacityUI,opacitySolo,opacityEditing] if (!deselect() || opacityAvailable(9) || !opacityUI(12) || !opacitySolo() || !opacityUI(3) || opacityEditing()) { [] return 4315; }
    [] return 0;
}
unverified proc checkMattePanel() uses [createCanvas,folderCreate,folderProperties,ns,layerSlot,layerActive,matteWindow,msg,mattePanelRows,mattePanelOwners,matteAction,opacityAvailable,matteEditOwner,matteOwner,opacityUI,opacityEditing,uiLanguage,matteTestInspector] {
    [createCanvas,folderCreate,folderProperties,ns] if (!createCanvas(64,40,1) || folderCreate()!=1 || folderCreate()!=2 ||
        !folderProperties(1,ns("Twin"),100,0) || !folderProperties(2,ns("Twin"),100,0)) { [] return 4300; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [matteWindow,p] var window = matteWindow(p);
    [window] if (!window) { [] return 4301; }
    [msg,window] var root = msg(window,"contentView");
    [mattePanelRows,root,p] var result = mattePanelRows(root,p);
    [result] if (!result) { [mattePanelOwners,root] result = mattePanelOwners(root); }
    [msg,window] msg(window,"close");
    [result] if (result) { [result] return result; }
    // With no layer mask to fall back to, Done and Solo still target
    // the group. A fresh window must select that exact ancestor.
    [createCanvas,folderCreate,matteAction,ns,opacityAvailable] if (!createCanvas(64,40,1) || folderCreate()!=1 || !matteAction(-1,-1,0,ns("Sky")) ||
        !matteAction(-1,0,10,0) || !opacityAvailable(3) || !opacityAvailable(12)) { [] return 4316; }
    [matteWindow,matteEditOwner] window = matteWindow(matteEditOwner());
    [window,matteOwner,msg,opacityUI,opacityEditing] var ok = window && matteOwner(msg(window,"contentView"))== -1 && opacityUI(3) && !opacityEditing();
    [msg,window] msg(window,"close");
    [ok] if (!ok) { [] return 4317; }
    [uiLanguage] var old = uiLanguage[0];
    [uiLanguage] uiLanguage[0] = 1;
    [matteTestInspector] result = matteTestInspector();
    [uiLanguage,old] uiLanguage[0] = old;
    [result] return result;
}

// The inspector is instantiated offscreen. Send native control values
// through its real responder, including a pending text edit at Apply.
unverified proc matteTestFilter(p) uses [revision,matteInspectorWindow,msg,msg1,sel,matteInspectorRespond,load64,matteDraftSpec,matteEffectValid,ns,matteCount,matteList,load32,paper,matteEffectKind,layerRead,selectionWeight,matteDraftClose] {
    [revision] var before = revision[0];
    [matteInspectorWindow,p] var window = matteInspectorWindow(p,-1,1);
    [window] if (!window) { [] return 4320; }
    [msg,window] var root = msg(window,"contentView");
    [msg1,root] var chooser = msg1(root,"viewWithTag:",1);
    [msg1,root] var mode = msg1(root,"viewWithTag:",2);
    [msg1,root] var strength = msg1(root,"viewWithTag:",-30);
    [msg1,root] var after = msg1(root,"viewWithTag:",41);
    [msg,after] var first = msg(after,"image");
    [first,msg,msg1,root,chooser,mode,strength,sel] if (!first || !msg(msg1(root,"viewWithTag:",40),"image") || msg(chooser,"numberOfItems")!=8 ||
        msg(mode,"numberOfItems")!=12 || !msg(strength,"target") || msg(strength,"action")!=sel("invoke")) { [] return 4321; }
    [] var k = 1;
    [k] while (k<=8) {
        [msg1,chooser,k] msg1(chooser,"selectItemAtIndex:",k-1);
        [matteInspectorRespond,root,load64,matteDraftSpec,k,matteEffectValid,msg,msg1] if (matteInspectorRespond(root,1)!=1 || load64(matteDraftSpec()+8)!=k ||
            !matteEffectValid(matteDraftSpec()) || msg(msg1(root,"viewWithTag:",4),"isHidden")!=(k!=8)) { [] return 4322; }
        [k] k = k+1;
    }
    [msg1,chooser] msg1(chooser,"selectItemAtIndex:",1);
    [msg1,strength] msg1(strength,"setIntegerValue:",75);
    [matteInspectorRespond,root,msg,msg1,load64,matteDraftSpec,after,first] if (matteInspectorRespond(root,1)!=1 || !msg(msg1(root,"viewWithTag:",-31),"isHidden") ||
        load64(matteDraftSpec()+80)!=75 || !msg(after,"image") || msg(after,"image")==first) { [] return 4323; }
    [msg1,mode] msg1(mode,"selectItemAtIndex:",11);
    [matteInspectorRespond,root,load64,matteDraftSpec] if (matteInspectorRespond(root,2)!=1 || load64(matteDraftSpec()+72)!=11) { [] return 4324; }
    [msg1,strength,ns] msg1(strength,"setStringValue:",ns("99x"));
    [matteInspectorRespond,root,revision,before,matteCount,p,load64,matteDraftSpec,matteList,load32,paper] if (matteInspectorRespond(root,7)!=1 || revision[0]!=before || matteCount(p) ||
        matteInspectorRespond(root,3)!=1 || load64(matteDraftSpec()+72) || load64(matteDraftSpec()+80)!=100 ||
        matteList(p) || load32(paper[0],0)!=4294901760) { [] return 4325; }
    [matteInspectorRespond,root,matteEffectKind,p,load32,paper,layerRead,selectionWeight] if (matteInspectorRespond(root,7)!=2 || matteEffectKind(p,0)!=1 ||
        load32(paper[0],0)!=4278255615 || load32(paper[0],4*79)!=4294901760 ||
        load32(layerRead(0),0)!=4294901760 || !selectionWeight(0,0)) { [] return 4326; }
    [matteDraftClose] matteDraftClose();
    [msg,window] msg(window,"close");

    [matteInspectorWindow,p] window = matteInspectorWindow(p,0,0);
    [msg,window] root = msg(window,"contentView");
    [root,msg,msg1] if (!root || msg(msg1(root,"viewWithTag:",1),"indexOfSelectedItem")!=1) { [] return 4327; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-20),"setIntegerValue:",50);
    [matteInspectorRespond,root,load64,matteDraftSpec,load32,paper,matteCount,p] if (matteInspectorRespond(root,-20)!=1 || load64(matteDraftSpec()+80)!=50 ||
        matteInspectorRespond(root,7)!=2 || load32(paper[0],0)!=4286611584 || matteCount(p)!=1) { [] return 4328; }
    [matteDraftClose] matteDraftClose();
    [msg,window] msg(window,"close");
    [] return 0;
}
unverified proc matteTestTransform(p) uses [revision,matteList,matteInspectorWindow,msg,matteDraftSpec,msg1,matteInspectorRespond,load64,matteDraft,matteCount,matteDraftClose,matteEffectKind,load32,paper,layerRead,selectionWeight] {
    [revision] var before = revision[0];
    [matteList,p] var old = matteList(p);
    [matteInspectorWindow,p] var window = matteInspectorWindow(p,0,2);
    [window] if (!window) { [] return 4330; }
    [msg,window] var root = msg(window,"contentView");
    [matteDraftSpec] var spec = matteDraftSpec();
    [msg1,root] var move = msg1(root,"viewWithTag:",-30);
    [msg1,root] var angle = msg1(root,"viewWithTag:",-34);
    [msg1,root] var px = msg1(root,"viewWithTag:",-36);
    [msg1,root] var py = msg1(root,"viewWithTag:",-37);
    [msg1,root] var mode = msg1(root,"viewWithTag:",2);
    [msg,mode,msg1,root,move] if (msg(mode,"numberOfItems")!=2 || !msg(mode,"indexOfSelectedItem") ||
        !msg(msg1(root,"viewWithTag:",41),"image") || !msg(move,"target")) { [] return 4331; }
    [msg1,angle] msg1(angle,"setIntegerValue:",-90);
    [msg1,px] msg1(px,"setIntegerValue:",-38);
    [msg1,py] msg1(py,"setIntegerValue:",42);
    [msg1,mode] msg1(mode,"selectItemAtIndex:",0);
    [matteInspectorRespond,root,load64,spec,matteDraft,matteList,p,old] if (matteInspectorRespond(root,-34)!=1 || load64(spec+40)!= -90 || load64(spec+72) ||
        load64(matteDraft[0]+40)!=0 || load64(matteDraft[0]+48)!= -16777216 || matteList(p)!=old) { [] return 4332; }
    [msg1,py] msg1(py,"setIntegerValue:",43);
    [matteInspectorRespond,root,load64,spec,revision,before,matteDraft] if (matteInspectorRespond(root,7)!=1 || load64(spec+64)!=42 || revision[0]!=before ||
        !matteInspectorRespond(root,3) || load64(spec+40) || load64(spec+64) ||
        load64(matteDraft[0]+40)!=16777216 || load64(matteDraft[0]+48)) { [] return 4333; }
    [msg1,move] msg1(move,"setIntegerValue:",-15361);
    [matteInspectorRespond,root,matteCount,p,revision,before,matteList,old] if (matteInspectorRespond(root,7)!=1 || matteCount(p)!=1 || matteInspectorRespond(root,6) ||
        revision[0]!=before || matteList(p)!=old) { [] return 4334; }
    [matteDraftClose] matteDraftClose();
    [msg,window] msg(window,"close");

    [matteInspectorWindow,p] window = matteInspectorWindow(p,0,2);
    [msg,window] root = msg(window,"contentView");
    [root] if (!root) { [] return 4335; }
    [msg1,root] msg1(msg1(root,"viewWithTag:",-30),"setIntegerValue:",10);
    [matteInspectorRespond,root,matteCount,p,matteEffectKind,load32,paper,layerRead,selectionWeight] if (matteInspectorRespond(root,7)!=2 || matteCount(p)!=2 || matteEffectKind(p,1)!=2 ||
        load32(paper[0],0) || load32(paper[0],40)!=4286611584 || load32(paper[0],4*79)!=4294901760 ||
        load32(layerRead(0),0)!=4294901760 || !selectionWeight(0,0)) { [] return 4336; }
    [matteDraftClose] matteDraftClose();
    [msg,window] msg(window,"close");
    [matteInspectorWindow,p] if (matteInspectorWindow(p,1,2)) { [] return 4337; }
    [] return 0;
}

unverified proc matteTestInspector() uses [createCanvas,bucket,selectBox,layerSlot,layerActive,matteTestFilter,matteTestTransform,matteWindow,msg,msg1,sel,matteRespond,matteCount,matteEnabled,matteInspectorWindow,load64,matteDraftSpec,matteInspectorRespond,matteRow,matteList,load32,paper,matteDraftClose] {
    [createCanvas,bucket,selectBox] if (!createCanvas(80,40,1) || !bucket(0,0,16711680,100) || !selectBox(0,0,20,39)) { [] return 4340; }
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [matteTestFilter,p] var result = matteTestFilter(p);
    [result] if (!result) { [matteTestTransform,p] result = matteTestTransform(p); }
    [result] if (result) { [result] return result; }
    [matteWindow,p] var window = matteWindow(p);
    [window] if (!window) { [] return 4341; }
    [msg,window] var root = msg(window,"contentView");
    [msg1,root] var add = msg1(root,"viewWithTag:",-101);
    [msg1,root] var edit = msg1(root,"viewWithTag:",-102);
    [msg1,root] var copy = msg1(root,"viewWithTag:",9);
    [msg1,root] var toggle = msg1(root,"viewWithTag:",8);
    [msg,edit,sel,add,copy,msg1,root] if (!msg(edit,"target") || msg(edit,"action")!=sel("invoke") || !msg(edit,"isEnabled") ||
        msg(add,"isEnabled") || msg(copy,"isEnabled") || msg(msg1(root,"viewWithTag:",7),"isEnabled") ||
        msg(msg1(root,"viewWithTag:",13),"isEnabled") || !msg(msg1(root,"viewWithTag:",25),"image")) { [] return 4342; }
    [matteRespond,root,msg,copy,add,matteCount,p,toggle,matteEnabled] if (!matteRespond(root,8) || !msg(copy,"isEnabled") || !msg(add,"isEnabled") ||
        !matteRespond(root,9) || matteCount(p)!=3 || !matteRespond(root,8) ||
        !matteRespond(root,-201) || msg(toggle,"isEnabled") || matteEnabled(p,1) || !matteEnabled(p,2)) { [] return 4343; }
    [matteInspectorWindow,p] var editor = matteInspectorWindow(p,1,0);
    [msg,editor] var view = msg(editor,"contentView");
    [view,load64,matteDraftSpec] if (!view || load64(matteDraftSpec()+8)!=10) { [] return 4344; }
    [msg1,view] msg1(msg1(view,"viewWithTag:",-30),"setIntegerValue:",-10);
    [matteInspectorRespond,view,matteEnabled,p,load64,matteRow,matteList,load32,paper] if (matteInspectorRespond(view,7)!=2 || matteEnabled(p,1) || !matteEnabled(p,2) ||
        load64(matteRow(matteList(p),1)+136)!= -10 || load32(paper[0],0)) { [] return 4345; }
    [matteDraftClose] matteDraftClose();
    [msg,editor] msg(editor,"close");
    [msg1,root] msg1(msg1(root,"viewWithTag:",1),"selectItemAtIndex:",1);
    [matteRespond,root,msg,add,edit,msg1] if (!matteRespond(root,1) || !msg(add,"isHidden") || !msg(edit,"isHidden") ||
        !msg(msg1(root,"viewWithTag:",-100),"isHidden")) { [] return 4346; }
    [msg,window] msg(window,"close");
    [] return 0;
}
