// Crash recovery uses a unique private draft URL for each open document.
// The editor never writes to a user's source URL on a timer. Drafts are
// full ORA snapshots; creating one does not set the saved revision.
// URL, deadline (ns), paint / vector revisions, rate and sheet visibility.
// [6..8] sheet generation, retained draft identity, selection revision.
buffer recovery[9];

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
    [msg1,ns,token] var name = msg1(ns("KritaCL-Auto-"),"stringByAppendingString:",token);
    [msg1,dir,name,ns] return msg1(msg1(dir,"URLByAppendingPathComponent:",name),"URLByAppendingPathExtension:",ns("ora"));
}
unverified proc validDraft(url) uses [msg,msg1,classOf,ns] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [msg,url] var name = msg(url,"lastPathComponent");
    [msg,name] var offset = msg(name,"length")-40;
    [name,offset,msg1,ns] if ((offset!=8 && offset!=13) ||
        !msg1(name,"hasPrefix:",ns(offset==8 ? "KritaCL-" : "KritaCL-Auto-")) ||
        !msg1(name,"hasSuffix:",ns(".ora"))) { [] return 0; }
    [msg1,msg,name,offset] var value = msg1(msg(name,"stringByDeletingPathExtension"),"substringFromIndex:",offset);
    [msg1,msg,classOf,value] var token = msg1(msg(classOf("NSUUID"),"alloc"),"initWithUUIDString:",value);
    [token] if (!token) { [] return 0; }
    [msg,token] msg(token,"release");
    [] return 1;
}
// A name alone never authorizes cleanup. Bind the autosave marker to
// the exact file that was written, even across process restarts. Compare
// the bytes with a freshly generated record, never parse external data.
unverified proc draftInfo(url) uses [msg,msg1,msg2,classOf,ns,projectFileLimit] {
    [msg,msg2,classOf,url] var info = msg2(msg(classOf("NSFileManager"),"defaultManager"),
        "attributesOfItemAtPath:error:",msg(url,"path"),0);
    [info,msg,msg1,ns,projectFileLimit] return info && msg1(msg(info,"fileType"),"isEqualToString:",ns("NSFileTypeRegular")) &&
        msg(info,"fileSize")>=76 && msg(info,"fileSize")<=projectFileLimit() ? info : 0;
}
unverified proc draftIdentity(url) uses [validDraft,msg,projectIdentity] {
    [validDraft,url,msg] if (!validDraft(url) || msg(msg(url,"lastPathComponent"),"length")!=53) { [] return 0; }
    [projectIdentity,url] return projectIdentity(url);
}
unverified proc projectIdentity(url) uses [msg,msg1,msg4,classOf,ns,draftInfo] {
    [msg,url] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [draftInfo,url] var info = draftInfo(url);
    [msg1,info,ns] var device = msg1(info,"objectForKey:",ns("NSFileSystemNumber"));
    [msg1,info,ns] var inode = msg1(info,"objectForKey:",ns("NSFileSystemFileNumber"));
    [msg1,info,ns] var size = msg1(info,"objectForKey:",ns("NSFileSize"));
    [msg,info] var modified = msg(info,"fileModificationDate");
    [device,inode,size,modified] if (!device || !inode || !size || !modified) { [] return 0; }
    [msg1,classOf,msg,url] var fields = msg1(classOf("NSMutableArray"),"arrayWithObject:",msg(url,"lastPathComponent"));
    [msg1,fields,device] msg1(fields,"addObject:",device);
    [msg1,fields,inode] msg1(fields,"addObject:",inode);
    [msg1,fields,size] msg1(fields,"addObject:",size);
    [msg1,fields,modified] msg1(fields,"addObject:",modified);
    [msg4,classOf,fields] return msg4(classOf("NSPropertyListSerialization"),"dataWithPropertyList:format:options:error:",fields,200,0,0);
}

