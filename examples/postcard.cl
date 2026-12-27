// Travel journal · Postcard. Last Light is printed at its original size
// on a separate layer. Disable Perspective to lay the print flat, or
// paint on Late afternoon to change the warmth of the light.
unverified proc postLocal(x,y,turn) uses [abiCall,gfx,surface,abiVec,symbol,vec,qvec] {
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiVec,symbol,surface,vec,x,y] abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(x,1080-y,0,0));
    [abiVec,symbol,surface,qvec,turn] abiVec(symbol("CGContextRotateCTM"),surface[0],0,0,0,0,0,qvec(-turn,0,0,0));
    [abiVec,symbol,surface,vec] return abiVec(symbol("CGContextTranslateCTM"),surface[0],0,0,0,0,0,vec(0,-1080,0,0));
}
unverified proc postPop() uses [abiCall,gfx,surface] {
    [abiCall,gfx,surface] return abiCall(gfx[20],surface[0],0,0,0,0,0,0);
}

// A transparency layer casts one soft shadow for the entire silhouette.
unverified proc postShadow(dx,dy,blur,alpha) uses [abiCall,gfx,surface,abiVec,symbol,qvec,vec] {
    [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
    [abiVec,symbol,qvec,alpha] var tint = abiVec(symbol("CGColorCreateGenericRGB"),0,0,0,0,0,0,qvec(65,40,23,alpha));
    [abiVec,symbol,surface,tint,vec,dx,dy,blur] abiVec(symbol("CGContextSetShadowWithColor"),surface[0],tint,0,0,0,0,vec(dx,-dy,blur,0));
    [abiCall,symbol,tint] abiCall(symbol("CGColorRelease"),tint,0,0,0,0,0,0);
    [abiCall,symbol,surface] return abiCall(symbol("CGContextBeginTransparencyLayer"),surface[0],0,0,0,0,0,0);
}
unverified proc postEndShadow() uses [abiCall,symbol,surface,postPop] {
    [abiCall,symbol,surface] abiCall(symbol("CGContextEndTransparencyLayer"),surface[0],0,0,0,0,0,0);
    [postPop] return postPop();
}
unverified proc postMove(x,y) uses [cg,vec] {
    [cg,vec,x,y] return cg(10,vec(x,1080-y,0,0));
}
unverified proc postPoint(x,y) uses [cg,vec] {
    [cg,vec,x,y] return cg(11,vec(x,1080-y,0,0));
}
unverified proc postCurve(a,b,c,d,x,y) uses [abiCurve,gfx,surface] {
    [abiCurve,gfx,surface,a,b,c,d,x,y] return abiCurve(gfx[25],surface[0],256*a,256*(1080-b),256*c,256*(1080-d),256*x,256*(1080-y));
}
unverified proc postFill(ink) uses [cg,rgba,abiCall,gfx,surface] {
    [cg,rgba,ink] cg(5,rgba(ink));
    [abiCall,gfx,surface] abiCall(gfx[26],surface[0],0,0,0,0,0,0);
    [abiCall,gfx,surface] return abiCall(gfx[27],surface[0],0,0,0,0,0,0);
}
unverified proc postStroke(ink,width) uses [cg,rgba,qvec,abiCall,gfx,surface] {
    [cg,rgba,ink] cg(8,rgba(ink));
    [cg,qvec,width] cg(9,qvec(width,0,0,0));
    [abiCall,gfx,surface] return abiCall(gfx[12],surface[0],0,0,0,0,0,0);
}
unverified proc postType(x,y,size,face,ink,text) uses [msgV,classOf,ns,vec,rgba,msg,msg2,gfx] {
    [msgV,classOf,ns,face,vec,size] var font = msgV(classOf("NSFont"),"fontWithName:size:",ns(face),0,0,0,vec(size,0,0,0));
    [font] if (!font) { [msgV,classOf,vec,size] font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(size,0,0,0)); }
    [msgV,classOf,rgba,ink] var color = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(ink));
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,color,gfx] msg2(attrs,"setObject:forKey:",color,gfx[17]);
    [msgV,ns,text,attrs,vec,x,y,size] return msgV(ns(text),"drawAtPoint:withAttributes:",attrs,0,0,0,vec(x,1080-y-size-4,0,0));
}

