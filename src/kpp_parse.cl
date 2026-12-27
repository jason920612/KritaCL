// Krita preset chunks (versions 2.2 and 5.0) contain XML, with a second XML vocabulary
// embedded as text in the tip and sensor parameters. Never resolve a
// path, load a DTD, or interpret arbitrary sensor or engine names.
unverified proc kpRoot(text,tag,limit) uses [msg,msg1,msg2,msg3,ns,classOf,oraIs] {
    [text,msg,limit] if (!text || msg(text,"length")>limit) { [] return 0; }
    [msg1,text,msg,classOf] text = msg1(text,"stringByTrimmingCharactersInSet:",msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet"));
    // A literal empty params doctype occurs in Krita sensor CDATA. Strip
    // only this spelling. Reject other declarations, including in CDATA.
    [msg2,text,ns] text = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns("<!DOCTYPE params>"),ns(""));
    [msg2,text,ns] var checked = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns("<![CDATA["),ns(""));
    [msg1,checked,ns] if (msg1(checked,"containsString:",ns("<!")) ||
        msg1(checked,"containsString:",ns("<?"))) { [] return 0; }
    // Some legacy producers nested a second CDATA section inside the
    // sensor's outer CDATA. Repair only the exact curve wrapper.
    [msg2,text,ns] text = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns("<curve><![CDATA["),ns("<curve>"));
    [msg2,text,ns] text = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns("]]></curve>"),ns("</curve>"));
    [msg3,msg,classOf,text] var doc = msg3(msg(classOf("NSXMLDocument"),"alloc"),"initWithXMLString:options:error:",text,524288,0);
    [doc] if (!doc) { [] return 0; }
    [msg,doc] msg(doc,"autorelease");
    [msg,doc] var root = msg(doc,"rootElement");
    [oraIs,msg,root,tag] return oraIs(msg(root,"name"),tag) ? root : 0;
}

// Strict unsigned decimal conversion with one rounding step. NSString's
// integerValue would also accept e.g. "20px" or silently convert NaN.
unverified proc kpScalar(text,unit,fallback) uses [msg,msg1] {
    [text] if (!text) { [fallback] return fallback; }
    [msg,text] var n = msg(text,"length");
    [n] if (n<1 || n>32) { [] return -1; }
    [] var i = 0;
    [] var value = 0;
    [] var fraction = 0;
    [i,n] while (i<n) {
        [msg1,text,i] var c = msg1(text,"characterAtIndex:",i);
        [c,fraction,i,n] if (c==46 && !fraction && i+1<n) { [] fraction = 1; }
        else {
            [c] if (c<48 || c>57) { [] return -1; }
            [fraction] if (!fraction) {
                [value,c] value = value*10+c-48;
                [value] if (value>1000000) { [] return -1; }
            } else {
                [fraction] if (fraction<1000000) {
                    [fraction] fraction = fraction*10;
                    [value,c] value = value*10+c-48;
                }
            }
        }
        [i] i = i+1;
    }
    [fraction,value,unit] return fraction ? (value*unit+fraction/2)/fraction : value*unit;
}
unverified proc kpFlag(text,fallback) uses [oraIs] {
    [text] if (!text) { [fallback] return fallback; }
    [oraIs,text] return oraIs(text,"true") || oraIs(text,"1") ? 1 : oraIs(text,"false") || oraIs(text,"0") ? 0 : -1;
}

