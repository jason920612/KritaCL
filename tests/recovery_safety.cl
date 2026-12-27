// All reads and writes stay in the supplied per-test directory. Exercise
// the timer with an unchanged revision and a missing or replaced file.
unverified proc checkDraftRefresh(dir) uses [draftWrite,recovery,draftMatches,msg,msg2,classOf,draftTickAt,saveORA,readLocalFile,msg1,draftEnd,firstDraft] {
    [draftWrite,dir,recovery,draftMatches] if (!draftWrite(dir) || !draftMatches(recovery[0])) { [] return 201; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [recovery] recovery[1] = 1;
    [draftTickAt,dir,recovery] if (draftTickAt(1,dir) || recovery[1]!=60000000001) { [] return 202; }
    [msg2,manager,recovery] if (!msg2(manager,"removeItemAtURL:error:",recovery[0],0)) { [] return 203; }
    [draftTickAt,dir,recovery,draftMatches] if (draftTickAt(recovery[1],dir)!=1 || !draftMatches(recovery[0])) { [] return 204; }

    // Another writer replaces the file with a valid project of equal
    // length. The next tick must publish a new draft at a different URL.
    [msg,recovery] var replaced = msg(msg(recovery[0],"retain"),"autorelease");
    [saveORA,replaced,draftMatches] if (!saveORA(replaced) || draftMatches(replaced)) { [] return 205; }
    [readLocalFile,replaced] var fixtureBytes = readLocalFile(replaced);
    [fixtureBytes,draftTickAt,dir,recovery,draftMatches,msg1,replaced] if (!fixtureBytes ||
        draftTickAt(recovery[1],dir)!=1 || !draftMatches(recovery[0]) ||
        msg1(replaced,"isEqual:",recovery[0])) { [] return 206; }
    [draftEnd] draftEnd();
    [firstDraft,dir,msg1,fixtureBytes,readLocalFile,replaced] return !firstDraft(dir) &&
        msg1(fixtureBytes,"isEqualToData:",readLocalFile(replaced)) ? 0 : 207;
}

// An explicit save or open relinquishes the same path even if its name
// looks like an automatic snapshot. Simulate another launch by dropping
// the in-memory owner and looking at just the directory on disk.
unverified proc checkDraftExplicit(dir) uses [draftWrite,recovery,msg,saveORA,draftRelinquish,draftEnd,firstDraft,restoreDraft,readLocalFile,loadORA] {
    [draftWrite,dir] if (!draftWrite(dir)) { [] return 208; }
    [msg,recovery] var saved = msg(msg(recovery[0],"retain"),"autorelease");
    [saveORA,saved,draftRelinquish] if (!saveORA(saved) || !draftRelinquish(saved)) { [] return 209; }
    [draftEnd] draftEnd();
    [firstDraft,dir,restoreDraft,saved,readLocalFile] if (firstDraft(dir) || restoreDraft(saved) ||
        !readLocalFile(saved)) { [] return 210; }
    [draftWrite,dir] if (!draftWrite(dir)) { [] return 211; }
    [msg,recovery] var opened = msg(msg(recovery[0],"retain"),"autorelease");
    [loadORA,opened,recovery] if (!loadORA(opened) || recovery[0]) { [] return 212; }
    [draftEnd] draftEnd();
    [firstDraft,dir,restoreDraft,opened,readLocalFile] return !firstDraft(dir) &&
        !restoreDraft(opened) && readLocalFile(opened) ? 0 : 213;
}

// Old versions used bare UUID names with no persistent marker. Recover
// those as unsaved documents, never automatically overwrite or delete.
unverified proc checkDraftLegacy(dir) uses [msg,msg1,classOf,ns,saveORA,readLocalFile,draftWrite,firstDraft,draftMatches,draftEnd,restoreDraft,recovery,projectDirty] {
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,ns,token] var name = msg1(ns("KritaCL-"),"stringByAppendingString:",token);
    [msg1,dir,name,ns] var legacy = msg1(msg1(dir,"URLByAppendingPathComponent:",name),"URLByAppendingPathExtension:",ns("ora"));
    [saveORA,legacy] if (!saveORA(legacy)) { [] return 214; }
    [readLocalFile,legacy] var fixtureBytes = readLocalFile(legacy);
    [fixtureBytes,draftWrite,dir,draftMatches,firstDraft] if (!fixtureBytes || !draftWrite(dir) ||
        !draftMatches(firstDraft(dir))) { [] return 215; }
    [draftEnd] draftEnd();
    [restoreDraft,firstDraft,dir,recovery,projectDirty] if (!restoreDraft(firstDraft(dir)) ||
        recovery[0] || !projectDirty()) { [] return 216; }
    [draftWrite,dir,recovery,draftMatches] if (!draftWrite(dir) || !draftMatches(recovery[0])) { [] return 217; }
    [draftEnd] draftEnd();
    [msg1,fixtureBytes,readLocalFile,legacy] return msg1(fixtureBytes,"isEqualToData:",readLocalFile(legacy)) ? 0 : 218;
}

unverified proc checkDraftSafety(dir) uses [newCanvas,afterOpen,layerAdd,projectDirty,checkDraftRefresh,checkDraftExplicit,checkDraftLegacy] {
    [dir,newCanvas] if (!dir || newCanvas(12,9)!=1) { [] return 200; }
    [afterOpen] afterOpen(9,1180,730);
    [layerAdd,projectDirty] if (!layerAdd() || !projectDirty()) { [] return 200; }
    [checkDraftRefresh,dir] var status = checkDraftRefresh(dir);
    [status] if (!status) { [checkDraftExplicit,dir] status = checkDraftExplicit(dir); }
    [status,checkDraftLegacy,dir] return status ? status : checkDraftLegacy(dir);
}