// Vary all three color channels by the same amount. Leave antialiased
// edges and translucent shadows premultiplied and intact.
unverified proc postGrain(ptr,amount) uses [load32,beaconRand,uiClamp,store32] {
    [] var i = 0;
    [i] while (i<1536*1080*4) {
        [load32,ptr,i] var p = load32(ptr,i);
        [p] if (p>=4278190080) {
            [beaconRand,amount] var d = beaconRand(amount+1)+beaconRand(amount+1)-amount;
            [uiClamp,p,d] var r = uiClamp(p/65536%256+d,0,255);
            [uiClamp,p,d] var g = uiClamp(p/256%256+d,0,255);
            [uiClamp,p,d] var b = uiClamp(p%256+d,0,255);
            [store32,ptr,i,r,g,b] store32(ptr,i,4278190080+r*65536+g*256+b);
        }
        [i] i = i+4;
    }
    [] return 1;
}

unverified proc postDesk() uses [rect,brushMix,beaconRand,beaconAlpha,line] {
    [] var y = 0;
    [y] while (y<1080) {
        [rect,y,brushMix] rect(0,y,1536,1,brushMix(16116955,14206381,y*255/1080)%16777216);
        [y] y = y+1;
    }
    [] var i = 44000;
    [i] while (i) {
        [beaconRand] var x = beaconRand(1536);
        [beaconRand] y = beaconRand(1080);
        [beaconAlpha,beaconRand] beaconAlpha(5+beaconRand(13));
        [line,x,y,beaconRand,i] line(x,y,x+1+beaconRand(9),y+beaconRand(5)-2,1,i%2 ? 9005638 : 16777206);
        [i] i = i-1;
    }
    [beaconAlpha] return beaconAlpha(256);
}

// Airmail envelope turned seven degrees clockwise. The perforated stamp
// and the cancellation remain on their own paint layer.
unverified proc postLetter() uses [postLocal,postShadow,rect,postEndShadow,beginOverlayClip,line,endOverlayClip,postPop] {
    [postLocal] postLocal(1240,267,34);
    [postShadow] postShadow(4,10,23,84);
    [rect] rect(-704,0,966,662,11836025);
    [rect] rect(-704,0,966,660,16511193);
    [postEndShadow] postEndShadow();
    [beginOverlayClip] beginOverlayClip(-700,424,958,652);
    [] var i = -720;
    [i] while (i<280) {
        [i] var ink = (i+720)%96 ? 12211526 : 4219253;
        [line,i,ink] line(i+18,0,i,21,18,ink);
        [line,i,ink] line(i+18,638,i,659,18,ink);
        [i] i = i+48;
    }
    [] i = 6;
    [i] while (i<660) {
        [line,i] line(237,i+20,260,i,18,(i-6)%96 ? 4219253 : 12211526);
        [i] i = i+48;
    }
    [endOverlayClip] endOverlayClip();
    [rect] rect(-678,23,917,614,16511193);
    [rect] rect(239,23,1,614,15128508);
    [] i = 337;
    [i] while (i<590) {
        [line,i] line(-240,i,187,i,1,13023648);
        [i] i = i+51;
    }
    [postPop] return postPop();
}

