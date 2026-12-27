// An ordinary, transparent SVG with one path, rectangle or ellipse per
// object. data-kritacl preserves endpoint order, exact RGB and brush units.
// Only canonical files generated here are accepted for editable read-back.
buffer svgPending[1024];


// Even a 64-node closed cubic with signed five-digit coordinates occupies
// less than 7168 bytes. Allow room for 128 such paths plus the SVG header.
unverified proc svgLimit() uses [] { [] return 1048576; }

// Do not intern a whole drawing in Codelang's process-wide string pool on
// every save or recovery tick. The encoder owns a temporary NSMutableData.
// Each decimal digit uses an overlapping word write with three spare bytes.
buffer svgSink[3]; // pointer, written, limit
unverified proc svgPut(value) uses [len,svgSink,copyMem,utf] {
    [len,value] var bytes = len(value);
    [svgSink,bytes] if (!svgSink[0] || svgSink[1]+bytes>svgSink[2]) { [svgSink] svgSink[1] = svgSink[2]+1; [] return 0; }
    [copyMem,svgSink,utf,value,bytes] copyMem(svgSink[0]+svgSink[1],utf(value),bytes);
    [svgSink,bytes] svgSink[1] = svgSink[1]+bytes;
    [] return 1;
}
unverified proc svgNumber(n) uses [svgSink,svgPut,store32] {
    [n,svgSink] if (!svgSink[0] || n< -16777215 || n>16777215 || svgSink[1]+9>svgSink[2]) { [svgSink] svgSink[1] = svgSink[2]+1; [] return 0; }
    [n] if (n<0) { [svgPut] svgPut("-"); [n] n = -n; }
    [] var divisor = 1;
    [n,divisor] while (n>=divisor*10) { [divisor] divisor = divisor*10; }
    [divisor] while (divisor) {
        [store32,svgSink,n,divisor] store32(svgSink[0],svgSink[1],48+n/divisor%10);
        [svgSink] svgSink[1] = svgSink[1]+1;
        [divisor] divisor = divisor/10;
    }
    [] return 1;
}

// Emit the sign before dividing so the center of pixel -1 stays "-0.5".
unverified proc svgHalf(twice) uses [svgPut,svgNumber] {
    [twice] if (twice<0) {
        [svgPut] svgPut("-");
        [twice] twice = -twice;
    }
    [svgNumber,twice] svgNumber(twice/2);
    [twice] if (twice%2) { [svgPut] svgPut(".5"); }
    [] return 1;
}

unverified proc svgField(k,pending) uses [vectorObjects,svgPending] {
    [pending,svgPending,k,vectorObjects] return pending ? svgPending[k] : vectorObjects[k];
}

