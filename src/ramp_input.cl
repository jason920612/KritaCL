// Canvas and strip hit testing share the same stop order. The position
// slider shows the unreversed stop coordinate, not its projection.
unverified proc rampPick(x,y,strip) uses [ramp,rampMarker,rampLocation,rampBox,rampRow] {
    [] var best = -1;
    [] var score = 145;
    [] var i = 0;
    [i,ramp] while (i<ramp[0]) {
        [strip,rampBox,rampLocation,i,rampMarker,x] var dx = x-(strip ? rampBox[4]+3+(rampLocation(i)*266+500)/1000 : rampMarker(i,0));
        [strip,rampRow,rampMarker,i,y] var dy = y-(strip ? rampRow(5)+27 : rampMarker(i,1));
        [dx,dy] var d = dx*dx+dy*dy;
        [d,score,ramp,i] if (d<score || (d==score && d<=144 && ramp[1]==i)) {
            [d] score = d;
            [i] best = i;
        }
        [i] i = i+1;
    }
    [best] return best;
}

unverified proc rampScreenPos(x,y,strip) uses [rampBox,rampGuidePoint,viewRound,ramp,uiClamp] {
    [strip,rampGuidePoint] var dx = strip ? 266 : rampGuidePoint(1,0)-rampGuidePoint(0,0);
    [strip,rampGuidePoint] var dy = strip ? 0 : rampGuidePoint(1,1)-rampGuidePoint(0,1);
    [dx,dy] var norm = dx*dx+dy*dy;
    [norm] if (!norm) { [] return 0; }
    [x,strip,rampBox,rampGuidePoint] x = x-(strip ? rampBox[4]+3 : rampGuidePoint(0,0));
    [y,rampGuidePoint] y = y-rampGuidePoint(0,1);
    [viewRound,x,dx,y,dy,norm] var pos = viewRound(1000*(x*dx+y*dy),norm);
    [uiClamp,ramp,pos] return uiClamp(ramp[4] ? 1000-pos : pos,0,1000);
}
unverified proc rampBound(pos) uses [ramp,rampAt,rampMove,uiClamp] {
    [ramp] var i = ramp[1];
    [ramp,i] if (!i || i>=ramp[0]-1) { [] return 0; }
    [rampMove,uiClamp,pos,rampAt,i] return rampMove(uiClamp(pos,rampAt[i-1]+1,rampAt[i+1]-1));
}

unverified proc rampAddStop() uses [ramp,rampAt,rampInsert] {
    [ramp] var i = ramp[1];
    [i,ramp] if (i==ramp[0]-1) { [i] i = i-1; }
    [] var count = 1;
    [i,count,ramp,rampAt] while (count<ramp[0] && rampAt[i+1]-rampAt[i]<2) {
        [i,ramp] i = (i+1)%(ramp[0]-1);
        [count] count = count+1;
    }
    [rampInsert,rampAt,i] return rampInsert((rampAt[i]+rampAt[i+1])/2);
}

unverified proc rampChangeColor(foreground) uses [ramp,rampRGB,rampAlpha,state,askColor,rememberColor,tr,rampSet] {
    [ramp] var i = ramp[1];
    [foreground,state,askColor,tr,rampRGB,i] var rgb = foreground ? state[1] : askColor(tr("色標顏色","Stop Color"),rampRGB[i]);
    [rgb] if (rgb<0) { [] return 0; }
    [rememberColor,rgb] rememberColor(rgb);
    [rampSet,rgb,rampAlpha,i] return rampSet(rgb,rampAlpha[i]);
}

