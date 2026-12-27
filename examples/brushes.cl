// Three studies of one form, painted by the same engines as the canvas.
// A simulated 30 Hz clock keeps the airbrush deposits reproducible.
unverified proc airHold(x,y,r,color,opacity,ticks) uses [paintDown,sprayTick,paintUp] {
    [paintDown,x,y,r,color,opacity] paintDown(x,y,r,color,opacity,0);
    [] var i = 0;
    [i,ticks] while (i<=ticks) {
        [sprayTick,i] sprayTick(1000000000+i*33333333);
        [i] i = i+1;
    }
    [paintUp] return paintUp();
}

unverified proc studyStroke(x,y,u,v,r,color,opacity) uses [paintDown,paintMove,paintUp] {
    [paintDown,x,y,r,color,opacity] paintDown(x,y,r,color,opacity,0);
    [paintMove,u,v] paintMove(u,v);
    [paintUp] return paintUp();
}

unverified proc airStudy() uses [shapeDraw,setBrushStyle,setSprayFlow,selectEllipse,studyStroke,airHold,deselect] {
    [setBrushStyle] setBrushStyle(5);
    [setSprayFlow] setSprayFlow(48);
    [shapeDraw] shapeDraw(9,115,90,395,370,0,16745035,100);
    [selectEllipse] selectEllipse(115,90,395,370);
    [studyStroke] studyStroke(158,351,378,172,100,15480150,94);
    [studyStroke] studyStroke(178,366,320,337,95,10494818,78);
    [studyStroke] studyStroke(233,379,398,232,100,10494818,96);
    [studyStroke] studyStroke(268,385,395,276,90,5315163,96);
    [airHold] airHold(342,307,97,5315163,68,8);
    [airHold] airHold(407,301,80,16749684,72,4);
    [airHold] airHold(293,373,66,15480150,82,5);
    [studyStroke] studyStroke(135,213,239,108,100,16764517,98);
    [airHold] airHold(195,165,93,16773292,98,8);
    [airHold] airHold(184,157,53,16775389,96,7);
    [deselect] deselect();
    [] var i = 0;
    [i] while (i<5) {
        [airHold,i] airHold(99+78*i,441,44,15480150,100,i*i);
        [i] i = i+1;
    }
    [] return 1;
}

// Build curved bands of pigment, then drag through their boundaries.
unverified proc river(offset,r,color,start,end,opacity) uses [affineSin,paintDown,paintMove,paintUp] {
    [start] var x = start;
    [start,end] var delta = start<end ? 4 : -4;
    [x,end,delta] while ((x-end)*delta<=0) {
        [offset,x,affineSin] var y = 237+offset-(x-720)/4+33*affineSin(x*3/2+150)/16777216;
        [x,start] if (x==start) { [paintDown,x,y,r,color,opacity] paintDown(x,y,r,color,opacity,0); }
        else { [paintMove,x,y] paintMove(x,y); }
        [x,delta] x = x+delta;
    }
    [paintUp] return paintUp();
}

unverified proc mixStudy() uses [shapeDraw,setBrushStyle,setSmudgeLoad,selectEllipse,deselect,studyStroke,setBrushSpacing,river] {
    [shapeDraw] shapeDraw(9,580,90,860,370,0,1718110,100);
    [selectEllipse] selectEllipse(580,90,860,370);
    [setBrushStyle] setBrushStyle(0);
    [river] river(-98,90,7725514,544,892,100);
    [river] river(-154,62,16511180,544,892,100);
    [river] river(43,24,1401476,544,892,100);
    [river] river(16,24,1484203,544,892,100);
    [river] river(3,22,16756061,544,892,100);
    [river] river(10,9,16478543,544,892,100);
    [river] river(-22,6,16511180,544,892,100);
    [setBrushStyle] setBrushStyle(6);
    [setSmudgeLoad] setSmudgeLoad(0);
    [setBrushSpacing] setBrushSpacing(8);
    [river] river(-100,71,0,626,802,92);
    [river] river(71,61,0,786,598,98);
    [river] river(29,40,0,624,776,91);
    [river] river(-20,44,0,830,666,97);
    [studyStroke] studyStroke(622,256,659,203,46,0,93);
    [studyStroke] studyStroke(754,276,836,227,58,0,99);
    [deselect] deselect();
    [setBrushSpacing] setBrushSpacing(0);
    [setBrushStyle] setBrushStyle(0);
    [studyStroke] studyStroke(571,441,667,441,25,1484203,100);
    [studyStroke] studyStroke(667,441,768,441,25,16756061,100);
    [studyStroke] studyStroke(768,441,869,441,25,1718110,100);
    [setBrushStyle] setBrushStyle(6);
    [studyStroke] studyStroke(603,451,691,425,36,0,100);
    [studyStroke] studyStroke(817,431,738,455,34,0,100);
    [studyStroke] studyStroke(683,450,786,430,25,0,100);
    [] return 1;
}

