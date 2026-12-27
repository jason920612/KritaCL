// AppKit shapes the entire Unicode string, including font fallback, line
// wrapping and explicit newlines. All drawing happens in a temporary mask.
// The document changes only after at least one visible pixel was produced.
buffer textTiles[1152];
buffer textDefaults[1];

unverified proc textAllowed(x,y,rgb,opacity) uses [layerCount,docWidth,docHeight] {
    [x,y,rgb,opacity,layerCount,docWidth,docHeight] return x>=0 && x<docWidth() && y>=0 && y<docHeight() &&
        rgb>=0 && rgb<=16777215 && opacity>=1 && opacity<=100 && layerCount()>=1 && layerCount()<12;
}

unverified proc textMask(raw,text,x,y,size) uses [msg,msg1,msg2,msgV,classOf,vec,load64,symbol,gfx,newBitmap,abiCall,abiVec,docWidth,docHeight] {
    [msgV,classOf,vec,size] var font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(size,0,0,0));
    [msg,classOf] var ink = msg(classOf("NSColor"),"whiteColor");
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg,classOf] var paragraph = msg(msg(classOf("NSMutableParagraphStyle"),"new"),"autorelease");
    [font,ink,attrs,paragraph] if (!font || !ink || !attrs || !paragraph) { [] return 0; }
    [msg1,paragraph] msg1(paragraph,"setLineBreakMode:",1);
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,ink,gfx] msg2(attrs,"setObject:forKey:",ink,gfx[17]);
    [msg2,attrs,paragraph,load64,symbol] msg2(attrs,"setObject:forKey:",paragraph,load64(symbol("NSParagraphStyleAttributeName")));
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [newBitmap,raw,w,h] var ctx = newBitmap(raw,w,h);
    [ctx] if (!ctx) { [] return 0; }
    [classOf] var graphics = classOf("NSGraphicsContext");
    [msg2,graphics,ctx] var target = msg2(graphics,"graphicsContextWithCGContext:flipped:",ctx,0);
    [target] if (target) {
        [msg,graphics] msg(graphics,"saveGraphicsState");
        [msg1,graphics,target] msg1(graphics,"setCurrentContext:",target);
        [abiCall,symbol,ctx] abiCall(symbol("CGContextSetShouldAntialias"),ctx,1,0,0,0,0,0);
        [abiCall,symbol,ctx] abiCall(symbol("CGContextSetShouldSmoothFonts"),ctx,0,0,0,0,0,0);
        [abiVec,gfx,ctx,vec,x,y,w,h] abiVec(gfx[19],ctx,0,0,0,0,0,vec(x,0,w-x,h-y));
        // Use a taller layout box than the clip so the last partly visible
        // line is drawn. A click near the right edge may show only a glyph
        // fragment. AppKit needs room to lay out at least one character.
        [x,size,w] var width = w-x<size ? size : w-x;
        [msgV,text,attrs,vec,x,size,width,y,h] msgV(text,"drawWithRect:options:attributes:",3,attrs,0,0,vec(x,-size*3,width,h-y+size*3));
        [msg,graphics] msg(graphics,"restoreGraphicsState");
    }
    [abiCall,gfx,ctx] abiCall(gfx[2],ctx,0,0,0,0,0,0);
    [target] return target!=0;
}