unverified proc kpParams(root,record) uses [msg,msg1,msg2,ns,classOf,oraAttr,oraIs,kpFlag,kpNum] {
    [msg,root] var n = msg(root,"childCount");
    [n] if (!n || n>1024) { [] return 0; }
    [msg,classOf] var params = msg(classOf("NSMutableDictionary"),"dictionary");
    [] var resources = 0;
    [] var i = 0;
    [i,n] while (i<n) {
        [msg1,root,i] var node = msg1(root,"childAtIndex:",i);
        [oraIs,msg,node] if (oraIs(msg(node,"name"),"resources")) {
            [resources,msg,node] if (resources || msg(node,"childCount")>128) { [] return 0; }
            [node] resources = node;
        } else {
            [oraAttr,node] var key = oraAttr(node,"name","");
            [msg,node,oraIs,key,msg1,params] if (!oraIs(msg(node,"name"),"param") || !msg(key,"length") ||
                msg(key,"length")>192 || msg1(params,"objectForKey:",key) ||
                msg(node,"childCount")>1 || (msg(node,"childCount") && msg(msg1(node,"childAtIndex:",0),"kind")!=7)) { [] return 0; }
            [msg,node] var value = msg(node,"stringValue");
            [value] if (!value) { [] return 0; }
            [msg2,params,value,key] msg2(params,"setObject:forKey:",value,key);
            [msg1,key,ns,oraIs,kpFlag,value] if (msg1(key,"hasPrefix:",ns("Pressure")) &&
                !msg1(key,"hasPrefix:",ns("PressureTexture/")) && !oraIs(key,"PressureSize") &&
                !oraIs(key,"PressureOpacity") && !oraIs(key,"PressureFlow") && kpFlag(value,0)==1) {
                [kpNum,record] kpNum(record,"approx",1);
            }
        }
        [i] i = i+1;
    }
    // A non-string dictionary key avoids aliasing a user-supplied param.
    [resources] if (resources) { [msg2,params,resources,classOf,msg] msg2(params,"setObject:forKey:",resources,msg(classOf("NSNull"),"null")); }
    [params] return params;
}

// Natural cubic spline. Each knot stores x,y in millionths, then two
// signed 64-bit words. Solve the tridiagonal system for first derivatives
// with one forward pass and one backward pass. The end equations impose
// zero second derivatives. Slopes use 100000 units per unit of dy/dx,
// keeping intermediate products in range even for adjacent x values.
unverified proc kpTangents(rows,count) uses [load32,store64,load64] {
    [] var i = 0;
    [] var lastWidth = 0;
    [] var lastSlope = 0;
    [] var lastUpper = 0;
    [] var lastRight = 0;
    [i,count] while (i<count) {
        [rows,i] var row = rows+i*24;
        [] var width = 0;
        [] var slope = 0;
        [i,count] if (i+1<count) {
            [load32,row] width = load32(row,24)-load32(row,0);
            [load32,row,width] slope = (load32(row,28)-load32(row,4))*100000/width;
        }
        // Weight each secant by the opposite interval. At the first
        // and last knot the only neighboring secant has full weight.
        [i,count,width,lastWidth] var left = !i ? 0 : i+1==count ? 1000000 : width*1000000/(width+lastWidth);
        [left] var right = 1000000-left;
        [left,lastUpper] var pivot = 2000000-left*lastUpper/1000000;
        [right,pivot] lastUpper = right*1000000/pivot;
        [left,lastSlope,right,slope,lastRight,pivot] lastRight = (3*(left*lastSlope+right*slope)-left*lastRight)/pivot;
        [store64,row,lastUpper] store64(row+8,lastUpper);
        [store64,row,lastRight] store64(row+16,lastRight);
        [width] lastWidth = width;
        [slope] lastSlope = slope;
        [i] i = i+1;
    }
    [i] while (i>1) {
        [i] i = i-1;
        [rows,i] var prev = rows+(i-1)*24;
        [load64,prev,lastRight] lastRight = load64(prev+16)-load64(prev+8)*lastRight/1000000;
        [store64,prev,lastRight] store64(prev+16,lastRight);
    }
    [] return 1;
}

// Evaluate a cubic Hermite segment as its chord plus the correction
// from the two tangents. Only the final output is clipped to [0,1].
unverified proc kpAtPressure(row,at) uses [load32,load64] {
    [load32,row] var x = load32(row,0);
    [load32,row] var y = load32(row,4);
    [at,x] if (at*1000000<=256*x) { [y] return y; }
    [load32,row,x] var width = load32(row,24)-x;
    [load32,row,y] var delta = load32(row,28)-y;
    [at,x,width] var t = (at*1000000-256*x)*100000/(256*width);
    [t] var u = 100000-t;
    [load64,row,width,delta] var a = load64(row+16)*width/100000-delta;
    [load64,row,width,delta] var b = delta-load64(row+40)*width/100000;
    [a,b,u,t] var bow = (a*u+b*t)/100000;
    [y,t,delta,bow,u] var value = y+t*delta/100000+(bow*t/100000)*u/100000;
    [value] return value<0 ? 0 : value>1000000 ? 1000000 : value;
}

