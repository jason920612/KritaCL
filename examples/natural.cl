// Synthetic tablet samples, in document pixels and pressure units of
// 1/256. Every mark, including each filled silhouette, is a brush stroke.
unverified proc studySine(angle,amplitude) uses [affineSin] {
    [affineSin,angle,amplitude] return affineSin(angle)*amplitude/16777216;
}

// Close each outline on lift. The overlap makes the fill opacity visible.
unverified proc studyHills(x,y) uses [artSet,setPenPressure,studySine,paintDown,paintMove,paintUp] {
    [artSet] if (!artSet(7,0,0) || !artSet(7,1,88) || !artSet(7,2,12)) { [] return 0; }
    [setPenPressure] setPenPressure(256);
    [paintDown,x,y] paintDown(x+81,y-35,5,14635829,100,0);
    [] var t = 6;
    [t] while (t<360) {
        [paintMove,x,y,studySine,t] paintMove(x+45+studySine(t+90,36),y-35+studySine(t,36));
        [t] t = t+6;
    }
    [paintUp] if (!paintUp()) { [] return 0; }
    [paintDown,x,y] paintDown(x-216,y+55,5,9881273,100,0);
    [paintMove,x,y] paintMove(x-117,y-18);
    [paintMove,x,y] paintMove(x-89,y+1);
    [paintMove,x,y] paintMove(x-18,y-64);
    [paintMove,x,y] paintMove(x+118,y+55);
    [paintUp] if (!paintUp()) { [] return 0; }
    [paintDown,x,y] paintDown(x-76,y+55,5,4098692,100,0);
    [paintMove,x,y] paintMove(x+86,y-37);
    [paintMove,x,y] paintMove(x+135,y+9);
    [paintMove,x,y] paintMove(x+159,y-3);
    [paintMove,x,y] paintMove(x+216,y+55);
    [paintUp] if (!paintUp()) { [] return 0; }
    [paintDown,x,y] paintDown(x-216,y+55,5,2440803,100,0);
    [paintMove,x,y] paintMove(x-143,y+10);
    [paintMove,x,y] paintMove(x-91,y+19);
    [paintMove,x,y] paintMove(x-63,y+9);
    [paintMove,x,y] paintMove(x+116,y+55);
    [paintUp] return paintUp();
}