unverified proc rampMotion(x,y) uses [rampEdit,ramp,rampBox,rampRGB,uiClamp,docWidth,docHeight,viewRound,rampScreenPos,rampBound,rampSet] {
    [rampEdit] var kind = rampEdit[1];
    [kind] if (!kind) { [] return 0; }
    [kind] if (kind<=2 || kind==7 || kind==8) {
        [docWidth] var w = docWidth();
        [docHeight] var h = docHeight();
        [viewRound,x,rampEdit,w,rampBox] var dx = viewRound((x-rampEdit[16])*w,rampBox[2]);
        [viewRound,y,rampEdit,h,rampBox] var dy = viewRound((y-rampEdit[17])*h,rampBox[3]);
        [kind] if (kind==8) {
            [x,rampBox,w,rampEdit,uiClamp] rampEdit[4] = uiClamp((x-rampBox[0])*w/rampBox[2],0,w-1);
            [y,rampBox,h,rampEdit,uiClamp] rampEdit[5] = uiClamp((y-rampBox[1])*h/rampBox[3],0,h-1);
        } else {
            [kind] if (kind==7) {
                [rampEdit] var ax = rampEdit[18];
                [rampEdit] var bx = rampEdit[20];
                [rampEdit] var ay = rampEdit[19];
                [rampEdit] var by = rampEdit[21];
                [dx,uiClamp,ax,bx,w] dx = uiClamp(dx,-(ax<bx ? ax : bx),w-1-(ax>bx ? ax : bx));
                [dy,uiClamp,ay,by,h] dy = uiClamp(dy,-(ay<by ? ay : by),h-1-(ay>by ? ay : by));
            }
            [] var end = 0;
            [end] while (end<=2) {
                [kind,end] if (kind==7 || kind*2==end+2) {
                    [rampEdit,end,uiClamp,dx,w] rampEdit[2+end] = uiClamp(rampEdit[18+end]+dx,0,w-1);
                    [rampEdit,end,uiClamp,dy,h] rampEdit[3+end] = uiClamp(rampEdit[19+end]+dy,0,h-1);
                }
                [end] end = end+2;
            }
        }
    } else {
        [kind] if (kind==3 || kind==4) {
            [rampBound,rampScreenPos,x,y,kind,rampEdit] rampBound(rampScreenPos(x,y,kind==4)+rampEdit[26]);
        } else {
            [uiClamp,x,rampBox] var n = uiClamp(x-rampBox[4]-88,0,123);
            [kind] if (kind==9) { [rampBound,n] rampBound((n*1000+61)/123); }
            [kind] if (kind==5) { [rampSet,rampRGB,ramp,n] rampSet(rampRGB[ramp[1]],(n*100+61)/123); }
            [kind] if (kind==6) { [rampEdit,n] rampEdit[6] = (n*100+61)/123; }
        }
    }
    [rampEdit] rampEdit[12] = 1;
    [rampEdit] rampEdit[15] = 0;
    [] return 2;
}

// A focus change belongs to the current snapshot and preserves redo.
unverified proc rampFocus(index) uses [ramp,rampSteps,rampEdit] {
    [ramp,index] ramp[1] = index;
    [rampSteps,rampEdit,index] rampSteps[48*rampEdit[22]+1] = index;
    [] return 1;
}

unverified proc rampGrab(x,y,strip) uses [rampFocus,rampEdit,ramp,rampAt,rampBox,rampPick,rampScreenPos,rampInsert,rampGuidePoint,docWidth,docHeight] {
    [rampEdit,strip,rampPick,x,y] var hit = !strip && rampEdit[14] ? -1 : rampPick(x,y,strip);
    [rampEdit,x] rampEdit[16] = x;
    [rampEdit,y] rampEdit[17] = y;
    [rampEdit] rampEdit[26] = 0;
    [] var i = 0;
    [i] while (i<4) {
        [rampEdit,i] rampEdit[18+i] = rampEdit[2+i];
        [i] i = i+1;
    }
    [hit] if (hit>=0) {
        [rampFocus,hit] rampFocus(hit);
        [hit,ramp] if (hit && hit<ramp[0]-1) {
            [rampEdit,strip] rampEdit[1] = strip ? 4 : 3;
            [rampEdit,rampAt,hit,rampScreenPos,x,y,strip] rampEdit[26] = rampAt[hit]-rampScreenPos(x,y,strip);
        } else {
            [strip] if (!strip) { [rampEdit,hit,ramp] rampEdit[1] = 1+((hit!=0)!=ramp[4]); }
        }
        [] return 2;
    }
    [strip] if (strip) {
        [rampInsert,rampScreenPos,x,y] if (rampInsert(rampScreenPos(x,y,1))) {
            [rampEdit] rampEdit[1] = 4;
            [rampEdit] rampEdit[12] = 1;
            [rampEdit] rampEdit[15] = 0;
        }
        [] return 2;
    }
    [rampGuidePoint,x] var u = x-rampGuidePoint(0,0);
    [rampGuidePoint,y] var v = y-rampGuidePoint(0,1);
    [rampGuidePoint] var dx = rampGuidePoint(1,0)-rampGuidePoint(0,0);
    [rampGuidePoint] var dy = rampGuidePoint(1,1)-rampGuidePoint(0,1);
    [dx,dy] var norm = dx*dx+dy*dy;
    [u,dx,v,dy] var along = u*dx+v*dy;
    [u,dy,v,dx] var cross = u*dy-v*dx;
    [rampEdit,along,norm,cross] if (!rampEdit[14] && along>0 && along<norm && cross*cross<=norm*36) {
        [rampEdit] rampEdit[1] = 7;
        [] return 2;
    }
    [x,rampBox] var sx = x-rampBox[0];
    [y,rampBox] var sy = y-rampBox[1];
    [sx,sy,rampBox] if (sx<0 || sy<0 || sx>=rampBox[2] || sy>=rampBox[3]) { [] return 0; }
    [rampEdit] rampEdit[1] = 8;
    [rampEdit] rampEdit[14] = 0;
    [rampEdit,sx,docWidth,rampBox] rampEdit[2] = sx*docWidth()/rampBox[2];
    [rampEdit,sy,docHeight,rampBox] rampEdit[3] = sy*docHeight()/rampBox[3];
    [rampEdit] rampEdit[4] = rampEdit[2];
    [rampEdit] rampEdit[5] = rampEdit[3];
    [] return 2;
}

