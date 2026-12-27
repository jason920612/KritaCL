// A two-times sheet. The last 320 logical pixels hold the two square
// thumbnails so all three exports use the same brush and color pipeline.
unverified proc reedsLoad(wet) uses [msg1,classOf,ns,finishStroke,mybCompile,mybDecode,setBrushStyle,myb] {
    [msg1,classOf,ns,wet] var data = msg1(classOf("NSData"),"dataWithContentsOfFile:",
        ns(wet ? "examples/myb/ReedsWet.myb" : "examples/myb/Reeds.myb"));
    [finishStroke,mybCompile,mybDecode,data,setBrushStyle] if (!finishStroke() || !mybCompile(mybDecode(data)) || !setBrushStyle(0)) { [] return 0; }
    [myb,wet] myb[0] = wet ? 2 : 1;
    [] return 1;
}

// Local origin, scale in percent, previous sample, pressure, speed and
// microsecond clock. Cubic curves specify only the tablet's trajectory.
buffer reedsPen[8];
unverified proc reedsAt(x,y,percent) uses [reedsPen] {
    [reedsPen,x] reedsPen[0] = 2*x;
    [reedsPen,y] reedsPen[1] = 2*y;
    [reedsPen,percent] reedsPen[2] = percent;
    [] return 1;
}

unverified proc reedsStart(x,y,r,ink,p,speed) uses [reedsPen,dynEvent,paintDown,myb] {
    [reedsPen,x] reedsPen[3] = reedsPen[0]+x*reedsPen[2]/50;
    [reedsPen,y] reedsPen[4] = reedsPen[1]+y*reedsPen[2]/50;
    [reedsPen,p] reedsPen[5] = p;
    [reedsPen,speed] reedsPen[6] = speed;
    [reedsPen] reedsPen[7] = reedsPen[7]+1000000;
    [dynEvent,p,reedsPen] dynEvent(p,0,0,0,reedsPen[7],1);
    [paintDown,reedsPen,r,ink] paintDown(reedsPen[3],reedsPen[4],(r*reedsPen[2]+25)/50,ink,100,0);
    [myb] return myb[1];
}

unverified proc reedsTurn(x1,y1,x2,y2,x3,y3,p) uses [reedsPen,artPrecision,dynEvent,paintMove] {
    [reedsPen] var x0 = reedsPen[3];
    [reedsPen] var y0 = reedsPen[4];
    [reedsPen,x1] x1 = reedsPen[0]+x1*reedsPen[2]/50;
    [reedsPen,y1] y1 = reedsPen[1]+y1*reedsPen[2]/50;
    [reedsPen,x2] x2 = reedsPen[0]+x2*reedsPen[2]/50;
    [reedsPen,y2] y2 = reedsPen[1]+y2*reedsPen[2]/50;
    [reedsPen,x3] x3 = reedsPen[0]+x3*reedsPen[2]/50;
    [reedsPen,y3] y3 = reedsPen[1]+y3*reedsPen[2]/50;
    [] var t = 1;
    [t] while (t<=64) {
        [t] var u = 64-t;
        [x0,x1,x2,x3,t,u] var x = (x0*u*u*u+3*x1*u*u*t+3*x2*u*t*t+x3*t*t*t+131072)/262144;
        [y0,y1,y2,y3,t,u] var y = (y0*u*u*u+3*y1*u*u*t+3*y2*u*t*t+y3*t*t*t+131072)/262144;
        [artPrecision,x,y,reedsPen] var d = artPrecision(x-reedsPen[3],y-reedsPen[4]);
        [d] if (d) {
            [reedsPen,d] reedsPen[7] = reedsPen[7]+d*1000000/(reedsPen[6]*65536);
            [dynEvent,reedsPen,u,p,t] dynEvent((reedsPen[5]*u+p*t+32)/64,0,0,0,reedsPen[7],1);
            [paintMove,x,y] paintMove(x,y);
            [reedsPen,x] reedsPen[3] = x;
            [reedsPen,y] reedsPen[4] = y;
        }
        [t] t = t+1;
    }
    [reedsPen,p] reedsPen[5] = p;
    [] return 1;
}

unverified proc reedsLift() uses [dynEvent,reedsPen,dynPointer,paintMove,paintUp] {
    [dynEvent,reedsPen] dynEvent(0,0,0,0,reedsPen[7]+1000,1);
    [dynPointer,reedsPen] dynPointer(reedsPen[3],reedsPen[4],0,0,1);
    [paintMove,reedsPen] paintMove(reedsPen[3],reedsPen[4]);
    [paintUp] return paintUp();
}

