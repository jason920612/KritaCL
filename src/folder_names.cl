// Use stable folder IDs for generated titles. Keep no Cocoa objects in
// document history. Imported names follow the same policy as paint layers.
unverified proc folderName(id) uses [tr,folderExists,stackInfo,memAlloc,store32,msg1,classOf,memFree,msg,ns] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [id] var base = 1304+97*(id-1);
    [stackInfo,base] var n = stackInfo[base];
    [n] if (n) {
        [memAlloc] var raw = memAlloc(100);
        [raw] if (!raw) { [] return 0; }
        [] var i = 0;
        [i,n] while (i<n) {
            [store32,raw,i,stackInfo,base] store32(raw,i,stackInfo[base+1+i]);
            [i] i = i+1;
        }
        [msg1,classOf,raw] var name = msg1(classOf("NSString"),"stringWithUTF8String:",raw);
        [memFree,raw] memFree(raw);
        [name] return name;
    }
    [msg,msg1,classOf,id] var indexLabel = msg(msg1(classOf("NSNumber"),"numberWithInteger:",id),"stringValue");
    [tr,msg1,ns,indexLabel] return msg1(ns(tr("群組 ","Group ")),"stringByAppendingString:",indexLabel);
}
unverified proc drawFolderName(id,x,y,width,color) uses [drawStackTitle,folderName] {
    [drawStackTitle,folderName,id,x,y,width,color] return drawStackTitle(folderName(id),x,y,width,color);
}
unverified proc folderSetTitle(id,title) uses [msg1,memAlloc,msg3,stackInfo,load32,memFree] {
    [msg1,title] var n = msg1(title,"lengthOfBytesUsingEncoding:",4);
    [n] if (n<1 || n>96) { [] return 0; }
    [memAlloc] var raw = memAlloc(100);
    [raw] if (!raw) { [] return 0; }
    [msg3,title,raw] var ok = msg3(title,"getCString:maxLength:encoding:",raw,100,4);
    [ok] if (ok) {
        [id] var base = 1304+97*(id-1);
        [stackInfo,base,n] stackInfo[base] = n;
        [] var i = 0;
        [i,n] while (i<n) {
            [stackInfo,base,i,load32,raw] stackInfo[base+1+i] = load32(raw,i)%256;
            [i] i = i+1;
        }
    }
    [memFree,raw] memFree(raw);
    [ok] return ok;
}
unverified proc folderInstall(id,parent,pct,mode,visible,mask,name) uses [folderInit,fitLayerName,cleanLayerName,folderSetTitle] {
    [folderInit,id,parent,pct,mode,visible,mask] if (!folderInit(id,parent,pct,mode,visible,mask)) { [] return 0; }
    [name] if (name) { [folderSetTitle,id,fitLayerName,cleanLayerName,name] folderSetTitle(id,fitLayerName(cleanLayerName(name))); }
    [] return 1;
}
unverified proc folderProperties(id,name,pct,mode) uses [folderExists,cleanLayerName,msg1,folderName,folderOpacity,folderMode,paintUp,editBegin,folderSetTitle,stackInfo,markStack,editCommit] {
    [folderExists,id,pct,mode] if (!folderExists(id) || pct<0 || pct>100 || mode<0 || mode>11) { [] return 0; }
    [cleanLayerName,name] var title = cleanLayerName(name);
    [msg1,title] var n = msg1(title,"lengthOfBytesUsingEncoding:",4);
    [n] if (n<1 || n>96) { [] return 0; }
    [folderOpacity,folderMode,id,pct,mode] var refresh = folderOpacity(id)!=pct || folderMode(id)!=mode;
    [msg1,title,folderName,id] var rename = !msg1(title,"isEqualToString:",folderName(id));
    [refresh,rename] if (!refresh && !rename) { [] return 0; }
    [paintUp] paintUp();
    [editBegin] editBegin(-1);
    [rename,folderSetTitle,id,title] if (rename && !folderSetTitle(id,title)) { [] return 0; }
    [stackInfo,id,pct] stackInfo[1234+6*(id-1)] = pct;
    [stackInfo,id,mode] stackInfo[1236+6*(id-1)] = mode;
    [refresh] if (refresh) { [markStack] markStack(); }
    [editCommit,refresh] return editCommit(refresh);
}
