// AppKit shapes the entire Unicode string, including font fallback, line
// wrapping and explicit newlines. All drawing happens in a temporary mask.
// The document changes only after at least one visible pixel was produced.
buffer textTiles[247];
buffer textDefaults[1];

unverified proc textAllowed(x,y,rgb,opacity) uses [layerCount] {
    [x,y,rgb,opacity,layerCount] return x>=0 && x<1200 && y>=0 && y<800 &&
        rgb>=0 && rgb<=16777215 && opacity>=1 && opacity<=100 && layerCount()>=1 && layerCount()<12;
}

unverified proc textMask(raw,text,x,y,size) uses [msg,msg1,msg2,msgV,classOf,vec,load64,symbol,gfx,newBitmap,abiCall,abiVec] {
    [msgV,classOf,vec,size] var font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(size,0,0,0));
    [msg,classOf] var ink = msg(classOf("NSColor"),"whiteColor");
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var paragraph = msg(msg(classOf("NSMutableParagraphStyle"),"new"),"autorelease");
    [font,ink,attrs,paragraph] if (!font || !ink || !attrs || !paragraph) { [] return 0; }
    [msg1,paragraph] msg1(paragraph,"setLineBreakMode:",1);
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,ink,gfx] msg2(attrs,"setObject:forKey:",ink,gfx[17]);
    [msg2,attrs,paragraph,load64,symbol] msg2(attrs,"setObject:forKey:",paragraph,load64(symbol("NSParagraphStyleAttributeName")));
    [newBitmap,raw] var ctx = newBitmap(raw,1200,800);
    [ctx] if (!ctx) { [] return 0; }
    [classOf] var graphics = classOf("NSGraphicsContext");
    [msg2,graphics,ctx] var target = msg2(graphics,"graphicsContextWithCGContext:flipped:",ctx,0);
    [target] if (target) {
        [msg,graphics] msg(graphics,"saveGraphicsState");
        [msg1,graphics,target] msg1(graphics,"setCurrentContext:",target);
        [abiCall,symbol,ctx] abiCall(symbol("CGContextSetShouldAntialias"),ctx,1,0,0,0,0,0);
        [abiCall,symbol,ctx] abiCall(symbol("CGContextSetShouldSmoothFonts"),ctx,0,0,0,0,0,0);
        [abiVec,gfx,ctx,vec,x,y] abiVec(gfx[19],ctx,0,0,0,0,0,vec(x,0,1200-x,800-y));
        // Use a taller layout box than the clip so the last partly visible
        // line is drawn. A click near the right edge may show only a glyph
        // fragment. AppKit needs room to lay out at least one character.
        [x,size] var width = 1200-x<size ? size : 1200-x;
        [msgV,text,attrs,vec,x,size,width,y] msgV(text,"drawWithRect:options:attributes:",3,attrs,0,0,vec(x,-size*3,width,800-y+size*3));
        [msg,graphics] msg(graphics,"restoreGraphicsState");
    }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [target] return target!=0;
}

// Convert coverage into premultiplied BGRA, honoring foreground color
// even for glyphs supplied by a color font. Skip transparent scanlines.
unverified proc textTint(raw,x,y,rgb,opacity) uses [textTiles,symbol,abiCall,blankPlanes,load32,store32,brushTile] {
    [] var i = 0;
    [i] while (i<247) {
        [textTiles,i] textTiles[i] = 0;
        [i] i = i+1;
    }
    [symbol] var compare = symbol("memcmp");
    [rgb] var red = rgb/65536;
    [rgb] var green = rgb/256%256;
    [rgb] var blue = rgb%256;
    [] var visible = 0;
    [y] while (y<800) {
        [x,y] var pos = (y*1200+x)*4;
        [abiCall,compare,raw,pos,blankPlanes,x] if (abiCall(compare,raw+pos,blankPlanes[0],(1200-x)*4,0,0,0,0)) {
            [x] var col = x;
            [col] while (col<1200) {
                [load32,raw,pos] var pixel = load32(raw,pos);
                [pixel] if (pixel) {
                    [pixel,opacity] var alpha = (pixel/16777216*opacity+50)/100;
                    [alpha,red,green,blue] var tint = alpha*16777216+((red*alpha+127)/255)*65536+
                        ((green*alpha+127)/255)*256+(blue*alpha+127)/255;
                    [store32,raw,pos,tint] store32(raw,pos,tint);
                    [alpha] if (alpha) {
                        [textTiles,brushTile,col,y] textTiles[brushTile(col,y)] = 1;
                        [] visible = 1;
                    }
                }
                [pos] pos = pos+4;
                [col] col = col+1;
            }
        }
        [y] y = y+1;
    }
    [visible] return visible;
}

