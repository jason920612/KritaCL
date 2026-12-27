// Headless tests. No modal event loop or pasteboard access.
unverified proc drawUI(w,h) uses [] { [] return 0; }

unverified proc textControlCases() uses [msg,msg1,msgV,classOf,vec,ns,textAccessory,textSizeValue] {
    [textSizeValue,ns] if (textSizeValue(ns(" 48 "))!=48 || textSizeValue(ns("8"))!=8 ||
        textSizeValue(ns("256"))!=256 || textSizeValue(ns("7")) || textSizeValue(ns("257")) ||
        textSizeValue(ns("8.5")) || textSizeValue(ns("9px")) || textSizeValue(ns(""))) { [] return 11; }
    // Check native control configuration without ever presenting the panel.
    [msg,classOf] msg(classOf("NSApplication"),"sharedApplication");
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msgV,msg,classOf,vec] var editor = msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,342,110));
    [msg,editor] msg(editor,"autorelease");
    [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns("48"));
    [textAccessory,alert,editor,field,msg] if (!textAccessory(alert,editor,field) ||
        !msg(alert,"accessoryView") || msg(msg(alert,"window"),"isVisible") ||
        msg(editor,"isRichText") || !msg(editor,"isEditable")) { [] return 12; }
    [msg1,editor,ns] msg1(editor,"setString:",ns("繁體中文\nKritaCL"));
    [msg1,msg,editor,ns] return msg1(msg(editor,"string"),"isEqualToString:",ns("繁體中文\nKritaCL")) ? 0 : 13;
}

unverified proc textInvalidCases() uses [ns,msg3,textLayer,layerCount,paintDirty,paintUndo] {
    [ns] var word = ns("字");
    [msg3,ns] var tooLong = msg3(ns(""),"stringByPaddingToLength:withString:startingAtIndex:",2049,ns("X"),0);
    [textLayer,word,tooLong,ns] if (textLayer(0,10,10,8,0,100) || textLayer(ns(""),10,10,8,0,100) ||
        textLayer(ns("  \n "),10,10,8,0,100) || textLayer(tooLong,10,10,8,0,100) ||
        textLayer(word,-1,0,48,0,100) || textLayer(word,0,800,48,0,100) ||
        textLayer(word,10,10,7,0,100) || textLayer(word,0,0,257,0,100) ||
        textLayer(word,10,10,8,16777216,100) || textLayer(word,10,10,8,0,0)) { [] return 21; }
    [layerCount,paintDirty,paintUndo] return layerCount()==1 && !paintDirty() && !paintUndo() ? 0 : 22;
}

unverified proc textGlyphCases() uses [textLayer,ns,layerCount,layerActive,layerPointer,paintDirty,load32,paper,paintUndo,paintRedo] {
    [textLayer,ns,layerCount,layerActive,paintDirty] if (!textLayer(ns("繁體中文\nKritaCL"),100,300,48,16711680,50) ||
        layerCount()!=2 || layerActive()!=1 || !paintDirty()) { [] return 31; }
    [layerPointer] var p = layerPointer(1);
    [] var firstLine = 0;
    [] var secondLine = 0;
    [] var partial = 0;
    [] var solid = 0;
    [] var i = 0;
    [i] while (i<960000) {
        [load32,p,i] var pixel = load32(p,i*4);
        [pixel] if (pixel) {
            [i] var col = i%1200;
            [i] var row = i/1200;
            [col,row] if (col<100 || col>=410 || row<300 || row>=455) { [] return 32; }
            [pixel] var a = pixel/16777216;
            // Premultiplied red has R == A. Other channels must be zero.
            [a,pixel] if (!a || a>128 || pixel!=a*16842752) { [] return 33; }
            [a] if (a==128) { [solid] solid = solid+1; }
            [a] if (a<128) { [partial] partial = partial+1; }
            [row] if (row<355) { [firstLine] firstLine = firstLine+1; }
            [row] if (row>=365) { [secondLine] secondLine = secondLine+1; }
            [load32,paper,i] if (load32(paper[0],i*4)==4294967295) { [] return 34; }
        }
        [i] i = i+1;
    }
    [firstLine,secondLine,partial,solid] if (firstLine<300 || secondLine<150 || partial<50 || solid<50) { [] return 35; }
    [paintUndo,paintRedo,layerCount,paintDirty,layerPointer,p] if (!paintUndo() || layerCount()!=1 ||
        paintDirty() || paintUndo() || !paintRedo() || layerCount()!=2 || layerPointer(1)!=p) { [] return 36; }
    [] return 0;
}

unverified proc textClipCases() uses [layerSelect,layerToggleLock,layerLock,layerPointer,layerActive,layerCount,layerAdd,textLayer,ns,load32,paintUndo,paintRedo] {
    [layerPointer] var previous = layerPointer(1);
    [layerSelect] layerSelect(0);
    [layerToggleLock] layerToggleLock(0);
    // One character per line near the bottom right. The third character
    // needs wrapping and the remaining lines extend beyond the canvas.
    [textLayer,ns,layerCount,layerActive,layerLock,layerPointer,previous] if (!textLayer(ns("繁體中文測試"),1150,600,48,65280,100) ||
        layerCount()!=3 || layerActive()!=1 || !layerLock(0) || layerLock(1) || layerPointer(2)!=previous) { [] return 41; }
    [layerPointer] var p = layerPointer(1);
    [] var wrapped = 0;
    [] var i = 0;
    [i] while (i<960000) {
        [load32,p,i] var pixel = load32(p,i*4);
        [pixel] if (pixel) {
            [i,pixel] if (i%1200<1150 || i/1200<600 || pixel!=pixel/16777216*16777472) { [] return 42; }
            [i] if (i/1200>=720) { [wrapped] wrapped = wrapped+1; }
        }
        [i] i = i+1;
    }
    [wrapped,paintUndo,layerActive,layerPointer,previous,paintRedo] if (wrapped<100 ||
        !paintUndo() || layerActive()!=0 || layerPointer(1)!=previous || !paintRedo()) { [] return 43; }
    [layerCount] while (layerCount()<12) { [layerAdd] if (!layerAdd()) { [] return 44; } }
    [textLayer,ns,layerCount] return !textLayer(ns("A"),0,0,48,0,100) && layerCount()==12 ? 0 : 45;
}

unverified proc main() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,textControlCases,textInvalidCases,textGlyphCases,textClipCases,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [textControlCases] var failed = textControlCases();
    [failed] if (!failed) { [textInvalidCases] failed = textInvalidCases(); }
    [failed] if (!failed) { [textGlyphCases] failed = textGlyphCases(); }
    [failed] if (!failed) { [textClipCases] failed = textClipCases(); }
    [msg,pool] msg(pool,"drain");
    [failed] if (failed) {
        [put] put("text test failed ");
        [num,failed] num(failed);
        [put] put("\n");
        [failed] return failed;
    }
    [put] put("native multilingual text and layer tests passed\n");
    [] return 0;
}
