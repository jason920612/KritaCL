// Same pressure, velocity, color and timing as the original Krita
// paint-op measurement in docs/MyPaintReference.md. No display required.
unverified proc mybTestPreset(wet) uses [ns,msg1,classOf,finishStroke,mybCompile,mybDecode,setBrushStyle,myb,setSmoothLevel,setBrushSymmetry,setPressureCurve,mybNominal] {
    [ns,wet] var path = ns(wet ? "examples/myb/ReedsWet.myb" : "examples/myb/Reeds.myb");
    [msg1,classOf,path] var data = msg1(classOf("NSData"),"dataWithContentsOfFile:",path);
    [finishStroke,mybCompile,mybDecode,data,setBrushStyle] if (!finishStroke() || !mybCompile(mybDecode(data)) || !setBrushStyle(0)) { [] return 0; }
    [myb,wet] myb[0] = wet ? 2 : 1;
    [setSmoothLevel] setSmoothLevel(0);
    [setBrushSymmetry] setBrushSymmetry(0);
    [setPressureCurve] setPressureCurve(0);
    [mybNominal] return mybNominal()==16;
}
unverified proc mybPass(wet,p,dt) uses [dynEvent,paintDown,paintMove,dynPointer,paintUp] {
    [wet] var x = wet ? 80 : 40;
    [] var time = 1000000;
    [dynEvent,time] dynEvent(0,0,0,0,time,1);
    [paintDown,x,wet] paintDown(x,64,16,wet ? 255 : 0,100,0);
    [x] while (x<=280) {
        [time,dt] time = time+dt;
        [dynEvent,p,time] dynEvent(p,0,0,0,time,1);
        [paintMove,x] paintMove(x,64);
        [x] x = x+2;
    }
    [dynEvent,time,dt] dynEvent(0,0,0,0,time+dt,1);
    [dynPointer] dynPointer(280,64,0,0,1);
    [paintMove] paintMove(280,64);
    [paintUp] return paintUp();
}
unverified proc mybStripe() uses [bucket,selectBox,deselect] {
    [bucket,selectBox,deselect] return bucket(0,0,16777215,100) && selectBox(0,0,159,127) &&
        bucket(0,0,16711680,100) && deselect();
}
unverified proc mybAlpha(x,y) uses [load32,layerPointer,rasterOffset] {
    [load32,layerPointer,rasterOffset,x,y] return load32(layerPointer(0),rasterOffset(x,y))/16777216;
}
// Measured on Krita's RGBA8 paint layer. Keep these expectations
// independent of the brush engine. A discrepancy fails the test.
unverified proc mybClose(a,b) uses [] {
    [a,b] return a>=b-4 && a<=b+4;
}
unverified proc mybDryRef(i,w,last) uses [mybClose,mybAlpha] {
    [i] var width = i==0 ? 10 : i==1 ? 14 : i==2 ? 20 : i==3 ? 28 : i==4 ? 8 : i==5 ? 10 : i==6 ? 14 : 20;
    [i] var end = i==0 || i==4 || i==5 ? 282 : i==2 ? 285 : i==3 ? 289 : i==7 ? 287 : 286;
    [i] var center = i==0 ? 51 : i==1 ? 104 : i==2 ? 156 : i==4 ? 50 : i==5 ? 102 : i==6 ? 155 : 207;
    [i] var lift = i==0 ? 25 : i==1 ? 60 : i==2 ? 88 : i==4 ? 26 : i==5 ? 32 : i==6 ? 97 : 144;
    [i] var tail = i==1 ? 31 : i==2 ? 52 : i==6 ? 53 : i%4==3 ? 87 : 0;
    [w,width,last,end,mybClose,mybAlpha,center,lift,tail,i] return w==width && last==end && mybClose(mybAlpha(160,64),center) &&
        mybClose(mybAlpha(280,64),lift) && mybClose(mybAlpha(283,64),tail) &&
        mybClose(mybAlpha(287,64),i==3 ? 84 : i==7 ? 51 : 0);
}
unverified proc mybWetRef(x,c) uses [mybClose] {
    [x] var red = x==100 ? 173 : x==145 ? 124 : x==160 ? 114 : x==185 ? 100 :
        x==210 ? 92 : x<285 ? 75 : x==285 ? 87 : 255;
    [x] var green = x==100 ? 0 : x==145 ? 3 : x==160 ? 11 : x==185 ? 24 :
        x==210 ? 35 : x<285 ? 45 : x==285 ? 58 : 255;
    [x] var blue = x==100 ? 82 : x==145 ? 134 : x==160 ? 152 : x==185 ? 180 :
        x==210 ? 198 : x<285 ? 225 : x==285 ? 227 : 255;
    [c,mybClose,red,green,blue] return c/16777216==255 && mybClose(c/65536%256,red) &&
        mybClose(c/256%256,green) && mybClose(c%256,blue);
}
unverified proc mybMeasurement() uses [newCanvas,mybTestPreset,mybPass,mybAlpha,put,num,paintUndo,mybStripe,load32,layerPointer,rasterOffset,mybDryRef,mybWetRef] {
    [newCanvas,mybTestPreset] if (!newCanvas(320,128) || !mybTestPreset(0)) { [] return 310; }
    [] var i = 0;
    [i] while (i<8) {
        [mybPass,i] if (!mybPass(0,64+64*(i%4),i<4 ? 20000 : 2000)) { [] return 311; }
        [] var w = 0;
        [] var j = 0;
        [j] while (j<128) {
            [mybAlpha,j] if (mybAlpha(160,j)>=5) { [w] w = w+1; }
            [j] j = j+1;
        }
        [] var last = 319;
        [last,mybAlpha] while (last>0 && mybAlpha(last,64)<5) { [last] last = last-1; }
        [put] put("Reeds "); [num,i] num(i+1); [put] put("  ");
        [num,w] num(w); [put] put("  "); [num,mybAlpha] num(mybAlpha(160,64)); [put] put("  ");
        [num,mybAlpha] num(mybAlpha(280,64)); [put] put("  "); [num,mybAlpha] num(mybAlpha(283,64)); [put] put("  ");
        [num,mybAlpha] num(mybAlpha(287,64)); [put] put("  "); [num,last] num(last); [put] put("\n");
        [mybDryRef,i,w,last] if (!mybDryRef(i,w,last)) { [i] return 320+i; }
        [paintUndo,mybAlpha] if (!paintUndo() || mybAlpha(160,64)) { [] return 312; }
        [i] i = i+1;
    }
    [mybTestPreset,mybStripe,mybAlpha,load32,layerPointer,rasterOffset,mybPass] if (!mybTestPreset(1) || !mybStripe() || mybAlpha(159,64)!=255 ||
        load32(layerPointer(0),rasterOffset(159,64))!=4294901760 ||
        load32(layerPointer(0),rasterOffset(160,64))!=4294967295 || !mybPass(1,256,20000)) { [] return 313; }
    [] i = 0;
    [i] while (i<9) {
        [i] var x = i==0 ? 100 : i==1 ? 145 : i==2 ? 160 : i==3 ? 185 : i==4 ? 210 :
            i==5 ? 270 : i==6 ? 280 : i==7 ? 285 : 290;
        [load32,layerPointer,rasterOffset,x] var c = load32(layerPointer(0),rasterOffset(x,64));
        [put] put("Wet "); [num,x] num(x); [put] put("  "); [num,c] num(c/65536%256); [put] put("  ");
        [num,c] num(c/256%256); [put] put("  "); [num,c] num(c%256); [put] put("\n");
        [mybWetRef,x,c] if (!mybWetRef(x,c)) { [i] return 330+i; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc measureMyb() uses [cocoaInit,msg,classOf,host,graphicsInit,paintInit,controlInit,mybMeasurement,put,num] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [host,msg,classOf] host[0] = msg(classOf("NSApplication"),"sharedApplication");
    [graphicsInit,paintInit] if (!graphicsInit() || !paintInit()) { [] return 2; }
    [controlInit,paintInit] controlInit(paintInit(),1180,730);
    [mybMeasurement] var status = mybMeasurement();
    [status] if (status) { [put] put("MyPaint replay failure "); [num,status] num(status); [put] put("\n"); }
    [msg,pool] msg(pool,"drain");
    [status] return status;
}
