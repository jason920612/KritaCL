// Self-contained external KRA fixture. No installed application, template
// files, third-party code or bundled paint data are required.
unverified proc assertNativeInstall(active,pixels,metadata) uses [load32,docWidth,docHeight] {
    [docWidth,docHeight] if (docWidth()!=6 || docHeight()!=4) { [] return 0; }
    [active,load32,metadata] if (active || load32(metadata,0)!=1 || load32(metadata,4)!=50 ||
        load32(metadata,8)!=2 || load32(metadata,12)!=1) { [] return 0; }
    // Device x=-64, y=0 translated by (+65,-1), clipped to 6x4.
    // Its leftmost column is default grey. The other five contain
    // straight BGRA (10,20,220,128) converted to premultiplied bytes.
    [] var i = 0;
    [i] while (i<24) {
        [i] var expected = i%6==0 ? 4287137928 : 2154695173;
        [load32,pixels,i,expected] if (load32(pixels,i*4)!=expected) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// Generate each of four 4096-byte planar channels from a single literal,
// fifteen 264-byte runs and one 135-byte run at a distance of one.
unverified proc syntheticTile(variant) uses [msg1,classOf,msg,store32] {
    [msg1,classOf] var payload = msg1(classOf("NSMutableData"),"dataWithLength:",204);
    [msg,payload] var p = msg(payload,"mutableBytes");
    [store32,p] store32(p,0,1);
    [] var ch = 0;
    [ch] while (ch<4) {
        [ch] var value = ch==0 ? 10 : ch==1 ? 20 : ch==2 ? 220 : 128;
        [ch] var start = 1+50*ch;
        [store32,p,start,value] store32(p,start,value*256);
        [] var j = 0;
        [j] while (j<16) {
            [store32,p,start,j] store32(p,start+2+j*3,224+(j==15 ? 126 : 255)*256);
            [j] j = j+1;
        }
        [ch] ch = ch+1;
    }
    // Invalid first reference, overrun, short output, truncated payload.
    [variant] if (variant==2) { [store32,p] store32(p,1,32); }
    [variant] if (variant==3) { [store32,p] store32(p,198,224+127*256); }
    [variant] if (variant==4) { [store32,p] store32(p,198,224+125*256); }
    [msg1,payload,variant] msg1(payload,"setLength:",variant==5 ? 200 : 201);
    [payload] return payload;
}

unverified proc syntheticXML(variant) uses [capture,put,msg1,ns,finish] {
    [capture] capture();
    [put] put("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE DOC PUBLIC '-//KDE//DTD krita 2.0//EN' 'http://www.calligra.org/DTD/krita-2.0.dtd'>\n");
    [variant] if (variant==9) { [put] put("<!DOCTYPE DOC [<!ENTITY extra 'value'>]>\n"); }
    [put] put("<DOC xmlns='http://www.calligra.org/DTD/krita' editor='Krita' syntaxVersion='2.0' kritaVersion='5.2.0'>\n");
    [put,variant] put(variant==8 ? "<IMAGE width='7681' height='4'" :
        variant==10 ? "<IMAGE width='7680' height='4321'" : "<IMAGE width='6' height='4'");
    [variant] if (variant==11) { [put] put(" x-res='300' y-res='0'"); }
    [variant] if (variant==12) { [put] put(" x-res='1000000.001' y-res='300'"); }
    [put] put(" profile='sRGB IEC61966-2.1' mime='application/x-kra' colorspacename='RGBA' name='Example'>\n<layers>\n");
    [put] put("<layer opacity='128' x='65' y='-1' channellockflags='1110' colorspacename='RGBA' visible='1' ");
    [put,variant] put(variant==7 ? "nodetype='grouplayer'" : "nodetype='paintlayer'");
    [put] put(" name='紫 &amp; &lt;月&gt; &apos;葉&apos; &quot;青&quot;' compositeop='screen' locked='0' selected='true' filename='layer3' channelflags=''/>\n</layers>\n");
    [put] put("<ProjectionBackgroundColor ColorData='AAAAAA=='/>\n<resources/>\n</IMAGE>\n</DOC>\n");
    [msg1,ns,finish] return msg1(ns(finish()),"dataUsingEncoding:",4);
}

unverified proc syntheticKRA(url,icc,variant) uses [msg,classOf,msg1,ns,store32,syntheticTile,syntheticXML,zipEntry,zipFinish,msg2] {
    [msg,classOf] var data = msg(classOf("NSMutableData"),"data");
    [msg,classOf] var dir = msg(classOf("NSMutableData"),"data");
    [msg1,ns,variant] var mime = msg1(ns(variant==1 ? "application/x-invalid" : "application/x-krita"),"dataUsingEncoding:",4);
    [msg1,classOf] var fallback = msg1(classOf("NSMutableData"),"dataWithLength:",4);
    [store32,msg,fallback] store32(msg(fallback,"mutableBytes"),0,4287137928);
    [msg1,ns] var header = msg1(ns("VERSION 2\nTILEWIDTH 64\nTILEHEIGHT 64\nPIXELSIZE 4\nDATA "),"dataUsingEncoding:",4);
    [msg1,classOf,header] var device = msg1(classOf("NSMutableData"),"dataWithData:",header);
    [msg1,device,ns,variant] msg1(device,"appendData:",msg1(ns(variant==6 ? "2\n" : "1\n"),"dataUsingEncoding:",4));
    [] var i = 0;
    [i,variant] while (i<(variant==6 ? 2 : 1)) {
        [msg1,device,ns] msg1(device,"appendData:",msg1(ns("-64,0,LZF,201\n"),"dataUsingEncoding:",4));
        [msg1,device,syntheticTile,variant] msg1(device,"appendData:",syntheticTile(variant));
        [i] i = i+1;
    }
    [zipEntry,data,dir,mime,syntheticXML,variant,icc,device,fallback,zipFinish,msg2,url] return
        zipEntry(data,dir,"mimetype",mime) && zipEntry(data,dir,"maindoc.xml",syntheticXML(variant)) &&
        zipEntry(data,dir,"Example/annotations/icc",icc) && zipEntry(data,dir,"Example/layers/layer3",device) &&
        zipEntry(data,dir,"Example/layers/layer3.defaultpixel",fallback) && zipEntry(data,dir,"Example/layers/layer3.icc",icc) &&
        zipFinish(data,dir,6) && msg2(data,"writeToURL:atomically:",url,1);
}

unverified proc checkKraOperators() uses [kraNativeXML,syntheticXML,kraNativeLayers,msg1,msg,ns,classOf,kraNativeRecord,load32] {
    [kraNativeLayers,kraNativeXML,syntheticXML] var stack = kraNativeLayers(kraNativeXML(syntheticXML(0)));
    [msg1,stack] var layer = msg1(stack,"childAtIndex:",0);
    [msg1,layer,ns] var attr = msg1(layer,"attributeForName:",ns("compositeop"));
    [msg,msg1,classOf] var record = msg(msg1(classOf("NSMutableData"),"dataWithLength:",16),"mutableBytes");
    [record,attr] if (!record || !attr) { [] return 0; }
    [] var i = 0;
    [i] while (i<15) {
        [i] var op = i==0 ? "normal" : i==1 ? "multiply" : i==2 ? "screen" :
            i==3 ? "overlay" : i==4 ? "darken" : i==5 ? "lighten" :
            i==6 ? "diff" : i==7 ? "exclusion" : i==8 ? "hard_light" :
            i==9 ? "dodge" : i==10 ? "burn" : i==11 ? "soft_light_svg" :
            i==12 ? "soft_light" : i==13 ? "plus" : "add";
        [msg1,attr,ns,op] msg1(attr,"setStringValue:",ns(op));
        [kraNativeRecord,layer,record] var selected = kraNativeRecord(layer,record);
        [i,selected,load32,record] if (i<12 ? selected!=1 || load32(record,8)!=i : selected!= -1) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc testNativeKRA(url) uses [abiCall,symbol,gfx,syntheticKRA,loadKRA,commits,setExtent,docWidth,docHeight,setPaperTransparent,transparentPaper,checkKraOperators,setResolution,docXRes,docYRes] {
    [checkKraOperators] if (!checkKraOperators()) { [] return 52; }
    [abiCall,symbol,gfx] var icc = abiCall(symbol("CGColorSpaceCopyICCData"),gfx[0],0,0,0,0,0,0);
    [icc] if (!icc) { [] return 20; }
    [] var i = 0;
    [] var status = 0;
    [i,status] while (i<13 && !status) {
        [setExtent] setExtent(7,9);
        [setResolution] setResolution(311111,222222);
        [setPaperTransparent] setPaperTransparent(0);
        [syntheticKRA,url,icc,i,loadKRA,commits,transparentPaper] if (!syntheticKRA(url,icc,i) || loadKRA(url)!=(i==0) ||
            transparentPaper()!=(i==0) ||
            commits[0]!=2) { [i] status = 21+i; }
        [i,docWidth,docHeight] if (docWidth()!=(i ? 7 : 6) || docHeight()!=(i ? 9 : 4)) { [i] status = 41+i; }
        [i,docXRes,docYRes] if (docXRes()!=(i ? 311111 : 72000) ||
            docYRes()!=(i ? 222222 : 72000)) { [i] status = 70+i; }
        [i] i = i+1;
    }
    [abiCall,symbol,icc] abiCall(symbol("CFRelease"),icc,0,0,0,0,0,0);
    [status] return status;
}
