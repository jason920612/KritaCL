// KritaCL workspace. Integer coordinates are logical points, origin at top left.
// Wheel pixels, hue, rendered hue + 1, observed rgb + 1, drag target, opacity preview.
buffer uiPicker[6];
// Store the background's complement so a fresh document starts with white.
buffer uiBackdrop[1];

unverified proc uiSwapColors() uses [state,uiBackdrop] {
    [state] var oldInk = state[1];
    [state,uiBackdrop] state[1] = 16777215-uiBackdrop[0];
    [uiBackdrop,oldInk] uiBackdrop[0] = 16777215-oldInk;
    [] return 1;
}

unverified proc uiClamp(v,lo,hi) uses [] {
    [v,lo,hi] return v < lo ? lo : v > hi ? hi : v;
}

unverified proc uiMinimum(c) uses [] {
    [c] var r = c/65536;
    [c] var g = c/256%256;
    [c] var b = c%256;
    [r,g,b] return r<g ? (r<b ? r : b) : (g<b ? g : b);
}

// Hue has six sectors of 256 steps. Preserve hue while picking neutral tones.
unverified proc uiSyncHue() uses [uiPicker,state,uiMinimum] {
    [state] var c = state[1];
    [uiPicker,c] if (uiPicker[3]==c+1) { [] return 0; }
    [uiPicker,c] uiPicker[3] = c+1;
    [c] var r = c/65536;
    [c] var g = c/256%256;
    [c] var b = c%256;
    [uiMinimum,c] var high = 255-uiMinimum(16777215-c);
    [high,uiMinimum,c] var delta = high-uiMinimum(c);
    [delta] if (!delta) { [] return 0; }
    [uiPicker,r,g,b,delta,high] uiPicker[1] = (r==high ? 1536+(g-b)*256/delta :
        g==high ? 512+(b-r)*256/delta : 1024+(r-g)*256/delta)%1536;
    [] return 0;
}

unverified proc uiSpectrum(hue) uses [] {
    [hue] var k = hue%256;
    [hue,k] return hue<256 ? 16711680+k*256 :
        hue<512 ? (255-k)*65536+65280 :
        hue<768 ? 65280+k :
        hue<1024 ? (255-k)*256+255 :
        hue<1280 ? k*65536+255 : 16711680+255-k;
}

// Quarter atan approximation. Both drawing and hit testing use this mapping.
unverified proc uiAngle(dx,dy) uses [] {
    [dx] var a = dx<0 ? -dx : dx;
    [dy] var b = dy<0 ? -dy : dy;
    [a,b] if (!a && !b) { [] return 0; }
    [a,b] var t = a>b ? 1024*b/a : 1024*a/b;
    [t] var h = (t*(192*1024+67*(1024-t))+524288)/1048576;
    [a,b] if (b>a) { [h] h = 384-h; }
    [dx] if (dx<0) { [h] h = 768-h; }
    [dy,h] return dy>0 ? (1536-h)%1536 : h;
}

unverified proc uiTint(hot,white,chroma) uses [] {
    [hot,white,chroma] return (white+hot/65536*chroma/255)*65536+
        (white+hot/256%256*chroma/255)*256+white+hot%256*chroma/255;
}

// Only regenerate the inner triangle on hue changes. Retain the full ring.
unverified proc uiRasterWheel() uses [uiPicker,memAlloc,uiAngle,uiSpectrum,store32,uiTint,uiClamp] {
    [uiPicker] var hue = uiPicker[1];
    [uiPicker,hue] if (uiPicker[2]==hue+1) { [] return 0; }
    [uiPicker] var fresh = !uiPicker[0];
    [fresh] if (fresh) {
        [uiPicker,memAlloc] uiPicker[0] = memAlloc(589824);
        [uiPicker] if (!uiPicker[0]) { [] return 0; }
    }
    [uiPicker] var ptr = uiPicker[0];
    [uiSpectrum,hue] var hot = uiSpectrum(hue);
    [fresh] var dy = fresh ? -192 : -138;
    [dy,fresh] while (dy<=(fresh ? 191 : 70)) {
        [dy] var span = (dy+138)*120/208;
        [fresh,span] var dx = fresh ? -192 : -span;
        [dx,fresh,span] while (dx<=(fresh ? 191 : span)) {
            [dx,dy] var r2 = dx*dx+dy*dy;
            [] var c = 2829359;
            [r2] if (r2>=24336 && r2<35344) {
                [uiAngle,uiSpectrum,dx,dy] var wheel = uiSpectrum(uiAngle(dx,dy));
                [wheel] c = wheel;
            } else {
                [dy,dx,span] if (dy>=-138 && dy<=70 && dx>=-span && dx<=span) {
                    [dy] var grey = (dy+138)*255/208;
                    [uiTint,hot,uiClamp,grey,dx] c = uiTint(hot,uiClamp((grey-dx*255/120)/2,0,grey),255-grey);
                }
            }
            [store32,ptr,dx,dy,c] store32(ptr,4*((dy+192)*384+dx+192),4278190080+c);
            [dx] dx = dx+1;
        }
        [dy] dy = dy+1;
    }
    [uiPicker,hue] uiPicker[2] = hue+1;
    [] return 0;
}

