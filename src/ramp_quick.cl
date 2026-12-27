// One modal session. The drawing and its undo ring are immutable until
// Apply. [0] open, [1] drag, [2..5] endpoints, [6] overall opacity,
// [7..11] captured target, [12] needs proof, [13] error, [14] hide guides,
// [15] selected favorite + 1, [16..21] drag anchor and original endpoints,
// [22..23] undo cursor and last step, [24] replace favorite pending,
// [25] compare original, [26] drag offset.
buffer rampEdit[27];
// 0 is the original tool, 1..33 are the local undo ring. Row 34 is
// reserved for temporarily drawing built-in palettes in either workspace.
buffer rampSteps[1680];
unverified proc rampCopy(row,restore) uses [rampSteps,ramp,rampAt,rampRGB,rampAlpha,rampEdit] {
    [row] var base = 48*row;
    [] var i = 0;
    [i] while (i<12) {
        [restore] if (restore) {
            [i] if (i<6) { [ramp,i,rampSteps,base] ramp[i] = rampSteps[base+i]; }
            [i] if (i<5) { [rampEdit,i,rampSteps,base] rampEdit[2+i] = rampSteps[base+42+i]; }
            [rampAt,i,rampSteps,base] rampAt[i] = rampSteps[base+6+i];
            [rampRGB,i,rampSteps,base] rampRGB[i] = rampSteps[base+18+i];
            [rampAlpha,i,rampSteps,base] rampAlpha[i] = rampSteps[base+30+i];
        } else {
            [i] if (i<6) { [rampSteps,base,i,ramp] rampSteps[base+i] = ramp[i]; }
            [i] if (i<5) { [rampSteps,base,i,rampEdit] rampSteps[base+42+i] = rampEdit[2+i]; }
            [rampSteps,base,i,rampAt] rampSteps[base+6+i] = rampAt[i];
            [rampSteps,base,i,rampRGB] rampSteps[base+18+i] = rampRGB[i];
            [rampSteps,base,i,rampAlpha] rampSteps[base+30+i] = rampAlpha[i];
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampTitle(id) uses [tr] {
    [tr,id] return id==0 ? tr("前景至背景","FG to BG") : id==1 ? tr("淡出","Fade") :
        id==2 ? tr("晨曦","Aurora") : id==3 ? tr("暮光","Dusk") :
        id==4 ? tr("深海","Ocean") : id==5 ? tr("熔岩","Ember") :
        id==6 ? tr("光譜","Spectrum") : id==7 ? tr("石墨","Graphite") : tr("自訂","Custom");
}
unverified proc rampModeName(id) uses [tr] {
    [tr,id] return id==0 ? tr("線性","Linear") : id==1 ? tr("放射","Radial") :
        id==2 ? tr("反射","Reflected") : id==3 ? tr("菱形","Diamond") :
        id==4 ? tr("圓錐","Conical") : tr("螺旋","Spiral");
}
unverified proc rampTone(x,y,h,sample,col) uses [rect,brushMix] {
    [sample] var alpha = sample/16777216;
    [alpha] if (alpha==255) { [rect,x,y,h,sample] return rect(x,y,1,h,sample%16777216); }
    [] var j = 0;
    [j,h] while (j<h) {
        [col,j] var bg = (col/5+j/5)%2 ? 7567744 : 11975866;
        [rect,x,y,j,h,brushMix,bg,sample,alpha] rect(x,y+j,1,h-j<5 ? h-j : 5,brushMix(bg,sample%16777216,alpha));
        [j] j = j+5;
    }
    [] return 1;
}
unverified proc rampStrip(x,y,w,h,reverse) uses [rampTone,rampSample] {
    [] var i = 0;
    [i,w] while (i<w) {
        [i,w] var t = (1000*i+(w-1)/2)/(w-1);
        [rampTone,x,i,y,h,rampSample,reverse,t] rampTone(x+i,y,h,rampSample(reverse ? 1000-t : t),i);
        [i] i = i+1;
    }
    [] return 1;
}
// Preserve the current custom gradient while drawing preset samples.
// Four columns, two rows. Controls and hit testing use the same metrics.
unverified proc rampPalettes(x,y,pitch,step) uses [rampCopy,rampChoose,ramp,rampStrip,uiRound] {
    [ramp] var active = ramp[5];
    [rampCopy] rampCopy(34,0);
    [] var i = 0;
    [i] while (i<8) {
        [x,i,pitch] var left = x+i%4*pitch;
        [y,i,step] var top = y+i/4*step;
        [rampChoose,i] rampChoose(i);
        [uiRound,left,top,pitch,step,i,active] uiRound(left,top,pitch-6,step-5,i==active ? 9033471 : 3948361);
        [rampStrip,left,top,pitch,step,ramp] rampStrip(left+3,top+3,pitch-12,step-11,ramp[4]);
        [i] i = i+1;
    }
    [rampCopy] return rampCopy(34,1);
}
unverified proc rampDock(x,h) uses [rampSync,dockY,dockHeight,label,rampTitle,ramp,tr,rampPalettes,english] {
    [rampSync] rampSync();
    [dockY,h] var top = dockY(1,h);
    [dockHeight,h] var height = dockHeight(1,h);
    [label,x,top,tr] label(x+21,top+6,13,16053750,tr("漸層預設","Gradients"));
    [label,x,top,rampTitle,ramp] label(x+161,top+6,12,9033471,rampTitle(ramp[5]));
    [height] var step = height<100 ? 23 : height<139 ? 32 : 36;
    [rampPalettes,x,top,step] rampPalettes(x+14,top+30,56,step);
    [height] if (height>=110) {
        [label,x,top,step,english,tr] label(x+15,top+31+step*2,english() ? 11 : 12,12041670,
            tr("⇧G   調整色標與透明度","⇧G   Edit stops and opacity"));
    }
    [] return 1;
}
unverified proc rampDockHit(sx,y,h) uses [dockY,dockHeight,rampChoose,rampOpen] {
    [y,dockY,h] var dy = y-dockY(1,h)-30;
    [dockHeight,h] var height = dockHeight(1,h);
    [height] var step = height<100 ? 23 : height<139 ? 32 : 36;
    [sx] var dx = sx-14;
    [dy,dx,step] if (dy>=0 && dx>=0 && dx<224 && dx%56<50 && dy<2*step && dy%step<step-5) {
        [rampChoose,dy,step,dx] rampChoose(dy/step*4+dx/56);
    }
    [height,dy,step] if (height>=110 && dy>=step*2) { [rampOpen] return rampOpen(); }
    [] return 1;
}

unverified proc rampToolbar(w) uses [rampSync,uiTrack,rampStrip,ramp,uiRound,label,rampModeName,tr] {
    [rampSync] rampSync();
    [uiTrack,w] var edge = 420+uiTrack(w);
    [rampStrip,edge,ramp] rampStrip(300,15,edge-415,26,ramp[4]);
    [uiRound,edge] uiRound(edge-105,12,100,32,3750462);
    [label,edge,rampModeName,ramp] label(edge-96,19,12,16053750,rampModeName(ramp[2]));
    [label,edge,tr] return label(edge-35,18,12,9033471,tr("編輯","Edit"));
}
