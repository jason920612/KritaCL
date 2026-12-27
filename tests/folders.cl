// An active leaf belongs to a single parent. Reordering a sibling next
// to a folder must never split the adjacent subtree or lose selection.
unverified proc checkFolderEdits() uses [createCanvas,layerAdd,layerActive,layerId,layerSelect,folderCreate,folderOf,folderJoin,folderExit,folderFirst,folderLast,folderCount,folderParent,layerShift,folderShift,folderDissolve,folderMask,folderBindMask,layerDelete,layerDuplicate,layerMergeDown,paintUndo,paintRedo,folderToggle,paintDown,layerVisible,layerToggle,layerFlatten,folderDepth] {
    [createCanvas,layerAdd,layerSelect] if (createCanvas(43,25,1)!=1 || !layerAdd() || !layerAdd() ||
        !layerAdd() || !layerAdd() || !layerSelect(1)) { [] return 1041; }
    [folderCreate] var outer = folderCreate();
    [outer,layerSelect,folderJoin,layerId] if (!outer || !layerSelect(3) ||
        !folderJoin(outer) || layerId(1)!=2 || layerId(2)!=4 || layerId(3)!=3) { [] return 1042; }
    [folderCreate] var child = folderCreate();
    [child,outer,folderParent,layerAdd,folderOf,layerActive,folderDepth] if (!child || folderParent(child)!=outer ||
        !layerAdd() || folderOf(layerActive())!=child || folderDepth(child)!=2) { [] return 1043; }
    [folderFirst,folderLast,outer,child,layerShift,folderShift] if (folderFirst(outer)!=1 || folderLast(outer)!=3 ||
        folderFirst(child)!=2 || layerShift(1) || folderShift(child,1)) { [] return 1044; }
    [layerSelect,layerShift,layerId,layerActive,folderFirst,folderLast,child] if (!layerSelect(0) ||
        !layerShift(1) || layerActive()!=3 || layerId(3)!=1 || folderFirst(child)!=1 || folderLast(child)!=2) { [] return 1045; }
    [folderShift,outer,layerActive,layerId,folderFirst,folderLast,paintUndo,paintRedo] if (!folderShift(outer,1) ||
        layerActive()!=0 || layerId(0)!=1 || folderFirst(outer)!=1 || folderLast(outer)!=3 ||
        !paintUndo() || layerActive()!=3 || !paintRedo() || layerActive()) { [] return 1046; }
    // The outside source cannot be put inside its own clipped group.
    [folderBindMask,folderMask,folderJoin,outer,child] if (!folderBindMask(outer,0) || folderMask(outer)!=1 ||
        folderBindMask(outer,2) || folderJoin(outer) || folderJoin(child)) { [] return 1047; }
    [layerShift,folderMask,outer,layerDelete,paintUndo,layerActive] if (!layerShift(1) || folderMask(outer)!=4 ||
        !layerDelete() || folderMask(outer) || !paintUndo() || folderMask(outer)!=4 || layerActive()!=3) { [] return 1048; }
    [layerSelect,layerMergeDown,layerDuplicate,layerActive,folderOf,child,paintUndo] if (!layerSelect(1) || layerMergeDown() ||
        !layerDuplicate() || folderOf(layerActive())!=child || !paintUndo()) { [] return 1049; }
    [folderToggle,outer,paintDown,layerVisible,layerToggle] if (!folderToggle(outer) || paintDown(3,3,2,0,100,0) ||
        !layerVisible(1) || !layerToggle(2) || !folderToggle(outer) || layerVisible(2)) { [] return 1050; }
    [folderExit,folderOf,layerActive,outer,folderFirst,child] if (!folderExit() ||
        folderOf(layerActive())!=outer || folderFirst(child)!=1 || layerActive()!=2) { [] return 1051; }
    [folderDissolve,outer,folderParent,child,folderOf,paintUndo] if (!folderDissolve(outer) ||
        folderParent(child) || folderOf(2) || !paintUndo() || folderParent(child)!=outer) { [] return 1052; }
    [layerSelect,layerDelete,folderCount,paintUndo,layerFlatten,layerAdd,folderOf] if (!layerSelect(1) ||
        !layerDelete() || folderCount()!=1 || !paintUndo() || folderCount()!=2 ||
        !layerFlatten() || folderCount() || !layerAdd() || folderOf(1) ||
        !paintUndo() || !paintUndo() || folderCount()!=2) { [] return 1053; }
    [] return 0;
}