unverified proc uiDot(cx,cy,c) uses [disk] {
    [disk,cx,cy] disk(cx,cy,7,1250325);
    [disk,cx,cy] disk(cx,cy,6,16777215);
    [disk,cx,cy,c] return disk(cx,cy,4,c);
}

unverified proc uiWheel(cx,cy) uses [uiSyncHue,uiRasterWheel,uiBlit,uiPicker,state,uiMinimum,uiDot,uiSpectrum,uiAngle] {
    [uiSyncHue] uiSyncHue();
    [uiRasterWheel] uiRasterWheel();
    [uiPicker] if (!uiPicker[0]) { [] return 0; }
    [uiBlit,uiPicker,cx,cy] uiBlit(uiPicker[0],cx-96,cy-96);
    [uiPicker] var hue = uiPicker[1];
    // Find the corresponding direction in the first octant by bisection.
    [hue] var targetH = hue%384;
    [targetH] if (targetH>192) { [targetH] targetH = 384-targetH; }
    [] var tx = 86;
    [] var ty = 0;
    [uiAngle,tx,ty,targetH] while (uiAngle(tx,-ty)<targetH) {
        [ty] ty = ty+1;
        [tx,ty] if (tx*tx+ty*ty>7482) { [tx] tx = tx-1; }
    }
    [hue] if ((hue/192+1)/2%2) {
        [tx] var swap = tx;
        [ty] tx = ty;
        [swap] ty = swap;
    }
    [hue] if (hue>=384 && hue<1152) { [tx] tx = -tx; }
    [hue] if (hue>=768) { [ty] ty = -ty; }
    [uiDot,cx,cy,tx,ty,uiSpectrum,hue] uiDot(cx+tx,cy-ty,uiSpectrum(hue));
    [state] var c = state[1];
    [uiMinimum,c] var white = uiMinimum(c);
    [uiMinimum,c] var black = uiMinimum(16777215-c);
    [uiDot,cx,cy,c,white,black] return uiDot(cx+(black-white)*60/255,cy-69+(black+white)*104/255,c);
}

// Each preset is a real (radius, opacity) pair for the round brush.
unverified proc uiRadius(idx) uses [] {
    [idx] return idx%4==0 ? 2 : idx%4==1 ? 6 : idx%4==2 ? 16 : 32;
}
unverified proc uiOpacity(idx) uses [] {
    [idx] return idx<4 ? 100 : 40;
}
unverified proc uiSwatch(idx) uses [] {
    [idx] return idx==0 ? 16777215 : idx==1 ? 16700276 : idx==2 ? 16755332 :
        idx==3 ? 15490896 : idx==4 ? 8232273 : idx==5 ? 2004110 :
        idx==6 ? 3113149 : 1777707;
}
unverified proc uiValue(n,unitText) uses [capture,put,num,finish] {
    [capture] capture();
    [num,n] num(n);
    [put,unitText] put(unitText);
    [finish] return finish();
}

unverified proc uiRound(x,y,w,h,c) uses [rect,disk] {
    [rect,x,y,w,h,c] rect(x+3,y,w-6,h,c);
    [rect,x,y,w,h,c] rect(x,y+3,w,h-6,c);
    [disk,x,y,c] disk(x+3,y+3,3,c);
    [disk,x,y,w,c] disk(x+w-3,y+3,3,c);
    [disk,x,y,h,c] disk(x+3,y+h-3,3,c);
    [disk,x,y,w,h,c] return disk(x+w-3,y+h-3,3,c);
}