unverified proc naturalStudy(kind,cx,cy) uses [artReset,artUse,artSet,studyHills,studySine,setPenPressure,paintDown,paintMove,paintUp] {
    [artReset,kind,artUse] if (!artReset(kind) || !artUse(kind)) { [] return 0; }
    [kind] if (kind==7) { [studyHills,cx,cy] return studyHills(cx,cy); }
    [kind,artSet] if (kind==1 && !artSet(1,0,18)) { [] return 0; }
    [kind,artSet] if (kind==2 && !artSet(2,1,11)) { [] return 0; }
    [kind,artSet] if (kind==3 && (!artSet(3,0,2) || !artSet(3,1,80) || !artSet(3,2,92))) { [] return 0; }
    [kind,artSet] if (kind==4 && (!artSet(4,0,2) || !artSet(4,1,28) || !artSet(4,2,65))) { [] return 0; }
    [kind,artSet] if (kind==5 && (!artSet(5,0,68) || !artSet(5,1,42))) { [] return 0; }
    [kind,artSet] if (kind==6 && !artSet(6,0,15)) { [] return 0; }
    [kind] var ink = kind==1 ? 1338481 : kind==2 ? 12145204 : kind==3 ? 3425387 :
        kind==4 ? 9187684 : kind==5 ? 2906515 : kind==6 ? 3702891 : 13189943;
    [kind] var r = kind==1 ? 47 : kind==2 ? 61 : kind==3 ? 10 : kind==4 ? 30 : kind==5 ? 39 : kind==6 ? 43 : 36;
    [] var t = 0;
    [t] while (t<=240) {
        [t] var x = (t-120)*7/4;
        [] var y = 0;
        [] var pressure = 256;
        [kind] if (kind==1) {
            [t,studySine] y = 45-t*3/8-studySine(t*3/2,32);
            [studySine,t] pressure = 36+studySine(t*3/4,207);
        }
        // Cross the second hatch threshold partway into the mark.
        [kind] if (kind==2) {
            [t] x = (t-120)*7/5-13;
            [t,studySine] y = 23-t/8+studySine(t*3/2,11);
            [t] pressure = 110+t*146/240;
        }
        // The turns approach earlier samples so Sketch can bridge them.
        [kind] if (kind==3) {
            [t,studySine] x = (t-120)*7/4-studySine(t*9,studySine(t*3/4,17)+13);
            [t,studySine] y = studySine(t*9+90,studySine(t*3/4,51)+11)-studySine(t*3/2,20);
        }
        [kind] if (kind==4) {
            [t,studySine] x = (t-120)*7/4+studySine(t*3,24);
            [t,studySine] y = studySine(t*3+180,62);
        }
        // Reverse horizontal travel twice to show the spring rounding each loop.
        [kind] if (kind==5) {
            [t,studySine] x = (t-120)*7/4+studySine(t*3,85);
            [t,studySine] y = studySine(t*3+90,54)-studySine(t*3/2,15)+6;
            [t,studySine] pressure = 155-studySine(t*3,93);
        }
        [kind] if (kind==6) {
            [t] x = (t-120)*3/2-11;
            [t] y = t<80 ? 62-t : t<140 ? t-98 : t<220 ? 182-t : -38;
            [t] pressure = 72+t*3/4;
        }
        [kind] if (kind==8) {
            [t,studySine] y = studySine(t*3/2,42);
            [t,studySine] pressure = 24+studySine(t*3/4,226);
        }
        [setPenPressure,pressure] setPenPressure(pressure);
        [t] if (!t) { [paintDown,cx,x,cy,y,r,ink] paintDown(cx+x,cy+y,r,ink,100,0); }
        else { [paintMove,cx,x,cy,y] paintMove(cx+x,cy+y); }
        [t] t = t+1;
    }
    [paintUp] return paintUp();
}

unverified proc naturalExample() uses [cocoaInit,msg,classOf,setExtent,graphicsInit,paintInit,bucket,setSmoothLevel,setBrushSpacing,naturalStudy,beginUI,snapshot,paper,abiVec,gfx,surface,vec,releaseImage,rect,label,abiCall,finishUI,msg1,ns,savePNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit,paintInit,bucket] if (!setExtent(1600,880) || !graphicsInit() || !paintInit() || !bucket(0,0,16578548,100)) { [] return 2; }
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSpacing] setBrushSpacing(0);
    [] var i = 0;
    [i] while (i<8) {
        [naturalStudy,i] if (!naturalStudy(i+1,506+i%2*770,110+i/2*220)) { [i] return 10+i; }
        [i] i = i+1;
    }
    [beginUI] if (!beginUI(1600,880,1)) { [] return 3; }
    [snapshot,paper] var img = snapshot(paper[0],1600,880);
    [img] if (!img) { [finishUI] finishUI(); [] return 4; }
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1600,880));
    [releaseImage,img] releaseImage(img);
    [rect] rect(800,42,1,796,14276822);
    [] i = 0;
    [i] while (i<8) {
        [i] var left = 58+i%2*800;
        [i] var top = i/2*220;
        [i] if (i && !(i%2)) { [rect,top] rect(54,top,1492,1,14276822); }
        [label,left,top,i] label(left,top+72,30,1779251,i==0 ? "Bristle" : i==1 ? "Hatching" : i==2 ? "Sketch" :
            i==3 ? "Curve" : i==4 ? "Dyna" : i==5 ? "Grid" : i==6 ? "Shape" : "Quick");
        [label,left,top,i] label(left+1,top+118,19,5595243,i==0 ? "Dry strands" : i==1 ? "Pressure shading" : i==2 ? "Linked lines" :
            i==3 ? "Trailing arcs" : i==4 ? "Spring motion" : i==5 ? "Spaced tiles" : i==6 ? "Layered fills" : "Round taper");
        [i] i = i+1;
    }
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [img] if (!img) { [] return 4; }
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/natural.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
