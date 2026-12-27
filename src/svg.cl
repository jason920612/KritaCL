// An ordinary, transparent SVG with one path, rectangle or ellipse per
// object. data-kritacl preserves endpoint order, exact RGB and brush units.
// Only canonical files generated here are accepted for editable read-back.
buffer svgPending[1024];

// Emit the sign before dividing so the center of pixel -1 stays "-0.5".
unverified proc svgHalf(twice) uses [put,num] {
    [twice] if (twice<0) {
        [put] put("-");
        [twice] twice = -twice;
    }
    [num,twice] num(twice/2);
    [twice] if (twice%2) { [put] put(".5"); }
    [] return 1;
}

unverified proc svgElement(kind,x0,y0,x1,y1,radius,rgb,opacity) uses [put,num,svgHalf] {
    [put,kind] put(kind==7 ? "  <path" : kind==8 ? "  <rect" : "  <ellipse");
    [put] put(" data-kritacl='");
    [num,kind] num(kind);
    [put] put(" ");
    [svgHalf,x0] svgHalf(x0*2);
    [put] put(" ");
    [svgHalf,y0] svgHalf(y0*2);
    [put] put(" ");
    [svgHalf,x1] svgHalf(x1*2);
    [put] put(" ");
    [svgHalf,y1] svgHalf(y1*2);
    [put] put(" ");
    [num,radius] num(radius);
    [put] put(" ");
    [num,rgb] num(rgb);
    [put] put(" ");
    [num,opacity] num(opacity);
    [x0,x1] var w = (x0<x1 ? x1-x0 : x0-x1)+1;
    [y0,y1] var h = (y0<y1 ? y1-y0 : y0-y1)+1;
    [kind] if (kind==7) {
        [put] put("' stroke-linecap='round' d='M ");
        [svgHalf,x0] svgHalf(x0*2+1);
        [put] put(" ");
        [svgHalf,y0] svgHalf(y0*2+1);
        [put] put(" L ");
        [svgHalf,x1] svgHalf(x1*2+1);
        [put] put(" ");
        [svgHalf,y1] svgHalf(y1*2+1);
    } else {
        [kind] if (kind==8) {
            [put] put("' x='");
            [svgHalf,x0,x1] svgHalf((x0<x1 ? x0 : x1)*2);
            [put] put("' y='");
            [svgHalf,y0,y1] svgHalf((y0<y1 ? y0 : y1)*2);
            [put] put("' width='");
            [num,w] num(w);
            [put] put("' height='");
            [num,h] num(h);
        } else {
            [put] put("' cx='");
            [svgHalf,x0,x1] svgHalf(x0+x1+1);
            [put] put("' cy='");
            [svgHalf,y0,y1] svgHalf(y0+y1+1);
            [put] put("' rx='");
            [svgHalf,w] svgHalf(w);
            [put] put("' ry='");
            [svgHalf,h] svgHalf(h);
        }
    }
    [radius] if (radius) {
        [put] put("' fill='none' stroke-width='");
        [num,radius] num(radius*2);
        [put] put("' stroke='rgb(");
    } else {
        [put] put("' fill='rgb(");
    }
    [num,rgb] num(rgb/65536);
    [put] put(",");
    [num,rgb] num(rgb/256%256);
    [put] put(",");
    [num,rgb] num(rgb%256);
    [put,opacity] put(opacity==100 ? ")' opacity='1." : ")' opacity='0.");
    [num,opacity] num(opacity/10%10);
    [num,opacity] num(opacity%10);
    [put] put("'/>\n");
    [] return 1;
}

unverified proc svgEncode(count,pending) uses [capture,put,finish,svgPending,vectorObjects,svgElement,ns,msg1,num,docWidth,docHeight] {
    [capture] capture();
    [put] put("<svg xmlns='http://www.w3.org/2000/svg' width='");
    [num,docWidth] num(docWidth());
    [put] put("' height='");
    [num,docHeight] num(docHeight());
    [put] put("' viewBox='0 0 ");
    [num,docWidth] num(docWidth());
    [put] put(" ");
    [num,docHeight] num(docHeight());
    [put] put("' data-kritacl='1'>\n");
    [] var k = 0;
    [k,count] while (k<count*8) {
        [pending] if (pending) {
            [svgElement,svgPending,k] svgElement(svgPending[k],svgPending[k+1],svgPending[k+2],svgPending[k+3],
                svgPending[k+4],svgPending[k+5],svgPending[k+6],svgPending[k+7]);
        } else {
            [svgElement,vectorObjects,k] svgElement(vectorObjects[k],vectorObjects[k+1],vectorObjects[k+2],vectorObjects[k+3],
                vectorObjects[k+4],vectorObjects[k+5],vectorObjects[k+6],vectorObjects[k+7]);
        }
        [k] k = k+8;
    }
    [put] put("</svg>\n");
    [msg1,ns,finish] return msg1(ns(finish()),"dataUsingEncoding:",4);
}

unverified proc saveSVG(url) uses [msg,msg2,svgEncode,vectorCount,vectorSaved] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [svgEncode,vectorCount] var data = svgEncode(vectorCount(),0);
    [data,msg2,url] if (!data || !msg2(data,"writeToURL:atomically:",url,1)) { [] return 0; }
    [vectorSaved] return vectorSaved();
}

