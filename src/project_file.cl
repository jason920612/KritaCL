// Only a successful, explicit project save establishes a writable URL.
// Opening a sample, third-party ORA, recovery copy or newer project may
// drop unsupported features. Preserve that original until Save As.
buffer projectFile[2]; // retained file URL, retained on-disk identity

unverified proc forgetProjectFile() uses [projectFile,msg] {
    [msg,projectFile] msg(projectFile[0],"release");
    [msg,projectFile] msg(projectFile[1],"release");
    [projectFile] projectFile[0] = 0;
    [projectFile] projectFile[1] = 0;
    [] return 1;
}

unverified proc bindSavedProject(url) uses [projectFile,projectIdentity,msg,forgetProjectFile] {
    [projectIdentity,url] var identity = projectIdentity(url);
    // Retain first. A second save reuses the current URL, which may have
    // no other owners after draining the save panel's autorelease pool.
    [identity] if (identity) { [msg,url] msg(url,"retain"); }
    [forgetProjectFile] forgetProjectFile();
    [identity] if (!identity) { [] return 0; }
    [projectFile,url] projectFile[0] = url;
    [projectFile,msg,identity] projectFile[1] = msg(identity,"retain");
    [] return 1;
}

unverified proc savedFileMatches() uses [projectFile,projectIdentity,msg1] {
    [projectFile,projectIdentity] var identity = projectIdentity(projectFile[0]);
    [identity,msg1,projectFile] return identity && msg1(identity,"isEqualToData:",projectFile[1]);
}

// 0 unbound, -1 write failed, -2 conflict, 1 saved. Recheck after the
// potentially long layer encode, immediately before the atomic write.
unverified proc updateSavedProject() uses [projectFile,savedFileMatches,oraArchive,msg2,bindSavedProject] {
    [projectFile] var url = projectFile[0];
    [url] if (!url) { [] return 0; }
    [savedFileMatches] if (!savedFileMatches()) { [] return -2; }
    [oraArchive] var archive = oraArchive();
    [archive] if (!archive) { [] return -1; }
    [savedFileMatches] if (!savedFileMatches()) { [] return -2; }
    [msg2,archive,url] if (!msg2(archive,"writeToURL:atomically:",url,1)) { [] return -1; }
    [bindSavedProject,url] bindSavedProject(url);
    [] return 1;
}

unverified proc saveProject(asNew) uses [saveOraPanel,updateSavedProject,msg,msg1,classOf,ns] {
    [asNew] if (asNew) { [saveOraPanel] return saveOraPanel(); }
    [updateSavedProject] var result = updateSavedProject();
    [result] if (result==1 || result== -1) { [result] return result; }
    [result] if (result== -2) {
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns] msg1(alert,"setMessageText:",ns("原檔已變更或移動"));
        [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("為保留外部修改，請選擇新名稱儲存這份完整專案。"));
        [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("另存新檔…"));
        [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
        [msg,alert] if (msg(alert,"runModal")!=1000) { [] return 0; }
    }
    [saveOraPanel] return saveOraPanel();
}

unverified proc showSavedProject() uses [projectFile,msg1,msg,host] {
    [projectFile] var url = projectFile[0];
    [url] if (!url) { [] return 0; }
    [msg1,host,msg,url] msg1(host[1],"setTitle:",msg(url,"lastPathComponent"));
    [] return 1;
}