// Darwin XATTR_NOFOLLOW. Only draftWrite sets this attribute, never a
// manual project save. An interrupted write remains an ordinary ORA.
unverified proc draftMarker(url,write) uses [draftIdentity,msg,msg1,classOf,abiCall,symbol,utf] {
    [draftIdentity,url] var stamp = draftIdentity(url);
    [msg,stamp] var n = msg(stamp,"length");
    [n] if (!n) { [] return 0; }
    [msg,url] var path = msg(url,"fileSystemRepresentation");
    [utf] var key = utf("io.github.jason920612.KritaCL.autosave.v1");
    [write,abiCall,symbol,path,key,msg,stamp,n] if (write &&
        abiCall(symbol("setxattr"),path,key,msg(stamp,"bytes"),n,0,1,0)) { [] return 0; }
    [msg1,classOf,n] var marker = msg1(classOf("NSMutableData"),"dataWithLength:",n);
    [marker,abiCall,symbol,path,key,msg,n] if (!marker ||
        abiCall(symbol("getxattr"),path,key,msg(marker,"mutableBytes"),n,0,1,0)!=n) { [] return 0; }
    [msg1,marker,stamp] return msg1(marker,"isEqualToData:",stamp) ? stamp : 0;
}
unverified proc draftMatches(url) uses [recovery,draftMarker,msg1] {
    [recovery,msg1,draftMarker,url] return recovery[7] && msg1(recovery[7],"isEqualToData:",draftMarker(url,0));
}
unverified proc draftRelease() uses [recovery,msg] {
    [recovery] if (recovery[0]) { [msg,recovery] msg(recovery[0],"release"); }
    [recovery] if (recovery[7]) { [msg,recovery] msg(recovery[7],"release"); }
    [recovery] recovery[0] = 0;
    [recovery] recovery[1] = 0;
    [recovery] recovery[7] = 0;
    [] return 1;
}
unverified proc draftRelinquish(url) uses [recovery,msg,msg1,draftMatches,abiCall,symbol,utf,draftRelease] {
    [recovery] var old = recovery[0];
    [old,url] if (!url || !old) { [] return 0; }
    [msg,old] var a = msg(msg(old,"URLByResolvingSymlinksInPath"),"path");
    [msg,url] var b = msg(msg(url,"URLByResolvingSymlinksInPath"),"path");
    [a,b,msg1] if (!a || !b || msg1(a,"caseInsensitiveCompare:",b)!=0) { [] return 0; }
    [draftMatches,old] if (draftMatches(old)) {
        [abiCall,symbol,msg,old,utf] abiCall(symbol("removexattr"),msg(old,"fileSystemRepresentation"),
            utf("io.github.jason920612.KritaCL.autosave.v1"),1,0,0,0,0);
    }
    [draftRelease] return draftRelease();
}
unverified proc draftEnd() uses [recovery,draftMatches,abiCall,symbol,msg,draftRelease] {
    [recovery] var url = recovery[0];
    [url,draftMatches] if (url && draftMatches(url)) {
        [abiCall,symbol,msg,url] abiCall(symbol("unlink"),msg(url,"fileSystemRepresentation"),0,0,0,0,0,0);
    }
    [draftRelease] return draftRelease();
}
unverified proc draftWrite(dir) uses [recovery,draftName,saveORA,msg,revision,vectorState,frameRate,vectorMode,draftMarker,draftEnd,projectBaseline,selectMap] {
    // Publish a fresh copy before retiring the previous one. A slow
    // encode cannot overwrite a replacement at the old path.
    [draftName,dir] var url = draftName(dir);
    [url,saveORA] if (!url || !saveORA(url)) { [] return 0; }
    [draftMarker,url] var stamp = draftMarker(url,1);
    [stamp] if (!stamp) { [] return 0; }
    [recovery] var deadline = recovery[1];
    [draftEnd] draftEnd();
    [recovery,msg,url] recovery[0] = msg(url,"retain");
    [recovery,deadline] recovery[1] = deadline;
    [recovery,msg,stamp] recovery[7] = msg(stamp,"retain");
    [recovery,projectBaseline] recovery[6] = projectBaseline[4];
    [recovery,revision] recovery[2] = revision[0];
    [recovery,vectorState] recovery[3] = vectorState[2];
    [recovery,frameRate] recovery[4] = frameRate();
    [recovery,vectorMode] recovery[5] = vectorMode();
    [recovery,selectMap] recovery[8] = selectMap[1];
    [] return 1;
}

unverified proc draftTickAt(now,dir) uses [state,timeline,projectDirty,projectBaseline,recovery,revision,vectorState,frameRate,vectorMode,draftDirectory,draftWrite,draftEnd,draftMatches,host,msg1,selectMap,statusTitle] {
    [state,timeline] if (state[10] || timeline[1]) { [] return 0; }
    [projectDirty] if (!projectDirty()) {
        [recovery] if (recovery[0] || recovery[1]) { [draftEnd] draftEnd(); }
        [] return 0;
    }
    [recovery] if (!recovery[1]) { [recovery,now] recovery[1] = now+60000000000; }
    [recovery,now] if (now<recovery[1]) { [] return 0; }
    [recovery,now] recovery[1] = now+60000000000;
    // A selection change refreshes an already dirty project's snapshot.
    // It never schedules a draft on its own.
    [recovery,revision,vectorState,frameRate,vectorMode,projectBaseline,selectMap,draftMatches] if (
        recovery[0] && recovery[6]==projectBaseline[4] && recovery[2]==revision[0] &&
        recovery[3]==vectorState[2] && recovery[4]==frameRate() && recovery[5]==vectorMode() &&
        recovery[8]==selectMap[1] && draftMatches(recovery[0])) { [] return 0; }
    [dir] if (!dir) { [draftDirectory] dir = draftDirectory(1); }
    [dir,draftWrite] if (dir && draftWrite(dir)) { [] return 1; }
    [msg1,host,statusTitle] msg1(host[1],"setTitle:",
        statusTitle("KritaCL   ·   自動復原副本寫入失敗，請手動儲存","KritaCL   ·   Couldn’t write a recovery copy. Save your project manually."));
    [] return -1;
}
unverified proc draftTick(now) uses [draftTickAt] { [draftTickAt,now] return draftTickAt(now,0); }

