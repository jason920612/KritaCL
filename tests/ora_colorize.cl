// Two independently editable colorize masks. Keep copies of source,
// hints, and generated base for a byte-for-byte comparison after reopen.
// An ordinary mask sits above the first row. The upper paint layer's
// colorize mask is disabled, but it must retain every parameter and pixel.
// Each 17x13 image occupies 884 bytes. The proof buffer has three per
// layer followed by one composite. An encoded sidecar adds 20 bytes.
unverified proc oraTintLayer(i,proof) uses [layerSlot,layerRead,tintOpen,revision,tintHints,store32,tintUpdate,load32,tintDrop,copyMem,tintCommit,matteAction,ns] {
    [layerSlot,i] var p = layerSlot(i);
    [layerRead,i] var src = layerRead(i);
    [tintOpen,src,i,revision] var draft = tintOpen(src,17,13,0,i ? 255 : 1,i ? 32 : 0,revision[0]);
    [draft] if (!draft) { [] return 0; }
    [tintHints,draft] var hints = tintHints(draft);
    [store32,hints] store32(hints,0,4278190080);
    [store32,hints] store32(hints,4,4278190081);
    [store32,hints] store32(hints,176,4294967295);
    [store32,hints,i] store32(hints,400,4287045120+i);
    [store32,hints] store32(hints,880,1);
    [tintUpdate,draft,revision] var base = tintUpdate(draft,revision[0],0);
    [base,load32,i] if (!base || load32(base,400)!=4287045120+i || load32(base,880)) {
        [tintDrop,draft] tintDrop(draft);
        [] return 0;
    }
    [copyMem,proof,src] copyMem(proof,src,884);
    [copyMem,proof,hints] copyMem(proof+884,hints,884);
    [copyMem,proof,base] copyMem(proof+1768,base,884);
    [tintCommit,p,draft] if (!tintCommit(p,draft)) { [tintDrop,draft] tintDrop(draft); [] return 0; }
    [matteAction,p,ns,i] return matteAction(p,0,3,ns(i ? "星光" : "山 & 海")) &&
        (i ? matteAction(p,0,4,0) : matteAction(p,0,0,ns("紙紋")));
}

unverified proc oraTintCheck(proof,enabled) uses [docWidth,docHeight,layerCount,layerActive,oraIs,matteTitle,layerSlot,abiCall,symbol,paper,matteTint,matteList,matteCount,matteActive,matteEnabled,load64,load32,mattePixels,matteTintHints,matteTintBase,layerRead] {
    [docWidth,docHeight,layerCount,layerActive,oraIs,matteTitle,layerSlot,abiCall,symbol,proof,paper] if (docWidth()!=17 || docHeight()!=13 || layerCount()!=2 || layerActive()!=1 ||
        !oraIs(matteTitle(layerSlot(0),1),"紙紋") || abiCall(symbol("memcmp"),proof+5304,paper[0],884,0,0,0,0)) { [] return 0; }
    [] var i = 0;
    [i] while (i<2) {
        [layerSlot,i] var p = layerSlot(i);
        [matteTint,matteList,p] var row = matteTint(matteList(p));
        [row,matteCount,p,i,matteActive,matteEnabled,enabled,oraIs,matteTitle,load64,load32,mattePixels,matteTintHints,matteTintBase,abiCall,symbol,proof,layerRead] if (!row || matteCount(p)!=2-i || matteActive(p)!=1-i || matteEnabled(p,0)!=(i ? enabled : 1) ||
            !oraIs(matteTitle(p,0),i ? "星光" : "山 & 海") || load64(row+136)!=(i ? 255 : 1) ||
            load64(row+144)!=(i ? 32 : 0) || load64(row+152)!=1-i || load32(mattePixels(p,0),220)!=255 ||
            !matteTintHints(row) || !matteTintBase(row) ||
            abiCall(symbol("memcmp"),proof,layerRead(i),884,0,0,0,0) ||
            abiCall(symbol("memcmp"),proof+884,matteTintHints(row),884,0,0,0,0) ||
            abiCall(symbol("memcmp"),proof+1768,matteTintBase(row),884,0,0,0,0)) { [] return 0; }
        [proof] proof = proof+2652;
        [i] i = i+1;
    }
    [] return 1;
}