unverified proc uiToolIcon(x,y,kind,c) uses [line,disk,rect] {
    [kind] if (kind==0) {
        [line,x,y,c] line(x-3,y+3,x+10,y-10,3,c);
        [line,x,y,c] line(x-3,y+3,x+6,y-6,5,c);
        [disk,x,y,c] disk(x-6,y+6,4,c);
        [line,x,y,c] line(x-6,y+7,x-11,y+10,3,c);
        [line,x,y,c] return line(x-6,y+8,x-11,y+10,2,c);
    }
    [kind] if (kind==1) {
        [line,x,y,c] line(x-11,y+3,x+3,y-11,2,c);
        [line,x,y,c] line(x+3,y-11,x+11,y-3,2,c);
        [line,x,y,c] line(x+11,y-3,x-1,y+9,2,c);
        [line,x,y,c] line(x-11,y+3,x-5,y+9,2,c);
        [line,x,y,c] line(x-5,y-3,x+3,y+5,2,c);
        [line,x,y,c] return line(x-5,y+9,x+11,y+9,2,c);
    }
    [kind] if (kind==2) {
        [disk,x,y,c] disk(x+7,y-7,4,c);
        [line,x,y,c] line(x+7,y-7,x+3,y-3,5,c);
        [line,x,y,c] line(x,y-7,x+7,y,2,c);
        [line,x,y,c] line(x+1,y-5,x-8,y+4,2,c);
        [line,x,y,c] line(x+5,y-1,x-4,y+8,2,c);
        [line,x,y,c] line(x-8,y+4,x-10,y+10,2,c);
        [line,x,y,c] return line(x-4,y+8,x-10,y+10,2,c);
    }
    // Hand silhouette for the pan tool.
    [line,x,y,c] line(x-6,y+2,x-6,y-7,2,c);
    [line,x,y,c] line(x-6,y-7,x-3,y-7,2,c);
    [line,x,y,c] line(x-3,y-3,x-3,y-11,2,c);
    [line,x,y,c] line(x-3,y-11,x+1,y-11,2,c);
    [line,x,y,c] line(x+1,y-3,x+1,y-11,2,c);
    [line,x,y,c] line(x+1,y-9,x+5,y-9,2,c);
    [line,x,y,c] line(x+5,y-2,x+5,y-9,2,c);
    [line,x,y,c] line(x-6,y+2,x-10,y-2,2,c);
    [line,x,y,c] line(x-10,y-2,x-11,y,2,c);
    [line,x,y,c] line(x-11,y,x-4,y+10,2,c);
    [line,x,y,c] line(x-4,y+10,x+5,y+10,2,c);
    [line,x,y,c] line(x+5,y+10,x+9,y+3,2,c);
    [line,x,y,c] line(x+9,y+3,x+9,y-5,2,c);
    [rect,x,y,c] return rect(x+5,y-7,4,2,c);
}

unverified proc uiHistoryIcon(x,y,d,c) uses [line] {
    [line,x,y,d,c] line(x-3*d,y-10,x-9*d,y-4,2,c);
    [line,x,y,d,c] line(x-9*d,y-4,x-3*d,y+2,2,c);
    [line,x,y,d,c] line(x-9*d,y-4,x+5*d,y-4,2,c);
    [line,x,y,d,c] line(x+5*d,y-4,x+9*d,y-1,2,c);
    [line,x,y,d,c] line(x+9*d,y-1,x+9*d,y+5,2,c);
    [line,x,y,d,c] line(x+9*d,y+5,x+5*d,y+8,2,c);
    [line,x,y,d,c] return line(x+5*d,y+8,x-d,y+8,2,c);
}

unverified proc uiTrack(w) uses [uiClamp] {
    [uiClamp,w] return uiClamp((w-696)/2,74,224);
}
unverified proc uiSlider(x,width,pct) uses [rect,disk] {
    [x,width,pct] var tip = x+width*pct/100;
    [rect,x,width] rect(x,26,width,4,5725027);
    [x,tip] if (tip>x) { [rect,x,tip] rect(x,26,tip-x,4,7715308); }
    [disk,tip] disk(tip,29,8,1710877);
    [disk,tip] return disk(tip,28,7,16053750);
}