unverified proc postStamp() uses [postLocal,postShadow,rect,disk,postEndShadow,beaconRand,line,postMove,postPoint,postFill,postType,postPop,beaconAlpha,cg,vec,postStroke,postCurve] {
    [postLocal] postLocal(1240,267,34);
    [postLocal] postLocal(61,40,-9);
    [postShadow] postShadow(1,2,4,75);
    [rect] rect(0,0,152,193,16776690);
    [] var i = 4;
    [i] while (i<193) {
        [i] if (i<152) {
            [disk,i] disk(i,0,4,16776690);
            [disk,i] disk(i,193,4,16776690);
        }
        [disk,i] disk(0,i,4,16776690);
        [disk,i] disk(152,i,4,16776690);
        [i] i = i+8;
    }
    [postEndShadow] postEndShadow();
    [rect] rect(8,8,136,177,10699570);
    [rect] rect(10,10,132,173,16773319);
    [rect] rect(13,13,126,167,14313544);
    [disk] disk(91,74,35,16770464);
    [rect] rect(13,108,126,72,3696245);
    [] i = 0;
    [i] while (i<55) {
        [beaconRand] var x = 18+beaconRand(104);
        [beaconRand] var y = 112+beaconRand(44);
        [line,x,y,beaconRand,i] line(x,y,x+2+beaconRand(12),y,1,i%3 ? 6394519 : 16764805);
        [i] i = i+1;
    }
    [line] line(75,55,75,122,2,6503736);
    [postMove] postMove(70,64);
    [postPoint] postPoint(70,113);
    [postPoint] postPoint(32,113);
    [postFill] postFill(16772564);
    [postMove] postMove(79,72);
    [postPoint] postPoint(111,113);
    [postPoint] postPoint(79,113);
    [postFill] postFill(16766327);
    [postMove] postMove(27,117);
    [postPoint] postPoint(121,117);
    [postPoint] postPoint(110,129);
    [postPoint] postPoint(43,129);
    [postFill] postFill(2239558);
    [line] line(39,120,113,120,2,15630419);
    [postType] postType(21,14,35,"Baskerville-Bold",16774617,"25");
    [postType] postType(33,157,14,"AvenirNext-DemiBold",16774364,"P O S T E S");
    [postPop] postPop();
    [postLocal] postLocal(134,253,-89);
    [beaconAlpha] beaconAlpha(205);
    [] var ink = 3555914;
    [cg,vec] cg(23,vec(-67,1080-67,134,134));
    [postStroke,ink] postStroke(ink,810);
    [cg,vec] cg(23,vec(-61,1080-61,122,122));
    [postStroke,ink] postStroke(ink,300);
    [line,ink] line(-54,-21,54,-21,2,ink);
    [line,ink] line(-54,21,54,21,2,ink);
    [postType,ink] postType(-45,-10,16,"Courier-Bold",ink,"14 AUG 62");
    [postType,ink] postType(-35,-44,13,"AvenirNext-DemiBold",ink,"P A C I F I C");
    [postType,ink] postType(-26,25,17,"Baskerville-Bold",ink,"★  ★  ★");
    [] i = -32;
    [i] while (i<33) {
        [postMove,i] postMove(69,i);
        [postCurve,i] postCurve(84,i+17,104,i-18,121,i);
        [postStroke,ink] postStroke(ink,660);
        [i] i = i+16;
    }
    [beaconAlpha] beaconAlpha(256);
    [postPop] postPop();
    [postPop] return postPop();
}

// Pressed eucalyptus. Each leaf has a lighter shoulder, a curved
// midrib and a few translucent side veins.
unverified proc postLeaf(x,y,turn,w,h,ink) uses [postLocal,postMove,postCurve,postFill,beaconAlpha,postStroke,line,postPop] {
    [postLocal,x,y,turn] postLocal(x,y,turn);
    [postMove] postMove(0,0);
    [postCurve,w,h] postCurve(w/5,-h,w,-h,w,0);
    [postCurve,w,h] postCurve(w,h*2/3,w/4,h,0,0);
    [postFill,ink] postFill(ink);
    [beaconAlpha] beaconAlpha(50);
    [postMove] postMove(0,0);
    [postCurve,w,h] postCurve(w/5,-h,w,-h,w,0);
    [postCurve,w,h] postCurve(w*2/3,-h/4,w/4,h/3,0,0);
    [postFill] postFill(16247224);
    [beaconAlpha] beaconAlpha(104);
    [postMove] postMove(-5,0);
    [postCurve,w,h] postCurve(w/4,h/3,w*2/3,-h/4,w-4,0);
    [postStroke] postStroke(15918508,351);
    [beaconAlpha] beaconAlpha(35);
    [] var j = 2;
    [j] while (j<9) {
        [w,j] var k = w*j/11;
        [line,k,w,h,j] line(k,0,k+w/8,h*(12-j)/16,1,16049342);
        [line,k,w,h,j] line(k,0,k+w/8,-h*(12-j)/16,1,3754814);
        [j] j = j+1;
    }
    [postPop] return postPop();
}