// Never replace a good ORA with a partially encoded set of sidecars.
unverified proc oraTintWriteFault(url,saved) uses [layerSlot,matteTint,matteList,mattePixels,maskByte,saveORA,store32,matteTintHints,matteTintBase,msg1,readProjectFile] {
    [layerSlot] var p = layerSlot(1);
    [matteTint,matteList,p] var row = matteTint(matteList(p));
    [row] if (!row) { [] return 0; }
    [mattePixels,p] var map = mattePixels(p,0);
    [maskByte,map] maskByte(map,220,254);
    [saveORA,url] var ok = !saveORA(url);
    [maskByte,map] maskByte(map,220,255);
    [store32,matteTintHints,row] store32(matteTintHints(row),880,2);
    [ok,saveORA,url] ok = ok && !saveORA(url);
    [store32,matteTintHints,row] store32(matteTintHints(row),880,1);
    [store32,matteTintBase,row] store32(matteTintBase(row),880,1);
    [ok,saveORA,url] ok = ok && !saveORA(url);
    [store32,matteTintBase,row] store32(matteTintBase(row),880,0);
    [ok,msg1,saved,readProjectFile,url] return ok && msg1(saved,"isEqualToData:",readProjectFile(url));
}

unverified proc oraTintCopy(files,key) uses [msg1,classOf] {
    [msg1,files,key] var item = msg1(files,"objectForKey:",key);
    [item,msg1,classOf] return item ? msg1(classOf("NSMutableData"),"dataWithData:",item) : 0;
}
unverified proc oraTintSeal(data) uses [msg,oraSelectionCRC,store32] {
    [msg,data] var p = msg(data,"mutableBytes");
    [msg,data] var end = msg(data,"length")-4;
    [oraSelectionCRC,p,end] var crc = oraSelectionCRC(p,end);
    [store32,p,end,crc] store32(p,end,crc);
    [crc] return crc;
}

