// Self-contained samples. No installed Krita, third-party material or
// filesystem access is required to exercise the ZIP or PNG readers.
unverified proc kppFixtureDeflate(data) uses [msg,msg1,classOf,abiCall,symbol,store64,load64,msg2] {
    [msg,data] var n = msg(data,"length");
    [abiCall,symbol,n] var limit = abiCall(symbol("compressBound"),n,0,0,0,0,0,0);
    [msg1,classOf,limit] var scratch = msg1(classOf("NSMutableData"),"dataWithLength:",limit+8);
    [msg,scratch] var p = msg(scratch,"mutableBytes");
    [p] if (!p) { [] return 0; }
    [store64,p,limit] store64(p,limit);
    [abiCall,symbol,p,msg,data,n] if (abiCall(symbol("compress2"),p+8,p,msg(data,"bytes"),n,6,0,0)) { [] return 0; }
    [msg2,classOf,p,load64] return msg2(classOf("NSData"),"dataWithBytes:length:",p+8,load64(p));
}

// Kinds 0..3 give Krita 2.2 tEXt, zTXt, iTXt and compressed iTXt.
// Add four for Krita 5.0. A real 200 x 200 PNG follows the new fields.
unverified proc kppFixturePNG(body,kind,png) uses [oraSelectionCRC,msg,msg2,classOf,apngChunk,copyMem,utf,apngFinish,kppFixtureDeflate,store32] {
    [kind,body,oraSelectionCRC] if (!body || kind<0 || kind>7 || oraSelectionCRC(0,0)<0) { [] return 0; }
    [msg,png] if (msg(png,"length")<45) { [] return 0; }
    [msg2,classOf,msg,png] var result = msg2(classOf("NSMutableData"),"dataWithBytes:length:",msg(png,"bytes"),33);
    [apngChunk,result] var version = apngChunk(result,"tEXt",11);
    [copyMem,version,utf] copyMem(version+8,utf("version"),7);
    [copyMem,version,utf,kind] copyMem(version+16,utf(kind<4 ? "2.2" : "5.0"),3);
    [apngFinish,version] apngFinish(version,11);
    [kind] kind = kind%4;
    [kind] if (kind%2) { [kppFixtureDeflate,body] body = kppFixtureDeflate(body); }
    [body] if (!body) { [] return 0; }
    [kind] var prefix = kind==0 ? 7 : kind==1 ? 8 : 11;
    [prefix,msg,body] var size = prefix+msg(body,"length");
    [apngChunk,result,kind,size] var field = apngChunk(result,kind==0 ? "tEXt" : kind==1 ? "zTXt" : "iTXt",size);
    [field] if (!field) { [] return 0; }
    [copyMem,field,utf] copyMem(field+8,utf("preset"),6);
    [kind] if (kind==3) { [store32,field] store32(field,15,1); }
    [msg,copyMem,field,prefix,body] copyMem(field+8+prefix,msg(body,"bytes"),msg(body,"length"));
    [apngFinish,field,size] apngFinish(field,size);
    [msg2,result,msg,png] msg2(result,"appendBytes:length:",msg(png,"bytes")+33,msg(png,"length")-33);
    [result] return result;
}
unverified proc kppFixturePreview(xml,kind,png) uses [kppFixturePNG,msg1,ns,kppValidPNG] {
    [kppValidPNG,png] if (!kppValidPNG(png)) { [] return 0; }
    [kppFixturePNG,msg1,ns,xml,kind,png] return kppFixturePNG(msg1(ns(xml),"dataUsingEncoding:",4),kind,png);
}

unverified proc kppFixture(xml,kind) uses [kppFixturePreview,oraRender] {
    [kppFixturePreview,xml,kind,oraRender] return kppFixturePreview(xml,kind,oraRender(0,200,200));
}

unverified proc kppFixtureZip(data,name,extra) uses [msg,classOf,msg1,ns,zipEntry,zipFinish] {
    [msg,classOf] var archive = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns] var mime = msg1(ns("application/x-krita-resourcebundle"),"dataUsingEncoding:",4);
    [msg1,ns] var manifest = msg1(ns("<manifest:manifest xmlns:manifest='urn:oasis:names:tc:opendocument:xmlns:manifest:1.0' manifest:version='1.2'><manifest:file-entry manifest:full-path='/' manifest:media-type='application/x-krita-resourcebundle'/><manifest:file-entry manifest:full-path='paintoppresets/test.kpp' manifest:media-type='paintoppresets'/></manifest:manifest>"),"dataUsingEncoding:",4);
    [zipEntry,archive,dir,mime,manifest,name,data] if (!zipEntry(archive,dir,"mimetype",mime) ||
        !zipEntry(archive,dir,"META-INF/manifest.xml",manifest) || !zipEntry(archive,dir,name,data)) { [] return 0; }
    [extra] if (extra) {
        [zipEntry,archive,dir,data,extra] if (!zipEntry(archive,dir,extra==1 ? "paintoppresets/TEST.kpp" : "paintoppresets/test.kpp",data)) { [] return 0; }
    }
    [zipFinish,archive,dir,extra] return zipFinish(archive,dir,3+(extra!=0)) ? archive : 0;
}

