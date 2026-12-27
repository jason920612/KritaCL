// Independently inspect what an SVG viewer will draw. The inactive
// incoming and outgoing handles of the open path exist only in metadata.
unverified proc pathSVGGeometry(data) uses [msg,msg1,msg3,classOf,ns,oraAttr,oraIs] {
    [msg3,msg,classOf,data] var xml = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithData:options:error:",data,524288,0);
    [xml] if (!xml) { [] return 0; }
    [msg1,msg,xml,ns] var curves = msg1(msg(xml,"rootElement"),"elementsForName:",ns("path"));
    [msg,curves] var ok = msg(curves,"count")==3;
    [ok] if (ok) {
        [msg1,curves] var strokeNode = msg1(curves,"objectAtIndex:",0);
        [msg1,curves] var fill = msg1(curves,"objectAtIndex:",1);
        [msg1,curves] var outline = msg1(curves,"objectAtIndex:",2);
        [oraIs,oraAttr,strokeNode,fill,outline] ok =
            oraIs(oraAttr(strokeNode,"d",""),"M 2.5 9.5 C 12.5 -0.5 16.5 3.5 22.5 18.5 C 30.5 37.5 51.5 12.5 56.5 17.5") &&
            oraIs(oraAttr(strokeNode,"stroke",""),"rgb(1,2,3)") && oraIs(oraAttr(strokeNode,"stroke-width",""),"4") &&
            oraIs(oraAttr(strokeNode,"stroke-linecap",""),"round") && oraIs(oraAttr(strokeNode,"stroke-linejoin",""),"round") &&
            oraIs(oraAttr(strokeNode,"fill",""),"none") && oraIs(oraAttr(strokeNode,"opacity",""),"0.34") &&
            oraIs(oraAttr(fill,"d",""),"M 2.5 9.5 C 12.5 -0.5 16.5 3.5 22.5 18.5 C 30.5 37.5 51.5 12.5 56.5 17.5 C 70.5 38.5 -8.5 -3.5 2.5 9.5 Z") &&
            oraIs(oraAttr(fill,"fill",""),"rgb(255,0,0)") && oraIs(oraAttr(fill,"stroke","absent"),"absent") &&
            oraIs(oraAttr(outline,"stroke-width",""),"8") && oraIs(oraAttr(outline,"opacity",""),"1.00");
    }
    [msg,xml] msg(xml,"release");
    [ok] return ok;
}

unverified proc pathSVGReject(source,old,replacement) uses [msg1,msg2,ns,svgStage] {
    [msg2,source,ns,old,replacement] var altered = msg2(source,"stringByReplacingOccurrencesOfString:withString:",ns(old),ns(replacement));
    [altered,msg1,source,svgStage] return altered && !msg1(source,"isEqualToString:",altered) &&
        !svgStage(msg1(altered,"dataUsingEncoding:",4));
}

unverified proc pathSVGTamper(data) uses [msg,msg1,msg2,classOf,svgLimit,svgStage,pathSVGReject,vectorState,vectorSelected,vectorDirty,pathWork,svgEncode] {
    [msg2,msg,classOf,data] var source = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [source] if (!source) { [] return 0; }
    [vectorState] var version = vectorState[2];
    [vectorState] var undo = vectorState[6];
    [pathWork] pathWork[0] = 1;
    [pathWork] pathWork[1] = 42;
    [pathWork] pathWork[192] = 234;
    [pathSVGReject,source] var ok =
        pathSVGReject(source,"C 12.5 -0.5","C 13.5 -0.5") &&
        pathSVGReject(source,"2.5 9.5 Z","2.5 9.5") &&
        pathSVGReject(source,"stroke-width='8'","stroke-width='6'") &&
        pathSVGReject(source,"20 -9 -4 70 38","20 -8 -4 70 38") &&
        pathSVGReject(source,"70 38 2 66051","70 38 0 66051") &&
        pathSVGReject(source,"data-nodes='2 9","data-nodes='2") &&
        pathSVGReject(source,"-9 -4 12","-16385 -4 12") &&
        pathSVGReject(source,"70 38'","70 16384'") &&
        pathSVGReject(source,"data-nodes='2","data-nodes='02") &&
        pathSVGReject(source,"</svg>","<script/></svg>");
    [msg,source] msg(source,"release");
    [ok,svgStage,msg1,classOf,svgLimit,msg2,msg,data] if (!ok ||
        svgStage(msg1(classOf("NSMutableData"),"dataWithLength:",svgLimit()+1)) ||
        svgStage(msg2(classOf("NSData"),"dataWithBytes:length:",msg(data,"bytes"),msg(data,"length")-1))) { [] return 0; }
    [vectorState,version,undo,vectorSelected,vectorDirty,pathWork,msg1,data,svgEncode] return
        vectorState[2]==version && vectorState[6]==undo && vectorSelected()==3 && !vectorDirty() &&
        pathWork[0]==1 && pathWork[1]==42 && pathWork[192]==234 && msg1(data,"isEqualToData:",svgEncode(4,0));
}