unverified proc postLeaves() uses [postShadow,postMove,postCurve,postStroke,postLeaf,postEndShadow] {
    [postShadow] postShadow(6,14,18,103);
    [postMove] postMove(-18,273);
    [postCurve] postCurve(103,89,218,95,395,-26);
    [postStroke] postStroke(7692611,1152);
    [postMove] postMove(42,198);
    [postCurve] postCurve(76,130,53,39,84,-23);
    [postStroke] postStroke(7562828,601);
    [postMove] postMove(104,147);
    [postCurve] postCurve(177,103,286,176,398,69);
    [postStroke] postStroke(8352077,561);
    [postMove] postMove(170,116);
    [postCurve] postCurve(187,103,210,35,193,-23);
    [postStroke] postStroke(9204815,731);
    [postLeaf] postLeaf(20,224,-452,122,41,4680021);
    [postLeaf] postLeaf(56,169,-648,105,37,5535079);
    [postLeaf] postLeaf(61,128,-308,108,46,4088910);
    [postLeaf] postLeaf(67,80,-625,106,40,2707009);
    [postLeaf] postLeaf(69,52,-223,95,29,7836534);
    [postLeaf] postLeaf(103,148,-381,96,40,3168072);
    [postLeaf] postLeaf(164,120,-577,114,43,5470821);
    [postLeaf] postLeaf(189,72,-298,84,29,8231536);
    [postLeaf] postLeaf(202,41,-576,82,33,4811096);
    [postLeaf] postLeaf(233,89,-335,105,35,4286034);
    [postLeaf] postLeaf(304,42,-98,111,36,5733988);
    [postLeaf] postLeaf(177,133,114,121,45,3167556);
    [postLeaf] postLeaf(242,133,-137,91,36,5995360);
    [postLeaf] postLeaf(310,117,19,102,30,6916202);
    [postLeaf] postLeaf(361,100,-160,111,33,5075035);
    [postLeaf] postLeaf(104,147,153,101,39,4484438);
    [postLeaf] postLeaf(48,189,83,145,52,3234636);
    [postLeaf] postLeaf(13,234,319,118,44,4945504);
    [postEndShadow] return postEndShadow();
}

unverified proc postPencil() uses [postShadow,postLocal,postMove,postPoint,postFill,rect,postCurve,line,postType,postPop,postEndShadow] {
    [postShadow] postShadow(6,13,19,121);
    [postLocal] postLocal(1084,1036,-115);
    [postMove] postMove(0,0);
    [postPoint] postPoint(90,-21);
    [postPoint] postPoint(101,21);
    [postFill] postFill(13541738);
    [postMove] postMove(0,0);
    [postPoint] postPoint(90,-21);
    [postPoint] postPoint(104,-8);
    [postFill] postFill(15980187);
    [postMove] postMove(0,0);
    [postPoint] postPoint(95,7);
    [postPoint] postPoint(101,21);
    [postFill] postFill(9855294);
    [postMove] postMove(0,0);
    [postPoint] postPoint(21,-5);
    [postPoint] postPoint(23,5);
    [postFill] postFill(3290428);
    [rect] rect(97,-21,520,42,2113085);
    [postMove] postMove(87,-21);
    [postCurve] postCurve(97,-20,102,-13,85,-7);
    [postPoint] postPoint(617,-7);
    [postPoint] postPoint(617,-21);
    [postFill] postFill(5337964);
    [postMove] postMove(85,-7);
    [postCurve] postCurve(96,-3,99,3,83,7);
    [postPoint] postPoint(617,7);
    [postPoint] postPoint(617,-7);
    [postFill] postFill(2838861);
    [postMove] postMove(83,7);
    [postCurve] postCurve(100,8,105,16,92,21);
    [postPoint] postPoint(617,21);
    [postPoint] postPoint(617,7);
    [postFill] postFill(1650481);
    [line] line(94,-8,616,-8,1,9611156);
    [line] line(92,7,616,7,1,2309177);
    [postType] postType(132,-7,12,"Baskerville-SemiBold",15979155,"2B   •   F I N E   G R A P H I T E");
    [rect] rect(350,-21,5,42,13738838);
    [rect] rect(359,-21,2,42,13738838);
    [rect] rect(350,-21,5,13,16770726);
    [rect] rect(359,-21,2,13,16770726);
    [postPop] postPop();
    [postEndShadow] return postEndShadow();
}

unverified proc postPrint(image) uses [postShadow,rect,postEndShadow,abiVec,gfx,surface,vec,postType,line,disk] {
    [postShadow] postShadow(8,21,34,116);
    [rect] rect(156,109,1224,864,11573886);
    [postEndShadow] postEndShadow();
    [postShadow] postShadow(2,4,7,138);
    [rect] rect(156,109,1224,864,12496789);
    [postEndShadow] postEndShadow();
    [rect] rect(156,109,1224,862,16776692);
    [abiVec,gfx,surface,image,vec] abiVec(gfx[13],surface[0],image,0,0,0,0,vec(192,167,1152,768));
    [postType] postType(685,930,20,"Baskerville-SemiBold",4740455,"L A S T    L I G H T");
    [line] line(520,942,649,942,1,11310200);
    [line] line(887,942,1016,942,1,11310200);
    [disk] disk(658,942,3,11364677);
    [disk] disk(878,942,3,11364677);
    [] return 1;
}

