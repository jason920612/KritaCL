// Use stable folder IDs for generated titles. Keep no Cocoa objects in
// document history. Imported names follow the same policy as paint layers.
unverified proc folderName(id) uses [tr,folderExists,memAlloc,store32,msg1,classOf,memFree,msg,ns,recordWord] {
    [folderExists,id] if (!folderExists(id)) { [] return 0; }
    [id] var base = 224*(id-1)+120;
    [base,recordWord] var n = recordWord(base);
    [n] if (n) {
        [memAlloc] var raw = memAlloc(100);
        [raw] if (!raw) { [] return 0; }
        [] var i = 0;
        [i,n] while (i<n) {
            [store32,raw,i,base,recordWord] store32(raw,i,recordWord(base+1+i));
            [i] i = i+1;
        }
        [msg1,classOf,raw] var name = msg1(classOf("NSString"),"stringWithUTF8String:",raw);
        [memFree,raw] memFree(raw);
        [name] return name;
    }
    [msg,msg1,classOf,id] var indexLabel = msg(msg1(classOf("NSNumber"),"numberWithInteger:",id),"stringValue");
    [tr,msg1,ns,indexLabel] return msg1(ns(tr("群組 ","Group ")),"stringByAppendingString:",indexLabel);
}
unverified proc drawFolderName(id,x,y,width,color) uses [drawStackTitle,folderName,folderExists,recordWord,uiStackNumber] {
    [folderExists,id,width,recordWord] if (folderExists(id) && (width<(id<10 ? 50 : 58) || id>=100) && !recordWord(224*(id-1)+120)) {
        [uiStackNumber,x,y,width,id,color] return uiStackNumber(x,y,width,id,color);
    }
    [drawStackTitle,folderName,id,x,y,width,color] return drawStackTitle(folderName(id),x,y,width,color);
}
unverified proc folderSetTitle(id,title) uses [msg1,memAlloc,msg3,load32,memFree,putRecordWord] {
    [msg1,title] var n = msg1(title,"lengthOfBytesUsingEncoding:",4);
    [n] if (n<1 || n>96) { [] return 0; }
    [memAlloc] var raw = memAlloc(100);
    [raw] if (!raw) { [] return 0; }
    [msg3,title,raw] var ok = msg3(title,"getCString:maxLength:encoding:",raw,100,4);
    [ok] if (ok) {
        [id] var base = 224*(id-1)+120;
        [base,n,putRecordWord] putRecordWord(base,n);
        [] var i = 0;
        [i,n] while (i<n) {
            [base,i,load32,raw,putRecordWord] putRecordWord(base+1+i,load32(raw,i)%256);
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
unverified proc folderProperties(id,name,pct,mode) uses [folderExists,cleanLayerName,msg1,folderName,folderOpacity,folderMode,paintUp,editBegin,folderSetTitle,markStack,editCommit,putRecordWord] {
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
    [id,pct,putRecordWord] putRecordWord(224*(id-1)+116,pct);
    [id,mode,putRecordWord] putRecordWord(224*(id-1)+118,mode);
    [refresh] if (refresh) { [markStack] markStack(); }
    [editCommit,refresh] return editCommit(refresh);
}