// Recompute downstream CRCs for semantic faults. Most cases hit the
// last attachment, after the complete first pair is already staged.
unverified proc oraTintFault(files,mode) uses [msg1,classOf,ns,oraMattePath,oraHintPath,oraTintCopy,msg,store64,maskByte,store32,oraTintSeal,msg2,loadOraMembers] {
    [msg1,classOf,files] var bad = msg1(classOf("NSMutableDictionary"),"dictionaryWithDictionary:",files);
    [mode] var index = mode==19 ? 0 : 2;
    [ns,oraMattePath,index] var key = ns(oraMattePath(index));
    [ns,oraHintPath,index] var left = ns(oraHintPath(index,1));
    [ns,oraHintPath,index] var right = ns(oraHintPath(index,2));
    [oraTintCopy,files,key] var record = oraTintCopy(files,key);
    [oraTintCopy,files,left] var hints = oraTintCopy(files,left);
    [oraTintCopy,files,right] var base = oraTintCopy(files,right);
    [bad,msg,record,hints,base] if (!bad || msg(record,"length")<367 || msg(hints,"length")!=904 || msg(base,"length")!=904) { [] return 0; }
    [msg,record] var p = msg(record,"mutableBytes");
    [p,msg,record] var e = p+msg(record,"length")-100;
    [msg,hints] var a = msg(hints,"mutableBytes");
    [msg,base] var b = msg(base,"mutableBytes");
    [mode] if (mode==0) { [store64,e] store64(e+8,0); }
    [mode] if (mode==1) { [store64,e] store64(e+16,33); }
    [mode] if (mode==2) { [store64,e] store64(e+24,2); }
    [mode] if (mode==3) { [store64,e] store64(e+32,1); }
    [mode] if (mode==4) { [maskByte,e] maskByte(e-1,0,254); }
    [mode] if (mode==5) { [store32,a] store32(a,896,2); }
    [mode] if (mode==6) { [store32,b] store32(b,896,1); }
    [mode] if (mode==7) { [store32,b] store32(b,896,4278190079); }
    [mode] if (mode==8) { [store32,a] store32(a,0,1163084098); }
    [mode] if (mode==9) { [store32,b] store32(b,4,4294967295); }
    [mode] if (mode==21) {
        // A valid filter record cannot claim the extra colorize pair.
        [store64,e] store64(e,1);
        [store64,e] store64(e+8,2);
        [store64,e] store64(e+16,0);
    }
    [mode] if (mode==19) {
        // Swap two complete, otherwise valid rows and move their sidecars.
        [oraTintCopy,files,ns,oraMattePath] var plain = oraTintCopy(files,ns(oraMattePath(1)));
        [plain] if (!plain) { [] return 0; }
        [store32,msg,plain] store32(msg(plain,"mutableBytes"),16,0);
        [oraTintSeal,plain] oraTintSeal(plain);
        [msg2,bad,plain,key] msg2(bad,"setObject:forKey:",plain,key);
        [msg1,bad,left] msg1(bad,"removeObjectForKey:",left);
        [msg1,bad,right] msg1(bad,"removeObjectForKey:",right);
        [ns,oraMattePath] key = ns(oraMattePath(1));
        [ns,oraHintPath] left = ns(oraHintPath(1,1));
        [ns,oraHintPath] right = ns(oraHintPath(1,2));
        [store32,p] store32(p,16,1);
    }
    [store32,a,oraTintSeal,record,mode] store32(a,12,oraTintSeal(record)+(mode==10));
    [store32,b,oraTintSeal,hints,mode] store32(b,12,oraTintSeal(hints)+(mode==11));
    [oraTintSeal,base] oraTintSeal(base);
    [mode] if (mode==12) { [store32,b] store32(b,16,4278190081); }
    [mode] if (mode==20) { [store32,a] store32(a,16,4278190081); }
    [mode] if (mode==13) { [msg1,hints] msg1(hints,"setLength:",903); }
    [mode] if (mode==14) { [msg1,base] msg1(base,"setLength:",905); }
    [msg2,bad,record,key] msg2(bad,"setObject:forKey:",record,key);
    [msg2,bad,hints,left] msg2(bad,"setObject:forKey:",hints,left);
    [msg2,bad,base,right] msg2(bad,"setObject:forKey:",base,right);
    [mode] if (mode==15) { [msg1,bad,right] msg1(bad,"removeObjectForKey:",right); }
    [mode] if (mode==16) { [msg1,bad,left] msg1(bad,"removeObjectForKey:",left); [msg1,bad,right] msg1(bad,"removeObjectForKey:",right); }
    [mode] if (mode==17) { [msg2,bad,base,ns,oraHintPath] msg2(bad,"setObject:forKey:",base,ns(oraHintPath(1,2))); }
    [mode] if (mode==18) { [msg2,bad,hints,ns,oraHintPath] msg2(bad,"setObject:forKey:",hints,ns(oraHintPath(0,1))); }
    [loadOraMembers,bad] return !loadOraMembers(bad);
}

unverified proc oraTintRollback(files) uses [createCanvas,bucket,oraUnpack,oraArchive,ns,oraHintPath,msg2,msg1,loadOraMembers,selectBox,matteAction,matteList,revision,oraTintFault,docWidth,docHeight,projectDirty,load32,layerRead,tileFailAfter,paintUndo,paintRedo] {
    [createCanvas,bucket] if (createCanvas(9,5,1)!=1 || !bucket(0,0,255,100)) { [] return 2410; }
    [oraUnpack,oraArchive] var bare = oraUnpack(oraArchive());
    [bare] if (!bare) { [] return 2411; }
    [ns,oraHintPath] var key = ns(oraHintPath(0,1));
    [msg2,bare,msg1,files,key] msg2(bare,"setObject:forKey:",msg1(files,"objectForKey:",key),key);
    [loadOraMembers,bare,selectBox,matteAction,ns] if (loadOraMembers(bare) || !selectBox(1,1,5,4) || !matteAction(-1000000,-1,2,ns("保留"))) { [] return 2412; }
    [matteList] var list = matteList(-1000000);
    [revision] var stamp = revision[0];
    [] var mode = 0;
    [mode] while (mode<22) {
        [oraTintFault,files,mode,stamp,revision,matteList,list,docWidth,docHeight,projectDirty,load32,layerRead] if (!oraTintFault(files,mode) || stamp!=revision[0] || matteList(-1000000)!=list ||
            docWidth()!=9 || docHeight()!=5 || !projectDirty() || load32(layerRead(0),0)!=4278190335) { [mode] return 2413+mode; }
        [mode] mode = mode+1;
    }
    // Fail raster allocation *after* both colorize pairs were adopted.
    [tileFailAfter] tileFailAfter(0);
    [loadOraMembers,files] var accepted = loadOraMembers(files);
    [tileFailAfter] tileFailAfter(-1);
    [accepted,stamp,revision,paintUndo,matteList,paintRedo,list] return !accepted && stamp==revision[0] && paintUndo() && !matteList(-1000000) &&
        paintRedo() && matteList(-1000000)==list ? 0 : 2435;
}