unverified proc rampSidebar(dx,y,flags) uses [rampRow,rampEdit,ramp,rampChoose,rampChangeColor,rampAddStop,rampRemove,rampStore,rampStored,rampRecall] {
    [rampEdit] var pending = rampEdit[24];
    [rampEdit] rampEdit[24] = 0;
    [dx] if (dx<0 || dx>=274) { [] return 0; }
    [rampEdit] rampEdit[15] = 0;
    [rampRow,y] var dy = y-rampRow(1);
    [dy,dx] if (dy>=0 && dy<66 && dy%33<28 && dx%93<86) {
        [ramp,dy,dx] ramp[2] = dy/33*3+dx/93;
        [] return 1;
    }
    [rampRow,y] dy = y-rampRow(2);
    [dy,dx] if (dy>=0 && dy<26 && dx%70<62) {
        [dx] if (dx>=210) { [ramp] ramp[4] = !ramp[4]; }
        else { [ramp,dx] ramp[3] = dx/70; }
        [] return 1;
    }
    [rampRow,y] dy = y-rampRow(4);
    [dy,dx] if (dy>=0 && dy<60 && dy%30<25 && dx%70<64) {
        [rampChoose,dy,dx] return rampChoose(dy/30*4+dx/70);
    }
    [rampRow,y] dy = y-rampRow(6);
    [dy] if (dy>=0 && dy<29) {
        [dx] if (dx<106 || (dx>=112 && dx<165)) { [rampChangeColor,dx] return rampChangeColor(dx>=112); }
        [dx] if (dx>=171 && dx<218) { [rampAddStop] return rampAddStop(); }
        [dx] if (dx>=225 && dx<272) { [rampRemove] return rampRemove(); }
    }
    [rampRow,y] dy = y-rampRow(11);
    [dy,dx] if (dy>=0 && dy<31 && dx%70<62) {
        [dx] var slot = dx/70;
        [rampStored,slot,pending] if (!rampStored(slot) || pending==slot+1) {
            [rampStore,slot] if (rampStore(slot)) { [rampEdit,slot] rampEdit[15] = slot+1; }
            [] return 0;
        }
        [flags] if (flags/131072%2) { [rampEdit,slot] rampEdit[24] = slot+1; [] return 0; }
        [slot,rampRecall] if (rampRecall(slot)) { [rampEdit,slot] rampEdit[15] = slot+1; [] return 1; }
    }
    [] return 0;
}