// Each pair follows the same path. The first pair changes only the
// pressure envelope. In the second only the sample timing changes.
unverified proc reedsCompare() uses [reedsAt,reedsStart,reedsTurn,reedsLift] {
    [] var i = 0;
    [i] while (i<4) {
        [reedsAt,i] reedsAt(196,202+i*118+(i>=2 ? 28 : 0),100);
        [i] if (i<2) {
            [i] var p = i ? 256 : 142;
            [reedsStart] if (!reedsStart(0,21,24,81768,18,130)) { [] return 0; }
            [reedsTurn,p] reedsTurn(56,-7,146,58,213,0,p*5/7);
            [reedsTurn,p] reedsTurn(276,-54,152,-43,146,-7,p);
            [reedsTurn,p] reedsTurn(139,38,305,53,379,4,p*7/9);
            [reedsTurn] reedsTurn(403,-12,434,-36,466,-27,6);
        } else {
            [reedsStart,i] if (!reedsStart(0,36,37,11484709,8,i==2 ? 58 : 1600)) { [] return 0; }
            [reedsTurn] reedsTurn(81,-16,114,-56,196,-8,245);
            [reedsTurn] reedsTurn(265,32,354,38,400,1,236);
            [reedsTurn] reedsTurn(425,-19,426,-37,466,-44,8);
        }
        [reedsLift] if (!reedsLift()) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

// A few tapered pulls of each pigment leave uneven edges for the wet
// brush to pick up. Use the same underpainting at thumbnail size.
unverified proc reedsPigments() uses [reedsStart,reedsTurn,reedsLift] {
    [] var i = 0;
    [i] while (i<15) {
        [i] var color = i<2 ? 16363318 : i<5 ? 15558428 : i<7 ? 13120054 :
            i<10 ? 37248 : i<13 ? 19818 : 1323094;
        [i] var x = 47+i*29;
        [i] var y = 420+(i*41%68)-i*5;
        [i] var tip = 83+(i*41%89)-i*6;
        [reedsStart,x,y,i,color] if (!reedsStart(x,y,34+i*13%14,color,6+i*23%135,110)) { [] return 0; }
        [reedsTurn,x,y,i] reedsTurn(x+14+i*29%52,y-45,x+26+i*23%34,y-117,x+56,y-152,256);
        [reedsTurn,x,tip,i] reedsTurn(x+78,tip+68,x+103,tip+14,x+104+i*37%65,tip,7+i*73%126);
        [reedsLift] if (!reedsLift()) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc reedsBlend() uses [reedsStart,reedsTurn,reedsLift] {
    [reedsStart] if (!reedsStart(86,317,48,16334858,124,115)) { [] return 0; }
    [reedsTurn] reedsTurn(137,255,199,200,279,264,256);
    [reedsTurn] reedsTurn(372,334,439,328,598,191,16);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(540,107,50,271991,165,105)) { [] return 0; }
    [reedsTurn] reedsTurn(427,204,364,219,280,181,256);
    [reedsTurn] reedsTurn(181,136,131,187,13,293,8);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(68,358,46,16756756,98,80)) { [] return 0; }
    [reedsTurn] reedsTurn(177,212,235,315,313,348,255);
    [reedsTurn] reedsTurn(392,381,462,340,561,267,32);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(31,381,26,16772764,42,170)) { [] return 0; }
    [reedsTurn] reedsTurn(193,66,346,415,492,284,193);
    [reedsTurn] reedsTurn(521,264,559,218,606,164,15);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(489,111,6,15397077,18,100)) { [] return 0; }
    [reedsTurn] reedsTurn(335,251,283,115,194,155,241);
    [reedsTurn] reedsTurn(143,175,62,208,17,285,7);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(29,309,10,5112381,2,112)) { [] return 0; }
    [reedsTurn] reedsTurn(100,201,152,121,256,234,216);
    [reedsTurn] reedsTurn(321,305,441,336,607,123,9);
    [reedsLift] return reedsLift();
}

// The dry thumbnail is a small botanical sketch of reeds. Broad
// pressure peaks build the seed head while the leaves lift to a point.
unverified proc reedsDryIcon() uses [reedsAt,reedsStart,reedsTurn,reedsLift] {
    [reedsAt] reedsAt(1482,40,100);
    [reedsStart] if (!reedsStart(38,239,6,147281,198,120)) { [] return 0; }
    [reedsTurn] reedsTurn(75,182,94,142,114,114,189);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(111,119,26,14630410,65,60)) { [] return 0; }
    [reedsTurn] reedsTurn(126,95,143,75,164,53,256);
    [reedsTurn] reedsTurn(181,34,201,25,211,11,10);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(28,232,36,345191,47,125)) { [] return 0; }
    [reedsTurn] reedsTurn(92,173,97,158,151,131,238);
    [reedsTurn] reedsTurn(180,116,221,93,240,60,4);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(34,222,22,165767,5,100)) { [] return 0; }
    [reedsTurn] reedsTurn(70,177,35,140,61,91,250);
    [reedsTurn] reedsTurn(80,64,95,49,101,27,1);
    [reedsLift] if (!reedsLift()) { [] return 0; }
    [reedsStart] if (!reedsStart(44,234,18,345191,9,120)) { [] return 0; }
    [reedsTurn] reedsTurn(104,161,157,207,191,173,228);
    [reedsTurn] reedsTurn(205,159,225,158,231,154,9);
    [reedsLift] return reedsLift();
}

