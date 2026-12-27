// Unflipped device context. The public draw functions take top-left
// logical points. Custom controls are painted into a cached interface
// layer. The canvas is transformed, clipped and composited on Metal.
buffer gfx[20];
buffer surface[6];

unverified proc graphicsInit() uses [gfx,abiCall,symbol,load64] {
    [gfx,abiCall,symbol,load64] gfx[0] = abiCall(symbol("CGColorSpaceCreateWithName"),load64(symbol("kCGColorSpaceSRGB")),0,0,0,0,0,0);
    [gfx,symbol] gfx[1] = symbol("CGBitmapContextCreate");
    [gfx,symbol] gfx[2] = symbol("CGContextRelease");
    [gfx,symbol] gfx[3] = symbol("CGBitmapContextCreateImage");
    [gfx,symbol] gfx[4] = symbol("CGImageRelease");
    [gfx,symbol] gfx[5] = symbol("CGContextSetRGBFillColor");
    [gfx,symbol] gfx[6] = symbol("CGContextFillRect");
    [gfx,symbol] gfx[7] = symbol("CGContextFillEllipseInRect");
    [gfx,symbol] gfx[8] = symbol("CGContextSetRGBStrokeColor");
    [gfx,symbol] gfx[9] = symbol("CGContextSetLineWidth");
    [gfx,symbol] gfx[10] = symbol("CGContextMoveToPoint");
    [gfx,symbol] gfx[11] = symbol("CGContextAddLineToPoint");
    [gfx,symbol] gfx[12] = symbol("CGContextStrokePath");
    [gfx,symbol] gfx[13] = symbol("CGContextDrawImage");
    [gfx,symbol] gfx[14] = symbol("CGContextScaleCTM");
    [gfx,symbol] gfx[15] = symbol("CGContextSetLineCap");
    [gfx,load64,symbol] gfx[16] = load64(symbol("NSFontAttributeName"));
    [gfx,load64,symbol] gfx[17] = load64(symbol("NSForegroundColorAttributeName"));
    [gfx] return gfx[0]!=0;
}
unverified proc newBitmap(p,w,h) uses [abiCall,gfx] {
    // kCGBitmapByteOrder32Little | kCGImageAlphaPremultipliedFirst
    [abiCall,gfx,p,w,h] return abiCall(gfx[1],p,w,h,8,w*4,gfx[0],8194);
}
unverified proc snapshot(p,w,h) uses [newBitmap,abiCall,gfx] {
    [newBitmap,p,w,h] var context = newBitmap(p,w,h);
    [context] if (!context) { [] return 0; }
    [abiCall,gfx,context] var image = abiCall(gfx[3],context,0,0,0,0,0,0);
    [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    [image] return image;
}
unverified proc releaseImage(image) uses [abiCall,gfx] {
    [abiCall,gfx,image] return abiCall(gfx[4],image,0,0,0,0,0,0);
}
unverified proc rgba(rgb) uses [qvec] {
    [rgb] var r = rgb/65536%256;
    [rgb] var g = rgb/256%256;
    [rgb] var b = rgb%256;
    [qvec,r,g,b] return qvec(r+r/128,g+g/128,b+b/128,256);
}
unverified proc cg(index,v) uses [surface,gfx,abiVec] {
    [abiVec,gfx,index,surface,v] return abiVec(gfx[index],surface[0],0,0,0,0,0,v);
}
unverified proc rect(x,y,w,h,rgb) uses [cg,rgba,vec,surface] {
    [cg,rgba,rgb] cg(5,rgba(rgb));
    [cg,vec,x,y,w,h,surface] return cg(6,vec(x,surface[1]-y-h,w,h));
}
unverified proc disk(x,y,r,rgb) uses [cg,rgba,vec,surface] {
    [cg,rgba,rgb] cg(5,rgba(rgb));
    [cg,vec,x,y,r,surface] return cg(7,vec(x-r,surface[1]-y-r,r*2,r*2));
}
unverified proc line(x,y,xx,yy,width,rgb) uses [cg,rgba,vec,surface,abiCall,gfx] {
    [cg,rgba,rgb] cg(8,rgba(rgb));
    [cg,vec,width] cg(9,vec(width,0,0,0));
    [cg,vec,x,y,surface] cg(10,vec(x,surface[1]-y,0,0));
    [cg,vec,xx,yy,surface] cg(11,vec(xx,surface[1]-yy,0,0));
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}
unverified proc label(x,y,size,rgb,text) uses [msg,msgV,msg2,ns,classOf,vec,rgba,surface,gfx] {
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msgV,classOf,vec,size] var font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(size,0,0,0));
    [msgV,classOf,rgba,rgb] var ink = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb));
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,ink,gfx] msg2(attrs,"setObject:forKey:",ink,gfx[17]);
    [msgV,ns,text,attrs,vec,x,y,surface,size] return msgV(ns(text),"drawAtPoint:withAttributes:",attrs,0,0,0,vec(x,surface[1]-y-size-4,0,0));
}
unverified proc uiBlit(ptr,x,y) uses [snapshot,abiVec,gfx,surface,vec,releaseImage] {
    [snapshot,ptr] var image = snapshot(ptr,384,384);
    [image] if (!image) { [] return 0; }
    [abiVec,gfx,surface,image,vec,x,y] abiVec(gfx[13],surface[0],image,0,0,0,0,vec(x,surface[1]-y-192,192,192));
    [releaseImage,image] return releaseImage(image);
}

unverified proc beginUI(w,h,scale) uses [surface,newBitmap,cg,vec,abiCall,gfx,msg,msg1,msg2,classOf] {
    [surface,newBitmap,w,h,scale] surface[0] = newBitmap(0,w*scale,h*scale);
    [surface] if (!surface[0]) { [] return 0; }
    [surface,h] surface[1] = h;
    [cg,vec,scale] cg(14,vec(scale,scale,0,0));
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [classOf] var graphics = classOf("NSGraphicsContext");
    [msg,graphics] msg(graphics,"saveGraphicsState");
    [msg1,msg2,graphics,surface] msg1(graphics,"setCurrentContext:",msg2(graphics,"graphicsContextWithCGContext:flipped:",surface[0],0));
    [] return 1;
}
unverified proc finishUI() uses [msg,classOf,abiCall,gfx,surface,msg1,releaseImage] {
    [msg,classOf] msg(classOf("NSGraphicsContext"),"restoreGraphicsState");
    [abiCall,gfx,surface] var image = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [image] if (!image) { [] return 0; }
    [msg1,classOf,image] var ci = msg1(classOf("CIImage"),"imageWithCGImage:",image);
    [releaseImage,image] releaseImage(image);
    [ci] return ci;
}
unverified proc interfaceLayer(w,h,scale) uses [beginUI,drawUI,finishUI,surface,msg] {
    [beginUI,w,h,scale] if (!beginUI(w,h,scale)) { [] return 0; }
    [drawUI,w,h] drawUI(w,h);
    [finishUI] var ci = finishUI();
    [surface] if (surface[2]) { [msg,surface] msg(surface[2],"release"); }
    [surface,msg,ci] surface[2] = msg(ci,"retain");
    [surface] return surface[2];
}