// Sample all 257 pressure levels. Extend the first and last values to
// the ends of the domain. Three extra bytes protect the final word store.
unverified proc kpSamples(record,key,text) uses [msg,msg1,classOf,ns,kpScalar,kpSet,kpNum,oraIs,store32,load32,kpTangents,kpAtPressure] {
    [text,oraIs] if (!text || oraIs(text,"0,0;1,1;") || oraIs(text,"0,0;1,1")) { [] return 1; }
    [msg,text] if (msg(text,"length")>4096) { [] return 0; }
    [msg1,text,ns] var points = msg1(text,"componentsSeparatedByString:",ns(";"));
    [msg,points] var count = msg(points,"count");
    [msg1,text,ns] if (msg1(text,"hasSuffix:",ns(";"))) { [count] count = count-1; }
    [count] if (count<2 || count>64) { [] return 0; }
    [msg,msg1,classOf,count] var rows = msg(msg1(classOf("NSMutableData"),"dataWithLength:",24*count),"mutableBytes");
    [msg1,classOf] var data = msg1(classOf("NSMutableData"),"dataWithLength:",260);
    [msg,data] var p = msg(data,"mutableBytes");
    [rows,p] if (!rows || !p) { [] return 0; }
    [] var i = 0;
    [] var px = -1;
    [i,count] while (i<count) {
        [msg1,points,i,ns] var pair = msg1(msg1(points,"objectAtIndex:",i),"componentsSeparatedByString:",ns(","));
        [msg,pair] if (msg(pair,"count")!=2) { [] return 0; }
        [kpScalar,msg1,pair] var x = kpScalar(msg1(pair,"objectAtIndex:",0),1000000,0);
        [kpScalar,msg1,pair] var y = kpScalar(msg1(pair,"objectAtIndex:",1),1000000,0);
        [x,px,y] if (x<=px || x>1000000 || y<0 || y>1000000) { [] return 0; }
        [store32,rows,i,x] store32(rows,i*24,x);
        [store32,rows,i,y] store32(rows,i*24+4,y);
        [x] px = x;
        [i] i = i+1;
    }
    [kpTangents,rows,count] kpTangents(rows,count);
    [] i = 0;
    [] var at = 0;
    [at] while (at<=256) {
        [i,count,at,load32,rows] while (i+1<count && at*1000000>=256*load32(rows,(i+1)*24)) { [i] i = i+1; }
        [i,count,load32,rows,kpAtPressure,at] var v = i+1==count ? load32(rows,i*24+4) : kpAtPressure(rows+i*24,at);
        [store32,p,at,v] store32(p,at,(v*255+500000)/1000000);
        [at] at = at+1;
    }
    [msg1,data] msg1(data,"setLength:",257);
    [count] if (count>2) { [kpNum,record] kpNum(record,"approx",1); }
    [kpSet,record,key,data] return kpSet(record,key,data);
}

unverified proc kppPressureParam(record,params,channel) uses [kpObj,kpFlag,kpNum,kpRoot,kpSamples,msg,msg1,oraAttr,oraIs] {
    [kpObj,params,channel] var enabled = kpObj(params,channel==0 ? "PressureSize" : channel==1 ? "PressureOpacity" : "PressureFlow");
    [kpObj,params,channel] var useCurve = kpObj(params,channel==0 ? "SizeUseCurve" : channel==1 ? "OpacityUseCurve" : "FlowUseCurve");
    [kpObj,params,channel] var sensor = kpObj(params,channel==0 ? "SizeSensor" : channel==1 ? "OpacitySensor" : "FlowSensor");
    [enabled,useCurve,sensor] if (!enabled && !useCurve && !sensor) { [] return 1; }
    [kpFlag,enabled] var on = kpFlag(enabled,1);
    [kpFlag,useCurve] var curve = kpFlag(useCurve,1);
    [on,curve] if (on<0 || curve<0) { [] return 0; }
    [on,curve] if (!on || !curve) { [] return 1; }
    [] var points = 0;
    [sensor] if (sensor) {
        [kpRoot,sensor] var node = kpRoot(sensor,"params",16384);
        [node] if (!node) { [] return 0; }
        [oraIs,oraAttr,node] if (oraIs(oraAttr(node,"id",""),"sensorslist")) {
            [kpNum,record] kpNum(record,"approx",1);
            [msg,node] var i = msg(node,"childCount");
            [i] while (i>0) {
                [i] i = i-1;
                [msg1,node,i] var child = msg1(node,"childAtIndex:",i);
                [oraIs,msg,child,oraAttr] if (oraIs(msg(child,"name"),"ChildSensor") && oraIs(oraAttr(child,"id",""),"pressure")) {
                    [child] node = child;
                    [] i = 0;
                }
            }
        }
        [oraIs,oraAttr,node] if (!oraIs(oraAttr(node,"id",""),"pressure")) { [kpNum,record] return kpNum(record,"approx",1); }
        [msg,node] if (msg(node,"childCount")) {
            [msg1,node] var item = msg1(node,"childAtIndex:",0);
            [msg,node,oraIs,item] if (msg(node,"childCount")!=1 || !oraIs(msg(item,"name"),"curve")) { [] return 0; }
            [msg,item] points = msg(item,"stringValue");
        }
    }
    [points] if (!points) { [kpObj,params,channel] points = kpObj(params,channel==0 ? "SizecommonCurve" : channel==1 ? "OpacitycommonCurve" : "FlowcommonCurve"); }
    [kpNum,record,channel] kpNum(record,channel==0 ? "pressureSize" : channel==1 ? "pressureOpacity" : "pressureFlow",1);
    [kpSamples,record,channel,points] return kpSamples(record,channel==0 ? "sizeCurve" : channel==1 ? "opacityCurve" : "flowCurve",points);
}