unverified proc kppFixtureBundle(data) uses [kppFixtureZip] {
    [kppFixtureZip,data] return kppFixtureZip(data,"paintoppresets/test.kpp",0);
}

// A streaming ZIP writer can put CRC and lengths after the payload.
// Construct that variant with both the signed and unsigned descriptors.
unverified proc checkKppDescriptor(archive,signedFlag) uses [msg,msg2,classOf,load32,store32,msg1,kppBundle] {
    [msg,archive] var src = msg(archive,"bytes");
    [msg,archive] var n = msg(archive,"length");
    [load32,src] var insert = 38+load32(src,18);
    [signedFlag] var delta = signedFlag ? 16 : 12;
    [msg2,classOf,src,insert] var zip = msg2(classOf("NSMutableData"),"dataWithBytes:length:",src,insert);
    [msg1,zip,delta] msg1(zip,"increaseLengthBy:",delta);
    [msg2,zip,src,insert,n] msg2(zip,"appendBytes:length:",src+insert,n-insert);
    [msg,zip] var p = msg(zip,"mutableBytes");
    [load32,src,n,delta] var central = load32(src,n-6)+delta;
    [store32,p,central] store32(p,central+8,8);
    [store32,p] store32(p,6,8);
    [signedFlag] if (signedFlag) { [store32,p,insert] store32(p,insert,134695760); }
    [] var i = 0;
    [central] var at = central;
    [i] while (i<3) {
        [store32,p,insert,delta,i,load32,src] store32(p,insert+delta-12+i*4,load32(src,14+i*4));
        [store32,p,i] store32(p,14+i*4,0);
        [i] if (i) { [store32,p,at,load32,delta] store32(p,at+42,load32(p,at+42)+delta); }
        [at,load32,p] at = at+46+load32(p,at+28)%65536;
        [i] i = i+1;
    }
    [store32,p,n,delta,central] store32(p,n+delta-6,central);
    [kppBundle,zip] if (!kppBundle(zip)) { [] return 0; }
    [store32,p,insert,delta] store32(p,insert+delta-4,0);
    [kppBundle,zip] return !kppBundle(zip);
}

unverified proc checkKppZip(data) uses [checkKppDescriptor,kppFixtureZip,kppFixtureBundle,kppBundle,msg,msg1,ns,load32,store32] {
    [kppFixtureBundle,data] var archive = kppFixtureBundle(data);
    [kppBundle,archive] var files = kppBundle(archive);
    [msg,files,msg1,ns,data] if (msg(files,"count")!=3 ||
        !msg1(msg1(files,"objectForKey:",ns("paintoppresets/test.kpp")),"isEqualToData:",data)) { [] return 3711; }
    [] var i = 0;
    [i] while (i<8) {
        [i] var path = i==0 ? "paintoppresets/../a.kpp" : i==1 ? "/a.kpp" :
            i==2 ? "C:/a.kpp" : i==3 ? "a//b.kpp" : i==4 ? "a\\b.kpp" : i==5 ? "a/./b.kpp" : "paintoppresets/test.kpp";
        [kppFixtureZip,data,path,i] var invalid = kppFixtureZip(data,path,i<6 ? 0 : i-5);
        [invalid,kppBundle] if (!invalid || kppBundle(invalid)) { [] return 3712; }
        [i] i = i+1;
    }
    [checkKppDescriptor,archive] if (!checkKppDescriptor(archive,0) || !checkKppDescriptor(archive,1)) { [] return 3723; }
    [kppBundle,kppFixtureZip,data] var unicode = kppBundle(kppFixtureZip(data,"paintoppresets/畫筆.kpp",0));
    [msg1,unicode,ns,data] if (!msg1(msg1(unicode,"objectForKey:",ns("paintoppresets/畫筆.kpp")),"isEqualToData:",data)) { [] return 3724; }
    // Corrupt the MIME body, then forge the CRC in both headers. Neither
    // a structurally valid directory nor matching headers are sufficient.
    [msg,archive] var p = msg(archive,"mutableBytes");
    [load32,p,msg,archive] var central = load32(p,msg(archive,"length")-6);
    [load32,p] var saved = load32(p,38);
    [store32,p] store32(p,38,0);
    [kppBundle,archive] if (kppBundle(archive)) { [] return 3713; }
    [store32,p,saved] store32(p,38,saved);
    [store32,p] store32(p,14,1);
    [store32,p,central] store32(p,central+16,1);
    [kppBundle,archive] if (kppBundle(archive)) { [] return 3714; }
    [kppFixtureBundle,data] archive = kppFixtureBundle(data);
    [msg,archive] p = msg(archive,"mutableBytes");
    [store32,p,central] store32(p,central+42,4294967295);
    [kppBundle,archive] if (kppBundle(archive)) { [] return 3715; }
    [store32,p,central] store32(p,central+42,0);
    [store32,p,central] store32(p,central+24,33554433);
    [kppBundle,archive] if (kppBundle(archive)) { [] return 3716; }
    [] return 0;
}