unverified proc pathSVGRoundTrip(dir,url,ora) uses [vectorReset,createCanvas,vectorAdd,pathWork,pathPoint,pathCommit,enterVectorEdit,saveSVG,readLocalFile,pathSVGGeometry,pathSVGTamper,loadSVG,pathGet,pathCount,vectorGet,vectorCount,vectorUndo,vectorRedo,msg1,svgEncode,saveORA,loadORA,vectorMode,draftWrite,draftRelease,firstDraft,restoreDraft,projectDirty,draftEnd,pathRead] {
    [vectorReset] vectorReset();
    [createCanvas,vectorAdd] if (createCanvas(63,41,1)!=1 || !vectorAdd(8,9,2,33,18,0,255,100)) { [] return 2601; }
    [pathWork] pathWork[0] = 3;
    [pathWork,pathPoint] pathWork[1] = pathPoint(2,9);
    [pathWork,pathPoint] pathWork[2] = pathPoint(-9,-4);
    [pathWork,pathPoint] pathWork[3] = pathPoint(12,-1);
    [pathWork,pathPoint] pathWork[4] = pathPoint(22,18);
    [pathWork,pathPoint] pathWork[5] = pathPoint(16,3);
    [pathWork,pathPoint] pathWork[6] = pathPoint(30,37);
    [pathWork,pathPoint] pathWork[7] = pathPoint(56,17);
    [pathWork,pathPoint] pathWork[8] = pathPoint(51,12);
    [pathWork,pathPoint] pathWork[9] = pathPoint(70,38);
    [pathCommit] if (!pathCommit(-1,20,2,66051,34) || !pathCommit(-1,21,0,16711680,91) ||
        !pathCommit(-1,21,4,16777215,100)) { [] return 2602; }
    [enterVectorEdit] enterVectorEdit();
    [saveSVG,url] if (!saveSVG(url)) { [] return 2603; }
    [readLocalFile,url] var referenceData = readLocalFile(url);
    [referenceData,pathSVGGeometry] if (!referenceData || !pathSVGGeometry(referenceData)) { [] return 2604; }
    [pathSVGTamper,referenceData,vectorUndo,vectorCount,vectorRedo] if (!pathSVGTamper(referenceData) ||
        !vectorUndo() || vectorCount()!=3 || !vectorRedo()) { [] return 2605; }
    [vectorReset] vectorReset();
    [loadSVG,url,pathGet,pathPoint,pathCount,vectorGet,msg1,referenceData,svgEncode] if (!loadSVG(url) || pathCount(0) ||
        pathCount(1)!=3 || vectorGet(2,5) || pathGet(1,0,1)!=pathPoint(-9,-4) || pathGet(1,2,2)!=pathPoint(70,38) ||
        !msg1(referenceData,"isEqualToData:",svgEncode(4,0))) { [] return 2606; }
    [enterVectorEdit] enterVectorEdit();
    [saveORA,ora,createCanvas] if (!saveORA(ora) || createCanvas(10,7,0)!=1) { [] return 2607; }
    [vectorReset] vectorReset();
    [loadORA,ora,vectorMode,msg1,referenceData,svgEncode] if (!loadORA(ora) || !vectorMode() ||
        !msg1(referenceData,"isEqualToData:",svgEncode(4,0))) { [] return 2608; }
    [draftWrite,dir] if (!draftWrite(dir)) { [] return 2609; }
    [draftRelease] draftRelease();
    [firstDraft,dir] var draft = firstDraft(dir);
    [vectorReset] vectorReset();
    [draft,restoreDraft,projectDirty,vectorMode,msg1,referenceData,svgEncode] if (!draft || !restoreDraft(draft) ||
        !projectDirty() || !vectorMode() || !msg1(referenceData,"isEqualToData:",svgEncode(4,0))) { [] return 2610; }
    [draftEnd] draftEnd();
    [pathRead] if (!pathRead(3)) { [] return 2611; }
    [pathWork,pathPoint] pathWork[8] = pathPoint(45,17);
    [pathCommit,pathGet,pathPoint,vectorUndo,vectorRedo] if (!pathCommit(3,21,4,16777215,100) ||
        pathGet(3,2,1)!=pathPoint(45,17) || !vectorUndo() || pathGet(3,2,1)!=pathPoint(51,12) ||
        !vectorRedo() || pathGet(3,2,1)!=pathPoint(45,17)) { [] return 2612; }
    [] return 0;
}