// Older presets store absolute or bundle:// filenames. They are hints to
// the resource resolver only. Never return directory or volume components.
unverified proc kpLeaf(text) uses [msg,msg1,msg2,ns,classOf,oraIs] {
    [text,msg] if (!text || msg(text,"length")>4096) { [] return 0; }
    [msg2,text,ns] text = msg2(text,"stringByReplacingOccurrencesOfString:withString:",ns("\\"),ns("/"));
    [msg,msg1,text,ns] var name = msg(msg1(text,"componentsSeparatedByString:",ns("/")),"lastObject");
    [msg,name,msg1,ns,oraIs] if (!msg(name,"length") || msg1(name,"lengthOfBytesUsingEncoding:",4)>255 ||
        oraIs(name,".") || oraIs(name,"..") || msg1(name,"containsString:",ns(":"))) { [] return 0; }
    [msg1,name,msg,classOf] var parts = msg1(name,"componentsSeparatedByCharactersInSet:",msg(classOf("NSCharacterSet"),"controlCharacterSet"));
    [msg,parts,name] return msg(parts,"count")==1 ? name : 0;
}

// Krita stores some embedded patterns as base64 of a base64-encoded PNG.
// The resource decoder validates the complete image before installation.
unverified proc kpEmbedded(text) uses [msg,msg2,classOf,load32] {
    [text,msg] if (!text || msg(text,"length")>4194304) { [] return 0; }
    [msg,msg2,classOf,text] var data = msg(msg2(msg(classOf("NSData"),"alloc"),"initWithBase64EncodedString:options:",text,0),"autorelease");
    [msg,data,load32] if (msg(data,"length")>=8 && load32(msg(data,"bytes"),0)!=1196314761) {
        [msg,msg2,classOf,data] data = msg(msg2(msg(classOf("NSData"),"alloc"),"initWithBase64EncodedData:options:",data,0),"autorelease");
    }
    [msg,data] var p = msg(data,"bytes");
    [p,msg,data,load32] return p && msg(data,"length")>=45 && load32(p,0)==1196314761 && load32(p,4)==169478669 ? data : 0;
}