unverified proc rampPointer(kind,flags,x,y,w,h) uses [rampLayout,rampEdit,rampMotion,rampRelease,rampHistory,rampFinish,rampBox,rampGrab,rampRow,rampSidebar,rampCheckpoint] {
    [kind,rampEdit,rampLayout,w,h] if (!rampEdit[0] || (kind!=1 && kind!=2 && kind!=6) || !rampLayout(w,h)) { [] return 0; }
    [kind] if (kind!=1) {
        [rampMotion,x,y] var moved = rampMotion(x,y);
        [kind] if (kind==2) { [rampRelease] return rampRelease(); }
        [moved] return moved;
    }
    [rampRelease] rampRelease();
    [y] if (y<56) {
        [rampEdit] rampEdit[24] = 0;
        [y] if (y<11 || y>=44) { [] return 2; }
        [x] if (x>=202 && x<283) { [rampHistory,x] rampHistory(x>=243); [] return 2; }
        [x] if (x>=300 && x<393) { [rampEdit] rampEdit[25] = !rampEdit[25]; [] return 2; }
        [x] if (x>=401 && x<496) { [rampEdit] rampEdit[14] = !rampEdit[14]; [] return 2; }
        [w,x] var edge = w-x;
        [edge] if (edge>19 && edge<=109) { [rampFinish] return rampFinish(2) ? 1 : 2; }
        [edge] if (edge>119 && edge<=201) { [rampFinish] return rampFinish(0); }
        [edge] if (edge>211 && edge<=329) { [rampFinish] return rampFinish(1) ? 1 : 2; }
        [] return 2;
    }
    [rampEdit] rampEdit[25] = 0;
    [x,rampBox] var dx = x-rampBox[4];
    [dx] if (dx< -22) {
        [rampEdit] rampEdit[24] = 0;
        [rampGrab,x,y] rampGrab(x,y,0);
        [] return 2;
    }
    [y,rampRow] var dy = y-rampRow(5);
    [dy,dx] if (dy>=0 && dy<40 && dx>= -8 && dx<281) {
        [rampEdit] rampEdit[24] = 0;
        [rampGrab,x,y] return rampGrab(x,y,1);
    }
    [] var i = 0;
    [i] while (i<3) {
        [rampRow,i,y] dy = y-rampRow(i+7);
        [dy,dx] if (dy>= -12 && dy<13 && dx>=80 && dx<220) {
            [rampEdit] rampEdit[24] = 0;
            [rampEdit,i] rampEdit[1] = i ? 4+i : 9;
            [rampMotion,x,y] return rampMotion(x,y);
        }
        [i] i = i+1;
    }
    [rampSidebar,dx,y,flags] if (rampSidebar(dx,y,flags)) { [rampCheckpoint] rampCheckpoint(); }
    [] return 2;
}

unverified proc rampKey(key,mods,again) uses [rampFocus,rampEdit,rampHistory,rampRelease,rampFinish,rampCopy,ramp,rampAlpha,rampAt,rampRGB,rampSet,rampMove,rampRemove,rampAddStop,rampChangeColor,rampCheckpoint,uiClamp] {
    [key] if (key==53) {
        [rampEdit] if (rampEdit[24]) { [rampEdit] rampEdit[24] = 0; [] return 2; }
        [rampEdit] if (rampEdit[1]) {
            [rampCopy,rampEdit] rampCopy(rampEdit[22],1);
            [rampEdit] rampEdit[1] = 0;
            [rampEdit] rampEdit[12] = 1;
            [] return 2;
        }
        [rampFinish] return rampFinish(0);
    }
    [key,again] if (!again && (key==36 || key==76)) {
        [rampRelease] rampRelease();
        [rampFinish] return rampFinish(2) ? 1 : 2;
    }
    [rampEdit] if (rampEdit[1]) { [] return 0; }
    [mods] var flags = mods/131072%16;
    [flags] if (flags>=8) {
        [key,flags] if (key==6 && flags<=9) { [rampHistory,flags] return rampHistory(flags==9); }
        [] return 0;
    }
    [rampEdit] rampEdit[24] = 0;
    [ramp] var i = ramp[1];
    [key] if (key==48) {
        [rampFocus,ramp,i,flags] rampFocus((i+ramp[0]+(flags%2 ? -1 : 1))%ramp[0]);
        [] return 2;
    }
    [again,key] if (again && (key<123 || key>126)) { [] return 0; }
    [rampEdit] rampEdit[25] = 0;
    [rampEdit] rampEdit[15] = 0;
    [flags,key] var step = (flags%2 ? 10 : 1)*(key==123 || key==125 ? -1 : 1);
    [key] if (key==123 || key==124) { [rampMove,rampAt,i,step,ramp] rampMove(rampAt[i]+(ramp[4] ? -step : step)); }
    [key] if (key==125 || key==126) { [rampSet,rampRGB,i,uiClamp,rampAlpha,step] rampSet(rampRGB[i],uiClamp(rampAlpha[i]+step,0,100)); }
    [key] if (key==51 || key==117) { [rampRemove] rampRemove(); }
    [key] if (key==24 || key==69) { [rampAddStop] rampAddStop(); }
    [key] if (key==7) { [ramp] ramp[4] = !ramp[4]; }
    [key] if (key==8) { [rampChangeColor] rampChangeColor(0); }
    [rampCheckpoint] rampCheckpoint();
    [] return 2;
}