// Long pressure-sensitive strokes follow three different hatch angles.
// The distance to the highlight controls both point size and darkness.
unverified proc leadHatch(step,r,slant,opacity) uses [affineSin,setPenPressure,paintDown,paintMove,paintUp] {
    [] var i = -260;
    [i] while (i<260) {
        [] var y = -150;
        [y] while (y<=150) {
            [i,slant,y,affineSin] var x = i+y*slant/100+affineSin(2581+i*7+y)*3/16777216;
            [x,y] var d = (x+60)*(x+60)+(y+52)*(y+52);
            [d] var pressure = 24+d/145;
            [setPenPressure,pressure] setPenPressure(pressure>256 ? 256 : pressure);
            [y] if (y== -150) {
                [paintDown,x,y,r,opacity] paintDown(1185+x,230+y,r,2241866,opacity,0);
            } else {
                [paintMove,x,y] paintMove(1185+x,230+y);
            }
            [y] y = y+25;
        }
        [paintUp] paintUp();
        [i,step] i = i+step;
    }
    [] return 1;
}

unverified proc leadStudy() uses [setBrushStyle,setPencilGrain,selectEllipse,deselect,leadHatch,setPenPressure,paintDown,paintMove,paintUp,affineSin] {
    [setBrushStyle] setBrushStyle(7);
    [setPencilGrain] setPencilGrain(70);
    [selectEllipse] selectEllipse(1045,90,1325,370);
    [leadHatch] leadHatch(8,15,-65,92);
    [leadHatch] leadHatch(6,5,42,84);
    [leadHatch] leadHatch(4,2,-81,97);
    [deselect] deselect();
    [] var a = 0;
    [a] while (a<=360) {
        [affineSin,a] var x = 1185+140*affineSin(a+90)/16777216;
        [affineSin,a] var y = 230+140*affineSin(a)/16777216;
        [setPenPressure,a,affineSin] setPenPressure(139+69*affineSin(a+30)/16777216);
        [a] if (a) { [paintMove,x,y] paintMove(x,y); } else { [paintDown,x,y] paintDown(x,y,2,2241866,97,0); }
        [a] a = a+2;
    }
    [paintUp] paintUp();
    [] var j = 0;
    [j] while (j<44) {
        [j] var sx = 1044+8*j;
        [j,affineSin] var dy = 5*affineSin(73*j)/16777216;
        [setPenPressure,j] setPenPressure(42+j*4);
        [paintDown,sx,dy] paintDown(sx,417+dy,6,2241866,94,0);
        [setPenPressure,j] setPenPressure(60+j*5);
        [paintMove,sx,dy] paintMove(sx-23,439+dy);
        [paintMove,sx,dy] paintMove(sx-45,464+dy);
        [paintUp] paintUp();
        [j] j = j+1;
    }
    [] return 1;
}

unverified proc swatchLabel(x,title,subtitle,a,b,c) uses [label,disk] {
    [label,x,title] label(x,25,28,1649205,title);
    [label,x,subtitle] label(x+104,32,17,6648699,subtitle);
    [disk,x,a] disk(x+306,44,9,a);
    [disk,x,b] disk(x+332,44,9,b);
    [disk,x,c] return disk(x+358,44,9,c);
}

unverified proc brushExample() uses [cocoaInit,msg,msg1,classOf,graphicsInit,setExtent,paintInit,bucket,airStudy,mixStudy,leadStudy,beginUI,snapshot,abiVec,gfx,surface,vec,releaseImage,swatchLabel,rect,abiCall,finishUI,ns,savePNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit] if (!setExtent(1440,510) || !graphicsInit()) { [] return 2; }
    [paintInit] var pixels = paintInit();
    [pixels,bucket] if (!pixels || !bucket(0,0,16513782,100)) { [] return 3; }
    [airStudy] airStudy();
    [mixStudy] mixStudy();
    [leadStudy] leadStudy();
    [beginUI] if (!beginUI(1440,510,1)) { [] return 4; }
    [snapshot,pixels] var img = snapshot(pixels,1440,510);
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1440,510));
    [releaseImage,img] releaseImage(img);
    [rect] rect(487,32,1,440,14606043);
    [rect] rect(952,32,1,440,14606043);
    [swatchLabel] swatchLabel(74,"噴槍","AIRBRUSH",16764517,15480150,5315163);
    [swatchLabel] swatchLabel(537,"混色筆","SMUDGE",7725514,16756061,1718110);
    [swatchLabel] swatchLabel(1002,"鉛筆","PENCIL",9082782,4807537,2241866);
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/brushes.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