// Convert coverage into premultiplied BGRA, honoring foreground color
// even for glyphs supplied by a color font. Skip transparent scanlines.
unverified proc textTint(raw,x,y,rgb,opacity) uses [textTiles,symbol,abiCall,blankPlanes,load32,store32,docColumns,docWidth,docHeight,docTiles] {
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [docColumns] var columns = docColumns();
    [docTiles] var count = docTiles();
    [] var i = 0;
    [i,count] while (i<count) {
        [textTiles,i] textTiles[i] = 0;
        [i] i = i+1;
    }
    [symbol] var compare = symbol("memcmp");
    [rgb] var red = rgb/65536;
    [rgb] var green = rgb/256%256;
    [rgb] var blue = rgb%256;
    [] var visible = 0;
    [y,h] while (y<h) {
        [x,y,w] var pos = (y*w+x)*4;
        [abiCall,compare,raw,pos,blankPlanes,x,w] if (abiCall(compare,raw+pos,blankPlanes[0],(w-x)*4,0,0,0,0)) {
            [x] var col = x;
            [col,w] while (col<w) {
                [load32,raw,pos] var pixel = load32(raw,pos);
                [pixel] if (pixel) {
                    [pixel,opacity] var alpha = (pixel/16777216*opacity+50)/100;
                    [alpha,red,green,blue] var tint = alpha*16777216+((red*alpha+127)/255)*65536+
                        ((green*alpha+127)/255)*256+(blue*alpha+127)/255;
                    [store32,raw,pos,tint] store32(raw,pos,tint);
                    [alpha] if (alpha) {
                        [textTiles,columns,col,y] textTiles[y/64*columns+col/64] = 1;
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

unverified proc textInsert(raw) uses [layerInsert,copyMem,planes,textTiles,stackInfo,editTiles,editCommit,docBytes,docTiles] {
    [layerInsert] var p = layerInsert();
    [p] if (p<0) { [] return 0; }
    [copyMem,planes,p,raw,docBytes] copyMem(planes[p],raw,docBytes());
    [docTiles] var count = docTiles();
    [] var tile = 0;
    [tile,count] while (tile<count) {
        [textTiles,tile] if (textTiles[tile]) {
            [editTiles,tile] editTiles[tile] = 1;
            [stackInfo,p,tile] stackInfo[3050+p*1152+tile] = 1;
        }
        [tile] tile = tile+1;
    }
    [editCommit] return editCommit(1);
}

// text is an NSString. The top-left anchor, font size and wrap area are
// measured in canvas pixels, independent of zoom and display scale.
unverified proc textLayer(text,x,y,size,rgb,opacity) uses [textAllowed,msg,memAlloc,textMask,textTint,textInsert,memFree,docBytes] {
    [textAllowed,x,y,rgb,opacity,size,text,msg] if (!textAllowed(x,y,rgb,opacity) ||
        size<8 || size>256 || !text || !msg(text,"length") || msg(text,"length")>2048) { [] return 0; }
    [memAlloc,docBytes] var raw = memAlloc(docBytes());
    [raw] if (!raw) { [] return 0; }
    [textMask,raw,text,x,y,size,textTint,rgb,opacity,textInsert] var ok = textMask(raw,text,x,y,size) &&
        textTint(raw,x,y,rgb,opacity) && textInsert(raw);
    [memFree,raw] memFree(raw);
    [ok] return ok;
}

// A multiline plain-text editor and an explicit pixel size. Keep the
// editor's display font readable even when the canvas text is very large.
unverified proc textAccessory(alert,editor,field) uses [tr,msg,msg1,msgV,ns,classOf,vec] {
    [msgV,msg,classOf,vec] var group = msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,346,152));
    [msgV,msg,classOf,vec] var scroll = msgV(msg(classOf("NSScrollView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,38,346,114));
    [msg,group] msg(group,"autorelease");
    [msg,scroll] msg(scroll,"autorelease");
    [tr,msg1,classOf,ns] var title = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("字級","Size")));
    [tr,msg1,classOf,ns] var hint = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("像素（8 至 256）","pixels (8 to 256)")));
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
    [tr,msg1,editor,ns] msg1(editor,"setAccessibilityLabel:",ns(tr("文字內容","Text")));
    [msg1,editor,msgV,classOf,vec] msg1(editor,"setFont:",msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(16,0,0,0)));
    [msgV,editor,vec] msgV(editor,"setTextContainerInset:",0,0,0,0,vec(7,7,0,0));
    [msg1,msg,editor] msg1(msg(editor,"textContainer"),"setWidthTracksTextView:",1);
    [msg1,scroll,editor] msg1(scroll,"setDocumentView:",editor);
    [msgV,title,vec] msgV(title,"setFrame:",0,0,0,0,vec(0,6,38,20));
    [msgV,field,vec] msgV(field,"setFrame:",0,0,0,0,vec(42,4,66,24));
    [tr,msg1,field,ns] msg1(field,"setAccessibilityLabel:",ns(tr("字級（像素）","Font size in pixels")));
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
unverified proc textPanel(x,y,rgb,opacity) uses [tr,textAllowed,msg,msg1,msgV,classOf,vec,ns,textDefaults,textAccessory,textSizeValue,textTrim,textLayer] {
    [textAllowed,x,y,rgb,opacity] if (!textAllowed(x,y,rgb,opacity)) { [] return -1; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msgV,msg,classOf,vec] var editor = msgV(msg(classOf("NSTextView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,342,110));
    [msg,editor] msg(editor,"autorelease");
    [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(""));
    [alert,editor,field] if (!alert || !editor || !field) { [] return -1; }
    [msg1,field,textDefaults] msg1(field,"setIntegerValue:",textDefaults[0] ? textDefaults[0] : 48);
    [tr,msg1,alert,ns] msg1(alert,"setMessageText:",ns(tr("新增文字","Add Text")));
    [tr,msg1,alert,ns] msg1(alert,"setInformativeText:",ns(tr("文字會從點選處開始，以目前的顏色與不透明度繪製在新圖層。","Text starts where you clicked and is painted on a new layer using the current color and opacity.")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("新增圖層","Add Layer")));
    [tr,msg1,alert,ns] var cancel = msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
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
        [tr,msg1,alert,ns,size] msg1(alert,"setInformativeText:",ns(size ?
            tr("請輸入文字，若內容過長請縮短後再試。","Enter some text. If the text is too long, shorten it and try again.") : tr("字級須為 8 至 256 之間的整數。","Enter a whole number from 8 to 256 for the font size.")));
        [msg1,msg,alert,size,field,editor] msg1(msg(alert,"window"),"makeFirstResponder:",size ? editor : field);
        [msg,alert] response = msg(alert,"runModal");
    }
    [response] return response==1001 ? 0 : -1;
}
