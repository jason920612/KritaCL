// All geometry is in window points, including the handles. The projected
// points already account for zoom, mirroring and both rotation angles.
// Use the same layout for hit testing and painting the transform strip.
unverified proc warpControlX(w,id) uses [] {
    [w] var wide = w>=1100;
    [id] if (id==9) { [wide] return wide ? 180 : 158; }
    [id] if (id<=4) { [id,w,wide] return w-(wide ? 108+(id-2)*97 : 96+(id-2)*82); }
    [id,wide] return id==5 ? (wide ? 464 : 400) :
        (wide ? 580+(id-6)*102 : 504+(id-6)*65);
}

unverified proc warpControlWidth(w,id) uses [] {
    [w] var wide = w>=1100;
    [id] if (id==9) { [wide] return wide ? 272 : 232; }
    [id] if (id==2) { [wide] return wide ? 94 : 82; }
    [id] if (id<=4) { [wide] return wide ? 89 : 74; }
    [id,wide] return id==5 ? (wide ? 106 : 96) : (wide ? 96 : 59);
}

// 1 consumes the strip's background. Clicks in the gaps never leak
// through to the ordinary toolbar or initiate a rotation in Tab mode.
unverified proc warpButton(x,y,w,h) uses [warp,warpControlX,warpControlWidth] {
    [warp,x,y,w,h] if (!warp[0] || x<0 || x>=w || y<0 || y>=56 || y>=h) { [] return 0; }
    [x,w,warpControlX] var offset = x-warpControlX(w,9);
    [y,offset,warpControlWidth,w] if (y>=6 && y<50 && offset>=0 && offset<warpControlWidth(w,9)) { [] return 9; }
    [y] if (y<11 || y>=45) { [] return 1; }
    [] var id = 2;
    [id] while (id<=7) {
        [x,warpControlX,w,id] var dx = x-warpControlX(w,id);
        [dx,warpControlWidth,w,id] if (dx>=0 && dx<warpControlWidth(w,id)) { [id] return id; }
        [id] id = id+1;
    }
    [] return 1;
}

// Open arc with an arrowhead. Reused for the rotation grip and Reset.
unverified proc warpArc(x,y,bg,ink) uses [disk,rect,line] {
    [disk,x,y,ink] disk(x,y,7,ink);
    [disk,x,y,bg] disk(x,y,5,bg);
    [rect,x,y,bg] rect(x,y-8,8,8,bg);
    [line,x,y,ink] line(x,y-6,x+3,y-6,2,ink);
    [line,x,y,ink] line(x+1,y-9,x+4,y-6,2,ink);
    [line,x,y,ink] return line(x+1,y-3,x+4,y-6,2,ink);
}