unverified proc textInsert(raw) uses [layerInsert,copyMem,planes,textTiles,stackInfo,editTiles,editCommit] {
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [copyMem,planes,p,raw] copyMem(planes[p],raw,3840000);
    [] var tile = 0;
    [tile] while (tile<247) {
        [textTiles,tile] if (textTiles[tile]) {
            [editTiles,tile] editTiles[tile] = 1;
            [stackInfo,p,tile] stackInfo[38+p*247+tile] = 1;
        }
        [tile] tile = tile+1;
    }
    [editCommit] return editCommit(1);
}

// text is an NSString. The top-left anchor, font size and wrap area are
// measured in canvas pixels, independent of zoom and display scale.
unverified proc textLayer(text,x,y,size,rgb,opacity) uses [textAllowed,msg,memAlloc,textMask,textTint,textInsert,memFree] {
    [textAllowed,x,y,rgb,opacity,size,text,msg] if (!textAllowed(x,y,rgb,opacity) ||
        size<8 || size>256 || !text || !msg(text,"length") || msg(text,"length")>2048) { [] return 0; }
    [memAlloc] var raw = memAlloc(3840000);
    [raw] if (!raw) { [] return 0; }
    [textMask,raw,text,x,y,size,textTint,rgb,opacity,textInsert] var ok = textMask(raw,text,x,y,size) &&
        textTint(raw,x,y,rgb,opacity) && textInsert(raw);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

// A multiline plain-text editor and an explicit pixel size. Keep the
// editor's display font readable even when the canvas text is very large.
unverified proc textAccessory(alert,editor,field) uses [msg,msg1,msgV,ns,classOf,vec] {
    [msgV,msg,classOf,vec] var group = msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,346,152));
    [msgV,msg,classOf,vec] var scroll = msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,38,346,114));
    [msg,group] msg(group,"autorelease");
    [msg,scroll] msg(scroll,"autorelease");
    [msg1,classOf,ns] var title = msg1(classOf("NSTextField"),"labelWithString:",ns("字級"));
    [msg1,classOf,ns] var hint = msg1(classOf("NSTextField"),"labelWithString:",ns("像素（8 至 256）"));
    [group,scroll,title,hint] if (!group || !scroll || !title || !hint) { [] return 0; }
    [msg1,scroll] msg1(scroll,"setBorderType:",2);
    [msg1,scroll] msg1(scroll,"setHasVerticalScroller:",1);
    [msg1,scroll] msg1(scroll,"setAutohidesScrollers:",1);
    [msg1,editor] msg1(editor,"setRichText:",0);
    [msg1,editor] msg1(editor,"setImportsGraphics:",0);
    [msg1,editor] msg1(editor,"setAllowsUndo:",1);
    [msg1,editor] msg1(editor,"setVerticallyResizable:",1);
    [msg1,editor] msg1(editor,"setHorizontallyResizable:",0);
    [msg1,editor] msg1(editor,"setAutoresizingMask:",2);
    [msg1,editor] msg1(editor,"setAutomaticQuoteSubstitutionEnabled:",0);
    [msg1,editor] msg1(editor,"setAutomaticDashSubstitutionEnabled:",0);
    [msg1,editor,ns] msg1(editor,"setAccessibilityLabel:",ns("文字內容"));
    [msg1,editor,msgV,classOf,vec] msg1(editor,"setFont:",msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(16,0,0,0)));
    [msgV,editor,vec] msgV(editor,"setTextContainerInset:",0,0,0,0,vec(7,7,0,0));
    [msg1,msg,editor] msg1(msg(editor,"textContainer"),"setWidthTracksTextView:",1);
    [msg1,scroll,editor] msg1(scroll,"setDocumentView:",editor);
    [msgV,title,vec] msgV(title,"setFrame:",0,0,0,0,vec(0,6,38,20));
    [msgV,field,vec] msgV(field,"setFrame:",0,0,0,0,vec(42,4,66,24));
    [msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns("字級（像素）"));
    [msgV,hint,vec] msgV(hint,"setFrame:",0,0,0,0,vec(116,6,215,20));
    [msg1,group,scroll] msg1(group,"addSubview:",scroll);
    [msg1,group,title] msg1(group,"addSubview:",title);
    [msg1,group,field] msg1(group,"addSubview:",field);
    [msg1,group,hint] msg1(group,"addSubview:",hint);
    [msg1,alert,group] msg1(alert,"setAccessoryView:",group);
    [msg1,msg,alert,editor] msg1(msg(alert,"window"),"setInitialFirstResponder:",editor);
    [] return 1;
}

