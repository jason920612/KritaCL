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
unverified proc checkMattePanel() uses [createCanvas,folderCreate,folderProperties,ns,layerSlot,layerActive,matteWindow,msg,mattePanelRows,mattePanelOwners,matteAction,opacityAvailable,matteEditOwner,matteOwner,opacityUI,opacityEditing] {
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
    [ok] return ok ? 0 : 4317;
}
