// Gesture feedback is drawn in window points after restoring the document
// transform. The pivot stays fixed even when the image is panned or mirrored.
unverified proc turnFeedback(cx,cy) uses [viewAngle,affineSin,viewRound,surface,cg,qvec,marqueeOutline,line,rgba,abiCall,gfx,disk,uiRound,label,uiAngleText,viewAbs] {
    [viewAngle] var degrees = viewAngle();
    [surface,cy] var y = surface[1]-cy;
    // Keep the interior clear. The fixed tick is upright, and a blue
    // needle follows the rotated vertical in subpixel (Q8) coordinates.
    [cg,qvec] cg(21,qvec(177,0,0,0));
    [marqueeOutline,cx,y] marqueeOutline(cx-19,y-19,38,38);
    [cg,qvec] cg(21,qvec(256,0,0,0));
    [line,cx,cy] line(cx,cy-24,cx,cy-16,3,1052949);
    [line,cx,cy] line(cx,cy-24,cx,cy-16,1,16777215);
    [cx,viewRound,affineSin,degrees] var tx = cx*256+viewRound(19*affineSin(degrees),65536);
    [y,viewRound,affineSin,degrees] var ty = y*256+viewRound(19*affineSin(degrees+90),65536);
    [] var pass = 0;
    [pass] while (pass<2) {
        [pass] var color = pass ? 7715308 : 1052949;
        [cg,rgba,color] cg(8,rgba(color));
        [cg,qvec,pass] cg(9,qvec(pass ? 512 : 1024,0,0,0));
        [cg,qvec,cx,y] cg(10,qvec(cx*256,y*256,0,0));
        [cg,qvec,tx,ty] cg(11,qvec(tx,ty,0,0));
        [abiCall,gfx,surface] abiCall(gfx[12],surface[0],0,0,0,0,0,0);
        [pass] var r = pass ? 768 : 1152;
        [cg,rgba,color] cg(5,rgba(color));
        [cg,qvec,tx,ty,r] cg(7,qvec(tx-r,ty-r,2*r,2*r));
        [pass] pass = pass+1;
    }
    [disk,cx,cy] disk(cx,cy,5,1052949);
    [disk,cx,cy] disk(cx,cy,3,16777215);
    [uiRound,cx,cy] uiRound(cx-29,cy+31,58,26,5662833);
    [uiRound,cx,cy] uiRound(cx-28,cy+32,56,24,2106158);
    [viewAbs,degrees] var magnitude = viewAbs(degrees);
    [magnitude] var half = !magnitude ? 7 : magnitude<10 ? 12 : magnitude<100 ? 16 : 20;
    [label,cx,half,cy,uiAngleText,degrees] return label(cx-half,cy+35,13,16777215,uiAngleText(degrees));
}

// Favor a spot above the nib, but keep the label below a press near the
// toolbar throughout the drag. Bound the offset even at 800% zoom.
unverified proc diameterFeedback(left,top,right,bottom) uses [uiClamp,state,uiRound,disk,line,label,uiValue] {
    [state] var diameter = state[0]*2;
    [uiClamp,state,left,right] var x = uiClamp(state[22]-38,left+8,right-84);
    [uiClamp,state] var gap = uiClamp((state[0]*state[4]+99)/100+12,22,68);
    [uiClamp,state,top,bottom,gap] var y = uiClamp(state[23]+(state[23]<top+102 ? gap : -gap-26),
        top+8,bottom-34);
    [uiRound,x,y] uiRound(x,y,76,26,5662833);
    [uiRound,x,y] uiRound(x+1,y+1,74,24,2106158);
    [disk,x,y] disk(x+15,y+13,6,7715308);
    [disk,x,y] disk(x+15,y+13,4,2106158);
    [line,x,y] line(x+10,y+18,x+20,y+8,2,7715308);
    [label,x,y,diameter,uiValue] return label(x+(diameter<10 ? 33 : diameter<100 ? 29 : 25),y+4,13,
        16777215,uiValue(diameter," px"));
}

unverified proc drawViewFeedback(w,h) uses [state,timeline,stripTop,beginOverlayClip,turnFeedback,diameterFeedback,endOverlayClip,dockLeft,dockRight] {
    [state] if (state[10]!=7 && state[10]!=8) { [] return 0; }
    [state] var border = 1-state[14];
    [border,dockLeft] var left = dockLeft()*border;
    [border] var top = 56*border;
    [w,border,dockRight] var right = w-dockRight()*border;
    [timeline,stripTop,w,h,border] var bottom = timeline[0] ? stripTop(w,h) : h-26*border;
    [right,left,bottom,top] if (right-left<92 || bottom-top<202) { [] return 0; }
    [beginOverlayClip,left,h,bottom,right,top] beginOverlayClip(left,h-bottom,right-left,bottom-top);
    [state] if (state[10]==8) {
        [turnFeedback,left,right,h,border] turnFeedback((left+right)/2,(h+30*border)/2);
    } else {
        [diameterFeedback,left,top,right,bottom] diameterFeedback(left,top,right,bottom);
    }
    [endOverlayClip] endOverlayClip();
    [] return 1;
}