unverified proc uiToolbar(w) uses [state,uiBackdrop,uiHistoryIcon,rect,label,uiToolIcon,uiRound,uiTrack,uiSlider,uiValue,line] {
    [rect,w] rect(0,0,w,56,2434600);
    [rect,w] rect(0,55,w,1,4671823);
    [uiHistoryIcon] uiHistoryIcon(26,28,1,14935786);
    [uiHistoryIcon] uiHistoryIcon(67,28,-1,14935786);
    [rect] rect(94,12,1,32,4671823);
    [state] var kind = state[3];
    [uiToolIcon,kind] uiToolIcon(126,28,kind,14935786);
    [label,kind] label(150,18,15,16053750,kind==0 ? "圓筆" : kind==1 ? "橡皮擦" : kind==2 ? "滴管" : "平移");
    [uiRound,uiBackdrop] uiRound(243,22,24,22,16777215-uiBackdrop[0]);
    [uiRound] uiRound(230,11,26,25,1710877);
    [uiRound,state] uiRound(231,12,24,23,state[1]);
    [rect] rect(284,12,1,32,4671823);
    [uiTrack,w] var sw = uiTrack(w);
    [label] label(300,18,14,14935786,"大小");
    [uiSlider,sw,state] uiSlider(348,sw,(state[0]-1)*100/99);
    [label,sw,uiValue,state] label(363+sw,18,14,16053750,uiValue(state[0]*2," px"));
    [label,sw] label(430+sw,18,14,14935786,"不透明度");
    [uiSlider,sw,state] uiSlider(506+sw,sw,state[2]);
    [label,sw,uiValue,state] label(522+2*sw,18,14,16053750,uiValue(state[2],"%"));
    [uiRound,w] uiRound(w-119,11,104,34,2513283);
    [line,w] line(w-102,19,w-102,30,2,16053750);
    [line,w] line(w-107,25,w-102,30,2,16053750);
    [line,w] line(w-97,25,w-102,30,2,16053750);
    [rect,w] rect(w-110,34,16,2,16053750);
    [label,w] return label(w-87,18,14,16053750,"儲存 ORA");
}

// Additional breathing space for large windows, without hiding the layer.
unverified proc uiGap(h) uses [uiClamp] {
    [uiClamp,h] return uiClamp((h-680)/8,0,20);
}

// Windows under 650 pt high trade two captions for a fourth visible layer.
unverified proc uiChipY(h) uses [uiGap] {
    [h,uiGap] return h<650 ? 290 : 315+uiGap(h)*2;
}
unverified proc uiPresetY(h) uses [uiGap] {
    [h,uiGap] return h<650 ? 324 : 389+uiGap(h)*3;
}
unverified proc uiLayerY(h) uses [uiGap] {
    [h,uiGap] return h<650 ? 395 : 469+uiGap(h)*5;
}
unverified proc uiLayerHeight(h) uses [uiClamp,uiLayerY] {
    [uiClamp,h,uiLayerY] return uiClamp((h-26-uiLayerY(h)-62)/4,22,40);
}

unverified proc uiStroke(cx,cy,idx) uses [uiRadius,line] {
    [uiRadius,idx] var thick = 1+idx%4*2+uiRadius(idx)/10;
    [idx] var c = idx<4 ? 16053750 : 8883867;
    [line,cx,cy,thick,c] line(cx-14,cy+3,cx-10,cy+5,thick,c);
    [line,cx,cy,thick,c] line(cx-10,cy+5,cx-6,cy+4,thick,c);
    [line,cx,cy,thick,c] line(cx-6,cy+4,cx+6,cy-4,thick,c);
    [line,cx,cy,thick,c] line(cx+6,cy-4,cx+10,cy-5,thick,c);
    [line,cx,cy,thick,c] return line(cx+10,cy-5,cx+14,cy-3,thick,c);
}

unverified proc uiRail(h) uses [rect,uiRound,uiToolIcon,state,line,smoothing,label] {
    [rect,h] rect(0,56,52,h-82,2434600);
    [rect,h] rect(51,56,1,h-82,4671823);
    [] var idx = 0;
    [idx] while (idx<4) {
        [idx] var cy = 86+idx*48;
        [state,idx] if (state[3]==idx) {
            [uiRound,cy] uiRound(5,cy-21,41,42,3704520);
        }
        [uiToolIcon,cy,idx,state] uiToolIcon(26,cy,idx,state[3]==idx ? 16777215 : 14935786);
        [idx] idx = idx+1;
    }
    [rect] rect(10,262,32,1,4671823);
    // Fit canvas icon.
    [] var k = 0;
    [k] while (k<4) {
        [k] var fx = k%2 ? 1 : -1;
        [k] var fy = k/2 ? 1 : -1;
        [line,fx,fy] line(26+fx*10,291+fy*9,26+fx*10,291+fy*3,2,14935786);
        [line,fx,fy] line(26+fx*10,291+fy*9,26+fx*4,291+fy*9,2,14935786);
        [k] k = k+1;
    }
    [rect] rect(10,318,32,1,4671823);
    [smoothing] if (smoothing()) { [uiRound] uiRound(5,329,41,50,3704520); }
    [line] line(14,350,17,345,2,14935786);
    [line] line(17,345,21,343,2,14935786);
    [line] line(21,343,30,347,2,14935786);
    [line] line(30,347,34,345,2,14935786);
    [line] line(34,345,38,339,2,14935786);
    [label] label(14,356,12,16053750,"防抖");
    [] return 0;
}