unverified proc kpPattern(record,params) uses [kpObj,kpFlag,kpScalar,kpSet,kpNum,kpLeaf,kpEmbedded,msg,ns] {
    [kpFlag,kpObj,params] var enabled = kpFlag(kpObj(params,"Texture/Pattern/Enabled"),0);
    [enabled] if (enabled<0) { [] return 1; }
    [enabled] if (!enabled) { [] return 0; }
    [kpObj,params] var strength = kpObj(params,"Texture/Strength/Value");
    [strength] if (!strength) { [kpObj,params] strength = kpObj(params,"Texture/Pattern/Strength"); }
    [kpScalar,strength] var amount = kpScalar(strength,100,100);
    [amount] if (amount<0 || amount>100) { [] return 3; }
    [amount] if (!amount) { [] return 0; }
    [kpScalar,kpObj,params] var scale = kpScalar(kpObj(params,"Texture/Pattern/Scale"),100,100);
    [kpScalar,kpObj,params] var mode = kpScalar(kpObj(params,"Texture/Pattern/TexturingMode"),1,0);
    [kpFlag,kpObj,params] var invert = kpFlag(kpObj(params,"Texture/Pattern/Invert"),0);
    [scale,mode,invert] if (scale<1 || scale>10000 || mode<0 || invert<0) { [] return 3; }
    [kpLeaf,kpObj,params] var name = kpLeaf(kpObj(params,"Texture/Pattern/PatternFileName"));
    [name] if (!name) { [kpLeaf,kpObj,params] name = kpLeaf(kpObj(params,"Texture/Pattern/Name")); }
    [kpObj,params] var embedded = kpObj(params,"Texture/Pattern/Pattern");
    [msg,embedded] if (msg(embedded,"length")) {
        [kpEmbedded,embedded] var data = kpEmbedded(embedded);
        [data] if (!data) { [] return 1; }
        [kpSet,record,data] kpSet(record,"patternData",data);
        [name] if (!name) { [ns] name = ns("embedded-pattern.png"); }
    }
    [name] if (!name) { [] return 5; }
    [kpSet,record,name] kpSet(record,"pattern",name);
    [kpNum,record,scale] kpNum(record,"patternScale",scale);
    [kpNum,record,mode] kpNum(record,"patternMode",mode);
    [kpNum,record,invert] kpNum(record,"patternInvert",invert);
    [kpNum,record,amount] kpNum(record,"patternAmount",amount);
    [mode,kpObj,params,kpFlag,kpScalar] if (mode || kpFlag(kpObj(params,"Texture/Strength/UseCurve"),0) ||
        kpScalar(kpObj(params,"Texture/Pattern/Brightness"),100,0)!=0 ||
        kpScalar(kpObj(params,"Texture/Pattern/Contrast"),100,100)!=100 ||
        kpScalar(kpObj(params,"Texture/Pattern/OffsetX"),1,0)!=0 || kpScalar(kpObj(params,"Texture/Pattern/OffsetY"),1,0)!=0) {
        [kpNum,record] kpNum(record,"approx",1);
    }
    [] return 0;
}

unverified proc kpGenerated(record,node,size) uses [msg,msg1,oraIs,oraAttr,kpNum,kpFlag,kpScalar] {
    [msg,node] if (msg(node,"childCount")!=1) { [] return 3; }
    [msg1,node] var mask = msg1(node,"childAtIndex:",0);
    [oraIs,msg,mask] if (!oraIs(msg(mask,"name"),"MaskGenerator")) { [] return 3; }
    [oraAttr,mask] var kind = oraAttr(mask,"id","default");
    [oraAttr,mask] var shape = oraAttr(mask,"type","circle");
    [oraIs,kind,shape] if ((!oraIs(kind,"default") && !oraIs(kind,"soft") && !oraIs(kind,"gauss")) ||
        (!oraIs(shape,"circle") && !oraIs(shape,"rect"))) { [] return 3; }
    [kpScalar,oraAttr,mask] var width = kpScalar(oraAttr(mask,"diameter",""),1000,0);
    [kpFlag,oraAttr,mask] var aa = kpFlag(oraAttr(mask,"antialiasEdges","1"),1);
    [kpScalar,oraAttr,mask] var x = kpScalar(oraAttr(mask,"hfade","1"),100,100);
    [kpScalar,oraAttr,mask] var y = kpScalar(oraAttr(mask,"vfade","1"),100,100);
    [width,x,y,aa] if (width<1 || x<0 || x>100 || y<0 || y>100 || aa<0) { [] return 3; }
    [width,size] var diameter = (width*size+500000)/1000000;
    [diameter,x,y,oraIs,kind,kpScalar,oraAttr,mask,node] if (diameter<1 || diameter>200 || x!=y || !oraIs(kind,"default") ||
        kpScalar(oraAttr(mask,"ratio","1"),100,100)!=100 || !oraIs(oraAttr(mask,"spikes","2"),"2") ||
        kpScalar(oraAttr(node,"density","1"),100,100)!=100 || !oraIs(oraAttr(node,"randomness","0"),"0")) {
        [kpNum,record] kpNum(record,"approx",1);
    }
    [kpNum,record,diameter] kpNum(record,"diameter",diameter<1 ? 1 : diameter>200 ? 200 : diameter);
    [kpNum,record,aa] kpNum(record,"antialias",aa);
    [kpNum,record,oraIs,shape] kpNum(record,"shape",oraIs(shape,"rect"));
    [kpNum,record,x,y] kpNum(record,"soft",100-(x+y)/2);
    [] return 0;
}

