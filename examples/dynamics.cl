// Four original strokes. Select each example through the same editable
// scratch slot used in the panel. All coordinates and timestamps are
// synthetic for a deterministic replay without tablet hardware.
unverified proc studyDynamics(row) uses [setBrushStyle,dynEditBegin,dynExample,dynEditCommit,setBrushSpacing,affineSin,dynEvent,paintDown,paintMove,paintUp,dynPointer,dynSample] {
    [row] var style = row==0 ? 7 : row==1 ? 1 : row==2 ? 0 : 5;
    [row] var radius = row==0 ? 46 : row==1 ? 30 : row==2 ? 33 : 50;
    [row] var color = row==0 ? 1915218 : row==1 ? 2960795 : row==2 ? 12602693 : 3821929;
    [setBrushStyle,style,dynEditBegin,dynExample,row,dynEditCommit] if (!setBrushStyle(style) || !dynEditBegin() || dynExample(row+1)<0 || !dynEditCommit()) { [] return 0; }
    [setBrushSpacing,row] setBrushSpacing(row==1 ? 114 : row==0 ? 7 : row==3 ? 10 : 0);
    [] var t = 0;
    [] var now = 1000000;
    [t] while (t<=256) {
        [t] var x = 362+t*31/8;
        [t] var theta = 360*t/256;
        [affineSin,theta] var wave = affineSin(theta);
        [affineSin,theta] var bent = affineSin(90+theta);
        [row,wave] var y = 92+row*184-wave*28/16777216;
        [row,t,wave] var pressure = row==3 ? 24+t*232/256 : row==0 ? 206 : row==1 ? 176+wave*68/16777216 : 256;
        [bent] var inclination = 150-103*bent/16777216;
        [inclination,affineSin,theta] var tx = inclination*affineSin(90+theta/2)/16777216;
        [inclination,affineSin,theta] var ty = inclination*affineSin(theta/2)/16777216;
        [t] var speed = 220+t*7;
        [now,speed] now = now+3875000/speed;
        [dynEvent,pressure,tx,ty,theta,now] dynEvent(pressure,tx,ty,theta,now,7);
        [dynPointer,x,y] dynPointer(x,y,0,0,0);
        [dynSample,t] dynSample[6] = 362*256+t*992;
        [dynSample,row,wave] dynSample[7] = (92+row*184)*256-wave*28/65536;
        [t] if (!t) { [paintDown,x,y,radius,color] paintDown(x,y,radius,color,100,0); }
        else { [paintMove,x,y] paintMove(x,y); }
        [t] t = t+1;
    }
    [paintUp] return paintUp();
}

unverified proc dynamicsExample() uses [cocoaInit,msg,classOf,setExtent,graphicsInit,paintInit,bucket,setPencilGrain,setSprayFlow,setSmoothLevel,studyDynamics,beginUI,snapshot,paper,abiVec,gfx,surface,vec,releaseImage,rect,label,abiCall,finishUI,msg1,ns,savePNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit,paintInit,bucket] if (!setExtent(1440,736) || !graphicsInit() || !paintInit() || !bucket(0,0,16578548,100)) { [] return 2; }
    [setPencilGrain] setPencilGrain(79);
    [setSprayFlow] setSprayFlow(94);
    [setSmoothLevel] setSmoothLevel(0);
    [] var i = 0;
    [i] while (i<4) {
        [studyDynamics,i] if (!studyDynamics(i)) { [] return 3; }
        [i] i = i+1;
    }
    [beginUI] if (!beginUI(1440,736,1)) { [] return 4; }
    [snapshot,paper] var img = snapshot(paper[0],1440,736);
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1440,736));
    [releaseImage,img] releaseImage(img);
    [] i = 0;
    [i] while (i<4) {
        [i] var top = i*184;
        [i] if (i) { [rect,top] rect(54,top,1332,1,14276822); }
        [label,top,i] label(58,top+54,30,1779251,i==0 ? "Pencil" : i==1 ? "Calligraphy" : i==2 ? "Round" : "Airbrush");
        [label,top,i] label(59,top+100,19,5595243,i==0 ? "Tilt · Side shading" : i==1 ? "Direction · Tip angle" :
            i==2 ? "Speed · Taper" : "Pressure · Flow");
        [i] i = i+1;
    }
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/dynamics.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