unverified proc uiEye(cx,cy,visible) uses [line,disk] {
    [visible] var c = visible ? 14935786 : 8883867;
    [] var sign = -1;
    [sign] while (sign<=1) {
        [line,cx,cy,sign,c] line(cx-9,cy,cx-4,cy+sign*4,1,c);
        [line,cx,cy,sign,c] line(cx-4,cy+sign*4,cx+4,cy+sign*4,1,c);
        [line,cx,cy,sign,c] line(cx+4,cy+sign*4,cx+9,cy,1,c);
        [sign] sign = sign+2;
    }
    [visible] if (visible) { [disk,cx,cy,c] return disk(cx,cy,2,c); }
    [line,cx,cy,c] return line(cx-7,cy+7,cx+7,cy-7,2,c);
}

unverified proc uiLayerControls(x,y,active,total,pct) uses [label,rect,uiValue,line,disk] {
    [rect,x,y] rect(x,y,248,1,4671823);
    [label,x,y] label(x+14,y+6,15,16053750,"圖層");
    [total] var c = total<4 ? 14935786 : 6448746;
    [rect,x,y,c] rect(x+63,y+14,14,2,c);
    [rect,x,y,c] rect(x+69,y+8,2,14,c);
    [active,total] c = active+1<total ? 14935786 : 6448746;
    [line,x,y,c] line(x+96,y+18,x+102,y+12,2,c);
    [line,x,y,c] line(x+102,y+12,x+108,y+18,2,c);
    [active] c = active>0 ? 14935786 : 6448746;
    [line,x,y,c] line(x+126,y+12,x+132,y+18,2,c);
    [line,x,y,c] line(x+132,y+18,x+138,y+12,2,c);
    [label,x,y] label(x+160,y+7,13,14935786,"清空");
    [total] c = total>1 ? 14935786 : 6448746;
    [rect,x,y,c] rect(x+215,y+9,16,2,c);
    [rect,x,y,c] rect(x+220,y+6,6,2,c);
    [line,x,y,c] line(x+217,y+13,x+218,y+22,2,c);
    [line,x,y,c] line(x+218,y+22,x+228,y+22,2,c);
    [line,x,y,c] line(x+228,y+22,x+229,y+13,2,c);
    [label,x,y] label(x+14,y+36,12,12041670,"不透明度");
    [rect,x,y] rect(x+82,y+43,100,3,5725027);
    [pct] if (pct) { [rect,x,y,pct] rect(x+82,y+43,pct,3,7715308); }
    [disk,x,y,pct] disk(x+82+pct,y+44,6,16053750);
    [label,x,y,uiValue,pct] return label(x+198,y+36,12,14935786,uiValue(pct,"%"));
}