// Verify a masked group around another group, including the source slot
// moving through a change in canvas dimensions and native KRA storage.
unverified proc checkKraFolders(url) uses [createCanvas,bucket,layerAdd,layerToggle,folderCreate,folderProperties,ns,folderBindMask,folderOf,folderName,folderOpacity,folderMode,folderParent,folderMask,folderCount,folderVisible,folderToggle,oraIs,load32,state,canvasChange,paintUndo,saveKRA,loadKRA,layerActive,layerCount,transparentPaper,unpackRasterZip,readLocalFile,kraLayers,msg1,kraFlatStack,oraAttr,layerSetOpacity,layerOpacity] {
    [createCanvas,bucket,layerAdd] if (createCanvas(67,9,1)!=1 || !bucket(0,0,0,40) ||
        !layerAdd() || !bucket(0,0,13210142,100)) { [] return 1054; }
    [folderCreate] var outer = folderCreate();
    [outer,folderProperties,ns,folderBindMask,layerAdd,bucket,layerToggle] if (!outer ||
        !folderProperties(outer,ns("海 & 岸 < ' >"),73,2) || !folderBindMask(outer,0) ||
        !layerToggle(0) || !layerAdd() || !bucket(0,0,3454780,100)) { [] return 1055; }
    [folderCreate] var inner = folderCreate();
    [inner,folderProperties,ns,folderToggle,folderName,oraIs,paintUndo,folderMode] if (!inner ||
        !folderProperties(inner,ns("浪花"),91,11) || !folderToggle(inner) ||
        !folderProperties(inner,ns("浪花 2"),90,1) || !paintUndo() ||
        !oraIs(folderName(inner),"浪花") || folderMode(inner)!=11) { [] return 1056; }
    [state,load32] var saved = load32(state[9],0);
    [saved,canvasChange,folderMask,folderParent,inner,outer,paintUndo,load32,state] if (saved/16777216!=74 ||
        !canvasChange(93,47,1,0) || folderMask(outer)!=1 || folderParent(inner)!=outer ||
        !paintUndo() || load32(state[9],0)!=saved) { [] return 1057; }
    [url,saveKRA,createCanvas,loadKRA,layerActive,layerCount,folderCount,transparentPaper] if (!saveKRA(url) ||
        createCanvas(4,4,0)!=1 || !loadKRA(url) || layerActive()!=2 || layerCount()!=3 ||
        folderCount()!=2 || !transparentPaper()) { [] return 1058; }
    [folderOf] outer = folderOf(1);
    [folderOf] inner = folderOf(2);
    [folderParent,inner,outer,folderMask,folderMode,folderOpacity,folderVisible,oraIs,folderName,load32,state,saved] if (
        !outer || !inner || folderParent(inner)!=outer || folderMask(outer)!=1 || folderMode(outer)!=2 ||
        folderOpacity(outer)!=73 || folderOpacity(inner)!=91 || folderVisible(inner) ||
        !oraIs(folderName(outer),"海 & 岸 < ' >") || !oraIs(folderName(inner),"浪花") ||
        load32(state[9],0)!=saved) { [] return 1059; }
    // Reject unsupported pass-throughs before changing live state.
    [unpackRasterZip,readLocalFile,url] var files = unpackRasterZip(readLocalFile(url),2);
    [kraLayers,msg1,files,ns] var stack = kraLayers(msg1(files,"objectForKey:",ns("maindoc.xml")));
    [msg1,stack] var top = msg1(stack,"childAtIndex:",0);
    [oraAttr,oraIs,top] if (!oraIs(oraAttr(top,"nodetype",""),"grouplayer")) { [] return 1060; }
    [msg1,top,ns] var flag = msg1(top,"attributeForName:",ns("passthrough"));
    [msg1,flag,ns] msg1(flag,"setStringValue:",ns("1"));
    [layerSetOpacity,kraFlatStack,stack,layerOpacity,paintUndo,state,load32,saved] if (!layerSetOpacity(55) ||
        kraFlatStack(stack,1) || layerOpacity(2)!=55 || !paintUndo() || load32(state[9],0)!=saved) { [] return 1061; }
    [] return 0;
}

unverified proc testFolders() uses [cocoaInit,msg,classOf,host,installMenu,graphicsInit,paintInit,controlInit,msg1,msg2,ns,checkFolderUI,checkFolderEdits,checkKraFolders,checkOraFolders,checkFolderRender,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [installMenu,graphicsInit,paintInit] if (!installMenu() || !graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),960,620);
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,token] var base = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",token);
    [msg1,base,ns] var ora = msg1(base,"URLByAppendingPathExtension:",ns("ora"));
    [msg1,base,ns] var kra = msg1(base,"URLByAppendingPathExtension:",ns("kra"));
    [checkFolderUI] var status = checkFolderUI();
    [status] if (!status) { [checkFolderEdits] status = checkFolderEdits(); }
    [status] if (!status) { [checkKraFolders,kra] status = checkKraFolders(kra); }
    [status] if (!status) { [checkOraFolders,ora] status = checkOraFolders(ora); }
    [status] if (!status) { [checkFolderRender] status = checkFolderRender(); }
    [msg2,manager,kra] msg2(manager,"removeItemAtURL:error:",kra,0);
    [msg2,manager,ora] msg2(manager,"removeItemAtURL:error:",ora,0);
    [msg,pool] msg(pool,"drain");
    [status] if (!status) { [put] put("Nested folders, masks, branch edits, history, ORA, KRA, 16-bit and layer tree OK\n"); }
    else { [put] put("Folder test failure "); [num,status] num(status); [put] put("\n"); }
    [status] return status;
}