unverified proc warpFlipIcon(x,y,vertical,ink) uses [line,rect] {
    [] var i = -1;
    [i] while (i<=1) {
        [vertical] if (vertical) {
            [rect,x,i,y,ink] rect(x+6*i-1,y-1,3,2,ink);
            [i] if (i) {
                [line,x,y,i,ink] line(x-7,y+4*i,x+6,y+4*i,1,ink);
                [line,x,y,i,ink] line(x+6,y+4*i,x-7,y+8*i,1,ink);
                [line,x,y,i,ink] line(x-7,y+8*i,x-7,y+4*i,1,ink);
            }
        } else {
            [rect,x,y,i,ink] rect(x-1,y+6*i-1,2,3,ink);
            [i] if (i) {
                [line,x,i,y,ink] line(x+4*i,y+7,x+4*i,y-6,1,ink);
                [line,x,i,y,ink] line(x+4*i,y-6,x+8*i,y+7,1,ink);
                [line,x,i,y,ink] line(x+8*i,y+7,x+4*i,y+7,1,ink);
            }
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc warpControl(w,id) uses [warpControlX,warpControlWidth,warp,uiRound,warpFlipIcon,warpArc,label,line,rect,english,tr] {
    [w] var wide = w>=1100;
    [warpControlX,w,id] var x = warpControlX(w,id);
    [warpControlWidth,w,id] var span = warpControlWidth(w,id);
    [id,warp] var on = id>=6 && warp[id+5];
    [id,on] var bg = id==2 ? 2513283 : on ? 3704520 : 3750462;
    [id,on] var ink = id==2 || on ? 16777215 : 14935786;
    [uiRound,x,span,bg] uiRound(x,11,span,34,bg);
    [wide] var inset = wide ? 19 : 15;
    [id] if (id>=6) {
        [warpFlipIcon,x,inset,id,ink] warpFlipIcon(x+inset,28,id==7,ink);
        [wide] if (wide) {
            [label,x,english,ink,id,tr] return label(x+(english() ? 41 : 36),19,13,ink,
                id==6 ? tr("水平翻轉","Flip H") : tr("垂直翻轉","Flip V"));
        }
        [label,x,ink,id,tr,english] return label(x+(english() ? 36 : 29),19,13,ink,
            id==6 ? tr("水平","H") : tr("垂直","V"));
    }
    [id] if (id==5) {
        [warp] var smooth = warp[10];
        [x,inset] var sx = x+inset;
        [smooth] if (smooth) {
            [line,sx] line(sx-6,31,sx,25,2,7715308);
            [line,sx] line(sx,25,sx+6,25,2,7715308);
            [line,sx] line(sx-6,34,sx,28,2,7715308);
            [line,sx] line(sx,28,sx+6,28,2,7715308);
        } else {
            [rect,sx] rect(sx-7,29,5,5,14935786);
            [rect,sx] rect(sx-2,24,5,5,14935786);
            [rect,sx] rect(sx+3,19,5,5,14935786);
        }
        [label,sx,ink,smooth,tr,english] return label(sx+(english() ? 14 : 11),19,13,ink,
            smooth ? tr("平滑取樣","Smooth") : tr("最鄰近法","Nearest"));
    }
    [x,inset,english] var cx = x+inset+(english() ? 0 : 5);
    [id] if (id==4) { [warpArc,cx,bg,ink] warpArc(cx,28,bg,ink); }
    [id] if (id==3) {
        [line,cx,ink] line(cx-5,23,cx+5,33,2,ink);
        [line,cx,ink] line(cx+5,23,cx-5,33,2,ink);
    }
    [id] if (id==2) {
        [line,cx,ink] line(cx-5,28,cx,33,2,ink);
        [line,cx,ink] line(cx,33,cx+9,23,2,ink);
    }
    [label,cx,id,ink,tr] return label(cx+(id==2 ? 17 : 13),19,13,ink,
        id==2 ? tr("套用","Apply") : id==3 ? tr("取消","Cancel") : tr("重設","Reset"));
}

// One edit control opens exact sizing and rotation. Keep the values
// stationary when metrics gain a digit, even at the 900 pt minimum.
unverified proc warpMeasurements(w) uses [warpControlX,warpControlWidth,uiRound,rect,line,label,tr,uiAngleText,warp,uiValue] {
    [warpControlX,w] var left = warpControlX(w,9);
    [warpControlWidth,w] var span = warpControlWidth(w,9);
    [uiRound,left,span] uiRound(left,6,span,44,4671823);
    [uiRound,left,span] uiRound(left+1,7,span-2,42,3158584);
    [w,left] var start = left+(w>=1100 ? 16 : 10);
    [w] var stride = w>=1100 ? 86 : 74;
    [] var i = 0;
    [i] while (i<3) {
        [start,i,stride] var x = start+i*stride;
        [i] if (i) { [rect,x] rect(x-6,14,1,28,4671823); }
        [label,x,i,tr] label(x,9,11,12041670,i==0 ? tr("寬","Width") :
            i==1 ? tr("高","Height") : tr("角度","Angle"));
        [label,x,i,uiAngleText,warp,uiValue] label(x,25,14,16053750,
            i==2 ? uiAngleText(warp[9]) : uiValue(warp[7+i]," px"));
        [i] i = i+1;
    }
    [left,span] var penX = left+span-17;
    [line,penX] line(penX-4,31,penX+3,24,4,7715308);
    [line,penX] line(penX+2,22,penX+5,25,1,3158584);
    [rect,penX] rect(penX-7,33,2,2,7715308);
    [] return 1;
}

unverified proc warpToolbar(w) uses [rect,line,label,tr,warp,warpMeasurements,warpControl] {
    [rect,w] rect(0,0,w,56,2434600);
    [rect,w] rect(0,55,w,1,4671823);
    // Frame icon with four square handles and a diagonal resize arrow.
    [rect] rect(16,18,22,20,7715308);
    [rect] rect(18,20,18,16,2434600);
    [] var i = 0;
    [i] while (i<4) {
        [i] var bx = 17+20*(i%2);
        [i] var by = 19+18*(i/2);
        [rect,bx,by] rect(bx-3,by-3,6,6,2434600);
        [rect,bx,by] rect(bx-2,by-2,4,4,16119290);
        [i] i = i+1;
    }
    [line] line(23,32,31,24,2,7715308);
    [line] line(31,24,26,24,2,7715308);
    [line] line(31,24,31,29,2,7715308);
    [label,tr] label(50,8,14,16053750,tr("自由變形","Free Transform"));
    [label,warp,tr] label(50,29,11,7715308,warp[13]==2 ? tr("⇧ 每次轉 15°","⇧ Snap 15°") :
        warp[13]==1 ? tr("移動中","Moving") : tr("⇧ 等比例縮放","⇧ Keep ratio"));
    [warpMeasurements,w] warpMeasurements(w);
    [] i = 2;
    [i] while (i<=7) {
        [warpControl,w,i] warpControl(w,i);
        [i] i = i+1;
    }
    [w] if (w>=1280) {
        [rect] rect(798,12,1,32,4671823);
        [label,tr] label(818,9,12,14935786,tr("拖曳框內移動，框外旋轉","Drag inside to move"));
        [label,tr] label(818,28,12,12041670,tr("按住 ⇧ 每次旋轉 15°","Drag outside to rotate"));
    }
    [] return 1;
}

unverified proc warpOutline(fromHandle,toHandle,pass) uses [warpPoint,line] {
    [warpPoint,fromHandle,toHandle,line,pass] return line(warpPoint(fromHandle,0),warpPoint(fromHandle,1),
        warpPoint(toHandle,0),warpPoint(toHandle,1),pass ? 2 : 4,pass ? 8375807 : 1052949);
}

unverified proc warpBox() uses [warpOutline,warpPoint,warpGripVisible,warp,rect,disk,line,warpArc] {
    [] var pass = 0;
    [pass] while (pass<2) {
        [] var i = 3;
        [i] while (i<=9) {
            [warpOutline,i,pass] warpOutline(i,i==9 ? 3 : i+2,pass);
            [i] i = i+2;
        }
        [warpOutline,pass] warpOutline(4,2,pass);
        [pass] pass = pass+1;
    }
    [warpGripVisible] var small = !warpGripVisible(4) || !warpGripVisible(6);
    [] var grip = 3;
    [grip] while (grip<=10) {
        [warpGripVisible,grip] if (warpGripVisible(grip)) {
            [warpPoint,grip] var x = warpPoint(grip,0);
            [warpPoint,grip] var y = warpPoint(grip,1);
            [warp,grip] var active = warp[13]==grip;
            [small,active,grip] var r = small ? 3 : active ? 6 : grip%2 ? 5 : 4;
            [rect,x,y,r] rect(x-r,y-r,2*r,2*r,1052949);
            [rect,x,y,r,active] rect(x-r+1,y-r+1,2*r-2,2*r-2,active ? 8375807 : 16777215);
        }
        [grip] grip = grip+1;
    }
    [warpPoint] var cx = warpPoint(1,0);
    [warpPoint] var cy = warpPoint(1,1);
    [small] if (!small) {
        [line,cx,cy] line(cx-9,cy,cx+9,cy,4,1052949);
        [line,cx,cy] line(cx,cy-9,cx,cy+9,4,1052949);
        [line,cx,cy] line(cx-9,cy,cx+9,cy,2,16777215);
        [line,cx,cy] line(cx,cy-9,cx,cy+9,2,16777215);
    }
    [disk,cx,cy,small] disk(cx,cy,small ? 3 : 5,1052949);
    [disk,cx,cy,small,warp] disk(cx,cy,small ? 2 : 3,warp[13]==1 ? 16777215 : 8375807);
    [warpPoint] var rx = warpPoint(2,0);
    [warpPoint] var ry = warpPoint(2,1);
    [warp] var bg = warp[13]==2 ? 3113149 : 2513283;
    [disk,rx,ry] disk(rx,ry,12,1052949);
    [disk,rx,ry] disk(rx,ry,11,8375807);
    [disk,rx,ry,bg] disk(rx,ry,10,bg);
    [warpArc,rx,ry,bg] return warpArc(rx,ry+1,bg,16777215);
}

unverified proc drawWarp(w,h) uses [warp,state,dockLeft,dockRight,timeline,stripTop,beginOverlayClip,warpBox,endOverlayClip,warpToolbar] {
    [warp] if (!warp[0]) { [] return 0; }
    [state] var border = 1-state[14];
    [border,dockLeft] var left = dockLeft()*border;
    [border,w,dockRight] var right = w-dockRight()*border;
    [timeline,stripTop,w,h,border] var bottom = timeline[0] ? stripTop(w,h) : h-26*border;
    [left,right,bottom] if (right>left && bottom>56) {
        [beginOverlayClip,left,h,bottom,right] beginOverlayClip(left,h-bottom,right-left,bottom-56);
        [warpBox] warpBox();
        [endOverlayClip] endOverlayClip();
    }
    [warpToolbar,w] return warpToolbar(w);
}