unverified proc postLayer(i,name,image) uses [layerAdd,editablePlane,editBegin,planeAt,surface,newBitmap,classOf,msg,msg1,msg2,abiCall,gfx,postDesk,postLetter,postStamp,postPrint,postPencil,postLeaves,postGrain,docTiles,putSlotTag,editTiles,editCommit,installLayerName,ns] {
    [i,layerAdd] if (i && !layerAdd()) { [] return 0; }
    [editablePlane] var p = editablePlane();
    [p] if (p<0) { [] return 0; }
    [editBegin,p] editBegin(p);
    [planeAt,p] var ptr = planeAt(p);
    [surface,newBitmap,ptr] surface[0] = newBitmap(ptr,1536,1080);
    [surface] if (!surface[0]) { [] return 0; }
    [surface] surface[1] = 1080;
    [classOf] var graphics = classOf("NSGraphicsContext");
    [msg,graphics] msg(graphics,"saveGraphicsState");
    [msg1,graphics,msg2,surface] msg1(graphics,"setCurrentContext:",msg2(graphics,"graphicsContextWithCGContext:flipped:",surface[0],0));
    [abiCall,gfx,surface] abiCall(gfx[15],surface[0],1,0,0,0,0,0);
    [i] if (i==0) { [postDesk] postDesk(); }
    [i] if (i==1) { [postLetter] postLetter(); }
    [i] if (i==2) { [postStamp] postStamp(); }
    [i] if (i==3) { [postPrint,image] postPrint(image); }
    [i] if (i==4) { [postPencil] postPencil(); }
    [i] if (i==5) { [postLeaves] postLeaves(); }
    [msg,graphics] msg(graphics,"restoreGraphicsState");
    [abiCall,gfx,surface] abiCall(gfx[2],surface[0],0,0,0,0,0,0);
    [surface] surface[0] = 0;
    [postGrain,ptr,i] postGrain(ptr,i==0 ? 13 : i==3 ? 7 : 10);
    [docTiles] var t = docTiles();
    [t] while (t) {
        [t] t = t-1;
        [putSlotTag,p,t] putSlotTag(p,t,1);
        [editTiles,t] editTiles[t] = 1;
    }
    [editCommit,installLayerName,i,ns,name] return editCommit(0) && installLayerName(i,ns(name));
}

