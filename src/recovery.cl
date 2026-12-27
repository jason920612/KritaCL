// Crash recovery uses a unique private draft URL for each open document.
// The editor never writes to a user's source URL on a timer. Drafts are
// full ORA snapshots; creating one does not set the saved revision.
// URL, deadline (ns), paint / vector revisions, rate and sheet visibility.
buffer recovery[8]; // sheet generation and retained file attributes in [6..7]

// A project includes more than painting history. Saving just the SVG
// must not clear the pending changes to the complete project.
buffer projectBaseline[5]; // fps, sheet visibility, vector version, saved/current sheet import
unverified proc visibleSheet() uses [vectorCount,vectorMode] {
    [vectorCount,vectorMode] return vectorCount() && vectorMode();
}
unverified proc markProjectSaved() uses [projectBaseline,frameRate,visibleSheet,vectorState] {
    [projectBaseline,frameRate] projectBaseline[0] = frameRate();
    [projectBaseline,visibleSheet] projectBaseline[1] = visibleSheet();
    [projectBaseline,vectorState] projectBaseline[2] = vectorState[2];
    [projectBaseline] projectBaseline[3] = projectBaseline[4];
    [] return 1;
}
unverified proc projectDirty() uses [paintDirty,vectorDirty,frameRate,visibleSheet,vectorState,projectBaseline] {
    [paintDirty,vectorDirty,frameRate,visibleSheet,vectorState,projectBaseline] return paintDirty() || vectorDirty() ||
        frameRate()!=(projectBaseline[0] ? projectBaseline[0] : 12) || visibleSheet()!=projectBaseline[1] ||
        vectorState[2]!=projectBaseline[2] || projectBaseline[3]!=projectBaseline[4];
}

unverified proc draftDirectory(create) uses [classOf,msg,msg1,msg2,msg4,ns] {
    [msg,classOf] var files = msg(classOf("NSFileManager"),"defaultManager");
    [msg,msg2,files] var root = msg(msg2(files,"URLsForDirectory:inDomains:",14,1),"firstObject");
    [msg1,root,ns] var dir = msg1(root,"URLByAppendingPathComponent:",ns("KritaCL/Recovery"));
    [create,msg4,files,dir] if (create && !msg4(files,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,1,0,0)) { [] return 0; }
    [dir] return dir;
}
unverified proc showDrafts() uses [draftDirectory,msg1,msg,classOf] {
    [draftDirectory] var dir = draftDirectory(1);
    [dir,msg1,msg,classOf] return dir && msg1(msg(classOf("NSWorkspace"),"sharedWorkspace"),"openURL:",dir);
}

unverified proc draftName(dir) uses [classOf,msg,msg1,ns] {
    [msg,classOf] var token = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,ns,token] var name = msg1(ns("KritaCL-"),"stringByAppendingString:",token);
    [msg1,dir,name,ns] return msg1(msg1(dir,"URLByAppendingPathComponent:",name),"URLByAppendingPathExtension:",ns("ora"));
}
unverified proc validDraft(url) uses [msg,msg1,classOf,ns] {
    [msg,url] var name = msg(url,"lastPathComponent");
    [msg,name,msg1,ns] if (msg(name,"length")!=48 || !msg1(name,"hasPrefix:",ns("KritaCL-")) ||
        !msg1(name,"hasSuffix:",ns(".ora"))) { [] return 0; }
    [msg1,msg,name] var value = msg1(msg(name,"stringByDeletingPathExtension"),"substringFromIndex:",8);
    [msg1,msg,classOf,value] var token = msg1(msg(classOf("NSUUID"),"alloc"),"initWithUUIDString:",value);
    [token] if (!token) { [] return 0; }
    [msg,token] msg(token,"release");
    [] return 1;
}
// Only clean up the file as we last wrote it. An explicit save/open or
// an external replacement turns that path into an ordinary user file.
unverified proc draftInfo(url) uses [msg,msg2,classOf] {
    [msg,msg2,classOf,url] return msg2(msg(classOf("NSFileManager"),"defaultManager"),
        "attributesOfItemAtPath:error:",msg(url,"path"),0);
}
unverified proc draftTrack(url) uses [recovery,msg,draftInfo] {
    [recovery] if (recovery[7]) { [msg,recovery] msg(recovery[7],"release"); }
    [recovery,msg,draftInfo,url] recovery[7] = url ? msg(draftInfo(url),"retain") : 0;
    [] return 1;
}
unverified proc draftMatches(url) uses [recovery,draftInfo,msg,msg1] {
    [recovery] var before = recovery[7];
    [draftInfo,url] var now = draftInfo(url);
    [before,now,msg,msg1] return before && now && msg(before,"fileSystemFileNumber")==msg(now,"fileSystemFileNumber") &&
        msg(before,"fileSize")==msg(now,"fileSize") &&
        msg1(msg(before,"fileModificationDate"),"isEqualToDate:",msg(now,"fileModificationDate"));
}
unverified proc draftRelinquish(url) uses [recovery,msg,msg1,draftTrack] {
    [recovery] var old = recovery[0];
    [old,url] if (!url || !old) { [] return 0; }
    [msg,old] var a = msg(msg(old,"URLByResolvingSymlinksInPath"),"path");
    [msg,url] var b = msg(msg(url,"URLByResolvingSymlinksInPath"),"path");
    [a,b,msg1] if (!a || !b || msg1(a,"caseInsensitiveCompare:",b)!=0) { [] return 0; }
    [msg,old] msg(old,"release");
    [recovery] recovery[0] = 0;
    [recovery] recovery[1] = 0;
    [draftTrack] return draftTrack(0);
}
unverified proc draftEnd() uses [recovery,msg2,msg,classOf,validDraft,draftMatches,draftTrack] {
    [recovery] var url = recovery[0];
    [url] if (url) {
        [validDraft,url,draftMatches] if (validDraft(url) && draftMatches(url)) {
            [msg2,msg,classOf,url] msg2(msg(classOf("NSFileManager"),"defaultManager"),"removeItemAtURL:error:",url,0);
        }
        [msg,url] msg(url,"release");
    }
    [recovery] recovery[0] = 0;
    [recovery] recovery[1] = 0;
    [draftTrack] return draftTrack(0);
}
unverified proc draftWrite(dir) uses [recovery,draftName,saveORA,msg,revision,vectorState,frameRate,vectorMode,draftTrack,draftMatches,draftRelinquish,projectBaseline] {
    [recovery,draftMatches] if (recovery[0] && !draftMatches(recovery[0])) {
        [draftRelinquish,recovery] draftRelinquish(recovery[0]);
    }
    [recovery,draftName,dir] var url = recovery[0] ? recovery[0] : draftName(dir);
    [url,saveORA] if (!url || !saveORA(url)) { [] return 0; }
    [recovery] if (!recovery[0]) { [recovery,msg,url] recovery[0] = msg(url,"retain"); }
    [draftTrack,url] draftTrack(url);
    [recovery,projectBaseline] recovery[6] = projectBaseline[4];
    [recovery,revision] recovery[2] = revision[0];
    [recovery,vectorState] recovery[3] = vectorState[2];
    [recovery,frameRate] recovery[4] = frameRate();
    [recovery,vectorMode] recovery[5] = vectorMode();
    [] return 1;
}