unverified proc kpTip(record,params) uses [kpRoot,kpObj,kpScalar,kpGenerated,kpNum,kpSet,kpFlag,kpLeaf,kpEmbedded,oraAttr,oraIs,msg,ns] {
    [kpRoot,kpObj,params] var brush = kpRoot(kpObj(params,"brush_definition"),"Brush",65536);
    [brush] if (!brush) { [] return 1; }
    [kpScalar,oraAttr,brush] var step = kpScalar(oraAttr(brush,"spacing","0.1"),100,10);
    [kpScalar,kpObj,params] var size = kpScalar(kpObj(params,"SizeValue"),1000,1000);
    [step,size] if (step<0 || size<1 || size>1000) { [] return 3; }
    [kpNum,record,step] kpNum(record,"spacing",step>300 ? 300 : step);
    [step,kpFlag,oraAttr,brush,oraIs] if (step>300 || kpFlag(oraAttr(brush,"useAutoSpacing","0"),0) ||
        !oraIs(oraAttr(brush,"angle","0"),"0")) { [kpNum,record] kpNum(record,"approx",1); }
    [oraAttr,brush] var type = oraAttr(brush,"type","");
    [oraIs,type] if (oraIs(type,"auto_brush")) { [kpGenerated,record,brush,size] return kpGenerated(record,brush,size); }
    [oraIs,type] var png = oraIs(type,"png_brush");
    [png,oraIs,type] if (!png && !oraIs(type,"gbr_brush")) { [] return 3; }
    [kpLeaf,oraAttr,brush] var name = kpLeaf(oraAttr(brush,"filename",""));
    [name] if (!name) { [kpLeaf,kpObj,params] name = kpLeaf(kpObj(params,"requiredBrushFile")); }
    [kpObj,params] var embedded = kpObj(params,"brush_data");
    [png,embedded,msg] if (png && msg(embedded,"length")) {
        [kpEmbedded,embedded] var data = kpEmbedded(embedded);
        [data] if (!data) { [] return 1; }
        [kpSet,record,data] kpSet(record,"tipData",data);
        [name] if (!name) { [ns] name = ns("embedded-tip.png"); }
    }
    [name] if (!name) { [] return 4; }
    [oraIs,msg,name,png] if (!oraIs(msg(msg(name,"pathExtension"),"lowercaseString"),png ? "png" : "gbr")) { [] return 3; }
    [kpScalar,oraAttr,brush] var scale = kpScalar(oraAttr(brush,"scale","1"),1000,1000);
    [scale] if (scale<1 || scale>100000) { [] return 3; }
    [scale,size] scale = (scale*size+5000)/10000;
    [scale] if (scale<1) { [] return 3; }
    [kpSet,record,name] kpSet(record,"tip",name);
    [kpNum,record,scale] kpNum(record,"tipScale",scale);
    [kpNum,record] kpNum(record,"antialias",1);
    [kpNum,record] kpNum(record,"approx",1);
    [] return 0;
}

// Version 5 embeds a resource collection. Resolve only exact matching
// items in the requested resource category. Ambiguous data is rejected.
unverified proc kppAttachment(record,params) uses [msg,msg1,msg2,classOf,oraIs,oraAttr,kpObj,kpSet,kpLeaf] {
    [msg1,params,msg,classOf] var list = msg1(params,"objectForKey:",msg(classOf("NSNull"),"null"));
    [msg,list] var i = msg(list,"childCount");
    [i] while (i>0) {
        [i] i = i-1;
        [msg1,list,i] var node = msg1(list,"childAtIndex:",i);
        [oraIs,msg,node] if (!oraIs(msg(node,"name"),"resource")) { [] return 1; }
        [oraAttr,node] var type = oraAttr(node,"type","");
        [oraIs,type] var pattern = oraIs(type,"patterns");
        [pattern,oraIs,type] if (pattern || oraIs(type,"brushes")) {
            [kpLeaf,oraAttr,node] var name = kpLeaf(oraAttr(node,"filename",""));
            [msg1,name,kpObj,record,pattern] if (msg1(name,"isEqualToString:",kpObj(record,pattern ? "pattern" : "tip"))) {
                [msg,msg2,classOf,node] var raw = msg(msg2(msg(classOf("NSData"),"alloc"),
                    "initWithBase64EncodedString:options:",msg(node,"stringValue"),0),"autorelease");
                [pattern] var key = pattern ? "patternData" : "tipData";
                [kpObj,record,key] var previous = kpObj(record,key);
                [msg,raw,previous,msg1] if (msg(raw,"length")<12 || (previous && !msg1(previous,"isEqualToData:",raw))) { [] return 1; }
                [kpSet,record,key,raw] kpSet(record,key,raw);
            }
        }
    }
    [] return 0;
}