// The gradient is a real 8-bit selection confined to the printed image.
// The filter acts on the original ink before the paper is projected.
unverified proc postLight(spec) uses [memAlloc,docBytes,maskByte,uiClamp,applyMask,store64,matteEffectCommit,layerSlot,ns,resetSelection] {
    [memAlloc,docBytes] var map = memAlloc(docBytes()/4+4);
    [map] if (!map) { [] return 0; }
    [] var y = 145;
    [y] while (y<913) {
        [] var x = 192;
        [x] while (x<1344) {
            [maskByte,map,y,x,uiClamp] maskByte(map,y*1536+x,uiClamp(373-(x+y)/5,0,255));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [applyMask,map] if (!applyMask(map,0)) { [] return 0; }
    [store64,spec] store64(spec,1);
    [store64,spec] store64(spec+8,5);
    [store64,spec] store64(spec+16,142);
    [store64,spec] store64(spec+24,108);
    [store64,spec] store64(spec+32,83);
    [store64,spec] store64(spec+80,66);
    [matteEffectCommit,layerSlot,spec,ns] var ok = matteEffectCommit(layerSlot(3),-1,spec,ns("斜陽 · Late afternoon"),1);
    [resetSelection] resetSelection();
    [ok] return ok;
}

unverified proc postTilt(spec) uses [store64,matteEffectCommit,layerSlot,ns] {
    [store64,spec] store64(spec,2);
    [store64,spec] store64(spec+8,-78);
    [store64,spec] store64(spec+16,-9);
    [store64,spec] store64(spec+24,94);
    [store64,spec] store64(spec+32,94);
    [store64,spec] store64(spec+40,-6);
    [store64,spec] store64(spec+48,-2);
    [store64,spec] store64(spec+56,1);
    [store64,spec] store64(spec+64,-1);
    [store64,spec] store64(spec+72,1);
    [matteEffectCommit,layerSlot,spec,ns] return matteEffectCommit(layerSlot(3),-1,spec,ns("透視 · Perspective"),1);
}

unverified proc postBuild(image,spec) uses [beaconSeed,createCanvas,postLayer,layerSelect,postLight,postTilt] {
    [beaconSeed] beaconSeed[0] = 141962;
    [createCanvas,postLayer,image,layerSelect,postLight,spec,postTilt] return createCanvas(1536,1080,1) && postLayer(0,"暖紙 · Paper",0) &&
        postLayer(1,"航空信 · Airmail",0) && postLayer(2,"郵票與郵戳 · Postage",0) &&
        postLayer(3,"明信片 · Postcard",image) && postLayer(4,"鉛筆 · Pencil",0) &&
        postLayer(5,"尤加利葉 · Eucalyptus",0) && layerSelect(3) &&
        postLight(spec) && postTilt(spec+96);
}

unverified proc postCheck(spec,merged,source) uses [layerSlot,matteList,docWidth,docHeight,layerCount,layerActive,matteCount,matteActive,matteEnabled,oraIs,matteTitle,load32,mattePixels,abiCall,symbol,matteRow,paper,msg,docBytes,layerRead] {
    [layerSlot] var p = layerSlot(3);
    [matteList,p] var list = matteList(p);
    [docWidth,docHeight,layerCount,layerActive,list,matteCount,p,matteActive,matteEnabled,oraIs,matteTitle,load32,mattePixels,abiCall,symbol,spec,matteRow,paper,msg,merged,docBytes] if (docWidth()!=1536 || docHeight()!=1080 || layerCount()!=6 || layerActive()!=3 ||
        !list || matteCount(p)!=2 || matteActive(p)!=1 || !matteEnabled(p,0) || !matteEnabled(p,1) ||
        !oraIs(matteTitle(p,0),"斜陽 · Late afternoon") || !oraIs(matteTitle(p,1),"透視 · Perspective") ||
        load32(mattePixels(p,0),500*1536+500)%256!=173 ||
        abiCall(symbol("memcmp"),spec,matteRow(list,0)+128,96,0,0,0,0) ||
        abiCall(symbol("memcmp"),spec+96,matteRow(list,1)+128,96,0,0,0,0) ||
        abiCall(symbol("memcmp"),paper[0],msg(merged,"bytes"),docBytes(),0,0,0,0)) { [] return 0; }
    [layerRead] var restored = layerRead(3);
    [restored,abiCall,symbol,msg,source,docBytes] return restored && !abiCall(symbol("memcmp"),restored,msg(source,"bytes"),docBytes(),0,0,0,0);
}

unverified proc postcardExample() uses [cocoaInit,msg,classOf,graphicsInit,paintInit,controlInit,beaconBuild,msg2,paper,docBytes,snapshot,msg1,postBuild,releaseImage,ns,savePNG,oraRender,layerRead,saveORA,createCanvas,loadORA,postCheck] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1340,816);
    [beaconBuild] if (!beaconBuild()) { [] return 3; }
    // Keep the image data alive across replacement of the source canvas.
    [msg2,classOf,paper,docBytes] var card = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [card] if (!card) { [] return 4; }
    [snapshot,msg,card] var artwork = snapshot(msg(card,"bytes"),1152,768);
    [artwork] if (!artwork) { [] return 4; }
    [msg,msg1,classOf] var spec = msg(msg1(classOf("NSMutableData"),"dataWithLength:",192),"mutableBytes");
    [spec,postBuild,artwork] var ok = spec && postBuild(artwork,spec);
    [releaseImage,artwork] releaseImage(artwork);
    [ok] if (!ok) { [] return 5; }
    [msg1,classOf,ns] var png = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/postcard.png"));
    [msg1,classOf,ns] var ora = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/postcard.ora"));
    [snapshot,paper] var image = snapshot(paper[0],1536,1080);
    [image] if (!image) { [] return 6; }
    [msg1,classOf,ns] var small = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/postcard-small.png"));
    [savePNG,image,png,msg2,oraRender,small] ok = savePNG(image,png) && msg2(oraRender(image,1024,720),"writeToURL:atomically:",small,1);
    [releaseImage,image] releaseImage(image);
    [ok] if (!ok) { [] return 7; }
    [msg2,classOf,paper,docBytes] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],docBytes());
    [layerRead] var raw = layerRead(3);
    [raw] if (!raw) { [] return 8; }
    [msg2,classOf,raw,docBytes] var source = msg2(classOf("NSData"),"dataWithBytes:length:",raw,docBytes());
    [saveORA,ora] if (!saveORA(ora)) { [] return 9; }
    [createCanvas,loadORA,ora,postCheck,spec,merged,source] if (!createCanvas(4,4,1) || !loadORA(ora) || !postCheck(spec,merged,source)) { [] return 10; }
    [msg,pool] msg(pool,"drain");
    [] return 0;
}