// Treat input as inert text. Extract eight bounded decimal values per row,
// then regenerate the entire file and compare every byte. No XML parser,
// resources, scripts, entities or additional attributes are interpreted.
unverified proc svgRow(row,k) uses [msg,msg1,ns,svgPending,vectorBounded] {
    [msg,row] if (msg(row,"length")>320) { [] return 0; }
    [msg1,row,ns] var parts = msg1(row,"componentsSeparatedByString:",ns("'"));
    [msg,parts] if (msg(parts,"count")<3) { [] return 0; }
    [msg1,parts,ns] var fields = msg1(msg1(parts,"objectAtIndex:",1),"componentsSeparatedByString:",ns(" "));
    [msg,fields] if (msg(fields,"count")!=8) { [] return 0; }
    [] var j = 0;
    [j] while (j<8) {
        [msg1,fields,j] var field = msg1(fields,"objectAtIndex:",j);
        [msg,field] if (!msg(field,"length") || msg(field,"length")>8) { [] return 0; }
        [svgPending,k,j,msg,field] svgPending[k+j] = msg(field,"integerValue");
        [j] j = j+1;
    }
    [svgPending,k,vectorBounded] return (svgPending[k]!=7 || svgPending[k+5]) &&
        vectorBounded(svgPending[k],svgPending[k+1],svgPending[k+2],svgPending[k+3],
        svgPending[k+4],svgPending[k+5],svgPending[k+6],svgPending[k+7]);
}

// Validate into scratch storage. A return value of zero means failure,
// while a successful empty sheet returns one. This lets an ORA reader
// validate both halves of a project before changing the active canvas.
unverified proc svgStage(data) uses [msg,msg1,msg2,classOf,ns,svgRow,svgEncode] {
    [data,msg] if (!data || msg(data,"length")>49152) { [] return 0; }
    [msg2,msg,classOf,data] var text = msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4);
    [text] if (!text) { [] return 0; }
    [msg1,text,ns] var rows = msg1(text,"componentsSeparatedByString:",ns("\n"));
    [msg,text] msg(text,"release");
    [msg,rows] var count = msg(rows,"count")-3;
    [count] if (count<0 || count>128) { [] return 0; }
    [] var i = 0;
    [i,count] while (i<count) {
        [svgRow,msg1,rows,i] if (!svgRow(msg1(rows,"objectAtIndex:",i+1),i*8)) { [] return 0; }
        [i] i = i+1;
    }
    [msg1,data,svgEncode,count] if (!msg1(data,"isEqualToData:",svgEncode(count,1))) { [] return 0; }
    [count] return count+1;
}

unverified proc svgInstall(count) uses [vectorReset,vectorState,vectorObjects,svgPending] {
    // Install only after the entire document has passed validation.
    [vectorReset] vectorReset();
    [vectorState,count] vectorState[0] = count;
    [] var i = 0;
    [i,count] while (i<count*8) {
        [vectorObjects,i,svgPending] vectorObjects[i] = svgPending[i];
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc loadSVG(url) uses [readLocalFile,svgStage,svgInstall] {
    [svgStage,readLocalFile,url] var staged = svgStage(readLocalFile(url));
    [staged,svgInstall] return staged ? svgInstall(staged-1) : 0;
}

unverified proc svgPanel(opening) uses [classOf,msg,msg1,ns,loadSVG,saveSVG,tr] {
    [classOf,msg,opening] var panel = opening ? msg(classOf("NSOpenPanel"),"openPanel") : msg(classOf("NSSavePanel"),"savePanel");
    [panel] if (!panel) { [] return -1; }
    [opening] if (opening) {
        [msg1,panel] msg1(panel,"setCanChooseDirectories:",0);
        [msg1,panel] msg1(panel,"setAllowsMultipleSelection:",0);
        [msg1,panel,ns,tr] msg1(panel,"setMessage:",ns(tr("開啟由 KritaCL 儲存的 SVG 向量圖形。","Open an SVG file saved by KritaCL.")));
    } else {
        [msg1,panel,ns,tr] msg1(panel,"setNameFieldStringValue:",ns(tr("向量圖形.svg","Vector Artwork.svg")));
        [msg1,panel,ns,tr] msg1(panel,"setPrompt:",ns(tr("儲存向量圖形","Save Vector Artwork")));
        [msg1,panel] msg1(panel,"setCanCreateDirectories:",1);
        [msg1,panel] msg1(panel,"setAllowsOtherFileTypes:",0);
    }
    [msg1,classOf,ns] var type = msg1(classOf("UTType"),"typeWithFilenameExtension:",ns("svg"));
    [type] if (type) {
        [msg1,panel,classOf,type] msg1(panel,"setAllowedContentTypes:",msg1(classOf("NSArray"),"arrayWithObject:",type));
    } else {
        [msg1,panel,classOf,ns] msg1(panel,"setAllowedFileTypes:",msg1(classOf("NSArray"),"arrayWithObject:",ns("svg")));
    }
    [msg,panel] var response = msg(panel,"runModal");
    [response] if (response!=1) { [response] return response==0 ? 0 : -1; }
    [msg,panel] var url = msg(panel,"URL");
    [opening,loadSVG,saveSVG,url] var ok = opening ? loadSVG(url) : saveSVG(url);
    [ok] return ok ? 1 : -1;
}
unverified proc saveSVGPanel() uses [svgPanel] { [svgPanel] return svgPanel(0); }
unverified proc loadSVGPanel() uses [svgPanel] { [svgPanel] return svgPanel(1); }