unverified proc oraColorizeFixture(url,manager) uses [rasterZipLimit,ns,oraHintPath,oraHintFits,msg,msg1,classOf,createCanvas,bucket,oraTintLayer,layerAdd,copyMem,paper,oraTintCheck,saveORA,readProjectFile,oraUnpack,oraHintMembers,oraMaskMembers,oraTintWriteFault,loadORA,projectDirty,matteAction,layerSlot,recovery,draftTickAt,draftRelease,restoreDraft,draftEnd,msg2,oraTintRollback] {
    [rasterZipLimit,ns,oraHintPath,oraHintFits] if (rasterZipLimit(ns(oraHintPath(0,1)),0)!=132710420 || !oraHintFits(2,2,7680,4320) ||
        oraHintFits(3,3,7680,4320) || oraHintFits(2,5,7680,4320)) { [] return 2400; }
    [msg,msg1,classOf] var proof = msg(msg1(classOf("NSMutableData"),"dataWithLength:",6188),"mutableBytes");
    [proof,createCanvas,bucket,oraTintLayer,layerAdd] if (!proof || createCanvas(17,13,1)!=1 || !bucket(0,0,16777215,100) ||
        !oraTintLayer(0,proof) || !layerAdd() || !oraTintLayer(1,proof+2652)) { [] return 2401; }
    [copyMem,proof,paper] copyMem(proof+5304,paper[0],884);
    [oraTintCheck,proof,saveORA,url] if (!oraTintCheck(proof,0) || !saveORA(url)) { [] return 2402; }
    [readProjectFile,url] var saved = readProjectFile(url);
    [oraUnpack,saved] var files = oraUnpack(saved);
    [files,oraHintMembers,oraMaskMembers,oraTintWriteFault,url,saved] if (!files || oraHintMembers(files)!=4 || oraMaskMembers(files)!=3 || !oraTintWriteFault(url,saved)) { [] return 2403; }
    [createCanvas,loadORA,url,projectDirty,oraTintCheck,proof] if (createCanvas(1,1,0)!=1 || !loadORA(url) || projectDirty() || !oraTintCheck(proof,0)) { [] return 2404; }
    [matteAction,layerSlot,projectDirty,recovery] if (!matteAction(layerSlot(1),0,4,0) || !projectDirty() || recovery[0]) { [] return 2405; }
    [copyMem,proof,paper] copyMem(proof+5304,paper[0],884);
    [msg,manager] var dir = msg(manager,"temporaryDirectory");
    [draftTickAt,dir] if (draftTickAt(1,dir) || draftTickAt(60000000001,dir)!=1) { [] return 2406; }
    [msg,recovery] var draft = msg(msg(recovery[0],"retain"),"autorelease");
    [draftRelease] draftRelease();
    [createCanvas,restoreDraft,draft,projectDirty,oraTintCheck,proof] var ok = createCanvas(1,1,0)==1 && restoreDraft(draft) && projectDirty() && oraTintCheck(proof,1);
    [draftEnd] draftEnd();
    [msg2,manager,draft] msg2(manager,"removeItemAtURL:error:",draft,0);
    [ok,oraTintRollback,files] return ok ? oraTintRollback(files) : 2407;
}
