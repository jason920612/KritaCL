// Window status is owned by the UI and can be refreshed in place.
// Never translate a file's last path component, even when it happens
// to be identical to a translated status.
buffer windowStatus[2];

unverified proc fileTitle(name) uses [msg,windowStatus] {
    [msg,windowStatus] msg(windowStatus[0],"release");
    [msg,windowStatus] msg(windowStatus[1],"release");
    [windowStatus] windowStatus[0] = 0;
    [windowStatus] windowStatus[1] = 0;
    [name] return name;
}

unverified proc statusTitle(zh,en) uses [fileTitle,msg,ns,windowStatus,english] {
    [fileTitle] fileTitle(0);
    [windowStatus,msg,ns,zh] windowStatus[0] = msg(ns(zh),"retain");
    [windowStatus,msg,ns,en] windowStatus[1] = msg(ns(en),"retain");
    [windowStatus,english] return windowStatus[english()];
}

// Use a string preference so future locales can be added without
// changing the meaning of an index. Ignore missing or malformed values.
unverified proc readLanguage(defaults) uses [msg1,ns,classOf,uiLanguage,english] {
    [msg1,defaults,ns] var code = msg1(defaults,"objectForKey:",ns("KritaCL.InterfaceLanguage"));
    [uiLanguage,msg1,code,classOf,ns] uiLanguage[0] =
        msg1(code,"isKindOfClass:",classOf("NSString")) && msg1(code,"isEqualToString:",ns("en"));
    [english] return english();
}

unverified proc storeLanguage(defaults) uses [msg2,ns,tr] {
    [defaults] if (!defaults) { [] return 0; }
    [msg2,defaults,ns,tr] msg2(defaults,"setObject:forKey:",ns(tr("zh-Hant","en")),ns("KritaCL.InterfaceLanguage"));
    [] return 1;
}
