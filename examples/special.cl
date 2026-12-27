// Draw the unmodified motifs into one bitmap, then install it as a single
// paint layer. The right column is edited by ordinary freehand strokes.
unverified proc studyFlower(x,y) uses [line,affineSin,disk] {
    [] var angle = 0;
    [angle] while (angle<360) {
        [affineSin,angle] var dx = affineSin(90+angle);
        [affineSin,angle] var dy = affineSin(angle);
        [line,x,y,dx,dy] line(x+dx*13/16777216,y+dy*13/16777216,x+dx*37/16777216,y+dy*37/16777216,24,15097412);
        [line,x,y,dx,dy] line(x+dx*12/16777216,y+dy*12/16777216,x+dx*29/16777216,y+dy*29/16777216,4,11877193);
        [angle] angle = angle+45;
    }
    [disk,x,y] disk(x,y,18,2176851);
    [disk,x,y] disk(x,y,12,16302430);
    [disk,x,y] disk(x,y,5,2176851);
    [] return 1;
}

unverified proc studyMotifs(x) uses [line,disk,beginOverlayClip,rect,endOverlayClip] {
    [] var i = 0;
    [i] while (i<6) {
        [i] var y = 229+14*i;
        [i] var ink = i==0 ? 15097412 : i==1 ? 15833177 : i==2 ? 16302430 : i==3 ? 8699309 : i==4 ? 2391677 : 1918292;
        [line,x,y,ink] line(x-178,y,x+178,y,10,ink);
        [i] i = i+1;
    }
    // The center of the lattice is the same size as its neighbours.
    [] i = 0;
    [i] while (i<75) {
        [i] var column = i%15;
        [i] var row = i/15;
        [column,row] var accent = column==7 && row==2;
        [disk,x,column,row,accent] disk(x+25*(column-7),440+25*(row-2),8,accent ? 15097412 :
            (column+row)%2 ? 2391677 : 2571610);
        [i] i = i+1;
    }
    // A tiny landscape with a low sun and several layers of foothills.
    [beginOverlayClip,x] beginOverlayClip(x-184,880-672,368,112);
    [rect,x] rect(x-184,560,368,112,14084584);
    [disk,x] disk(x,603,30,15097412);
    [disk,x] disk(x-115,778,191,9816261);
    [disk,x] disk(x+90,733,135,4750731);
    [disk,x] disk(x-96,814,190,2391677);
    [disk,x] disk(x+145,838,219,1918292);
    [disk,x] disk(x-165,811,177,2571610);
    [endOverlayClip] endOverlayClip();
    [] return 1;
}

unverified proc studyBase() uses [beginUI,rect,studyFlower,studyMotifs,abiCall,symbol,surface,memAlloc,store32,replaceDocument,memFree,finishUI] {
    [beginUI] if (!beginUI(1440,880,1)) { [] return 0; }
    [rect] rect(0,0,1440,880,16578548);
    [studyFlower] studyFlower(566,88);
    [studyMotifs] studyMotifs(566);
    [studyMotifs] studyMotifs(1142);
    [abiCall,symbol,surface] var data = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [abiCall,symbol,surface] var stride = abiCall(symbol("CGBitmapContextGetBytesPerRow"),surface[0],0,0,0,0,0,0);
    [memAlloc] var metadata = memAlloc(16);
    [metadata] if (!metadata) { [finishUI] finishUI(); [] return 0; }
    [store32,metadata] store32(metadata,0,1);
    [store32,metadata] store32(metadata,4,100);
    [data,stride,replaceDocument,metadata] var ok = data && stride==5760 && replaceDocument(1,0,data,metadata);
    [memFree,metadata] memFree(metadata);
    [finishUI] finishUI();
    [ok] return ok;
}

unverified proc studyStroke(x,y,r,x2,y2) uses [paintDown,paintMove,paintUp] {
    [paintDown,x,y,r] paintDown(x,y,r,0,100,0);
    [x,y,x2,y2] if (x!=x2 || y!=y2) { [paintMove,x2,y2] paintMove(x2,y2); }
    [paintUp] return paintUp();
}