unverified proc svgElement(k,pending) uses [svgField,svgPut,svgNumber,svgHalf,svgPath] {
    [svgField,k,pending] var kind = svgField(k,pending);
    [svgField,k,pending] var x0 = svgField(k+1,pending);
    [svgField,k,pending] var y0 = svgField(k+2,pending);
    [svgField,k,pending] var x1 = svgField(k+3,pending);
    [svgField,k,pending] var y1 = svgField(k+4,pending);
    [svgField,k,pending] var radius = svgField(k+5,pending);
    [svgField,k,pending] var rgb = svgField(k+6,pending);
    [svgField,k,pending] var opacity = svgField(k+7,pending);
    [svgPut,kind] svgPut(kind==8 ? "  <rect" : kind==9 ? "  <ellipse" : "  <path");
    [svgPut] svgPut(" data-kritacl='");
    [] var field = 0;
    [field] while (field<8) {
        [field] if (field) { [svgPut] svgPut(" "); }
        [svgNumber,svgField,k,field,pending] svgNumber(svgField(k+field,pending));
        [field] field = field+1;
    }
    [x0,x1] var w = (x0<x1 ? x1-x0 : x0-x1)+1;
    [y0,y1] var h = (y0<y1 ? y1-y0 : y0-y1)+1;
    [kind] if (kind>=20) {
        [svgPath,k,pending,kind] if (!svgPath(k/8,pending,kind)) { [] return 0; }
    } else {
        [kind] if (kind==7) {
            [svgPut] svgPut("' stroke-linecap='round' d='M ");
            [svgHalf,x0] svgHalf(x0*2+1);
            [svgPut] svgPut(" ");
            [svgHalf,y0] svgHalf(y0*2+1);
            [svgPut] svgPut(" L ");
            [svgHalf,x1] svgHalf(x1*2+1);
            [svgPut] svgPut(" ");
            [svgHalf,y1] svgHalf(y1*2+1);
        } else {
            [kind] if (kind==8) {
                [svgPut] svgPut("' x='");
                [svgHalf,x0,x1] svgHalf((x0<x1 ? x0 : x1)*2);
                [svgPut] svgPut("' y='");
                [svgHalf,y0,y1] svgHalf((y0<y1 ? y0 : y1)*2);
                [svgPut] svgPut("' width='");
                [svgNumber,w] svgNumber(w);
                [svgPut] svgPut("' height='");
                [svgNumber,h] svgNumber(h);
            } else {
                [svgPut] svgPut("' cx='");
                [svgHalf,x0,x1] svgHalf(x0+x1+1);
                [svgPut] svgPut("' cy='");
                [svgHalf,y0,y1] svgHalf(y0+y1+1);
                [svgPut] svgPut("' rx='");
                [svgHalf,w] svgHalf(w);
                [svgPut] svgPut("' ry='");
                [svgHalf,h] svgHalf(h);
            }
        }
    }
    [radius] if (radius) {
        [svgPut] svgPut("' fill='none' stroke-width='");
        [svgNumber,radius] svgNumber(radius*2);
        [svgPut] svgPut("' stroke='rgb(");
    } else {
        [svgPut] svgPut("' fill='rgb(");
    }
    [svgNumber,rgb] svgNumber(rgb/65536);
    [svgPut] svgPut(",");
    [svgNumber,rgb] svgNumber(rgb/256%256);
    [svgPut] svgPut(",");
    [svgNumber,rgb] svgNumber(rgb%256);
    [svgPut,opacity] svgPut(opacity==100 ? ")' opacity='1." : ")' opacity='0.");
    [svgNumber,opacity] svgNumber(opacity/10%10);
    [svgNumber,opacity] svgNumber(opacity%10);
    [svgPut] svgPut("'/>\n");
    [] return 1;
}

unverified proc svgEncode(count,pending) uses [svgLimit,msg1,msg,classOf,svgSink,svgPut,svgNumber,docWidth,docHeight,svgElement] {
    [count] if (count<0 || count>128) { [] return 0; }
    [count] var capacity = 256+count*7168;
    [capacity,svgLimit] if (capacity>svgLimit()) { [] return 0; }
    [msg1,classOf,capacity] var data = msg1(classOf("NSMutableData"),"dataWithLength:",capacity+3);
    [svgSink,msg,data] svgSink[0] = msg(data,"mutableBytes");
    [svgSink] if (!svgSink[0]) { [] return 0; }
    [svgSink] svgSink[1] = 0;
    [svgSink,capacity] svgSink[2] = capacity;
    [svgPut] svgPut("<svg xmlns='http://www.w3.org/2000/svg' width='");
    [svgNumber,docWidth] svgNumber(docWidth());
    [svgPut] svgPut("' height='");
    [svgNumber,docHeight] svgNumber(docHeight());
    [svgPut] svgPut("' viewBox='0 0 ");
    [svgNumber,docWidth] svgNumber(docWidth());
    [svgPut] svgPut(" ");
    [svgNumber,docHeight] svgNumber(docHeight());
    [svgPut] svgPut("' data-kritacl='1'>\n");
    [] var k = 0;
    [k,count] while (k<count*8) {
        [svgElement,k,pending] if (!svgElement(k,pending)) { [svgSink] svgSink[0] = 0; [] return 0; }
        [k] k = k+8;
    }
    [svgPut] svgPut("</svg>\n");
    [svgSink] svgSink[0] = 0;
    [svgSink,capacity] if (svgSink[1]>capacity) { [] return 0; }
    [msg1,data,svgSink] msg1(data,"setLength:",svgSink[1]);
    [data] return data;
}