// A crash can leave two complete snapshots between publish and cleanup.
// Prefer the newest verified one. Legacy UUID files predate the marker,
// so offer one for reading only when no verified snapshot is available.
unverified proc firstDraft(dir) uses [msg,msg1,msg4,classOf,validDraft,draftMarker,draftInfo] {
    [msg,classOf] var files = msg(classOf("NSFileManager"),"defaultManager");
    [dir] if (!dir) { [] return 0; }
    [msg4,files,dir] var entries = msg4(files,"contentsOfDirectoryAtURL:includingPropertiesForKeys:options:error:",dir,0,4,0);
    [msg,entries] var n = msg(entries,"count");
    [] var i = 0;
    [] var legacy = 0;
    [] var newest = 0;
    [] var latest = 0;
    [i,n] while (i<n) {
        [msg1,entries,i] var url = msg1(entries,"objectAtIndex:",i);
        [validDraft,url] if (validDraft(url)) {
            [draftMarker,url] if (draftMarker(url,0)) {
                [msg,draftInfo,url] var date = msg(draftInfo(url),"fileModificationDate");
                [date,latest,msg1] if (date && (!latest || msg1(date,"compare:",latest)==1)) {
                    [date] latest = date;
                    [url] newest = url;
                }
            } else {
                [legacy,msg,url,draftInfo] if (!legacy && msg(msg(url,"lastPathComponent"),"length")==48 &&
                    draftInfo(url)) { [url] legacy = url; }
            }
        }
        [i] i = i+1;
    }
    [newest,legacy] return newest ? newest : legacy;
}

unverified proc restoreDraft(url) uses [loadORA,validDraft,recovery,revision,msg,msg1,draftMarker,draftRelease] {
    [url,recovery,validDraft] if (!url || recovery[0] || !validDraft(url)) { [] return 0; }
    [draftMarker,url] var stamp = draftMarker(url,0);
    [stamp,msg,url,loadORA] if ((!stamp && msg(msg(url,"lastPathComponent"),"length")!=48) || !loadORA(url)) { [] return 0; }
    // Mark this document unsaved even when the last action was a vector edit.
    [revision] revision[1] = -1;
    [draftRelease] draftRelease();
    // Never claim an old unmarked file or a file changed while loading.
    [stamp,msg1,draftMarker,url] if (stamp && msg1(stamp,"isEqualToData:",draftMarker(url,0))) {
        [recovery,msg,url] recovery[0] = msg(url,"retain");
        [recovery,msg,stamp] recovery[7] = msg(stamp,"retain");
    }
    [recovery] recovery[2] = -1;
    [] return 1;
}

unverified proc offerRecovery() uses [classOf,msg,msg1,ns,firstDraft,draftDirectory,showDrafts,restoreDraft,host,tr,statusTitle] {
    [msg1,classOf,ns] var running = msg1(classOf("NSRunningApplication"),"runningApplicationsWithBundleIdentifier:",ns("io.github.jason920612.KritaCL"));
    [msg,running] if (msg(running,"count")>1) { [] return 0; }
    [firstDraft,draftDirectory] var url = firstDraft(draftDirectory(0));
    [url] if (!url) { [] return 0; }
    [msg,url] var legacy = msg(msg(url,"lastPathComponent"),"length")==48;
    [classOf,msg] var alert = msg(classOf("NSAlert"),"new");
    [msg1,alert,ns,legacy,tr] msg1(alert,"setMessageText:",ns(legacy ?
        tr("復原資料夾中有舊版專案","An older project is in the Recovery folder") :
        tr("找到上次未關閉的繪圖專案","Recover the project from your last session?")));
    [msg1,alert,ns,legacy,tr] msg1(alert,"setInformativeText:",ns(legacy ?
        tr("舊版檔案沒有自動儲存標記。復原會開啟副本，原檔會保留在復原資料夾。",
            "This older file has no autosave marker. If you recover it, KritaCL opens a copy and keeps the original in the Recovery folder.") :
        tr("可從最新的自動副本復原。稍後也能從檔案選單打開復原資料夾。",
            "Recover the latest autosave now, or open the Recovery folder later from the File menu.")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("復原","Recover")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("稍後","Later")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("顯示資料夾","Show Folder")));
    [msg,alert] var answer = msg(alert,"runModal");
    [msg,alert] msg(alert,"release");
    [answer] if (answer==1002) { [showDrafts] showDrafts(); }
    [answer] if (answer!=1000) { [] return 0; }
    [restoreDraft,url] var ok = restoreDraft(url);
    [msg1,host,ok,statusTitle] msg1(host[1],"setTitle:",
        ok ? statusTitle("KritaCL   ·   從副本復原，請另存專案","KritaCL   ·   Project recovered. Save it as a new file.") :
        statusTitle("KritaCL   ·   復原失敗，已保留原副本","KritaCL   ·   Recovery failed. The recovery copy is still available."));
    [ok] return ok;
}