unverified proc studySpecial() uses [specialSet,cloneSample,studyStroke] {
    [specialSet] if (!specialSet(1,100,0,45)) { [] return 0; }
    [] var i = 0;
    [i] while (i<3) {
        [i] var x = 1010+132*i;
        [cloneSample,studyStroke,x] if (!cloneSample(0,566,88) || !studyStroke(x,88,57,x,88)) { [] return 0; }
        [i] i = i+1;
    }
    [specialSet,studyStroke] if (!specialSet(2,100,0,45) || !studyStroke(1049,264,84,1073,224) ||
        !studyStroke(1190,264,84,1214,304)) { [] return 0; }
    [specialSet,studyStroke] if (!specialSet(3,100,0,45) || !studyStroke(1142,440,96,1142,440) ||
        !studyStroke(1142,440,96,1142,440)) { [] return 0; }
    [specialSet,studyStroke] if (!specialSet(4,100,0,45) || !studyStroke(948,616,70,1336,616)) { [] return 0; }
    [] i = 0;
    [i] while (i<4) {
        [i] var a = 419+i*98;
        [a] var b = a+576;
        [specialSet,studyStroke,a] if (!specialSet(5,100,0,90) || !studyStroke(a,792,39,a,792)) { [] return 0; }
        [specialSet,i,studyStroke,b] if (!specialSet(5,100,(180+90*i)%360,30) || !studyStroke(b,792,39,b,792)) { [] return 0; }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc specialExample() uses [cocoaInit,msg,classOf,setExtent,graphicsInit,paintInit,studyBase,setSmoothLevel,setPenPressure,setBrushSpacing,studySpecial,beginUI,snapshot,paper,abiVec,gfx,surface,vec,releaseImage,rect,label,line,abiCall,finishUI,msg1,ns,savePNG] {
    [cocoaInit] if (!cocoaInit()) { [] return 1; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [setExtent,graphicsInit,paintInit,studyBase] if (!setExtent(1440,880) || !graphicsInit() || !paintInit() || !studyBase()) { [] return 2; }
    [setSmoothLevel] setSmoothLevel(0);
    [setPenPressure] setPenPressure(256);
    [setBrushSpacing] setBrushSpacing(0);
    [studySpecial] if (!studySpecial()) { [] return 3; }
    [beginUI] if (!beginUI(1440,880,1)) { [] return 4; }
    [snapshot,paper] var img = snapshot(paper[0],1440,880);
    [img] if (!img) { [finishUI] finishUI(); [] return 4; }
    [abiVec,gfx,surface,img,vec] abiVec(gfx[13],surface[0],img,0,0,0,0,vec(0,0,1440,880));
    [releaseImage,img] releaseImage(img);
    [] var row = 0;
    [row] while (row<5) {
        [row] var y = 88+176*row;
        [row] if (row) { [rect,y] rect(54,y-88,1332,1,14276822); }
        [label,row,y] label(58,y-38,30,1779251,row==0 ? "Clone" : row==1 ? "Push" : row==2 ? "Magnify" : row==3 ? "Blur" : "Normal map");
        [label,row,y] label(59,y+8,19,5595243,row==0 ? "Sample and repeat" : row==1 ? "Bend the stripes" :
            row==2 ? "Enlarge the center" : row==3 ? "Soften the edges" : "Tilt the surface");
        [line,y] line(836,y,872,y,3,9871782);
        [line,y] line(861,y-11,872,y,3,9871782);
        [line,y] line(861,y+11,872,y,3,9871782);
        [row] row = row+1;
    }
    // The arrows annotate the encoded vectors, never the paint layer.
    [] var i = 0;
    [i] while (i<4) {
        [label,i] label((i%2 ? 983 : 978)+i*98,773,36,i==0 || i==3 ? 16777215 : 1779251,i==0 ? "←" : i==1 ? "↑" : i==2 ? "→" : "↓");
        [i] i = i+1;
    }
    [abiCall,gfx,surface] img = abiCall(gfx[3],surface[0],0,0,0,0,0,0);
    [finishUI] finishUI();
    [img] if (!img) { [] return 5; }
    [msg1,classOf,ns] var url = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/special.png"));
    [savePNG,img,url] var ok = savePNG(img,url);
    [releaseImage,img] releaseImage(img);
    [msg,pool] msg(pool,"drain");
    [ok] return ok ? 0 : 5;
}