unverified proc uiLayers(x,h) uses [uiLayerY,uiLayerHeight,layerCount,layerActive,uiPicker,state,layerOpacity,uiLayerControls,uiRound,uiEye,layerVisible,layerId,label,rect,uiValue] {
    [uiLayerY,h] var y = uiLayerY(h);
    [uiLayerHeight,h] var pitch = uiLayerHeight(h);
    [layerCount] var total = layerCount();
    [layerActive] var active = layerActive();
    [uiPicker,state,layerOpacity,active] var pct = uiPicker[4]==5 && state[10]==3 ? uiPicker[5] : layerOpacity(active);
    [uiLayerControls,x,y,active,total,pct] uiLayerControls(x,y,active,total,pct);
    [] var i = 0;
    [i,total] while (i<total) {
        [total,i] var plane = total-1-i;
        [layerVisible,plane] var visible = layerVisible(plane);
        [y,i,pitch] var top = y+60+i*pitch;
        [top,pitch] var cy = top+(pitch-2)/2;
        [plane,active] var chosen = plane==active;
        [uiRound,x,top,pitch,chosen] uiRound(x+10,top,228,pitch-2,chosen ? 2773364 : 2434600);
        [uiEye,x,cy,visible] uiEye(x+29,cy,visible);
        [rect,x,cy,chosen] rect(x+53,cy-8,20,13,chosen ? 7715308 : 6448746);
        [rect,x,cy,visible] rect(x+56,cy-5,20,13,visible ? 16053750 : 8883867);
        [label,x,cy,visible] label(x+90,cy-9,13,visible ? 16053750 : 8883867,"圖層");
        [label,x,cy,visible,uiValue,layerId,plane] label(x+122,cy-9,13,visible ? 16053750 : 8883867,uiValue(layerId(plane),""));
        [label,x,cy,uiValue,chosen,pct,layerOpacity,plane] label(x+189,cy-8,12,12041670,uiValue(chosen ? pct : layerOpacity(plane),"%"));
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc uiDock(w,h) uses [uiGap,uiWheel,state,label,uiValue,rect,uiSwatch,uiRound,uiStroke,uiRadius,uiOpacity,uiChipY,uiPresetY,uiLayers] {
    [w] var x = w-248;
    [uiGap,h] var gap = uiGap(h);
    [rect,x,h] rect(x,56,248,h-82,2829359);
    [rect,x,h] rect(x,56,1,h-82,4671823);
    [label,x] label(x+16,67,15,16053750,"色彩");
    [state] var c = state[1];
    [label,x,uiValue,c] label(x+87,69,12,12041670,uiValue(c/65536,""));
    [label,x,uiValue,c] label(x+144,69,12,12041670,uiValue(c/256%256,""));
    [label,x,uiValue,c] label(x+201,69,12,12041670,uiValue(c%256,""));
    [label,x] label(x+73,69,12,16755332,"R");
    [label,x] label(x+129,69,12,8232273,"G");
    [label,x] label(x+187,69,12,7715308,"B");
    [uiWheel,x,gap] uiWheel(x+124,190+gap);
    [h] if (h>=650) { [label,x,gap] label(x+16,293+gap*2,12,12041670,"色票"); }
    [] var idx = 0;
    [idx] while (idx<8) {
        [uiSwatch,idx] var chip = uiSwatch(idx);
        [x,idx] var sx = x+15+idx*28;
        [uiChipY,h] var sy = uiChipY(h);
        [chip,c] if (chip==c) {
            [uiRound,sx,sy] uiRound(sx-2,sy-2,26,26,7715308);
            [uiRound,sx,sy] uiRound(sx-1,sy-1,24,24,1710877);
        }
        [uiRound,sx,sy,chip] uiRound(sx,sy,22,22,chip);
        [idx] idx = idx+1;
    }
    [gap,h] var brushY = h<650 ? 318 : 352+gap*3;
    [rect,x,brushY] rect(x,brushY,248,1,4671823);
    [h] if (h>=650) { [label,x,brushY] label(x+16,brushY+9,15,16053750,"筆刷預設"); }
    [] idx = 0;
    [idx] while (idx<8) {
        [x,idx] var bx = x+14+idx%4*56;
        [uiPresetY,h,idx,gap] var by = uiPresetY(h)+idx/4*(36+gap/2);
        [state,uiRadius,uiOpacity,idx] var chosen = state[3]==0 && state[0]==uiRadius(idx) && state[2]==uiOpacity(idx);
        [uiRound,bx,by,chosen,gap] uiRound(bx,by,50,31+gap/2,chosen ? 7715308 : 4671823);
        [uiRound,bx,by,chosen,gap] uiRound(bx+1,by+1,48,29+gap/2,chosen ? 2773364 : 2303531);
        [uiStroke,bx,by,idx,gap] uiStroke(bx+25,by+15+gap/4,idx);
        [idx] idx = idx+1;
    }

    [uiLayers,x,h] return uiLayers(x,h);
}

unverified proc uiStatus(w,h) uses [rect,label,uiValue,state,uiRound] {
    [h] var y = h-26;
    [rect,w,y] rect(0,y,w,26,2434600);
    [rect,w,y] rect(0,y,w,1,4671823);
    [label,y] label(16,y+5,12,14935786,"1200 × 800 px");
    [label,y] label(138,y+5,12,12041670,"RGBA8    /    sRGB");
    [uiRound,w,y] uiRound(w-514,y+3,79,20,3750462);
    [uiRound,w,y] uiRound(w-426,y+3,84,20,3750462);
    [uiRound,w,y] uiRound(w-333,y+3,84,20,3750462);
    [label,w,y] label(w-499,y+5,12,14935786,"匯入圖片");
    [label,w,y] label(w-414,y+5,12,14935786,"匯出 JPEG");
    [label,w,y] label(w-319,y+5,12,14935786,"匯出 PNG");
    [label,w,y] label(w-210,y+5,12,14935786,"符合視窗");
    [rect,w,y] rect(w-138,y+5,1,16,4671823);
    [rect,w,y] rect(w-115,y+13,11,2,14935786);
    [label,w,y,state,uiValue] label(w-83,y+5,12,16053750,uiValue(state[4],"%"));
    [rect,w,y] rect(w-31,y+13,11,2,14935786);
    [rect,w,y] return rect(w-27,y+9,2,10,14935786);
}

unverified proc drawUI(w,h) uses [rect,uiToolbar,uiRail,uiDock,uiStatus,state] {
    [rect,w,h] rect(0,0,w,h,1710877);
    [state] if (state[14]) { [] return 0; }
    [uiToolbar,w] uiToolbar(w);
    [uiRail,h] uiRail(h);
    [uiDock,w,h] uiDock(w,h);
    [uiStatus,w,h] return uiStatus(w,h);
}

unverified proc uiDrag(x,y,w,h) uses [uiPicker,uiTrack,state,uiClamp,uiAngle,uiGap,uiSpectrum,uiTint,uiMinimum] {
    [uiPicker] var mode = uiPicker[4];
    [uiTrack,w] var sw = uiTrack(w);
    [mode] if (mode==1) {
        [state,uiClamp,x,sw] state[0] = uiClamp((99*(x-348)+sw/2)/sw+1,1,100);
        [] return 1;
    }
    [mode] if (mode==2) {
        [state,uiClamp,x,sw] state[2] = uiClamp((100*(x-sw-506)+sw/2)/sw,0,100);
        [] return 1;
    }
    [mode] if (mode==5) {
        [uiPicker,uiClamp,x,w] uiPicker[5] = uiClamp(x-w+166,0,100);
        [] return 1;
    }
    [mode] if (mode!=3 && mode!=4) { [] return 0; }
    [x,w] var dx = x-w+124;
    [y,uiGap,h] var dy = y-190-uiGap(h);
    [state,uiMinimum] var white = uiMinimum(state[1]);
    [state,uiMinimum] var black = uiMinimum(16777215-state[1]);
    [mode] if (mode==3) {
        [uiPicker,uiAngle,dx,dy] uiPicker[1] = uiAngle(dx,dy);
        [black,white] if (black+white>=255) { [] white = 0; [] black = 0; }
    } else {
        [uiClamp,dy] var grey = uiClamp(((dy+69)*255+52)/104,0,255);
        [uiClamp,grey,dx] white = uiClamp((grey-dx*255/60)/2,0,grey);
        [grey,white] black = grey-white;
    }
    [state,uiTint,uiSpectrum,uiPicker,white,black] state[1] = uiTint(uiSpectrum(uiPicker[1]),white,255-white-black);
    [uiPicker,state] uiPicker[3] = state[1]+1;
    [state] state[3] = 0;
    [] return 1;
}

unverified proc uiDrop() uses [uiPicker,layerSetOpacity] {
    // Capture one history entry for the entire layer opacity adjustment.
    [uiPicker] if (uiPicker[4]==5) {
        [layerSetOpacity,uiPicker] layerSetOpacity(uiPicker[5]);
    }
    [uiPicker] uiPicker[4] = 0;
    [] return 1;
}

unverified proc uiLayerHit(sx,y,h) uses [uiLayerY,uiLayerHeight,layerAdd,layerDelete,layerShift,layerSelect,layerToggle,layerCount,uiPicker,uiClamp] {
    [y,uiLayerY,h] var dy = y-uiLayerY(h);
    [dy,sx] if (dy<0 || sx<10 || sx>=238) { [] return 1; }
    [dy] if (dy<30) {
        [sx] if (sx>=55 && sx<86) { [layerAdd] layerAdd(); }
        [sx] if (sx>=86 && sx<117) { [layerShift] layerShift(1); }
        [sx] if (sx>=117 && sx<148) { [layerShift] layerShift(-1); }
        [sx] if (sx>=151 && sx<195) { [] return 4; }
        [sx] if (sx>=207) { [layerDelete] layerDelete(); }
        [] return 1;
    }
    [dy] if (dy<60) {
        [sx] if (sx<74 || sx>190) { [] return 1; }
        [uiPicker] uiPicker[4] = 5;
        [uiPicker,uiClamp,sx] uiPicker[5] = uiClamp(sx-82,0,100);
        [] return 9;
    }
    [dy,layerCount,uiLayerHeight,h] var i = layerCount()-1-(dy-60)/uiLayerHeight(h);
    [i] if (i<0) { [] return 1; }
    [sx] if (sx<47) { [layerToggle,i] layerToggle(i); }
    else { [layerSelect,i] layerSelect(i); }
    [] return 1;
}

// 0 canvas, 1 panel, 2 undo, 3 redo, 4 clear, 5 PNG, 6-/7 fit/8+,
// 9 drag, 10 import image, 11 export JPEG, 12 save layered document.
unverified proc uiHit(x,y,w,h) uses [uiPicker,uiTrack,state,uiSyncHue,uiDrag,uiGap,uiSwatch,uiRadius,uiOpacity,uiSwapColors,uiLayerHit,uiChipY,uiPresetY,toggleSmooth] {
    [uiPicker] uiPicker[4] = 0;
    [y] if (y<56) {
        [y] if (y<7 || y>48) { [] return 1; }
        [x] if (x>=6 && x<47) { [] return 2; }
        [x] if (x>=47 && x<88) { [] return 3; }
        [x,w] if (x>=w-119 && x<w-15) { [] return 12; }
        [x] if (x>=230 && x<267) { [uiSwapColors] return uiSwapColors(); }
        [uiTrack,w] var sw = uiTrack(w);
        [x,sw] if (x>=339 && x<=357+sw) { [uiPicker] uiPicker[4] = 1; }
        [x,sw] if (x>=497+sw && x<=515+2*sw) { [uiPicker] uiPicker[4] = 2; }
        [uiPicker] if (!uiPicker[4]) { [] return 1; }
        [uiDrag,x,y,w,h] uiDrag(x,y,w,h);
        [] return 9;
    }
    [y,h] if (y>=h-26) {
        [x,w] if (x>=w-514 && x<w-435) { [] return 10; }
        [x,w] if (x>=w-426 && x<w-342) { [] return 11; }
        [x,w] if (x>=w-333 && x<w-249) { [] return 5; }
        [x,w] return x<w-219 ? 1 : x<w-138 ? 7 : x<w-92 ? 6 : x>=w-44 ? 8 : 1;
    }
    [x] if (x<52) {
        [y] if (y>=62 && y<254) { [state,y] state[3] = (y-62)/48; }
        [y] if (y>=329 && y<379) { [toggleSmooth] toggleSmooth(); }
        [y] return y>=270 && y<=312 ? 7 : 1;
    }
    [x,w] var sx = x-w+248;
    [sx] if (sx<0) { [] return 0; }
    [uiGap,h] var gap = uiGap(h);
    [sx] var dx = sx-124;
    [y,gap] var dy = y-190-gap;
    [dx,dy] var r2 = dx*dx+dy*dy;
    [r2] if (r2<=9216) {
        [uiSyncHue] uiSyncHue();
        [uiPicker,r2] uiPicker[4] = r2>5476 ? 3 : 4;
        [uiDrag,x,y,w,h] uiDrag(x,y,w,h);
        [] return 9;
    }
    [uiChipY,h] var chipY = uiChipY(h);
    [y,chipY,sx] if (y>=chipY-3 && y<chipY+25 && sx>=12 && sx<236) {
        [state,uiSwatch,sx] state[1] = uiSwatch((sx-12)/28);
        [state] state[3] = 0;
        [] return 1;
    }
    [uiPresetY,h] var brushY = uiPresetY(h)-2;
    [y,brushY,gap,sx] if (y>=brushY && y<brushY+2*(36+gap/2) && sx>=11 && sx<235) {
        [y,brushY,gap,sx] var idx = (y-brushY)/(36+gap/2)*4+(sx-11)/56;
        [state,uiRadius,idx] state[0] = uiRadius(idx);
        [state,uiOpacity,idx] state[2] = uiOpacity(idx);
        [state] state[3] = 0;
        [] return 1;
    }
    [uiLayerHit,sx,y,h] return uiLayerHit(sx,y,h);
}
