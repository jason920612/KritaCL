// The installed formula is an immutable NSString. Keep its dependency
// mask alongside it so an unsuccessful edit cannot change later exports.
buffer brushSource[2];

unverified proc brushFormula() uses [brushSource,ns] {
    [brushSource,ns] return brushSource[0] ? brushSource[0] : ns("x*x+y*y<240 ? 0 : x*x+y*y<470 ? 200 :\n        x*x+(y+56)*(y+56)<1430 ||\n        (x-53)*(x-53)+(y+17)*(y+17)<1430 ||\n        (x+53)*(x+53)+(y+17)*(y+17)<1430 ||\n        (x-33)*(x-33)+(y-45)*(y-45)<1430 ||\n        (x+33)*(x+33)+(y-45)*(y-45)<1430 ? 255 : 0");
}
unverified proc brushSourceText() uses [brushFormula,brushSource,msg1,ns] {
    [brushFormula] var formula = brushFormula();
    [brushSource] var deps = brushSource[0] ? brushSource[1] : 3;
    [msg1,ns,formula] var text = msg1(ns("intent BrushTip(x:-100..100,y:-100..100) -> 0..255 {\n    uses [];\n    ensures result==("),
        "stringByAppendingString:",formula);
    [msg1,text,ns] text = msg1(text,"stringByAppendingString:",ns(");\n}\nfn brushTip implements BrushTip {\n    return ["));
    [msg1,text,ns,deps] text = msg1(text,"stringByAppendingString:",ns(deps==3 ? "x,y" : deps==2 ? "y" : deps==1 ? "x" : ""));
    [msg1,text,ns] text = msg1(text,"stringByAppendingString:",ns("] = "));
    [msg1,text,formula] text = msg1(text,"stringByAppendingString:",formula);
    [msg1,text,ns] return msg1(text,"stringByAppendingString:",ns(";\n}\n"));
}
unverified proc installBrushProgram(input,full) uses [brushCompile,msg,msg1,brushScan,brushSource,customCommit] {
    [brushCompile,input,full] if (!brushCompile(input,full)) { [] return 0; }
    [msg1,input,brushScan] var formula = msg1(msg1(input,"substringToIndex:",brushScan[5]),"substringFromIndex:",brushScan[4]);
    [msg,formula] var copy = msg(formula,"copy");
    [copy] if (!copy) { [] return 0; }
    [customCommit] customCommit(1);
    [msg,brushSource] msg(brushSource[0],"release");
    [brushSource,copy] brushSource[0] = copy;
    [brushSource,brushScan] brushSource[1] = brushScan[2];
    [] return 1;
}
unverified proc resetBrushProgram() uses [brushSource,msg,customCommit] {
    [customCommit] customCommit(0);
    [msg,brushSource] msg(brushSource[0],"release");
    [brushSource] brushSource[0] = 0;
    [brushSource] brushSource[1] = 0;
    [] return 1;
}
unverified proc importBrushProgram(url) uses [readBoundedFile,msg,msg2,classOf,installBrushProgram] {
    [readBoundedFile,url] var data = readBoundedFile(url,8192);
    [data] if (!data) { [] return 0; }
    [msg,msg2,classOf,data] var input = msg(msg2(msg(classOf("NSString"),"alloc"),"initWithData:encoding:",data,4),"autorelease");
    [input,installBrushProgram] return input && installBrushProgram(input,1);
}
unverified proc exportBrushProgram(url) uses [brushSourceText,msg,msg1,msg2] {
    [msg1,brushSourceText] var data = msg1(brushSourceText(),"dataUsingEncoding:",4);
    [data,url,msg,msg2] return data && url && msg(url,"isFileURL") && msg(data,"length")<=8192 &&
        msg2(data,"writeToURL:atomically:",url,1);
}