unverified proc saveSVG(url) uses [msg,msg2,svgEncode,vectorCount,vectorSaved] {
    [url,msg] if (!url || !msg(url,"isFileURL")) { [] return 0; }
    [svgEncode,vectorCount] var data = svgEncode(vectorCount(),0);
    [data,msg2,url] if (!data || !msg2(data,"writeToURL:atomically:",url,1)) { [] return 0; }
    [vectorSaved] return vectorSaved();
}

// Treat input as inert text. Extract bounded metadata and control points,
// then regenerate the entire file and compare every byte. No XML parser,
// resources, scripts, entities or additional attributes are interpreted.
unverified proc svgRow(row,k) uses [msg,msg1,ns,svgPending,vectorBounded,svgPathRow] {
    [msg,row] if (msg(row,"length")>7168) { [] return 0; }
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
    [svgPending,k] if (svgPending[k]==20 || svgPending[k]==21) {
        [svgPathRow,parts,k] return svgPathRow(parts,k);
    }
    [svgPending,k,vectorBounded] return (svgPending[k]!=7 || svgPending[k+5]) &&
        vectorBounded(svgPending[k],svgPending[k+1],svgPending[k+2],svgPending[k+3],
        svgPending[k+4],svgPending[k+5],svgPending[k+6],svgPending[k+7]);
}

// Bound line count and per-row length before splitting a file into
// strings. One header, at most 128 objects and one closing tag.
unverified proc svgRowsSafe(data) uses [msg,svgLimit,symbol,abiCall] {
    [msg,data] var remaining = msg(data,"length");
    [remaining,svgLimit] if (remaining<8 || remaining>svgLimit()) { [] return 0; }
    [msg,data] var p = msg(data,"bytes");
    [symbol] var find = symbol("memchr");
    [] var lines = 0;
    [remaining] while (remaining) {
        [abiCall,find,p,remaining] var end = abiCall(find,p,10,remaining,0,0,0,0);
        [end,p,lines] if (!end || end-p>7168 || lines>=130) { [] return 0; }
        [remaining,end,p] remaining = remaining-(end-p)-1;
        [end] p = end+1;
        [lines] lines = lines+1;
    }
    [lines] return lines>=2;
}

// Validate into scratch storage. A return value of zero means failure,
// while a successful empty sheet returns one. This lets an ORA reader
// validate both halves of a project before changing the active canvas.
unverified proc svgStage(data) uses [msg,msg1,msg2,classOf,ns,svgRow,svgEncode,svgRowsSafe] {
    [data,svgRowsSafe] if (!data || !svgRowsSafe(data)) { [] return 0; }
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

unverified proc svgInstall(count) uses [vectorReset,vectorState,vectorObjects,svgPending,svgInstallPath] {
    // Install only after the entire document has passed validation.
    [count] if (count<0 || count>128) { [] return 0; }
    [vectorReset] vectorReset();
    [vectorState,count] vectorState[0] = count;
    [] var i = 0;
    [i,count] while (i<count*8) {
        [i] if (!(i%8)) { [svgInstallPath,i] svgInstallPath(i/8); }
        [vectorObjects,i,svgPending] vectorObjects[i] = svgPending[i];
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc loadSVG(url) uses [readBoundedFile,svgLimit,svgStage,svgInstall] {
    [svgStage,readBoundedFile,url,svgLimit] var staged = svgStage(readBoundedFile(url,svgLimit()));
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
