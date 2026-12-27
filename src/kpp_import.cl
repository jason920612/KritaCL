// Each result is kept separate. Unsupported engines and missing
// resources leave existing brush settings untouched.
unverified proc kpResult(code) uses [tr] {
    [code] if (code==1) { [tr] return tr("檔案損毀或超出限制","Invalid or oversized data"); }
    [code] if (code==2) { [tr] return tr("不支援的引擎","Unsupported engine"); }
    [code] if (code==3) { [tr] return tr("不支援的筆尖或混合模式","Unsupported tip or blending"); }
    [code] if (code==4) { [tr] return tr("缺少筆尖","Missing tip"); }
    [code] if (code==5) { [tr] return tr("缺少材質","Missing texture"); }
    [code] if (code==6) { [tr] return tr("同名，保留原筆刷","Duplicate, kept existing brush"); }
    [code] if (code==7) { [tr] return tr("筆刷庫已滿（256 支）","Library full (256 brushes)"); }
    [code] if (code==8) { [tr] return tr("部分設定近似","Approximate settings"); }
    [code] if (code==9) { [tr] return tr("無法讀取原筆刷庫，已停止匯入","Cannot read the existing library. Import stopped."); }
    [code] if (code==10) { [tr] return tr("無法儲存或超過 32 MiB，未新增筆刷","Write failed or over 32 MiB. No brushes added."); }
    [code] if (code==11) { [tr] return tr("資源包沒有 .kpp 預設","No .kpp presets in this bundle"); }
    [tr] return tr("已轉換","Converted");
}

unverified proc kpReport(report,name,code,extra) uses [msg1,ns,kpResult,msg] {
    [name] if (name) {
        [msg1,report,name] msg1(report,"appendString:",name);
        [msg1,report,ns] msg1(report,"appendString:",ns("  ·  "));
    }
    [msg1,report,ns,kpResult,code] msg1(report,"appendString:",ns(kpResult(code)));
    [extra,msg] if (extra && msg(extra,"length")) {
        [msg1,report,ns] msg1(report,"appendString:",ns("  "));
        [msg1,report,extra] msg1(report,"appendString:",extra);
    }
    [msg1,report,ns] msg1(report,"appendString:",ns("\n"));
    [] return 0;
}

unverified proc kpStage(data,files,cache,list,report,path) uses [kppXML,kppParse,kpText,kpInt,kpFind,msg,kpResolve,kpValid,kpReport,msg1] {
    [kppXML,data] var xml = kppXML(data);
    [xml,kppParse] var record = xml ? kppParse(xml) : 0;
    [kpText,record] var name = kpText(record,"name");
    [record,kpInt] var code = record ? kpInt(record,"error") : 1;
    [code,kpFind,list,name] if (!code && kpFind(list,name)>=0) { [] code = 6; }
    [code,msg,list] if (!code && msg(list,"count")>=256) { [] code = 7; }
    [code] if (!code) { [kpResolve,record,files,cache] code = kpResolve(record,files,cache,0); }
    [code] if (!code) { [kpResolve,record,files,cache] code = kpResolve(record,files,cache,1); }
    [code,kpValid,record] if (!code && !kpValid(record)) { [] code = 1; }
    [code] if (code) {
        [code,kpText,record] var extra = code==4 ? kpText(record,"tip") : code==5 ? kpText(record,"pattern") :
            code==2 ? kpText(record,"engine") : 0;
        [kpReport,report,name,msg,path,code,extra] return kpReport(report,name ? name : msg(path,"lastPathComponent"),code,extra);
    }
    [msg1,list,record] msg1(list,"addObject:",record);
    [kpReport,report,name,kpInt,record] kpReport(report,name,kpInt(record,"approx") ? 8 : 0,0);
    [] return 1;
}

// .bundle members are considered in a stable order. Only the two
// resource directories inside this archive can supply referenced masks.
unverified proc kpImport(data,bundle,url,report) uses [kpLibrary,kpReport,kppBundle,msg,classOf,msg1,sel,ns,kpStage,kpCommit] {
    [kpLibrary] if (kpLibrary[2]) { [kpReport,report] kpReport(report,0,9,0); [] return -1; }
    [bundle,kppBundle,data] var files = bundle ? kppBundle(data) : 0;
    [data,bundle,files] if (!data || (bundle && !files)) { [kpReport,report] return kpReport(report,0,1,0); }
    [msg,classOf] var list = msg(classOf("NSMutableArray"),"array");
    [kpLibrary] if (kpLibrary[0]) { [msg1,list,kpLibrary] msg1(list,"addObjectsFromArray:",kpLibrary[0]); }
    [msg,classOf] var cache = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg1,msg,files,sel] var paths = msg1(msg(files,"allKeys"),"sortedArrayUsingSelector:",sel("compare:"));
    [] var i = 0;
    [] var found = 0;
    [] var added = 0;
    [i,bundle,msg,paths] while (i<(bundle ? msg(paths,"count") : 1)) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg1,paths,i] var path = msg1(paths,"objectAtIndex:",i);
        [bundle,msg1,path,ns,msg] if (!bundle || (msg1(path,"hasPrefix:",ns("paintoppresets/")) &&
            !msg1(msg(path,"pathExtension"),"caseInsensitiveCompare:",ns("kpp")))) {
            [bundle,msg1,files,path,data] var entry = bundle ? msg1(files,"objectForKey:",path) : data;
            [added,kpStage,entry,files,cache,list,report,path] added = added+kpStage(entry,files,cache,list,report,path);
            [found] found = found+1;
        }
        [msg,pool] msg(pool,"drain");
        [i] i = i+1;
    }
    [found] if (!found) { [kpReport,report] return kpReport(report,0,11,0); }
    [added,kpCommit,list,url] if (added && !kpCommit(list,url)) { [kpReport,report] kpReport(report,0,10,0); [] return -1; }
    [added] return added;
}

unverified proc kpImportURL(source,shelf,report) uses [msg,msg1,ns,kpReport,readBoundedFile,kpImport] {
    [msg,source] var ext = msg(msg(source,"pathExtension"),"lowercaseString");
    [msg1,ext,ns] var bundle = msg1(ext,"isEqualToString:",ns("bundle"));
    [bundle,msg1,ext,ns] if (!bundle && !msg1(ext,"isEqualToString:",ns("kpp"))) { [kpReport,report] return kpReport(report,0,1,0); }
    [readBoundedFile,source,bundle] var data = readBoundedFile(source,bundle ? 134217728 : 8388608);
    [kpImport,data,bundle,shelf,report] return kpImport(data,bundle,shelf,report);
}