unverified proc draftTick(now) uses [state,timeline,projectDirty,projectBaseline,recovery,revision,vectorState,frameRate,vectorMode,draftDirectory,draftWrite,draftEnd,host,msg1,ns] {
    [state,timeline] if (state[10] || timeline[1]) { [] return 0; }
    [projectDirty] if (!projectDirty()) {
        [recovery] if (recovery[0] || recovery[1]) { [draftEnd] draftEnd(); }
        [] return 0;
    }
    [recovery] if (!recovery[1]) { [recovery,now] recovery[1] = now+60000000000; }
    [recovery,now] if (now<recovery[1]) { [] return 0; }
    [recovery,now] recovery[1] = now+60000000000;
    [recovery,revision,vectorState,frameRate,vectorMode,projectBaseline] if (recovery[0] && recovery[6]==projectBaseline[4] && recovery[2]==revision[0] &&
        recovery[3]==vectorState[2] && recovery[4]==frameRate() && recovery[5]==vectorMode()) { [] return 0; }
    [draftDirectory] var dir = draftDirectory(1);
    [dir,draftWrite] if (dir && draftWrite(dir)) { [] return 1; }
    [msg1,host,ns] msg1(host[1],"setTitle:",ns("KritaCL   ·   自動復原副本寫入失敗，請手動儲存"));
    [] return -1;
}

unverified proc firstDraft(dir) uses [msg,msg1,msg4,classOf,validDraft] {
    [msg,classOf] var files = msg(classOf("NSFileManager"),"defaultManager");
    [dir] if (!dir) { [] return 0; }
    [msg4,files,dir] var entries = msg4(files,"contentsOfDirectoryAtURL:includingPropertiesForKeys:options:error:",dir,0,4,0);
    [msg,entries] var n = msg(entries,"count");
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,entries,i] var url = msg1(entries,"objectAtIndex:",i);
        [validDraft,url] if (validDraft(url)) { [url] return url; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc restoreDraft(url) uses [loadORA,validDraft,recovery,revision,msg,draftTrack] {
    [url,recovery,validDraft,loadORA] if (!url || recovery[0] || !validDraft(url) || !loadORA(url)) { [] return 0; }
    // Mark this document unsaved even when the last action was a vector edit.
    [revision] revision[1] = -1;
    [recovery,msg,url] recovery[0] = msg(url,"retain");
    [draftTrack,url] draftTrack(url);
    [recovery] recovery[2] = -1;
    [] return 1;
}

unverified proc offerRecovery() uses [classOf,msg,msg1,ns,firstDraft,draftDirectory,showDrafts,restoreDraft,host] {
    [msg1,classOf,ns] var running = msg1(classOf("NSRunningApplication"),"runningApplicationsWithBundleIdentifier:",ns("io.github.jason920612.KritaCL"));
    [msg,running] if (msg(running,"count")>1) { [] return 0; }
    [firstDraft,draftDirectory] var url = firstDraft(draftDirectory(0));
    [url] if (!url) { [] return 0; }
    [classOf,msg] var alert = msg(classOf("NSAlert"),"new");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("找到上次未關閉的繪圖專案"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("可從自動副本復原。稍後也能從檔案選單打開復原資料夾。"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("復原"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("稍後"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("顯示資料夾"));
    [msg,alert] var answer = msg(alert,"runModal");
    [msg,alert] msg(alert,"release");
    [answer] if (answer==1002) { [showDrafts] showDrafts(); }
    [answer] if (answer!=1000) { [] return 0; }
    [restoreDraft,url] var ok = restoreDraft(url);
    [msg1,host,ns,ok] msg1(host[1],"setTitle:",ns(ok ? "KritaCL   ·   從副本復原，請另存專案" : "KritaCL   ·   復原失敗，已保留原副本"));
    [ok] return ok;
}
