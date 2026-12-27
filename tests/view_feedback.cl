// The overlay starts transparent. Read logical points in a 900 x 580
// bitmap, including at double backing scale, before finishUI releases it.
unverified proc feedbackPixel(ptr,x,y,scale) uses [load32] {
    [load32,ptr,y,x,scale] return load32(ptr,(y*900*scale+x)*scale*4);
}

unverified proc feedbackInk(ptr,scale,test) uses [feedbackPixel] {
    [ptr] if (!ptr) { [] return 490; }
    [test] if (test<2) {
        // At +90° the hand points to the right. Tab changes the pivot,
        // and at -90° the hand must point to the left.
        [test] var cx = test ? 450 : 352;
        [test] var cy = test ? 290 : 305;
        [test] var step = test ? -11 : 11;
        [feedbackPixel,ptr,cx,cy,scale,step] if (!feedbackPixel(ptr,cx,cy,scale) ||
            !feedbackPixel(ptr,cx+step,cy,scale) || feedbackPixel(ptr,cx-step,cy,scale) ||
            !feedbackPixel(ptr,cx,cy+44,scale)) { [] return 491; }
        [feedbackPixel,ptr,scale,test] if (feedbackPixel(ptr,test ? 352 : 450,test ? 305 : 290,scale)) { [] return 492; }
    }
    // A 56 px nib is centered at (352,305). Only its badge is drawn here.
    [test,feedbackPixel,ptr,scale] if (test==2 && (!feedbackPixel(ptr,352,250,scale) ||
        feedbackPixel(ptr,352,305,scale) || feedbackPixel(ptr,352,277,scale))) { [] return 493; }
    // In canvas-only mode a top-left press puts the badge below the nib.
    [test,feedbackPixel,ptr,scale] if (test==3 && (!feedbackPixel(ptr,30,80,scale) ||
        feedbackPixel(ptr,2,2,scale) || feedbackPixel(ptr,2,80,scale))) { [] return 494; }
    // Keep clear of both the right dock and the timeline's top edge.
    [test,feedbackPixel,ptr,scale] if (test==4 && (!feedbackPixel(ptr,600,481,scale) ||
        feedbackPixel(ptr,653,481,scale) || feedbackPixel(ptr,600,503,scale))) { [] return 495; }
    [] return 0;
}

unverified proc feedbackFrame(test) uses [state,timeline,beginUI,drawViewFeedback,abiCall,symbol,surface,feedbackInk,finishUI] {
    [test] var scale = test%2+1;
    [beginUI,scale] if (!beginUI(900,580,scale)) { [] return 496; }
    [state] state[10] = 0;
    [drawViewFeedback] var idle = drawViewFeedback(900,580);
    [state,test] state[10] = test<2 ? 8 : 7;
    [state,test] state[14] = test%2;
    [state,test] state[21] = test ? -90 : 90;
    [state,test] state[22] = test==3 ? 2 : test==4 ? 651 : 352;
    [state,test] state[23] = test==3 ? 2 : test==4 ? 553 : 305;
    [state,test] state[0] = test==3 ? 100 : test==4 ? 1 : 28;
    [state,test] state[4] = test==3 ? 800 : test==4 ? 5 : 100;
    [timeline,test] timeline[0] = test==4;
    [drawViewFeedback] var visible = drawViewFeedback(900,580);
    [abiCall,symbol,surface] var ptr = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [feedbackInk,ptr,scale,test] var result = feedbackInk(ptr,scale,test);
    [finishUI,idle,visible] if (!finishUI() || idle || !visible) { [] return 497; }
    [result] return result;
}

unverified proc checkViewFeedback() uses [state,timeline,feedbackFrame] {
    [state] var radius = state[0];
    [state] var zoom = state[4];
    [state] var drag = state[10];
    [state] var tab = state[14];
    [state] var angle = state[21];
    [state] var x = state[22];
    [state] var y = state[23];
    [timeline] var strip = timeline[0];
    [] var result = 0;
    [] var i = 0;
    [i,result] while (i<5 && !result) {
        [feedbackFrame,i] result = feedbackFrame(i);
        [i] i = i+1;
    }
    [state,radius] state[0] = radius;
    [state,zoom] state[4] = zoom;
    [state,drag] state[10] = drag;
    [state,tab] state[14] = tab;
    [state,angle] state[21] = angle;
    [state,x] state[22] = x;
    [state,y] state[23] = y;
    [timeline,strip] timeline[0] = strip;
    [result] return result;
}
