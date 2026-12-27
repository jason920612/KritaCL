// Exercise the same dock at the minimum height and on both sides of the
// compact-layout boundary. Existing preset, color and layer positions stay put.
unverified proc brushDockHits(w,h) uses [uiHit,uiBrushHeaderY,state,choosePreset,uiPresetActive,uiPresetY,uiPresetPitch,
    uiLayerY,brushStyle,uiNibName,ns,msg1,popupEvent] {
    [w] var x = w-248;
    [uiBrushHeaderY,h] var header = uiBrushHeaderY(h)+9;
    [uiPresetY,h] var y = uiPresetY(h);
    [uiPresetPitch,h] var pitch = uiPresetPitch(h);
    [y,pitch,uiLayerY,h] if (y+pitch*2>uiLayerY(h)) { [] return 550; }
    [choosePreset] if (!choosePreset(2) || choosePreset(8)) { [] return 551; }
    [msg1,ns,uiNibName] if (!msg1(ns(uiNibName()),"isEqualToString:",ns("柔邊筆"))) { [] return 552; }
    // Selecting a bank must not activate an engine or change the eraser.
    [state] state[3] = 1;
    [uiHit,x,header,w,h,state,brushStyle] if (uiHit(x+73,header,w,h)!=1 || state[26]!=1 ||
        brushStyle()!=2 || state[3]!=1 || uiHit(x+170,header,w,h)!=16) { [] return 553; }
    [] var i = 0;
    [i] while (i<6) {
        [i] if (i==3) {
            [uiHit,x,header,w,h,state,brushStyle] if (uiHit(x+112,header,w,h)!=1 || state[26]!=2 ||
                brushStyle()!=7 || uiHit(x+170,header,w,h)!=16) { [] return 565; }
        }
        [uiHit,x,i,y,pitch,w,h,state,brushStyle] if (uiHit(x+48+75*(i%3),y+pitch,w,h)!=1 ||
            brushStyle()!=5+i || state[3] || state[26]!=1+i/3 || !state[0] || !state[2]) { [] return 554; }
        [msg1,ns,uiNibName,i] if (!msg1(ns(uiNibName()),"isEqualToString:",
            ns(i==0 ? "噴槍" : i==1 ? "混色筆" : i==2 ? "鉛筆" : i==3 ? "水彩筆" :
                i==4 ? "粒子筆" : "自訂筆"))) { [] return 555; }
        [i] i = i+1;
    }
    [uiHit,x,header,w,h,state,brushStyle] if (!uiHit(x+36,header,w,h) || state[26] || brushStyle()!=10) { [] return 556; }
    [] i = 0;
    [i] while (i<8) {
        [h,i,y,pitch] var row = h<650 ? 339+36*(i/4) : y+pitch*(i/4)+15;
        [uiHit,x,i,row,w,h,uiPresetActive,state] if (!uiHit(x+39+56*(i%4),row,w,h) ||
            !uiPresetActive(i) || state[26]) { [] return 557; }
        [i] i = i+1;
    }
    // The eight radial choices always use the basic bank.
    [uiHit,x,header,w,h,popupEvent,uiPresetActive,state] if (!uiHit(x+100,header,w,h) ||
        !popupEvent(3,350,280,w,h) || !popupEvent(4,450,280,w,h) ||
        !uiPresetActive(0) || state[26]) { [] return 558; }
    [] return 0;
}

// Check for actual marks in every preview, independent of the current
// engine parameters. The second card alone should be highlighted.
unverified proc brushCardInk(ptr,w,h,scale) uses [uiPresetY,uiPresetPitch,load32,customState,state] {
    [ptr] if (!ptr) { [] return 559; }
    [uiPresetY,h] var y = uiPresetY(h);
    [h,uiPresetPitch] var cy = h<650 ? 11 : (uiPresetPitch(h)*2-39)/2;
    [ptr,y,w,scale] var first = ptr+4*scale*((y+4)*scale*w+w-231);
    [load32,first] var background = load32(first,0);
    [] var i = 0;
    [i] while (i<3) {
        [scale,i] var dx = 4*scale*75*i;
        [load32,first,dx] var fill = load32(first,dx);
        [fill,background,i] if (!fill || (fill!=background)!=(i==1)) { [] return 560; }
        [] var samples = 0;
        [] var col = 0;
        [col] while (col<44) {
            [first,dx,scale,cy,w,col] var pos = first+dx+4*scale*((cy-4)*scale*w+9+col);
            [] var row = -8;
            [row] while (row<=8) {
                [load32,pos,row,w,scale,fill] if (load32(pos+4*row*w*scale*scale,0)!=fill) { [samples] samples = samples+1; }
                [row] row = row+1;
            }
            [col] col = col+1;
        }
        // An imported programmable mask can be as small as a single dot.
        [samples,i,state,customState] if (samples<30 && !(i==2 && state[26]==2 && customState[0]==2)) { [] return 561; }
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc brushDockFrame(w,h,scale) uses [brushDockHits,useEnginePreset,state,beginUI,drawUI,abiCall,symbol,surface,brushCardInk,finishUI] {
    [brushDockHits,w,h] var result = brushDockHits(w,h);
    [result] if (result) { [result] return result; }
    [] var page = 1;
    [page,result] while (page<=2 && !result) {
        [useEnginePreset,page,state,beginUI,w,h,scale] if (!useEnginePreset(3+page*3) ||
            state[26]!=page || !beginUI(w,h,scale)) { [] return 562; }
        [drawUI,w,h] drawUI(w,h);
        [abiCall,symbol,surface] var ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
        [brushCardInk,ptr,w,h,scale] result = brushCardInk(ptr,w,h,scale);
        [finishUI] if (!finishUI()) { [] return 563; }
        [page] page = page+1;
    }
    [result] return result;
}

unverified proc checkBrushUI() uses [brushDockFrame,choosePreset,tipReady,uiHit,brushStyle,state] {
    [brushDockFrame] var result = brushDockFrame(900,580,1);
    [result] if (!result) { [brushDockFrame] result = brushDockFrame(960,649,1); }
    [result] if (!result) { [brushDockFrame] result = brushDockFrame(960,650,1); }
    [result] if (!result) { [brushDockFrame] result = brushDockFrame(1180,730,2); }
    [result] if (!result) { [brushDockFrame] result = brushDockFrame(1440,900,1); }
    [choosePreset] choosePreset(1);
    [result] if (!result) {
        [tipReady] var loaded = tipReady();
        [uiHit] var action = uiHit(840,326,900,580);
        [loaded,action,brushStyle,state] if (action!=(loaded ? 1 : 16) || brushStyle()!=(loaded ? 4 : 0) || state[26]) { [] result = 564; }
        [choosePreset] choosePreset(1);
    }
    [result] return result;
}