unverified proc kpPaint(record,params) uses [kpObj,kpScalar,kpFlag,kpNum,kppPressureParam,kpTip,kpPattern,kppAttachment,oraIs] {
    [kpObj,params] var blendMode = kpObj(params,"CompositeOp");
    [kpObj,params] var source = kpObj(params,"ColorSource/Type");
    [kpObj,params] var engine = kpObj(params,"paintop");
    [engine,oraIs] if (engine && !oraIs(engine,"paintbrush")) { [] return 1; }
    [blendMode,source,oraIs] if ((blendMode && !oraIs(blendMode,"normal") && !oraIs(blendMode,"erase")) ||
        (source && !oraIs(source,"plain"))) { [] return 3; }
    [kpFlag,kpObj,params] var eraser = kpFlag(kpObj(params,"EraserMode"),0);
    [kpScalar,kpObj,params] var opacity = kpScalar(kpObj(params,"OpacityValue"),100,100);
    [kpScalar,kpObj,params] var flow = kpScalar(kpObj(params,"FlowValue"),100,100);
    [kpScalar,kpObj,params] var action = kpScalar(kpObj(params,"PaintOpAction"),1,2);
    [eraser,opacity,flow,action] if (eraser<0 || opacity<0 || opacity>100 || flow<0 || flow>100 || action<1 || action>2) { [] return 3; }
    [kpNum,record,eraser,oraIs,blendMode] kpNum(record,"erase",eraser || oraIs(blendMode,"erase"));
    [kpNum,record,opacity] kpNum(record,"opacity",opacity);
    [kpNum,record,flow] kpNum(record,"flow",flow);
    [kpNum,record,action] kpNum(record,"paintOpAction",action);
    [kpFlag,kpObj,params] if (kpFlag(kpObj(params,"MaskingBrush/Enabled"),0) ||
        kpFlag(kpObj(params,"PaintOpSettings/isAirbrushing"),0)) { [kpNum,record] kpNum(record,"approx",1); }
    [kpTip,record,params] var code = kpTip(record,params);
    [code] if (code) { [code] return code; }
    [] var i = 0;
    [i] while (i<3) {
        [kppPressureParam,record,params,i] if (!kppPressureParam(record,params,i)) { [] return 1; }
        [i] i = i+1;
    }
    [kpPattern,record,params] code = kpPattern(record,params);
    [code,kppAttachment,record,params] return code ? code : kppAttachment(record,params);
}

unverified proc kppParse(xml) uses [kpRoot,oraAttr,oraIs,msg,classOf,kpParams,kpPaint,kpSet,kpNum] {
    [kpRoot,xml] var root = kpRoot(xml,"Preset",4194304);
    [root] if (!root) { [] return 0; }
    [oraAttr,root] var name = oraAttr(root,"name","");
    [oraAttr,root] var engine = oraAttr(root,"paintopid","");
    [msg,name,engine] if (!msg(name,"length") || msg(name,"length")>160 || !msg(engine,"length") || msg(engine,"length")>96) { [] return 0; }
    [msg,classOf] var record = msg(classOf("NSMutableDictionary"),"dictionary");
    [kpSet,record,name] kpSet(record,"name",name);
    [kpSet,record,engine] kpSet(record,"engine",engine);
    [oraIs,engine] if (!oraIs(engine,"paintbrush")) { [kpNum,record] kpNum(record,"error",2); }
    else {
        [kpParams,root,record] var params = kpParams(root,record);
        [params] if (!params) { [] return 0; }
        [kpPaint,record,params] var code = kpPaint(record,params);
        [code] if (code) { [kpNum,record,code] kpNum(record,"error",code); }
    }
    [record] return record;
}