unverified proc reedsTitle(x,text) uses [msg,msgV,msg2,ns,classOf,vec,rgba,surface,gfx] {
    [msgV,classOf,ns,vec] var font = msgV(classOf("NSFont"),"fontWithName:size:",ns("Baskerville-SemiBold"),0,0,0,vec(52,0,0,0));
    [font] if (!font) { [msgV,classOf,vec] font = msgV(classOf("NSFont"),"systemFontOfSize:",0,0,0,0,vec(48,0,0,0)); }
    [msgV,classOf,rgba] var ink = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(1388086));
    [msg,classOf] var attrs = msg(classOf("NSMutableDictionary"),"dictionary");
    [msg2,attrs,font,gfx] msg2(attrs,"setObject:forKey:",font,gfx[16]);
    [msg2,attrs,ink,gfx] msg2(attrs,"setObject:forKey:",ink,gfx[17]);
    [msgV,ns,text,attrs,vec,x,surface] return msgV(ns(text),"drawAtPoint:withAttributes:",attrs,0,0,0,vec(x,surface[1]-91,0,0));
}

unverified proc reedsLegend() uses [reedsTitle,label,rect] {
    [reedsTitle] reedsTitle(59,"Reeds");
    [reedsTitle] reedsTitle(774,"ReedsWet");
    [label] label(62,97,21,4676189,"Press harder for a bolder line. Move faster for a finer one.");
    [label] label(777,97,21,4676189,"Pull wet paint across colors to blend them.");
    [rect] rect(720,48,1,604,14144712);
    [rect] rect(62,393,590,1,14144712);
    [label] label(62,187,22,22368,"Light");
    [label] label(62,305,22,22368,"Firm");
    [label] label(62,451,22,10698785,"Slow");
    [label] label(62,569,22,10698785,"Fast");
    [] return 1;
}

unverified proc reedsExport(sheet,which) uses [beginUI,abiCall,symbol,surface,abiVec,gfx,vec,reedsLegend,finishUI,ns,classOf,msg1,savePNG,releaseImage] {
    [which] var w = which ? 256 : 1440;
    [which] var h = which ? 256 : 700;
    [which] var top = which==2 ? 404 : which==1 ? 40 : 0;
    [beginUI,w,h] if (!beginUI(w,h,1)) { [] return 0; }
    [abiCall,symbol,surface] abiCall(symbol("CGContextSetInterpolationQuality"),surface[0],3,0,0,0,0,0);
    [abiVec,gfx,surface,sheet,vec,which,h,top] abiVec(gfx[13],surface[0],sheet,0,0,0,0,vec(which ? -1482 : 0,h+top-700,1760,700));
    [which] if (!which) { [reedsLegend] reedsLegend(); }
    [abiCall,gfx,surface] var img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [img] if (!img) { [] return 0; }
    [msg1,classOf,ns,which] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns(which==2 ?
        "build/ReedsWet_prev.png" : which==1 ? "build/Reeds_prev.png" : "build/myb.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [ok] return ok;
}

unverified proc mybExample() uses [cocoaInit,msg,classOf,setExtent,graphicsInit,paintInit,bucket,setSmoothLevel,setBrushSymmetry,setPressureCurve,reedsLoad,reedsCompare,reedsDryIcon,reedsAt,reedsPigments,reedsBlend,paper,snapshot,reedsExport,releaseImage] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit,paintInit,bucket] if (!setExtent(3520,1400) || !graphicsInit() || !paintInit() || !bucket(0,0,16513265,100)) { [] return 2; }
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPressureCurve] setPressureCurve(0);
    [reedsLoad,reedsCompare,reedsDryIcon] if (!reedsLoad(0) || !reedsCompare() || !reedsDryIcon()) { [] return 3; }
    [] var i = 0;
    [i] while (i<2) {
        [reedsLoad,i] if (!reedsLoad(i)) { [] return 4; }
        [reedsAt] reedsAt(775,170,100);
        [i,reedsBlend,reedsPigments] if (!(i ? reedsBlend() : reedsPigments())) { [] return 5; }
        [reedsAt] reedsAt(1487,432,40);
        [i,reedsBlend,reedsPigments] if (!(i ? reedsBlend() : reedsPigments())) { [] return 6; }
        [i] i = i+1;
    }
    [snapshot,paper] var sheet = snapshot(paper[0],3520,1400);
    [sheet] if (!sheet) { [] return 7; }
    [reedsExport,sheet] var ok = reedsExport(sheet,0) && reedsExport(sheet,1) && reedsExport(sheet,2);
    [releaseImage,sheet] releaseImage(sheet);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 8;
}
