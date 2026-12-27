// Capture the active document's view state, then exercise hit testing
// and the same transparent Core Graphics overlay used over Metal.
buffer savedWarpUI[22];

unverified proc checkWarpButtons(w) uses [warpButton,warpControlWidth,warpControlX] {
    [warpButton,w] if (warpButton(-1,28,w,580) || warpButton(w,28,w,580) ||
        warpButton(10,-1,w,580) || warpButton(10,56,w,580) ||
        warpButton(10,55,w,580)!=1 || warpButton(45,28,w,580)!=1) { [] return 2260; }
    [warpControlX,w] var entry = warpControlX(w,9);
    [entry,warpControlWidth,w] var last = entry+warpControlWidth(w,9);
    [warpButton,w,entry,last] if (warpButton(entry,6,w,580)!=9 || warpButton(last-1,49,w,580)!=9 ||
        warpButton(entry-1,24,w,580)!=1 || warpButton(last,24,w,580)!=1 ||
        warpButton(entry,5,w,580)!=1 || warpButton(last-1,50,w,580)!=1) { [] return 2271; }
    // Labels, dimensions, angle and pencil are a single settings button.
    [entry] var px = entry;
    [px,last] while (px<last) {
        [warpButton,px,w] if (warpButton(px,16,w,580)!=9 || warpButton(px,34,w,580)!=9) { [] return 2272; }
        [px] px = px+1;
    }
    [] var i = 0;
    [i] while (i<6) {
        [i] var id = i<3 ? 5+i : 7-i;
        [warpControlX,w,id] var left = warpControlX(w,id);
        [left,warpControlWidth,w,id] var right = left+warpControlWidth(w,id);
        [left,last,right,w] if (left<last+4 || right>=w || right-left<55) { [] return 2261; }
        [warpButton,w,id,left,right] if (warpButton(left,11,w,580)!=id ||
            warpButton(right-1,44,w,580)!=id || warpButton((left+right)/2,28,w,580)!=id ||
            warpButton(left-1,28,w,580)!=1 || warpButton(right,28,w,580)!=1 ||
            warpButton(left,10,w,580)!=1 || warpButton(left,45,w,580)!=1) { [] return 2262; }
        [right] last = right;
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc warpOverlayInk(ptr,x,y,scale) uses [load32] {
    [load32,ptr,x,y,scale] return load32(ptr,4*scale*(900*y*scale+x));
}

unverified proc checkWarpInk(ptr,scale,mode) uses [warpOverlayInk,dockLeft,dockRight,stripTop,warpPoint] {
    [ptr,warpOverlayInk,scale] if (!ptr || !warpOverlayInk(ptr,4,55,scale) ||
        warpOverlayInk(ptr,4,56,scale)) { [] return 2263; }
    [ptr,warpOverlayInk,scale] var accent = warpOverlayInk(ptr,814,32,scale);
    [accent] if (accent/16777216!=255 || accent%256<=accent/65536%256) { [] return 2263; }
    // The blue pencil must be visible at the right of the settings area.
    [ptr,warpOverlayInk,scale] var pencil = warpOverlayInk(ptr,372,28,scale);
    [pencil] if (pencil%256<180 || pencil%256<=pencil/65536%256) { [] return 2273; }
    [mode] if (mode==1) {
        // A 900 pt wide box crosses the left rail and the right dock.
        [dockLeft] var left = dockLeft();
        [dockRight] var right = 900-dockRight();
        [warpOverlayInk,ptr,scale,left,right] if (warpOverlayInk(ptr,left-1,250,scale) ||
            !warpOverlayInk(ptr,left,250,scale) || !warpOverlayInk(ptr,right-1,250,scale) ||
            (right<900 && warpOverlayInk(ptr,right,250,scale))) { [] return 2264; }
    } else {
        [mode] if (mode==2) {
            // Clip at the top of the timeline, including in Tab mode.
            [stripTop] var edge = stripTop(900,580);
            [warpOverlayInk,ptr,scale,edge] if (!warpOverlayInk(ptr,350,edge-1,scale) ||
                warpOverlayInk(ptr,350,edge,scale) || warpOverlayInk(ptr,550,565,scale)) { [] return 2265; }
        } else {
            [] var i = 1;
            [i] while (i<=10) {
                [warpOverlayInk,ptr,scale,warpPoint,i] if (!warpOverlayInk(ptr,warpPoint(i,0),warpPoint(i,1),scale)) { [] return 2266; }
                [i] i = i+1;
            }
            [warpOverlayInk,ptr,scale] if (warpOverlayInk(ptr,474,300,scale)) { [] return 2267; }
        }
    }
    [] return 0;
}

unverified proc checkWarpOverlay() uses [warp,warpButton,checkWarpButtons,state,uiLanguage,timeline,beginUI,drawWarp,abiCall,symbol,surface,checkWarpInk,finishUI] {
    [warp] warp[0] = 0;
    [warpButton,drawWarp] if (warpButton(839,28,900,580) || drawWarp(900,580)) { [] return 2268; }
    [warp] warp[0] = 1;
    [] var width = 900;
    [width] while (width<=1440) {
        [checkWarpButtons,width] var result = checkWarpButtons(width);
        [result] if (result) { [result] return result; }
        [width] width = width+1;
    }
    [state] state[4] = 100;
    [state] state[5] = 0;
    [state] state[6] = 0;
    [state] state[20] = 0;
    [state] state[21] = 0;
    [warp] warp[5] = 900;
    [warp] warp[6] = 600;
    [] var mode = 0;
    [mode] while (mode<4) {
        [state,mode] state[14] = mode==2;
        [timeline,mode] timeline[0] = mode==2;
        [uiLanguage,mode] uiLanguage[0] = mode%2;
        [warp,mode] warp[7] = mode==1 ? 900 : 200;
        [warp,mode] warp[8] = mode==2 ? 600 : 100;
        [warp,mode] warp[9] = mode==3 ? -31 : 0;
        [warp,mode] warp[10] = mode%2;
        [warp,mode] warp[11] = mode==2;
        [warp,mode] warp[12] = mode==3;
        [warp,mode] warp[13] = mode==3 ? 6 : mode;
        [mode] var scale = mode%2+1;
        [beginUI,scale] if (!beginUI(900,580,scale)) { [] return 2269; }
        [drawWarp] drawWarp(900,580);
        [abiCall,symbol,surface] var pixels = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
        [checkWarpInk,pixels,scale,mode] var error = checkWarpInk(pixels,scale,mode);
        [finishUI] if (!finishUI()) { [] return 2270; }
        [error] if (error) { [error] return error; }
        [mode] mode = mode+1;
    }
    [] return 0;
}

unverified proc testWarpOverlay() uses [savedWarpUI,warp,state,timeline,uiLanguage,checkWarpOverlay] {
    [] var i = 0;
    [i] while (i<14) {
        [savedWarpUI,i,warp] savedWarpUI[i] = warp[i];
        [i] i = i+1;
    }
    [savedWarpUI,state] savedWarpUI[14] = state[4];
    [savedWarpUI,state] savedWarpUI[15] = state[5];
    [savedWarpUI,state] savedWarpUI[16] = state[6];
    [savedWarpUI,state] savedWarpUI[17] = state[14];
    [savedWarpUI,state] savedWarpUI[18] = state[20];
    [savedWarpUI,state] savedWarpUI[19] = state[21];
    [savedWarpUI,timeline] savedWarpUI[20] = timeline[0];
    [savedWarpUI,uiLanguage] savedWarpUI[21] = uiLanguage[0];
    [checkWarpOverlay] var result = checkWarpOverlay();
    [] i = 0;
    [i] while (i<14) {
        [warp,i,savedWarpUI] warp[i] = savedWarpUI[i];
        [i] i = i+1;
    }
    [state,savedWarpUI] state[4] = savedWarpUI[14];
    [state,savedWarpUI] state[5] = savedWarpUI[15];
    [state,savedWarpUI] state[6] = savedWarpUI[16];
    [state,savedWarpUI] state[14] = savedWarpUI[17];
    [state,savedWarpUI] state[20] = savedWarpUI[18];
    [state,savedWarpUI] state[21] = savedWarpUI[19];
    [timeline,savedWarpUI] timeline[0] = savedWarpUI[20];
    [uiLanguage,savedWarpUI] uiLanguage[0] = savedWarpUI[21];
    [result] return result;
}