unverified proc textTrim(value) uses [msg1,msg,classOf] {
    [msg1,value,msg,classOf] return msg1(value,"stringByTrimmingCharactersInSet:",
        msg(classOf("NSCharacterSet"),"whitespaceAndNewlineCharacterSet"));
}

unverified proc textSizeValue(value) uses [textTrim,msg,msg1,classOf] {
    [textTrim,value] var digits = textTrim(value);
    [msg,digits] if (!msg(digits,"length") || msg(digits,"length")>3) { [] return 0; }
    [msg,digits] var size = msg(digits,"integerValue");
    [size] if (size<8 || size>256) { [] return 0; }
    [msg,msg1,classOf,size] var canonical = msg(msg1(classOf("NSNumber"),"numberWithInteger:",size),"stringValue");
    [msg1,digits,canonical,size] return msg1(digits,"isEqualToString:",canonical) ? size : 0;
}

// 1 = inserted, 0 = cancelled, -1 = unavailable or no visible ink.
unverified proc textPanel(x,y,rgb,opacity) uses [textAllowed,msg,msg1,msgV,classOf,vec,ns,textDefaults,textAccessory,textSizeValue,textTrim,textLayer] {
    [textAllowed,x,y,rgb,opacity] if (!textAllowed(x,y,rgb,opacity)) { [] return -1; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msgV,msg,classOf,vec] var editor = msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,342,110));
    [msg,editor] msg(editor,"autorelease");
    [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(""));
    [alert,editor,field] if (!alert || !editor || !field) { [] return -1; }
    [msg1,field,textDefaults] msg1(field,"setIntegerValue:",textDefaults[0] ? textDefaults[0] : 48);
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("新增文字"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("文字會從點選處開始，以目前的顏色與不透明度繪製在新圖層。"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("新增圖層"));
    [msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,cancel,msg,ns] msg1(cancel,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [textAccessory,alert,editor,field] if (!textAccessory(alert,editor,field)) { [] return -1; }
    [msg,alert] var response = msg(alert,"runModal");
    [response] while (response==1000) {
        [msg,editor] var text = msg(editor,"string");
        [textSizeValue,msg,field] var size = textSizeValue(msg(field,"stringValue"));
        [size,msg,text,textTrim] if (size && msg(text,"length")<=2048 && msg(textTrim(text),"length")) {
            [textLayer,text,x,y,size,rgb,opacity] if (!textLayer(text,x,y,size,rgb,opacity)) { [] return -1; }
            [textDefaults,size] textDefaults[0] = size;
            [] return 1;
        }
        [msg1,alert,ns,size] msg1(alert,"setInformativeText:",ns(size ?
            "請輸入文字，若內容過長請縮短後再試。" : "字級須為 8 至 256 之間的整數。"));
        [msg1,msg,alert,size,field,editor] msg1(msg(alert,"window"),"makeFirstResponder:",size ? editor : field);
        [msg,alert] response = msg(alert,"runModal");
    }
    [response] return response==1001 ? 0 : -1;
}