// Use negative five-digit positions to exercise the longest SVG fields.
// Distinct encodings together exceed the Codelang runtime's 4 MiB string
// pool. Repeated saves must not permanently intern the generated artwork.
unverified proc pathSVGLarge(url,ora) uses [vectorReset,leaveVectorMode,createCanvas,pathWork,pathPoint,pathCommit,vectorStyle,svgEncode,msg,msg1,msg2,classOf,svgLimit,openVectorDocument,vectorCount,pathCount,pathGet,docWidth,docHeight,saveORA,loadORA,vectorMode] {
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [createCanvas] if (createCanvas(13,17,1)!=1) { [] return 2613; }
    [pathWork] pathWork[0] = 64;
    [] var i = 1;
    [i] while (i<=192) {
        [pathWork,i,pathPoint] pathWork[i] = pathPoint(-16385+i,-16384+(i%11));
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<128) {
        [pathCommit,i] if (!pathCommit(-1,21,4096,16777215-i,91)) { [] return 2614; }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<7) {
        [vectorStyle,i] if (!vectorStyle(4096,16777215-i,92)) { [] return 2615; }
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [svgEncode] var data = svgEncode(128,0);
        [data,msg,svgLimit,msg2,url] var ok = data && msg(data,"length")>750000 &&
            msg(data,"length")<=svgLimit() && msg2(data,"writeToURL:atomically:",url,1);
        [msg,pool] msg(pool,"drain");
        [ok] if (!ok) { [] return 2616; }
        [i] i = i+1;
    }
    [svgEncode] var referenceData = svgEncode(128,0);
    [vectorReset] vectorReset();
    [createCanvas,openVectorDocument,url,vectorCount,docWidth,docHeight,pathCount,pathGet,pathPoint,msg1,referenceData,svgEncode] if (
        createCanvas(4,8,0)!=1 || !openVectorDocument(url) || docWidth()!=13 || docHeight()!=17 || vectorCount()!=128 ||
        pathCount(127)!=64 || pathGet(127,63,2)!=pathPoint(-16193,-16384+192%11) ||
        !msg1(referenceData,"isEqualToData:",svgEncode(128,0))) { [] return 2617; }
    [saveORA,ora] if (!saveORA(ora)) { [] return 2618; }
    [vectorReset] vectorReset();
    [loadORA,ora,vectorMode,vectorCount,msg1,referenceData,svgEncode] return loadORA(ora) && !vectorMode() &&
        vectorCount()==128 && msg1(referenceData,"isEqualToData:",svgEncode(128,0)) ? 0 : 2619;
}

unverified proc pathSVGTest() uses [msg,msg1,msg2,msg4,classOf,ns,pathSVGRoundTrip,pathSVGLarge,draftEnd,vectorReset,leaveVectorMode] {
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg,classOf] var uuid = msg(msg(classOf("NSUUID"),"UUID"),"UUIDString");
    [msg1,msg,manager,uuid] var dir = msg1(msg(manager,"temporaryDirectory"),"URLByAppendingPathComponent:",uuid);
    [msg4,manager,dir] if (!msg4(manager,"createDirectoryAtURL:withIntermediateDirectories:attributes:error:",dir,0,0,0)) { [] return 2620; }
    [msg1,dir,ns] var url = msg1(dir,"URLByAppendingPathComponent:",ns("curves.svg"));
    [msg1,dir,ns] var ora = msg1(dir,"URLByAppendingPathComponent:",ns("curves.ora"));
    [pathSVGRoundTrip,dir,url,ora] var result = pathSVGRoundTrip(dir,url,ora);
    [result] if (!result) { [pathSVGLarge,url,ora] result = pathSVGLarge(url,ora); }
    [draftEnd] draftEnd();
    [msg2,manager,dir] msg2(manager,"removeItemAtURL:error:",dir,0);
    [leaveVectorMode] leaveVectorMode();
    [vectorReset] vectorReset();
    [result] return result;
}