unverified proc checkKppPreview(xml,plain) uses [kppFixturePreview,kppXML,oraIs,kppSafePNG,msg,msg2,classOf,load32,exportSwap,store32,apngFinish] {
    [kppFixturePreview,xml,plain] var png = kppFixturePreview(xml,6,plain);
    [oraIs,kppXML,png,xml] if (!oraIs(kppXML(png),xml)) { [] return 3725; }
    [kppSafePNG,png] var clean = kppSafePNG(png);
    [msg,clean] var pixels = msg(clean,"bytes");
    [pixels,exportSwap,load32,kppXML,clean] if (!pixels || exportSwap(load32(pixels,16))!=13 ||
        exportSwap(load32(pixels,20))!=9 || kppXML(clean)) { [] return 3726; }
    [msg,png] var p = msg(png,"mutableBytes");
    [msg,png] var n = msg(png,"length");
    [msg2,classOf,p] var twice = msg2(classOf("NSMutableData"),"dataWithBytes:length:",p,56);
    [msg2,twice,p,n] msg2(twice,"appendBytes:length:",p+33,n-33);
    [kppXML,twice] if (kppXML(twice)) { [] return 3727; }
    // Recompute the PNG CRC after breaking the first zlib header.
    [] var at = 8;
    [at,n,load32,p] while (at+12<n && load32(p,at+4)!=1413563465) {
        [at,exportSwap,load32,p] at = at+12+exportSwap(load32(p,at));
    }
    [at,n] if (at+16>=n) { [] return 3728; }
    [store32,p,at] store32(p,at+8,0);
    [apngFinish,p,at,exportSwap,load32] apngFinish(p+at,exportSwap(load32(p,at)));
    [kppXML,png,kppSafePNG] if (kppXML(png) || kppSafePNG(png)) { [] return 3729; }
    [] return 0;
}

unverified proc checkKppContainer() uses [checkKppPreview,abiCall,symbol,kppFixture,kppXML,kppValidPNG,oraIs,checkKppZip,msg,msg1,classOf,store32,load32,apngFinish,copyMem,utf,exportSwap,kppFixturePNG,oraRender] {
    [] var xml = "<Preset name='測試 Brush' paintopid='paintbrush'><param name='Opacity' type='string'>0.75</param></Preset>";
    [] var i = 0;
    [i] while (i<8) {
        [kppFixture,xml,i] var data = kppFixture(xml,i);
        [data,kppValidPNG,oraIs,kppXML,xml] if (!data || !kppValidPNG(data) || !oraIs(kppXML(data),xml)) { [i] return 3701+i; }
        [i] if (!i) { [checkKppZip,data] var status = checkKppZip(data); [status] if (status) { [status] return status; } }
        [i] i = i+1;
    }
    [oraRender] var plain = oraRender(0,13,9);
    [kppValidPNG,plain,kppXML] if (!kppValidPNG(plain) || kppXML(plain)) { [] return 3717; }
    [checkKppPreview,xml,plain] var preview = checkKppPreview(xml,plain);
    [preview] if (preview) { [preview] return preview; }
    [kppFixture,xml] var png = kppFixture(xml,1);
    [msg,png] var p = msg(png,"mutableBytes");
    [copyMem,p,utf] copyMem(p+49,utf("5.1"),3);
    [apngFinish,p] apngFinish(p+33,11);
    [kppXML,png] if (kppXML(png)) { [] return 3718; }
    [copyMem,p,utf] copyMem(p+49,utf("2.2"),3);
    [apngFinish,p] apngFinish(p+33,11);
    [store32,p] store32(p,72,0);
    [apngFinish,p,exportSwap,load32] apngFinish(p+56,exportSwap(load32(p,56)));
    [kppXML,png] if (kppXML(png)) { [] return 3719; }
    [kppFixture,xml] png = kppFixture(xml,0);
    [msg,png] p = msg(png,"mutableBytes");
    [store32,p] store32(p,52,0);
    [kppXML,png] if (kppXML(png)) { [] return 3720; }
    [apngFinish,p] apngFinish(p+33,11);
    [store32,p,exportSwap] store32(p,16,exportSwap(2049));
    [apngFinish,p] apngFinish(p+8,13);
    [kppXML,png] if (kppXML(png)) { [] return 3721; }
    // The long run is tiny on disk but exceeds the expanded text budget.
    [msg1,classOf] var huge = msg1(classOf("NSMutableData"),"dataWithLength:",2097153);
    [abiCall,symbol,msg,huge] abiCall(symbol("memset"),msg(huge,"mutableBytes"),97,2097153,0,0,0,0);
    [kppFixturePNG,huge,plain] var excess = kppFixturePNG(huge,3,plain);
    [excess,kppXML] if (!excess || kppXML(excess)) { [] return 3722; }
    [] return 0;
}
