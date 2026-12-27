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

// Ink, round, soft round and chalk, with two sizes and densities per nib.
unverified proc uiRadius(idx) uses [] {
    [idx] return idx==0 ? 2 : idx==1 ? 6 : idx==2 ? 16 : idx==3 ? 9 :
        idx==4 ? 10 : idx==5 ? 22 : idx==6 ? 36 : 23;
}
unverified proc uiOpacity(idx) uses [] {
    [idx] return idx<4 ? 100 : idx==4 ? 85 : idx==5 ? 40 : idx==6 ? 48 : 75;
}
unverified proc uiNib(idx) uses [] {
    [idx] return idx%4==0 ? 1 : idx%4==1 ? 0 : idx%4;
}
unverified proc choosePreset(idx) uses [setBrushStyle,uiNib,state,uiRadius,uiOpacity] {
    [idx] if (idx<0 || idx>7) { [] return 0; }
    [setBrushStyle,uiNib,idx] setBrushStyle(uiNib(idx));
    [state,uiRadius,idx] state[0] = uiRadius(idx);
    [state,uiOpacity,idx] state[2] = uiOpacity(idx);
    [state] state[3] = 0;
    [state] state[26] = 0;
    [] return 1;
}
unverified proc uiPresetActive(idx) uses [brushStyle,uiNib,state,uiRadius,uiOpacity] {
    [brushStyle,uiNib,idx,state,uiRadius,uiOpacity] return brushStyle()==uiNib(idx) &&
        state[0]==uiRadius(idx) && state[2]==uiOpacity(idx);
}
unverified proc uiBrushName(style) uses [tr] {
    [style,tr] return style==0 ? tr("圓筆","Round") : style==1 ? tr("書法筆","Calligraphy") : style==2 ? tr("柔邊筆","Soft") :
        style==3 ? tr("粉筆","Chalk") : style==4 ? tr("自訂筆尖","Custom Tip") : style==5 ? tr("噴槍","Airbrush") : style==6 ? tr("混色筆","Smudge") :
        style==7 ? tr("鉛筆","Pencil") : style==8 ? tr("水彩筆","Watercolor") : style==9 ? tr("粒子筆","Particle") : style==11 ? tr("匯入筆","Krita") : tr("自訂筆","Custom");
}
unverified proc uiNibName() uses [uiBrushName,brushStyle,special,specialName,artActive,artName,mybActive] {
    [mybActive] if (mybActive()) { [] return "MyPaint"; }
    [artActive] if (artActive()) { [artName,artActive] return artName(artActive()); }
    [special] if (special[0]) { [specialName,special] return specialName(special[0]); }
    [uiBrushName,brushStyle] return uiBrushName(brushStyle());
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

unverified proc uiToolIcon(x,y,kind,c) uses [line,disk,rect,ellipseTool,marquee,curveIcon] {
    [kind] if (kind==12) { [curveIcon,x,y,c] return curveIcon(x,y,c); }
    [kind] if (kind==11) {
        [rect,x,y,c] rect(x-10,y-10,20,2,c);
        [rect,x,y,c] rect(x-10,y-9,2,5,c);
        [rect,x,y,c] rect(x+8,y-9,2,5,c);
        [rect,x,y,c] rect(x-2,y-9,4,19,c);
        [rect,x,y,c] return rect(x-6,y+8,12,2,c);
    }
    [kind] if (kind==10) {
        [line,x,y,c] line(x-8,y-11,x+11,y+1,2,c);
        [line,x,y,c] line(x+11,y+1,x+3,y+2,2,c);
        [line,x,y,c] line(x+3,y+2,x+8,y+10,2,c);
        [line,x,y,c] line(x+8,y+10,x+3,y+12,2,c);
        [line,x,y,c] line(x+3,y+12,x-1,y+4,2,c);
        [line,x,y,c] line(x-1,y+4,x-6,y+10,2,c);
        [line,x,y,c] return line(x-6,y+10,x-8,y-11,2,c);
    }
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
    [kind] if (kind==4) {
        [line,x,y,c] line(x-11,y,x-1,y-10,2,c);
        [line,x,y,c] line(x-1,y-10,x+9,y,2,c);
        [line,x,y,c] line(x+9,y,x-1,y+10,2,c);
        [line,x,y,c] line(x-1,y+10,x-11,y,2,c);
        [line,x,y,c] line(x-10,y,x+8,y,2,c);
        [line,x,y,c] line(x-7,y-11,x-1,y-5,2,c);
        [line,x,y,c] line(x+9,y+5,x+9,y+8,2,c);
        [disk,x,y,c] return disk(x+9,y+9,2,c);
    }
    [kind] if (kind==5) {
        [rect,x,y,c] rect(x-11,y-9,22,18,c);
        [] var stop = 0;
        [stop] while (stop<18) {
            [rect,x,y,stop] rect(x-9+stop,y-7,1,14,65793*(39+stop*12));
            [stop] stop = stop+1;
        }
        [] return 0;
    }
    [kind] if (kind==6) {
        [marquee] if (marquee[0]==2) {
            [line,x,y,c] line(x-11,y-2,x-7,y-8,2,c);
            [line,x,y,c] line(x-7,y-8,x+3,y-10,2,c);
            [line,x,y,c] line(x+3,y-10,x+10,y-6,2,c);
            [line,x,y,c] line(x+10,y-6,x+10,y,2,c);
            [line,x,y,c] line(x+10,y,x+3,y+5,2,c);
            [line,x,y,c] line(x+3,y+5,x-8,y+4,2,c);
            [line,x,y,c] line(x-8,y+4,x-11,y-2,2,c);
            [disk,x,y,c] disk(x-6,y+5,3,c);
            [line,x,y,c] line(x-6,y+5,x-3,y+10,2,c);
            [line,x,y,c] return line(x-3,y+10,x+2,y+10,2,c);
        }
        [marquee] if (marquee[0]>=3) {
            [line,x,y,c] line(x-9,y+10,x+1,y,4,c);
            [line,x,y,c] line(x+4,y-3,x+9,y-8,3,c);
            [line,x,y,c] line(x-4,y-10,x-4,y-4,2,c);
            [line,x,y,c] line(x-7,y-7,x-1,y-7,2,c);
            [marquee] if (marquee[0]==3) { [disk,x,y,c] return disk(x+8,y+3,2,c); }
            [line,x,y,c] line(x+8,y+2,x+8,y+8,2,c);
            [line,x,y,c] return line(x+5,y+5,x+11,y+5,2,c);
        }
        [ellipseTool] if (ellipseTool()) {
            [] var sign = -1;
            [sign] while (sign<=1) {
                [line,x,y,c,sign] line(x-2,y+9*sign,x+2,y+9*sign,2,c);
                [line,x,y,c,sign] line(x+11*sign,y-2,x+11*sign,y+2,2,c);
                [line,x,y,c,sign] line(x+6*sign,y-8,x+9*sign,y-5,2,c);
                [line,x,y,c,sign] line(x+6*sign,y+8,x+9*sign,y+5,2,c);
                [sign] sign = sign+2;
            }
            [] return 0;
        }
        [] var offset = -11;
        [offset] while (offset<=7) {
            [rect,x,y,offset,c] rect(x+offset,y-10,4,2,c);
            [rect,x,y,offset,c] rect(x+offset,y+8,4,2,c);
            [offset] offset = offset+6;
        }
        [rect,x,y,c] rect(x-11,y-6,2,5,c);
        [rect,x,y,c] rect(x-11,y+1,2,5,c);
        [rect,x,y,c] rect(x+9,y-6,2,5,c);
        [rect,x,y,c] return rect(x+9,y+1,2,5,c);
    }
    [kind] if (kind==7) {
        [line,x,y,c] line(x-9,y+9,x+9,y-9,2,c);
        [disk,x,y,c] disk(x-9,y+9,2,c);
        [disk,x,y,c] return disk(x+9,y-9,2,c);
    }
    [kind] if (kind==8) {
        [rect,x,y,c] rect(x-11,y-9,22,2,c);
        [rect,x,y,c] rect(x-11,y+7,22,2,c);
        [rect,x,y,c] rect(x-11,y-7,2,14,c);
        [rect,x,y,c] return rect(x+9,y-7,2,14,c);
    }
    [kind] if (kind==9) {
        [] var i = -1;
        [i] while (i<=1) {
            [] var j = -1;
            [j] while (j<=1) {
                [line,x,y,i,j,c] line(x,y+j*9,x+i*5,y+j*8,2,c);
                [line,x,y,i,j,c] line(x+i*5,y+j*8,x+i*9,y+j*5,2,c);
                [line,x,y,i,j,c] line(x+i*9,y+j*5,x+i*11,y,2,c);
                [j] j = j+2;
            }
            [i] i = i+2;
        }
        [] return 0;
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

unverified proc uiSaveX(w) uses [] { [w] return w-(w<1200 ? 92 : 119); }
// A scaled vector's real stroke may exceed the slider's editable range.
// Show it here as well as in the optional wide-window vector readout.
unverified proc uiDiameter() uses [state,vectorEditing,vectorGet,vectorSelected] {
    [state,vectorEditing] if (state[0]==100 && vectorEditing()) {
        [vectorGet,vectorSelected] var radius = vectorGet(vectorSelected(),5);
        [radius] if (radius>100) { [radius] return radius*2; }
    }
    [state] return state[0]*2;
}
unverified proc toleranceWidth(w) uses [uiClamp,uiSaveX] {
    [uiClamp,uiSaveX,w] return uiClamp(uiSaveX(w)-740,68,196);
}

unverified proc selectionToolbar(w) uses [marquee,label,uiRound,rect,selectionTolerance,uiSlider,toleranceWidth,uiValue,english,tr] {
    [marquee] var tool = marquee[0];
    [label,tool] label(150,29,11,12041670,tool==0 ? "R" : tool==1 ? "⇧ R" : tool==2 ? "A" : tool==3 ? "W" : "⇧ W");
    [rect] rect(190,12,1,32,4671823);
    [rect] rect(417,12,1,32,4671823);
    [rect] rect(602,12,1,32,4671823);
    [] var i = 0;
    [i] while (i<9) {
        [i] var x = 200+42*i+(i<5 ? 0 : 17);
        [i,tool,marquee] var active = i<5 ? tool==i : marquee[1]==i-5;
        // Use the last button's full hit area for the English label.
        [uiRound,x,active,i,english] uiRound(x,12,english() && i==8 ? 42 : 38,32,active ? (i<5 ? 2513283 : 3704520) : 3750462);
        [english,i] var inset = english() ? (i==8 ? 2 : i>=2 && i<=4 ? 5 : i>=5 ? 9 : 7) : 6;
        [label,x,inset,i,active,english,tr] label(x+inset,19,english() ? (i==8 ? 9 : 11) : 13,active ? 16777215 : 14935786,
            i==0 ? tr("矩形","Rect") : i==1 ? tr("橢圓","Oval") : i==2 ? tr("套索","Lasso") : i==3 ? tr("魔棒","Wand") : i==4 ? tr("同色","Color") :
            i==5 ? tr("取代","New") : i==6 ? tr("加入","Add") : i==7 ? tr("減去","Sub") : tr("交集","Intersect"));
        [i] i = i+1;
    }
    [tool] if (tool<3) {
        [label,tr] label(615,10,12,14935786,tr("⌘A 全選    ⌘D 取消","⌘A All    ⌘D Deselect"));
        [label,tool,tr] return label(615,29,11,12041670,tool==2 ? tr("放開滑鼠自動閉合","Release to close") : tr("⌘⇧I 反向選取","⌘⇧I Invert"));
    }
    [selectionTolerance] var value = selectionTolerance();
    [toleranceWidth,w] var sw = toleranceWidth(w);
    [label,tr] label(613,19,13,14935786,tr("容差","Tol."));
    [uiSlider,sw,value] uiSlider(649,sw,(100*value+127)/255);
    [label,sw,uiValue,value] return label(662+sw,18,14,16053750,uiValue(value,""));
}

unverified proc uiToolbar(w) uses [state,uiBackdrop,uiHistoryIcon,rect,label,uiToolIcon,uiRound,uiTrack,uiSlider,uiValue,line,uiNibName,uiToolKind,selectionToolbar,uiSaveX,mirroredView,uiDiameter,opacityEditing,tr,english,rampToolbar,kraBound,kraProtected] {
    [rect,w] rect(0,0,w,56,2434600);
    [rect,w] rect(0,55,w,1,4671823);
    [uiHistoryIcon] uiHistoryIcon(26,28,1,14935786);
    [uiHistoryIcon] uiHistoryIcon(67,28,-1,14935786);
    [rect] rect(94,12,1,32,4671823);
    [uiToolKind] var kind = uiToolKind();
    [uiToolIcon,state] uiToolIcon(126,28,state[3],state[19] ? 7715308 : 14935786);
    [label,kind,uiNibName,tr,english] label(150,kind<=1 || kind==6 ? 8 : 18,english() && (kind==6 || kind==8 || kind==9) ? 12 : 15,16053750,kind==0 ? uiNibName() : kind==1 ? tr("橡皮擦","Eraser") :
        kind==2 ? tr("滴管","Picker") : kind==3 ? tr("平移","Pan") : kind==4 ? tr("填色","Fill") : kind==5 ? tr("漸層","Gradient") :
        kind==6 ? tr("選取","Select") : kind==7 ? tr("直線","Line") : kind==8 ? tr("矩形","Rect") : kind==9 ? tr("橢圓","Oval") :
        kind==11 ? tr("文字","Text") : kind>=12 ? tr("曲線","Path") : tr("編輯物件","Edit Object"));
    [kind] if (kind<=1) {
        [opacityEditing] if (opacityEditing()) { [label,tr] label(150,30,11,8372203,tr("編輯遮罩","Editing mask")); }
        else { [label,tr] label(150,30,11,12041670,tr("⇧ 拖曳調筆徑","⇧ Drag to size")); }
    }
    [kind] if (kind==8 || kind==9 || kind==12 || kind==21) {
        [uiRound,state] uiRound(185,14,38,28,state[15] ? 2513283 : 3750462);
        [label,state,tr,english] label(english() ? (state[15] ? 196 : 192) : 191,19,13,16053750,state[15] ? tr("實心","Fill") : tr("外框","Line"));
    }
    [kind] if (kind!=6) {
        [uiRound,uiBackdrop] uiRound(243,22,24,22,16777215-uiBackdrop[0]);
        [uiRound] uiRound(230,11,26,25,1710877);
        [uiRound,state] uiRound(231,12,24,23,state[1]);
        [rect] rect(284,12,1,32,4671823);
    }
    [uiTrack,w] var sw = uiTrack(w);
    [kind,state] if (kind<=1 || kind==7 || kind==12 || kind==20 || ((kind==8 || kind==9 || kind==21) && !state[15])) {
        [label,kind,tr] label(300,18,14,14935786,kind>=7 ? tr("線寬","Width") : tr("大小","Size"));
        [uiSlider,sw,state] uiSlider(348,sw,(state[0]-1)*100/99);
        [label,sw,uiValue,uiDiameter] label(363+sw,18,14,16053750,uiValue(uiDiameter()," px"));
    }
    [kind] if (kind==6) { [selectionToolbar,w] selectionToolbar(w); }
    [kind] if (kind==5) { [rampToolbar,w] rampToolbar(w); }
    [kind,state] if ((kind>=2 && kind<=4) || ((kind==8 || kind==9 || kind==21) && state[15]) || kind==10 || kind==11) {
        [label,kind,state,tr,english] label(306,kind==3 ? 8 : 18,english() && kind==5 ? 12 : 14,14935786,kind==2 ? tr("點選畫布取樣合成顏色","Click to sample the composite") :
            kind==3 ? tr("拖曳平移    滾輪縮放    0 符合視窗","Drag to pan    Scroll to zoom    0 Fit to window") :
            kind==4 ? tr("填滿相連的同色區域","Fill adjacent matching pixels") :
            kind==10 ? tr("點選向量物件，拖曳控制點調整形狀","Select an object and drag its handles to reshape it") :
            kind==11 ? (!state[2] ? tr("請提高文字不透明度","Increase text opacity") : tr("點選畫布以新增文字圖層","Click to add a text layer")) :
            tr("Y   切換外框與實心","Y   Toggle outline and fill"));
        [kind] if (kind==3) {
            [label,tr] label(306,29,12,12041670,tr("⇧ + 空白鍵拖曳旋轉    4 / 6 每次旋轉 15°    5 歸零","⇧ Space drag to rotate    4 / 6 Rotate 15°    5 Reset"));
        }
    }
    [kind] if (kind<=1 || kind==4 || kind==5 || (kind>=7 && kind<=9) || kind>=11) {
        [label,sw,tr] label(430+sw,18,14,14935786,tr("不透明度","Opacity"));
        [uiSlider,sw,state] uiSlider(506+sw,sw,state[2]);
        [label,sw,uiValue,state] label(518+2*sw,18,14,16053750,uiValue(state[2],"%"));
    }
    [uiSaveX,w] var saveX = uiSaveX(w);
    [uiRound,saveX,mirroredView] uiRound(saveX-42,11,35,34,mirroredView() ? 3704520 : 3750462);
    [label,saveX,tr,english] label(saveX-(english() ? 39 : 36),19,english() ? 10 : 12,16053750,tr("鏡像","Mirror"));
    [w] if (w<1200) {
        [uiRound,saveX] uiRound(saveX,11,77,34,2513283);
        [label,saveX,state,tr,english,kraBound,kraProtected] return label(saveX+(english() ? 7 : 9),18,english() ? 13 : 14,16053750,state[19] ? tr("儲存 SVG","Save SVG") : kraProtected() ? tr("另存…","Save As…") : kraBound() ? tr("儲存 KRA","Save KRA") : tr("儲存 ORA","Save ORA"));
    }
    [uiRound,w] uiRound(w-119,11,104,34,2513283);
    [line,w] line(w-102,19,w-102,30,2,16053750);
    [line,w] line(w-107,25,w-102,30,2,16053750);
    [line,w] line(w-97,25,w-102,30,2,16053750);
    [rect,w] rect(w-110,34,16,2,16053750);
    [label,w,state,tr,english,kraBound,kraProtected] return label(w-87,18,english() ? 13 : 14,16053750,state[19] ? tr("儲存 SVG","Save SVG") : kraProtected() ? tr("另存…","Save As…") : kraBound() ? tr("儲存 KRA","Save KRA") : tr("儲存 ORA","Save ORA"));
}

// Additional breathing space for large windows, without hiding the layer.
unverified proc uiGap(h) uses [uiClamp] {
    [uiClamp,h] return uiClamp((h-680)/8,0,20);
}

// At the minimum height the color chips and layer dock stay fixed.
// Shorter brush rows leave space for both bank tabs and the saved tip.
unverified proc uiChipY(h) uses [dockY,uiGap] {
    [dockY,h,uiGap] return dockY(0,h)+(h<650 ? 234 : 259+uiGap(h)*2);
}
unverified proc uiPresetY(h) uses [dockY] {
    [dockY,h] return dockY(1,h)+(h<650 ? 21 : 33);
}
unverified proc uiPresetPitch(h) uses [uiGap] {
    [h,uiGap] return h<650 ? 28 : 36+uiGap(h)/2;
}
unverified proc uiBrushHeaderY(h) uses [dockY] {
    [h,dockY] return dockY(1,h);
}
unverified proc uiLayerY(h) uses [dockY] {
    [h,dockY] return dockY(2,h);
}
unverified proc uiLayerHeight(h) uses [uiClamp,dockHeight] {
    [uiClamp,h,dockHeight] return uiClamp((dockHeight(2,h)-62)/4,22,40);
}

// List offsets count from the top of the drawing. Follow a newly active
// plane, while still allowing inspection of other rows without selecting.
unverified proc uiLayerRows(h) uses [dockHeight,uiLayerHeight] {
    [h,dockHeight,uiLayerHeight] var rows = (dockHeight(2,h)-60)/uiLayerHeight(h);
    [rows] return rows>0 ? rows : 1;
}
// Short scroll tracks must retain a visible, draggable thumb even for
// thousands of rows. Both rendering and pointer mapping use this size.
unverified proc uiLayerThumb(length,rows,total) uses [uiClamp] {
    [length,rows,total,uiClamp] return uiClamp(length*rows/total,12,length-1);
}
unverified proc uiLayerOffset(h) uses [state,layerActive,folderRows,folderList,uiLayerRows,uiClamp] {
    [folderRows] var total = folderRows();
    [layerActive] var active = layerActive();
    [uiLayerRows,h] var rows = uiLayerRows(h);
    [folderList] var row = folderList[1];
    [row,state,folderList,rows] var resize = rows<folderList[3] && row>=state[16] && row<state[16]+folderList[3];
    [folderList,rows] folderList[3] = rows;
    [state,active,total,row,folderList,resize] if (state[17]!=active+1 || state[18]!=total || row!=folderList[2] || resize) {
        [folderList,row] folderList[2] = row;
        [state,row] if (state[16]>row) { [state,row] state[16] = row; }
        [state,row,rows] if (row>=state[16]+rows) { [state,row,rows] state[16] = row-rows+1; }
        [state,active] state[17] = active+1;
        [state,total] state[18] = total;
    }
    [state,uiClamp,total,rows] state[16] = total<=rows ? 0 : uiClamp(state[16],0,total-rows);
    [state] return state[16];
}
unverified proc uiScrollLayers(delta,h) uses [uiLayerOffset,state,uiClamp,uiLayerRows,folderList] {
    [uiLayerOffset,h] var current = uiLayerOffset(h);
    [folderList,uiLayerRows,h] var limit = folderList[0]-uiLayerRows(h);
    [limit] if (limit<=0) { [] return 0; }
    [state,uiClamp,current,delta,limit] state[16] = uiClamp(current+(delta>0 ? -1 : 1),0,limit);
    [state,current] return state[16]!=current;
}
unverified proc uiLayerJump(y,h) uses [uiLayerThumb,uiLayerRows,uiLayerOffset,uiLayerHeight,uiLayerY,folderList,state,uiClamp] {
    [uiLayerOffset,h] uiLayerOffset(h);
    [uiLayerRows,h] var rows = uiLayerRows(h);
    [folderList] var total = folderList[0];
    [total,rows] if (total<=rows) { [] return 0; }
    [uiLayerHeight,h,rows] var length = uiLayerHeight(h)*rows-2;
    [uiLayerThumb,length,rows,total] var thumb = uiLayerThumb(length,rows,total);
    [y,uiLayerY,h,thumb] var point = y-uiLayerY(h)-60-thumb/2;
    [state,uiClamp,point,total,rows,length,thumb] state[16] =
        uiClamp((point*(total-rows)+(length-thumb)/2)/(length-thumb),0,total-rows);
    [] return 1;
}

unverified proc uiStrokeLine(cx,cy,thick,tip,c) uses [line] {
    [line,cx,cy,tip,c] line(cx-14,cy+3,cx-10,cy+5,tip,c);
    [line,cx,cy,thick,c] line(cx-10,cy+5,cx-6,cy+4,thick,c);
    [line,cx,cy,thick,c] line(cx-6,cy+4,cx+6,cy-4,thick,c);
    [line,cx,cy,thick,c] line(cx+6,cy-4,cx+10,cy-5,thick,c);
    [line,cx,cy,tip,c] return line(cx+10,cy-5,cx+14,cy-3,tip,c);
}
unverified proc uiStroke(cx,cy,idx) uses [uiNib,uiStrokeLine,brushFalloff,rect] {
    [uiNib,idx] var style = uiNib(idx);
    [idx] var large = idx>=4;
    [style] if (style==0) {
        [large] var width = large ? 9 : 4;
        [uiStrokeLine,cx,cy,width,large] return uiStrokeLine(cx,cy,width,width,large ? 8883867 : 16053750);
    }
    [style] if (style==1) {
        [uiStrokeLine,cx,cy,large] return uiStrokeLine(cx,cy,large ? 6 : 2,1,large ? 13356760 : 16053750);
    }
    [style] if (style==2) {
        [large] var diameter = large ? 12 : 8;
        [diameter] var i = diameter;
        [i] while (i>0) {
            [i,diameter] var gain = 256-256*i*i/(diameter*diameter);
            [large,gain] var shade = 48+(large ? 105 : 200)*gain*gain/65536;
            [uiStrokeLine,cx,cy,i,shade] uiStrokeLine(cx,cy,i,i,shade*65793);
            [i] i = i-2;
        }
        [] return 0;
    }
    [large] var radius = large ? 6 : 3;
    [] var x = -15;
    [x] while (x<=15) {
        [x] var dy = x< -9 ? (x+9)/2+5 : x>9 ? (x-9)/2-5 : -x*5/9;
        [radius] var y = -radius;
        [y,radius] while (y<=radius) {
            [brushFalloff,radius,y,x,large] var grain = brushFalloff(3,radius,4*y*y,20+x,20+y,3,large ? 162 : 210);
            [grain] if (grain) { [rect,cx,x,cy,dy,y,grain] rect(cx+x,cy+dy+y,1,1,(grain+42)*65793); }
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [] return 0;
}

unverified proc uiPitch(h) uses [uiClamp,state] {
    [uiClamp,h,state] return uiClamp((h-198)/(11+state[19]),state[19] ? 31 : 34,48);
}

unverified proc uiRail(h) uses [rect,uiRound,uiToolIcon,state,line,smoothing,label,uiPitch,opacityToolAllowed,tr,english] {
    [rect,h] rect(0,56,52,h-82,2434600);
    [rect,h] rect(51,56,1,h-82,4671823);
    [] var idx = 0;
    [uiPitch,h] var pitch = uiPitch(h);
    [idx,state] while (idx<11+state[19]) {
        [idx,pitch] var cy = 62+idx*pitch+pitch/2;
        [idx] var tool = idx>=10 ? idx+1 : idx;
        [state,tool] if (state[3]==tool) {
            [uiRound,cy,pitch] uiRound(5,cy-pitch/2+3,41,pitch-6,3704520);
        }
        [uiToolIcon,cy,tool,state,opacityToolAllowed] uiToolIcon(26,cy,tool,
            !opacityToolAllowed(tool) ? 6448746 : state[3]==tool ? 16777215 : 14935786);
        [idx] idx = idx+1;
    }
    [pitch,state] var fy0 = 88+(11+state[19])*pitch;
    [rect,fy0] rect(10,fy0-24,32,1,4671823);
    // Fit canvas icon.
    [] var k = 0;
    [k] while (k<4) {
        [k] var fx = k%2 ? 1 : -1;
        [k] var fy = k/2 ? 1 : -1;
        [line,fx,fy,fy0] line(26+fx*10,fy0+fy*9,26+fx*10,fy0+fy*3,2,14935786);
        [line,fx,fy,fy0] line(26+fx*10,fy0+fy*9,26+fx*4,fy0+fy*9,2,14935786);
        [k] k = k+1;
    }
    [rect,fy0] rect(10,fy0+24,32,1,4671823);
    [smoothing] if (smoothing()) { [uiRound,fy0] uiRound(5,fy0+30,41,50,3704520); }
    [line,fy0] line(14,fy0+51,17,fy0+46,2,14935786);
    [line,fy0] line(17,fy0+46,21,fy0+44,2,14935786);
    [line,fy0] line(21,fy0+44,30,fy0+48,2,14935786);
    [line,fy0] line(30,fy0+48,34,fy0+46,2,14935786);
    [line,fy0] line(34,fy0+46,38,fy0+40,2,14935786);
    [label,fy0,tr,english] label(english() ? 8 : 14,fy0+57,english() ? 10 : 12,16053750,tr("平滑","Smooth"));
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

// Keep the stable number visible if a generated title would truncate
// to the same text on every row. Custom names still use AppKit layout.
unverified proc uiStackNumber(x,y,width,serial,ink) uses [capture,put,num,finish,label] {
    [] var digits = 1;
    [serial] var n = serial;
    [n] while (n>=10) {
        [n] n = n/10;
        [digits] digits = digits+1;
    }
    [capture] capture();
    [width,digits] if (width>=(digits+1)*7) {
        [put] put("#");
        [digits] digits = digits+1;
    }
    [num,serial] num(serial);
    [width,digits] var size = width>=digits*8 ? 12 : width>=digits*7 ? 10 : 9;
    [label,x,y,size,ink,finish] return label(x,y+(size<12 ? 2 : 1),size,ink,finish());
}

unverified proc uiLayerControls(x,y,active,total,pct) uses [folderOf,folderContains,label,rect,uiValue,line,disk,opacityEditing,tr,english] {
    [rect,x,y] rect(x,y,248,1,4671823);
    [total] if (total>=100) {
        [label,x,y,tr] label(x+16,y+1,10,16053750,tr("圖層","Layers"));
        [label,x,y,total,uiValue] label(x+16,y+14,10,12041670,uiValue(total,""));
    } else {
        [label,x,y,tr,english] label(x+(english() ? 16 : 19),y+7,english() ? 11 : 13,16053750,tr("圖層","Layers"));
        [label,x,y,total,uiValue,english] label(x+(english() ? 53 : 46),y+9,english() ? 9 : 10,12041670,uiValue(total,""));
    }
    [] var c = 14935786;
    [x,english] var plus = x+(english() ? 67 : 63);
    [rect,plus,y,c] rect(plus,y+14,14,2,c);
    [rect,plus,y,c] rect(plus+6,y+8,2,14,c);
    // A layer can swap only with siblings, including whole subtrees.
    [folderOf,active] var parent = folderOf(active);
    [folderContains,parent,active] c = folderContains(parent,active+1) ? 14935786 : 6448746;
    [line,x,y,c] line(x+96,y+18,x+102,y+12,2,c);
    [line,x,y,c] line(x+102,y+12,x+108,y+18,2,c);
    [folderContains,parent,active] c = folderContains(parent,active-1) ? 14935786 : 6448746;
    [line,x,y,c] line(x+126,y+12,x+132,y+18,2,c);
    [line,x,y,c] line(x+132,y+18,x+138,y+12,2,c);
    [label,x,y,opacityEditing,tr] label(x+160,y+7,13,14935786,opacityEditing() ? tr("隱藏","Hide") : tr("清除","Clear"));
    [total] c = total>1 ? 14935786 : 6448746;
    [rect,x,y,c] rect(x+215,y+9,16,2,c);
    [rect,x,y,c] rect(x+220,y+6,6,2,c);
    [line,x,y,c] line(x+217,y+13,x+218,y+22,2,c);
    [line,x,y,c] line(x+218,y+22,x+228,y+22,2,c);
    [line,x,y,c] line(x+228,y+22,x+229,y+13,2,c);
    [label,x,y,tr] label(x+14,y+36,12,12041670,tr("不透明度","Opacity"));
    [rect,x,y] rect(x+82,y+43,100,3,5725027);
    [pct] if (pct) { [rect,x,y,pct] rect(x+82,y+43,pct,3,7715308); }
    [disk,x,y,pct] disk(x+82+pct,y+44,6,16053750);
    [label,x,y,uiValue,pct] return label(x+198,y+36,12,14935786,uiValue(pct,"%"));
}

// The lock position opens the editor on a live source. Distinct glyphs
// are still identifiable without color. A missing link gets a warning dot.
unverified proc uiSourceBadge(p,cx,cy) uses [generatedKind,uiRound,rect,cloneLayerTarget,disk,line,sourceSpec,load64] {
    [generatedKind,p] var kind = generatedKind(p);
    [kind] var ink = kind==1 ? 8177646 : kind==2 ? 9288136 : 15122913;
    [uiRound,cx,cy] uiRound(cx-12,cy-10,24,20,1710877);
    [kind] if (kind==1) {
        [rect,cx,cy,ink] rect(cx-7,cy-7,11,11,ink);
        [rect,cx,cy] rect(cx-5,cy-5,7,7,1710877);
        [rect,cx,cy] rect(cx-3,cy-3,11,11,1710877);
        [rect,cx,cy,ink] rect(cx-2,cy-2,9,9,ink);
        [cloneLayerTarget,p] if (cloneLayerTarget(p)<0) { [disk,cx,cy] disk(cx+7,cy-5,3,16740719); }
    }
    [kind] if (kind==2) {
        [rect,cx,cy,ink] rect(cx-7,cy-6,15,13,ink);
        [rect,cx,cy] rect(cx-6,cy-5,13,11,1710877);
        [line,cx,cy,ink] line(cx-5,cy+4,cx-1,cy,2,ink);
        [line,cx,cy,ink] line(cx-1,cy,cx+3,cy+4,2,ink);
        [line,cx,cy,ink] line(cx+1,cy+2,cx+5,cy-2,2,ink);
        [disk,cx,cy,ink] disk(cx-3,cy-3,1,ink);
        [sourceSpec,p] var link = sourceSpec(p,2);
        [link,load64] if (!link || !load64(link+32)) { [disk,cx,cy] disk(cx+7,cy-5,3,16700276); }
    }
    [kind] if (kind==3) {
        [rect,cx,cy] rect(cx-7,cy-6,4,13,8086158);
        [rect,cx,cy] rect(cx-2,cy-6,4,13,11769528);
        [rect,cx,cy,ink] rect(cx+3,cy-6,4,13,ink);
    }
    [] return 1;
}
unverified proc uiLock(cx,cy,locked) uses [rect,line,disk] {
    [locked] var c = locked ? 16700276 : 11120824;
    [line,cx,cy,c] line(cx-4,cy-1,cx-4,cy-5,1,c);
    [line,cx,cy,c] line(cx-4,cy-5,cx-2,cy-7,1,c);
    [line,cx,cy,c] line(cx-2,cy-7,cx+2,cy-7,1,c);
    [line,cx,cy,c] line(cx+2,cy-7,cx+4,cy-5,1,c);
    [line,cx,cy,c,locked] line(cx+4,cy-5,cx+4,cy-(locked ? 1 : 4),1,c);
    [locked] if (locked) {
        [rect,cx,cy,c] rect(cx-6,cy-1,12,8,c);
        [disk,cx,cy] disk(cx,cy+2,2,1710877);
        [rect,cx,cy] return rect(cx-1,cy+3,2,2,1710877);
    }
    [line,cx,cy,c] line(cx-6,cy-1,cx+6,cy-1,1,c);
    [line,cx,cy,c] line(cx-6,cy-1,cx-6,cy+7,1,c);
    [line,cx,cy,c] line(cx+6,cy-1,cx+6,cy+7,1,c);
    [line,cx,cy,c] return line(cx-6,cy+7,cx+6,cy+7,1,c);
}

// Keep compact labels distinct at the narrowest nested layer width.
// Pickers and dialogs always use the full blend mode names.
unverified proc uiBlendName(mode) uses [english] {
    [english] if (english()) {
        [mode] return mode==0 ? "Norm" : mode==1 ? "Mult" : mode==2 ? "Scrn" :
            mode==3 ? "Over" : mode==4 ? "Dark" : mode==5 ? "Light" :
            mode==6 ? "Diff" : mode==7 ? "Excl" : mode==8 ? "Hard" :
            mode==9 ? "Ddg" : mode==10 ? "Burn" : "Soft";
    }
    [mode] return mode==0 ? "正常" : mode==1 ? "增值" : mode==2 ? "濾色" :
        mode==3 ? "覆蓋" : mode==4 ? "變暗" : mode==5 ? "變亮" :
        mode==6 ? "差異" : mode==7 ? "排除" : mode==8 ? "實光" :
        mode==9 ? "加亮" : mode==10 ? "加深" : "柔光";
}

unverified proc uiBlendFull(mode) uses [english,uiBlendName] {
    [english] if (english()) {
        [mode] return mode==0 ? "Normal" : mode==1 ? "Multiply" : mode==2 ? "Screen" :
            mode==3 ? "Overlay" : mode==4 ? "Darken" : mode==5 ? "Lighten" :
            mode==6 ? "Difference" : mode==7 ? "Exclusion" : mode==8 ? "Hard Light" :
            mode==9 ? "Color Dodge" : mode==10 ? "Color Burn" : "Soft Light";
    }
    [mode,uiBlendName] return mode==1 ? "色彩增值" : mode==9 ? "顏色加亮" : mode==10 ? "顏色加深" : uiBlendName(mode);
}

unverified proc uiBlendMenu(x,y) uses [uiRound,label,layerMode,layerActive,uiBlendFull,tr,english] {
    [x,y,uiRound] uiRound(x+7,y-244,234,246,1052949);
    [x,y,uiRound] uiRound(x+8,y-246,232,245,6448746);
    [x,y,uiRound] uiRound(x+9,y-245,230,243,2434600);
    [x,y,label,tr] label(x+20,y-237,13,14935786,tr("混合模式","Blend Mode"));
    [x,y,label] label(x+165,y-236,11,12041670,"⇧ [    /    ⇧ ]");
    [layerMode,layerActive] var mode = layerMode(layerActive());
    [] var i = 0;
    [i] while (i<12) {
        [x,i] var bx = x+18+i%2*108;
        [y,i] var by = y-212+i/2*34;
        [uiRound,bx,by,i,mode] uiRound(bx,by,103,30,i==mode ? 2513283 : 3750462);
        [label,bx,by,i,uiBlendFull,english] label(bx+(english() ? 12 : (i==1 || i==9 || i==10) ? 25 : 38),by+6,13,16053750,
            uiBlendFull(i));
        [i] i = i+1;
    }
    [] return 0;
}

unverified proc uiLayers(x,h) uses [uiStackNumber,folderRowAt,uiLayerThumb,objectPanel,adjustKind,uiLayerY,uiLayerHeight,layerCount,layerActive,uiPicker,state,layerOpacity,uiLayerControls,uiRound,uiEye,layerVisible,layerId,label,uiValue,uiLock,layerLock,uiBlendName,layerMode,line,uiLayerRows,uiLayerOffset,layerGroup,layerMask,disk,layerNameLength,layerSlot,drawLayerName,stackInfo,folderList,drawFolderRow,folderOf,folderDepth,folderIndent,opacityBadge,drawOpacityBadge,english,tr,matteEditOwner,generatedKind,uiSourceBadge] {
    [state] if (state[19]) { [objectPanel,x,h] return objectPanel(x,h); }
    [uiLayerY,h] var y = uiLayerY(h);
    [uiLayerHeight,h] var pitch = uiLayerHeight(h);
    [layerCount] var total = layerCount();
    [layerActive] var active = layerActive();
    [uiPicker,state,layerOpacity,active] var pct = uiPicker[4]==5 && state[10]==3 ? uiPicker[5] : layerOpacity(active);
    [uiLayerControls,x,y,active,total,pct] uiLayerControls(x,y,active,total,pct);
    [uiLayerRows,h] var rows = uiLayerRows(h);
    [uiLayerOffset,h] var offset = uiLayerOffset(h);
    [folderList] total = folderList[0];
    [total,rows] if (total>rows) {
        [pitch,rows] var length = pitch*rows-2;
        [uiLayerThumb,length,rows,total] var thumb = uiLayerThumb(length,rows,total);
        [uiRound,x,y,length] uiRound(x+234,y+60,7,length,1710877);
        [uiRound,x,y,offset,length,thumb,total,rows] uiRound(x+234,y+60+offset*(length-thumb)/(total-rows),7,thumb,8883867);
    }
    [] var i = 0;
    [i,total,rows] while (i<total && i<rows) {
        [folderRowAt,i,offset] var plane = folderRowAt(i+offset);
        [y,i,pitch] var top = y+60+i*pitch;
        [total,rows] var width = total>rows ? 219 : 228;
        [plane] if (plane<0) {
            [drawFolderRow,plane,x,top,pitch,width,i,offset,folderList]
                drawFolderRow(-plane,x,top,pitch,width,i+offset==folderList[1]);
        } else {
            [layerVisible,plane] var visible = layerVisible(plane);
            [top,pitch] var cy = top+(pitch-2)/2;
            [plane,active] var chosen = plane==active;
            [uiRound,x,top,pitch,chosen,width] uiRound(x+10,top,width,pitch-2,chosen ? 2773364 : 2434600);
            [uiEye,x,cy,visible] uiEye(x+29,cy,visible);
            [adjustKind,plane] var filterKind = adjustKind(plane);
            [filterKind] if (filterKind) {
                [uiRound,x,cy] uiRound(x+46,cy-10,24,20,1710877);
                [label,x,cy] label(x+52,cy-9,13,7715308,"ƒx");
            } else {
                [layerSlot,plane] var key = layerSlot(plane);
                [generatedKind,key] if (generatedKind(key)) { [uiSourceBadge,key,x,cy] uiSourceBadge(key,x+58,cy); }
                else { [uiLock,x,cy,layerLock,plane,layerId,stackInfo] uiLock(x+58,cy,layerLock(plane) || layerId(plane)==stackInfo[2]); }
            }
            [layerGroup,plane] var group = layerGroup(plane);
            [layerMask,plane] var clipped = layerMask(plane);
            [folderOf,plane] var parent = folderOf(plane);
            [layerNameLength,layerSlot,plane,filterKind] var named = filterKind || layerNameLength(layerSlot(plane));
            [layerId,plane] var serial = layerId(plane);
            [named,parent,serial] if (named || parent || serial>=100) {
                [group] if (group) {
                    [label,x,cy,group] label(x+11,cy-7,10,7715308,group==1 ? "A" : group==2 ? "B" : "C");
                }
                [parent,folderIndent,folderDepth,x,cy] var dx = parent ? folderIndent(x,cy,folderDepth(parent)) : 0;
                [parent,dx] var space = (parent ? 61 : 46)-dx;
                [named,serial,space] if (!named && (serial>=100 || space<(serial<10 ? 46 : 54))) {
                    [uiStackNumber,x,dx,cy,space,serial,visible] uiStackNumber(x+77+dx,cy-9,space,serial,visible ? 16053750 : 8883867);
                } else {
                    [drawLayerName,plane,x,cy,visible,dx,space] drawLayerName(plane,x+77+dx,cy-9,space,visible ? 16053750 : 8883867);
                }
            } else {
                [label,x,cy,visible,group,clipped,english,tr] label(x+(english() ? 75 : 77),cy-9,english() ? 11 : 13,visible ? 16053750 : 8883867,
                    group==1 ? tr("A 組","Set A") : group==2 ? tr("B 組","Set B") : group==3 ? tr("C 組","Set C") : clipped ? tr("遮罩","Mask") : tr("圖層","Layer"));
                [label,x,cy,visible,uiValue,serial,english] label(x+107,cy-9,english() ? 11 : 13,visible ? 16053750 : 8883867,uiValue(serial,""));
            }
            [clipped] if (clipped) { [disk,x,cy] disk(x+71,cy,3,16700276); }
            [uiRound,x,cy,chosen,parent] uiRound(x+(parent ? 141 : 126),cy-9,parent ? 42 : 57,18,chosen ? 2513283 : 3750462);
            [label,x,cy,uiBlendName,layerMode,plane,parent,english] label(x+(parent ? 144 : english() ? 131 : 133),cy-8,english() && parent ? 10 : 12,14935786,uiBlendName(layerMode(plane)));
            [x,parent,english] var arrow = x+(parent ? (english() ? 176 : 175) : 169);
            [line,arrow,cy] line(arrow-4,cy-1,arrow,cy+3,1,14935786);
            [line,arrow,cy] line(arrow,cy+3,arrow+4,cy-1,1,14935786);
            [opacityBadge,plane] var badge = opacityBadge(plane);
            [badge] if (badge) {
                [drawOpacityBadge,x,cy,badge,chosen,plane,matteEditOwner,layerSlot] drawOpacityBadge(x,cy,badge,chosen && matteEditOwner()==layerSlot(plane),plane);
            } else {
                [label,x,cy,uiValue,chosen,pct,layerOpacity,plane] label(x+190,cy-8,12,12041670,uiValue(chosen ? pct : layerOpacity(plane),"%"));
            }
        }
        [i] i = i+1;
    }
    [] return 0;
}

// The compact preview uses the same area sampling as the canvas.
unverified proc uiSavedTip(x,y,height) uses [prepareTip,tipStamp,state,brushStyle,uiRound,label,rect,tr,english] {
    [height] var radius = height==19 ? 6 : 8;
    [prepareTip,radius] if (!prepareTip(radius)) { [] return 0; }
    [radius] var side = 2*radius+1;
    [uiRound,x,y,height,state,brushStyle] uiRound(x,y,94,height,!state[3] && brushStyle()==4 ? 7715308 : 4671823);
    [uiRound,x,y,height] uiRound(x+1,y+1,92,height-2,2303531);
    [label,x,y,height,tr,english] label(x+31,y+(height-17)/2,english() ? 11 : 13,16053750,tr("自訂筆尖","Saved Tip"));
    [] var i = 0;
    [i,side] while (i<side*side) {
        [tipStamp,i] var alpha = tipStamp[i];
        [alpha] if (alpha) {
            [rect,x,y,i,alpha,side,height] rect(x+(31-side)/2+i%side,y+(height-side)/2+i/side,1,1,(35+alpha*220/255)*65793);
        }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc uiBrushHeader(x,h) uses [uiBrushHeaderY,state,rect,uiRound,label,uiSavedTip,disk,tr,english] {
    [uiBrushHeaderY,h] var y = uiBrushHeaderY(h);
    [h] var height = h<650 ? 19 : 27;
    [state] var page = state[26];
    [uiRound,x,y,height] uiRound(x+20,y,114,height,1710877);
    [uiRound,x,page,y,height] uiRound(x+21+37*page,y+1,37,height-2,2513283);
    [label,x,y,height,page,tr,english] label(x+(english() ? 26 : 27),y+(height-16)/2,english() ? 11 : 12,page==0 ? 16777215 : 12041670,tr("基本","Basic"));
    [label,x,y,height,page,tr,english] label(x+(english() ? 66 : 64),y+(height-16)/2,12,page==1 ? 16777215 : 12041670,tr("進階","Adv"));
    [label,x,y,height,page,tr,english] label(x+(english() ? 106 : 101),y+(height-16)/2,12,page==2 ? 16777215 : 12041670,tr("特效","FX"));
    [page,uiSavedTip,x,y,height] if (!page && uiSavedTip(x+138,y,height)) { [] return 1; }
    [uiRound,x,y,height] uiRound(x+138,y,94,height,3750462);
    [y,height] var cy = y+height/2;
    [rect,x,cy] rect(x+147,cy-3,13,1,14935786);
    [rect,x,cy] rect(x+147,cy+3,13,1,14935786);
    [disk,x,cy] disk(x+151,cy-3,2,14935786);
    [disk,x,cy] disk(x+156,cy+3,2,14935786);
    [label,x,y,height,tr] return label(x+166,y+(height-16)/2,12,14935786,tr("筆刷設定…","Settings…"));
}

// Deterministic miniatures sample a tapered S-curve. Vary their texture
// with the current engine controls without modifying a live brush stroke.
unverified proc uiEngineStroke(cx,cy,style,amount) uses [rect,uiClamp] {
    [] var x = -22;
    [x] while (x<=22) {
        [x] var bend = x*(x*x-440)/900;
        [x] var pressure = 484-x*x;
        [style,pressure] var r = style==5 ? 4+pressure/210 : style==6 ? 2+pressure/165 : 1+pressure/310;
        [r] var y = -r;
        [y,r] while (y<=r) {
            [x,y] var seed = (x+33)*97+(y+6)*359;
            [seed] var grain = (seed*seed/41+seed*19)%251;
            [] var color = 0;
            [style] if (style==5) {
                [r,y] var weight = 244-(y*y*190)/(r*r);
                [grain,weight,amount] if (grain<weight*(100+amount)/200) {
                    [grain,weight] var light = 42+weight*(125+grain%91)/256;
                    [light] color = light*65793;
                }
            } else {
                [style] if (style==6) {
                    // A warm stroke picking up cool color at its leading edge.
                    [uiClamp,x,amount,y,grain] var mix = uiClamp(50+x*(180-amount)/50+y*5+grain%11-5,0,100);
                    [y,r,grain] var shadow = y*y*27/(r*r)+grain%12;
                    [mix,shadow] color = (255-mix*15/10-shadow)*65536+
                        (158+mix/2-shadow)*256+105+mix*15/10-shadow;
                } else {
                    [grain,amount,y,r] if (grain>amount*y*y*2/(r*r)) {
                        [grain,amount,y,r] var shade = 240-grain*amount/260-y*y*82/(r*r);
                        [shade] color = shade*65793;
                    }
                }
            }
            [color] if (color) { [rect,cx,x,cy,bend,y,color] rect(cx+x,cy+bend+y,1,1,color); }
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [] return 1;
}

// A translucent wash with pooled pigment at the edge. The spread and
// the inner highlight follow the water setting. No random drawing state.
unverified proc uiWashStroke(cx,cy,water) uses [rect] {
    [] var x = -23;
    [x] while (x<=23) {
        [x] var bend = x*(x*x-475)/1050;
        [x] var t = x+23;
        [x,water,t] var r = 2+water/45+(529-x*x)/240+(t*13+t*t/7)%3/2;
        [r] var y = -r;
        [y,r] while (y<=r) {
            [t,y] var grain = (t*31+(y+8)*79+t*t*13+y*y*17)%29;
            [r,y,water,grain] var light = (r*r-y*y)*(28+water/3)/(r*r)+grain-30;
            [y,r,grain] if (y*y<r*r || grain>6) {
                [rect,cx,x,cy,bend,y,light,t] rect(cx+x,cy+bend+y,1,1,
                    (44+2*t+light)*65536+(194-2*t+light)*256+173+t/2+light);
            }
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [] return 1;
}

// A small bundle of crossing filaments. Sample at most seven paths so
// the ends remain distinct in the 68 pt card.
unverified proc uiParticleStroke(cx,cy,count) uses [line,disk] {
    [count] var paths = count==1 ? 1 : 2+count/11;
    [] var i = 0;
    [i,paths] while (i<paths) {
        [i,paths] var spread = paths==1 ? 0 : 7*i/(paths-1)-3;
        [spread,i] var color = !spread ? 16771522 : i%2 ? 16760144 : 15368250;
        [i,cx] var tip = cx+22-i%3*3;
        [line,cx,cy,i,spread,color] line(cx-23+i%3*2,cy-2-spread,cx-13,cy+3-spread/2,1,color);
        [line,cx,cy,spread,color] line(cx-13,cy+3-spread/2,cx-6,cy+4+spread/2,1,color);
        [line,cx,cy,spread,color] line(cx-6,cy+4+spread/2,cx+8,cy-3+spread,1,color);
        [line,cx,cy,spread,tip,color] line(cx+8,cy-3+spread,tip,cy+2*spread-1,1,color);
        [disk,tip,cy,spread,color] disk(tip,cy+2*spread-1,spread ? 1 : 2,color);
        [i] i = i+1;
    }
    [] return 1;
}

// Average imported masks over the full footprint, so a narrow mark
// between sampling points still contributes. For the built-in tip, keep
// the same four-sample preview before and after its first stroke.
unverified proc uiCustomStamp(cx,cy,r,strength,bg) uses [customState,customCoverage,customPreview,rect] {
    [r] var side = 2*r+1;
    [side] var delta = 50/side;
    [r] var y = -r;
    [y,r] while (y<=r) {
        [y,side] var v = 200*y/side;
        [r] var x = -r;
        [x,r] while (x<=r) {
            [] var sum = 0;
            [customState] if (customState[0]==2) {
                [customCoverage,x,y,r,side] sum = 4*customCoverage(x+r,y+r,side);
            } else {
                [x,side] var u = 200*x/side;
                [customPreview,u,v,delta] sum = customPreview(u-delta,v-delta)+customPreview(u+delta,v-delta)+
                    customPreview(u-delta,v+delta)+customPreview(u+delta,v+delta);
            }
            [sum,strength] var alpha = (sum*(100+strength)+400)/800;
            [alpha] if (alpha) {
                [bg,alpha] var red = (bg/65536*(255-alpha)+255*alpha+127)/255;
                [bg,alpha,y] var green = (bg/256%256*(255-alpha)+(156-y*4)*alpha+127)/255;
                [bg,alpha,x] var blue = (bg%256*(255-alpha)+(199+x*3)*alpha+127)/255;
                [rect,cx,x,cy,y,red,green,blue] rect(cx+x,cy+y,1,1,red*65536+green*256+blue);
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [] return 1;
}

unverified proc uiCardStroke(cx,cy,style,value,short,bg) uses [uiEngineStroke,uiWashStroke,uiParticleStroke,uiCustomStamp] {
    [style] if (style<=7) { [uiEngineStroke,cx,cy,style,value] return uiEngineStroke(cx,cy,style,value); }
    [style] if (style==8) { [uiWashStroke,cx,cy,value] return uiWashStroke(cx,cy,value); }
    [style] if (style==9) { [uiParticleStroke,cx,cy,value] return uiParticleStroke(cx,cy,value); }
    [uiCustomStamp,cx,cy,short,value,bg] uiCustomStamp(cx-19,cy+2,short ? 6 : 7,value/2,bg);
    [uiCustomStamp,cx,cy,short,value,bg] uiCustomStamp(cx,cy-1,short ? 9 : 11,value,bg);
    [uiCustomStamp,cx,cy,short,value,bg] return uiCustomStamp(cx+19,cy+2,short ? 6 : 7,value/2,bg);
}

unverified proc uiEngineCards(x,y,height) uses [state,brushStyle,sprayFlow,smudgeLoad,pencilGrain,waterWetness,particleCount,customStrength,uiRound,uiCardStroke,label,uiBrushName,uiValue,english,tr] {
    [state] var first = state[26]==2 ? 8 : 5;
    [first] var style = first;
    [style,first] while (style<first+3) {
        [x,style,first] var bx = x+14+75*(style-first);
        [state,brushStyle,style] var chosen = state[3]==0 && brushStyle()==style;
        [style,sprayFlow,smudgeLoad,pencilGrain,waterWetness,particleCount,customStrength] var value =
            style==5 ? sprayFlow() : style==6 ? smudgeLoad() : style==7 ? pencilGrain() :
            style==8 ? waterWetness() : style==9 ? particleCount() : customStrength();
        [chosen] var bg = chosen ? 2773364 : 2303531;
        [uiRound,bx,y,height,chosen] uiRound(bx,y,68,height,chosen ? 7715308 : 4671823);
        [uiRound,bx,y,height,bg] uiRound(bx+1,y+1,66,height-2,bg);
        [height] var short = height<60;
        [uiCardStroke,bx,y,height,style,value,short,bg] uiCardStroke(bx+34,y+(short ? 11 : (height-34)/2),style,value,short,bg);
        [label,bx,y,height,short,style,uiBrushName,english] label(bx+(english() ? (style==8 ? 4 : style==7 ? 18 : style==9 ? 13 : 10) : style==6 || style>=8 ? 15 : 21),y+height-(short ? 32 : 37),
            english() ? 12 : 13,16053750,uiBrushName(style));
        [short,english] var size = short || english() ? 10 : 11;
        [height,y,short] var ty = y+height-(short ? 17 : 19);
        [bx,value,short,style,english] var tx = bx+(english() ? (value<10 ? 12 : value<100 ? 8 : 5)+(style==9 ? 4 : 0) :
            (value<10 ? 13 : value<100 ? 10 : 7)+(short ? 1 : -1)+(style==9 ? 5 : 0));
        [label,tx,ty,size,style,chosen,tr] label(tx,ty,size,chosen ? 13951487 : 12041670,style==5 ? tr("流量","Flow") : style==6 ? tr("帶色","Load") :
            style==7 ? tr("顆粒","Grain") : style==8 ? tr("水量","Water") : style==9 ? tr("粒子","Count") : tr("強度","Power"));
        [label,tx,ty,size,chosen,value,uiValue,style,english] label(tx+(english() ? (style<=6 ? 26 : style==7 ? 29 : 32) : 2*size+4),
            ty,size,chosen ? 13951487 : 12041670,uiValue(value,style==9 ? "" : "%"));
        [style] style = style+1;
    }
    [] return 1;
}

unverified proc uiBrushDock(x,h) uses [rampDock,curvePanel,curveActive,uiBrushHeader,uiPresetY,uiPresetPitch,state,uiEngineCards,uiPresetActive,uiRound,uiStroke] {
    [state] if (state[3]==5) { [rampDock,x,h] return rampDock(x,h); }
    [curveActive] if (curveActive()) { [curvePanel,x,h] return curvePanel(x,h); }
    [uiBrushHeader,x,h] uiBrushHeader(x,h);
    [uiPresetY,h] var y = uiPresetY(h);
    [uiPresetPitch,h] var pitch = uiPresetPitch(h);
    [pitch,h] var height = pitch-(h<650 ? 4 : 5);
    [state] if (state[26]) { [uiEngineCards,x,y,height,pitch] return uiEngineCards(x,y,height+pitch); }
    [] var idx = 0;
    [idx] while (idx<8) {
        [x,idx] var bx = x+14+idx%4*56;
        [y,idx,pitch] var by = y+idx/4*pitch;
        [state,uiPresetActive,idx] var chosen = state[3]==0 && uiPresetActive(idx);
        [uiRound,bx,by,chosen,height] uiRound(bx,by,50,height,chosen ? 7715308 : 4671823);
        [uiRound,bx,by,chosen,height] uiRound(bx+1,by+1,48,height-2,chosen ? 2773364 : 2303531);
        [uiStroke,bx,by,idx,height] uiStroke(bx+25,by+height/2,idx);
        [idx] idx = idx+1;
    }
    [] return 1;
}

unverified proc uiColorDock(x,top,h) uses [uiGap,uiWheel,state,label,uiValue,uiSwatch,uiRound,uiChipY,tr] {
    [uiGap,h] var gap = uiGap(h);
    [label,x,top,tr] label(x+22,top+12,14,16053750,tr("色彩","Color"));
    [state] var c = state[1];
    [uiRound,x,top] uiRound(x+63,top+9,174,24,3750462);
    [label,x,uiValue,c,top] label(x+87,top+13,12,12041670,uiValue(c/65536,""));
    [label,x,uiValue,c,top] label(x+144,top+13,12,12041670,uiValue(c/256%256,""));
    [label,x,uiValue,c,top] label(x+201,top+13,12,12041670,uiValue(c%256,""));
    [label,x,top] label(x+73,top+13,12,16755332,"R");
    [label,x,top] label(x+129,top+13,12,8232273,"G");
    [label,x,top] label(x+187,top+13,12,7715308,"B");
    [uiWheel,x,gap,top] uiWheel(x+124,top+134+gap);
    [h] if (h>=650) { [label,x,gap,top,tr] label(x+16,top+237+gap*2,12,12041670,tr("色票","Swatches")); }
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
    [] return 1;
}

// Align the popup above the layer list whenever possible. A top-docked
// layer list has no space above it, so let it cover the column instead.
unverified proc uiBlendBase(h) uses [uiLayerY] {
    [uiLayerY,h] var y = uiLayerY(h);
    [y] return y<302 ? 302 : y;
}
unverified proc dockTitle(id) uses [tr] {
    [id,tr] return id==0 ? tr("色彩","Color") : id==1 ? tr("筆刷","Brushes") : tr("圖層","Layers");
}
unverified proc uiDockGrip(id,x,y,h) uses [rect,dockFolded,label,dockTitle,line] {
    [dockFolded,id] var folded = dockFolded(id);
    [y,id,h,folded] var cy = y+(folded || id==2 ? 15 : !id ? 21 : h<650 ? 9 : 13);
    [] var i = -1;
    [i] while (i<=1) {
        [rect,x,cy,i] rect(x+7,cy-1+4*i,2,2,10068909);
        [rect,x,cy,i] rect(x+11,cy-1+4*i,2,2,10068909);
        [i] i = i+1;
    }
    [folded] if (!folded) { [] return 1; }
    [line,x,cy] line(x+23,cy-4,x+27,cy,1,7715308);
    [line,x,cy] line(x+27,cy,x+23,cy+4,1,7715308);
    [label,x,y,dockTitle,id] label(x+36,y+6,14,16053750,dockTitle(id));
    [line,x,cy] line(x+222,cy-4,x+230,cy+4,1,12041670);
    [line,x,cy] line(x+222,cy+4,x+230,cy-4,1,12041670);
    [] return 1;
}
unverified proc uiDock(w,h) uses [dockLeft,dockRight,dockShown,dockFolded,dockX,dockY,rect,uiColorDock,uiBrushDock,uiLayers,uiDockGrip,blendPopup,uiBlendMenu,uiBlendBase] {
    [dockLeft] if (dockLeft()>52) {
        [rect,h] rect(52,56,248,h-82,2829359);
        [rect,h] rect(299,56,1,h-82,4671823);
    }
    [dockRight] if (dockRight()) {
        [rect,w,h] rect(w-248,56,248,h-82,2829359);
        [rect,w,h] rect(w-248,56,1,h-82,4671823);
    }
    [] var i = 0;
    [i] while (i<3) {
        [dockShown,i] if (dockShown(i)) {
            [dockX,i,w] var x = dockX(i,w);
            [dockY,i,h] var y = dockY(i,h);
            [dockFolded,i] if (!dockFolded(i)) {
                [i] if (!i) { [uiColorDock,x,y,h] uiColorDock(x,y,h); }
                [i] if (i==1) { [uiBrushDock,x,h] uiBrushDock(x,h); }
                [i] if (i==2) { [uiLayers,x,h] uiLayers(x,h); }
            } else { [rect,x,y] rect(x+1,y,246,30,2434600); }
            [rect,x,y] rect(x,y,248,1,4671823);
            [uiDockGrip,i,x,y,h] uiDockGrip(i,x,y,h);
        }
        [i] i = i+1;
    }
    [blendPopup] if (blendPopup[0]) { [uiBlendMenu,dockX,w,uiBlendBase,h] uiBlendMenu(dockX(2,w),uiBlendBase(h)); }
    [] return 1;
}

unverified proc uiDocumentSize() uses [capture,num,put,finish,docWidth,docHeight] {
    [capture] capture();
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put] put(" px");
    [finish] return finish();
}

// The paper control stays visible while the left side shows pointer data.
// A white or checked swatch indicates the document's current background.
unverified proc uiPaperButton(x,y) uses [transparentPaper,uiRound,rect,label,tr,english] {
    [transparentPaper] var clear = transparentPaper();
    [uiRound,x,y,clear] uiRound(x,y+3,55,20,clear ? 2513283 : 3750462);
    [rect,x,y] rect(x+7,y+7,12,12,16777215);
    [clear] if (clear) {
        [rect,x,y] rect(x+7,y+7,6,6,10330535);
        [rect,x,y] rect(x+13,y+13,6,6,10330535);
    }
    [label,x,y,clear,tr,english] return label(x+(english() ? 23 : 24),y+5,english() ? 10 : 12,16053750,clear ? tr("透明","Clear") : tr("白底","White"));
}

unverified proc uiAngleText(degrees) uses [capture,put,num,finish] {
    [capture] capture();
    [degrees] if (degrees) { [put,degrees] put(degrees<0 ? "−" : "+"); }
    [num,degrees] num(degrees<0 ? -degrees : degrees);
    [put] put("°");
    [finish] return finish();
}

// 70 pt accommodates the icon and either signed three-digit extreme.
unverified proc uiAngleButton(x,y) uses [viewAngle,uiRound,disk,rect,line,label,uiAngleText] {
    [viewAngle] var angle = viewAngle();
    [angle] var bg = angle ? 2513283 : 3750462;
    [angle] var fg = angle ? 16777215 : 14935786;
    [uiRound,x,y,bg] uiRound(x,y+3,70,20,bg);
    [disk,x,y,fg] disk(x+14,y+13,6,fg);
    [disk,x,y,bg] disk(x+14,y+13,4,bg);
    [rect,x,y,bg] rect(x+14,y+6,7,8,bg);
    [line,x,y,fg] line(x+14,y+8,x+17,y+8,2,fg);
    [line,x,y,fg] line(x+15,y+6,x+17,y+8,2,fg);
    [line,x,y,fg] line(x+15,y+10,x+17,y+8,2,fg);
    [angle] var magnitude = angle<0 ? -angle : angle;
    [magnitude] var inset = !magnitude ? 37 : magnitude<10 ? 32 : magnitude<100 ? 29 : 25;
    [label,x,inset,y,fg,uiAngleText,angle] return label(x+inset,y+5,12,fg,uiAngleText(angle));
}

// Keep the first 250 pt free for cursorStatus and the following 125 pt
// for vector controls, even at the minimum window width of 900 pt.
unverified proc uiStatus(w,h) uses [rect,label,uiValue,state,uiRound,uiVectorStatus,uiDocumentSize,stackInfo,uiPaperButton,uiAngleButton,opacityEditing,opacityStatus,tr,english] {
    [h] var y = h-26;
    [rect,w,y] rect(0,y,w,26,2434600);
    [rect,w,y] rect(0,y,w,1,4671823);
    [label,y,uiDocumentSize] label(16,y+5,12,14935786,uiDocumentSize());
    [label,y,stackInfo] label(138,y+5,12,12041670,stackInfo[2] ? "RGBA16+8 / sRGB" : "RGBA8    /    sRGB");
    [opacityEditing] if (opacityEditing()) {
        [opacityStatus,w,y] opacityStatus(w,y);
    } else {
        [uiVectorStatus,w,y] uiVectorStatus(w,y);
        [uiRound,w,y] uiRound(w-514,y+3,60,20,3750462);
        [uiRound,w,y] uiRound(w-448,y+3,66,20,3750462);
        [uiRound,w,y] uiRound(w-376,y+3,66,20,3750462);
        [label,w,y,tr,english] label(w-(english() ? 502 : 508),y+5,12,14935786,tr("匯入圖片","Import"));
        [label,w,y,tr,english] label(w-443,y+5,english() ? 11 : 12,14935786,tr("匯出 JPEG","Save JPEG"));
        [label,w,y,tr,english] label(w-369,y+5,english() ? 11 : 12,14935786,tr("匯出 PNG","Save PNG"));
    }
    [uiPaperButton,w,y] uiPaperButton(w-304,y);
    [uiAngleButton,w,y] uiAngleButton(w-243,y);
    [label,w,y,tr,english] label(w-(english() ? 161 : 163),y+5,12,14935786,tr("符合視窗","Fit View"));
    [rect,w,y] rect(w-105,y+5,1,16,4671823);
    [rect,w,y] rect(w-92,y+13,11,2,14935786);
    [label,w,y,state,uiValue] label(w-(state[4]<10 ? 60 : state[4]<100 ? 64 : 68),y+5,12,16053750,uiValue(state[4],"%"));
    [rect,w,y] rect(w-24,y+13,10,2,14935786);
    [rect,w,y] return rect(w-20,y+9,2,10,14935786);
}

unverified proc drawUI(w,h) uses [rect,uiToolbar,uiRail,uiDock,uiStatus,state] {
    [rect,w,h] rect(0,0,w,h,1710877);
    [state] if (state[14]) { [] return 0; }
    [uiToolbar,w] uiToolbar(w);
    [uiRail,h] uiRail(h);
    [uiDock,w,h] uiDock(w,h);
    [uiStatus,w,h] return uiStatus(w,h);
}

unverified proc uiDrag(x,y,w,h) uses [objectScrollTo,dockX,dockY,uiPicker,uiTrack,state,uiClamp,uiAngle,uiGap,uiSpectrum,uiTint,uiMinimum,uiLayerJump,marquee,toleranceWidth] {
    [uiPicker] var mode = uiPicker[4];
    [mode] if (mode==8) { [objectScrollTo,y,h] return objectScrollTo(y,h); }
    [mode] if (mode==7) {
        [toleranceWidth,w] var track = toleranceWidth(w);
        [marquee,uiClamp,x,track] marquee[2] = 1+uiClamp(((x-649)*255+track/2)/track,0,255);
        [] return 1;
    }
    [mode] if (mode==6) { [uiLayerJump,y,h] return uiLayerJump(y,h); }
    [uiTrack,w] var sw = uiTrack(w);
    [mode] if (mode==1) {
        [state,uiClamp,x,sw] state[0] = uiClamp((99*(x-348)+sw/2)/sw+1,1,100);
        [] return 1;
    }
    [mode] if (mode==2) {
        [state,uiClamp,x,sw] state[2] = uiClamp((100*(x-sw-506)+sw/2)/sw,state[19],100);
        [] return 1;
    }
    [mode] if (mode==5) {
        [uiPicker,uiClamp,x,w,dockX] uiPicker[5] = uiClamp(x-dockX(2,w)-82,0,100);
        [] return 1;
    }
    [mode] if (mode!=3 && mode!=4) { [] return 0; }
    [x,w,dockX] var dx = x-dockX(0,w)-124;
    [y,uiGap,h,dockY] var dy = y-dockY(0,h)-134-uiGap(h);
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
    [state] if (state[3]<4 || state[3]==6) { [state] state[3] = 0; }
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

unverified proc uiLayerHit(sx,y,h) uses [folderReveal,folderRowAt,layerActive,objectHit,state,adjustKind,fxOpen,uiLayerY,uiLayerHeight,layerAdd,layerDelete,layerShift,layerSelect,layerToggle,folderList,folderOf,folderRowHit,uiPicker,uiClamp,layerToggleLock,blendPopup,uiLayerJump,uiLayerOffset,uiLayerRows,opacityBadge,opacityEditing,opacityUI,leaveVectorMode,matteEditOwner,matteCount,layerSlot,mattePanel,matteHasEffects,matteList,generatedKind] {
    [state] if (state[19]) { [objectHit,sx,y,h] return objectHit(sx,y,h); }
    [y,uiLayerY,h] var dy = y-uiLayerY(h);
    [dy,sx,uiLayerJump,y,h] if (dy>=60 && sx>=230 && uiLayerJump(y,h)) {
        [uiPicker] uiPicker[4] = 6;
        [] return 9;
    }
    [dy,sx] if (dy<0 || sx<10 || sx>=238) { [] return 1; }
    [dy] if (dy<30) {
        [sx,layerAdd] if (sx>=55 && sx<86 && layerAdd()) { [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive())); }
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
    [dy,uiLayerHeight,h] var row = (dy-60)/uiLayerHeight(h);
    [row,uiLayerRows,h] if (row>=uiLayerRows(h)) { [] return 1; }
    [uiLayerOffset,h,row] row = uiLayerOffset(h)+row;
    [row,folderList] if (row>=folderList[0]) { [] return 1; }
    [row,folderRowAt] var i = folderRowAt(row);
    [i] if (i<0) { [folderRowHit,i,sx] return folderRowHit(-i,sx); }
    [sx] if (sx<44) { [layerToggle,i] layerToggle(i); [] return 1; }
    [sx,adjustKind,i,generatedKind,layerSlot] if (sx<72 && !adjustKind(i) && !generatedKind(layerSlot(i))) { [layerToggleLock,i] layerToggleLock(i); [] return 1; }
    // A failed scratch read leaves the previous layer active. Never
    // direct the remaining mask, blend or filter action to that layer.
    [layerSelect,i] layerSelect(i);
    [layerActive,i] if (layerActive()!=i) { [] return 1; }
    [sx] if (sx<72) { [generatedKind,layerSlot,i,fxOpen] return generatedKind(layerSlot(i)) ? 17 : fxOpen(1); }
    [opacityBadge,i] var badge = opacityBadge(i);
    [badge,sx] if (badge && sx>=185 && sx<229) {
        [leaveVectorMode] leaveVectorMode();
        [opacityEditing,matteEditOwner] if (opacityEditing() && matteEditOwner()<0) { [opacityUI] opacityUI(3); }
        [matteCount,layerSlot,i,matteHasEffects,matteList] if (matteCount(layerSlot(i))>1 || matteHasEffects(matteList(layerSlot(i)))) { [mattePanel] return mattePanel(); }
        [opacityUI,badge] opacityUI(badge==2 ? 4 : 3);
        [] return 1;
    }
    [folderOf,i] var blendX = folderOf(i) ? 141 : 126;
    [sx,blendX,opacityEditing] if (sx<blendX && opacityEditing()) { [opacityUI] opacityUI(3); }
    [sx,blendX] if (sx>=blendX && sx<183) { [blendPopup] blendPopup[0] = 1; }
    [] return 1;
}

unverified proc uiBlendHit(x,y,w,h) uses [blendPopup,dockX,uiBlendBase,layerSetMode] {
    [blendPopup] blendPopup[0] = 0;
    [x,w,dockX] var bx = x-dockX(2,w)-18;
    [y,uiBlendBase,h] var by = y-uiBlendBase(h)+212;
    [bx,by] if (bx>=0 && bx<216 && by>=0 && by<204 && bx%108<103 && by%34<30) {
        [layerSetMode,bx,by] layerSetMode(by/34*2+bx/108);
    }
    [] return 1;
}

unverified proc uiBrushHit(sx,y,h) uses [curveActive,curvePanelHit,uiBrushHeaderY,state,useSavedTip,uiPresetY,uiPresetPitch,useEnginePreset,choosePreset] {
    [uiBrushHeaderY,h] var top = uiBrushHeaderY(h);
    [curveActive] if (curveActive()) { [curvePanelHit,sx,y,top,h] return curvePanelHit(sx,y-top,h); }
    [y,top,h] if (y>=top && y<top+(h<650 ? 19 : 27)) {
        [sx] if (sx>=20 && sx<134) {
            [state,sx] state[26] = sx<58 ? 0 : sx<95 ? 1 : 2;
            [] return 1;
        }
        [sx] if (sx>=138 && sx<232) {
            [state,useSavedTip] if (state[26] || !useSavedTip()) { [] return 16; }
            [state] state[3] = 0;
            [state] state[26] = 0;
            [] return 1;
        }
    }
    [uiPresetY,h,y] var offset = y-uiPresetY(h)+2;
    [uiPresetPitch,h] var pitch = uiPresetPitch(h);
    [offset,pitch,sx] if (offset<0 || offset>=2*pitch || sx<11 || sx>=235) { [] return 1; }
    [state] if (state[26]) {
        [useEnginePreset,state,sx] useEnginePreset((state[26]==2 ? 8 : 5)+(sx-11)/75);
        [] return 1;
    }
    [choosePreset,offset,pitch,sx] return choosePreset(offset/pitch*4+(sx-11)/56);
}

// 0 canvas, 1 panel, 2 undo, 3 redo, 4 clear, 5 PNG, 6-/7 fit/8+,
// 9 drag, 10 import image, 11 export JPEG, 12 save, 13 color, 14 mirror view,
// 15 exact angle, 16 brush settings.
unverified proc uiHit(x,y,w,h) uses [rampDockHit,rampOpen,curveStart,uiPicker,uiTrack,state,uiSyncHue,uiDrag,uiGap,uiSwatch,uiBrushHit,uiSwapColors,uiLayerHit,uiChipY,dockAt,dockX,dockY,dockLeft,dockRight,dockFolded,toggleSmooth,blendPopup,uiBlendHit,uiPitch,uiToolKind,vectorToggleMode,enterVectorEdit,activateTextTool,togglePaper,uiSaveX,marquee,toleranceWidth,opacityStatusHit,opacityEditing,opacityToolAllowed] {
    [uiPicker] uiPicker[4] = 0;
    [blendPopup] if (blendPopup[0]) { [uiBlendHit,x,y,w,h] return uiBlendHit(x,y,w,h); }
    [y] if (y<56) {
        [y] if (y<7 || y>48) { [] return 1; }
        [x] if (x>=6 && x<47) { [] return 2; }
        [x] if (x>=47 && x<88) { [] return 3; }
        [uiSaveX,w] var saveX = uiSaveX(w);
        [x,saveX] if (x>=saveX-42 && x<saveX-7) { [] return 14; }
        [x,w,saveX] if (x>=saveX && x<w-15) { [] return 12; }
        [uiToolKind] var kind = uiToolKind();
        [kind] if (kind==6) {
            [x] if (x>=200 && x<410) { [marquee,x] marquee[0] = (x-200)/42; }
            [x] if (x>=427 && x<595) { [marquee,x] marquee[1] = (x-427)/42; }
            [marquee,x,toleranceWidth,w] if (marquee[0]>=3 && x>=640 && x<=658+toleranceWidth(w)) {
                [uiPicker] uiPicker[4] = 7;
                [uiDrag,x,y,w,h] uiDrag(x,y,w,h);
                [] return 9;
            }
            [] return 1;
        }
        [x,kind] if (x>=185 && x<223 && (kind==8 || kind==9 || kind==12 || kind==21)) {
            [state] state[15] = !state[15];
            [] return 1;
        }
        [x,kind,uiTrack,w] if (kind==5 && x>=300 && x<415+uiTrack(w)) { [rampOpen] return rampOpen(); }
        [x] if (x>=230 && x<267) { [uiSwapColors] return uiSwapColors(); }
        [uiTrack,w] var sw = uiTrack(w);
        [state,kind,x,sw] if ((kind<=1 || kind==7 || kind==12 || kind==20 || ((kind==8 || kind==9 || kind==21) && !state[15])) &&
            x>=339 && x<=357+sw) { [uiPicker] uiPicker[4] = 1; }
        [kind,x,sw] if ((kind<=1 || kind==4 || kind==5 || (kind>=7 && kind<=9) || kind>=11) &&
            x>=497+sw && x<=515+2*sw) { [uiPicker] uiPicker[4] = 2; }
        [uiPicker] if (!uiPicker[4]) { [] return 1; }
        [uiDrag,x,y,w,h] uiDrag(x,y,w,h);
        [] return 9;
    }
    [y,h] if (y>=h-26) {
        [x,w,opacityEditing] if (x>=255 && x<w-304 && opacityEditing()) { [opacityStatusHit,x] return opacityStatusHit(x); }
        [x] if (x>=255 && x<312) { [vectorToggleMode] return vectorToggleMode(); }
        [x] if (x>=318 && x<375) { [enterVectorEdit] return enterVectorEdit(); }
        [x,w] if (x>=w-514 && x<w-454) { [] return 10; }
        [x,w] if (x>=w-448 && x<w-382) { [] return 11; }
        [x,w] if (x>=w-376 && x<w-310) { [] return 5; }
        [x,w] if (x>=w-304 && x<w-249) { [togglePaper] togglePaper(); [] return 1; }
        [x,w] if (x>=w-243 && x<w-173) { [] return 15; }
        [x,w] return x<w-173 ? 1 : x<w-105 ? 7 : x<w-72 ? 6 : x>=w-33 ? 8 : 1;
    }
    [x] if (x<52) {
        [uiPitch,h] var pitch = uiPitch(h);
        [pitch,state] var fy0 = 88+(11+state[19])*pitch;
        [y,pitch,opacityToolAllowed] if (y>=62 && y<62+11*pitch && !opacityToolAllowed((y-62)/pitch)) { [] return 1; }
        [y,pitch] if (y>=62 && y<62+10*pitch) { [state,y,pitch] state[3] = (y-62)/pitch; }
        [y,pitch] if (y>=62+10*pitch && y<62+11*pitch) { [activateTextTool] return activateTextTool(); }
        [state,y,pitch] if (state[19] && y>=62+11*pitch && y<62+12*pitch) { [curveStart] return curveStart(0); }
        [y,fy0] if (y>=fy0+30 && y<fy0+80) { [toggleSmooth] toggleSmooth(); }
        [y,fy0] return y>=fy0-21 && y<=fy0+21 ? 7 : 1;
    }
    [x,w,dockLeft,dockRight] if (x>=dockLeft() && x<w-dockRight()) { [] return 0; }
    [dockAt,x,y,w,h] var panel = dockAt(x,y,w,h);
    [panel,dockFolded] if (panel<0 || dockFolded(panel)) { [] return 1; }
    [x,w,dockX,panel] var sx = x-dockX(panel,w);
    [panel,state] if (panel==1 && state[3]==5) { [rampDockHit,sx,y,h] return rampDockHit(sx,y,h); }
    [panel] if (panel==1) { [uiBrushHit,sx,y,h] return uiBrushHit(sx,y,h); }
    [panel] if (panel==2) { [uiLayerHit,sx,y,h] return uiLayerHit(sx,y,h); }
    [dockY,h,y] var cy = y-dockY(0,h);
    [sx,cy] if (sx>=63 && sx<237 && cy>=7 && cy<35) { [] return 13; }
    [uiGap,h] var gap = uiGap(h);
    [sx] var dx = sx-124;
    [cy,gap] var dy = cy-134-gap;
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
        [state] if (state[3]<4 || state[3]==6) { [state] state[3] = 0; }
        [] return 1;
    }
    [] return 1;
}

// Rapid palette. Right-click latches the palette. Right-drag and release
// selects in a single gesture. Keep the centre inside even near a window edge.
buffer quickPalette[6]; // open, centre x/y, hover, original click x/y
buffer blendPopup[1];

unverified proc popupOpen() uses [quickPalette] {
    [quickPalette] return quickPalette[0];
}
unverified proc dismissPickers() uses [quickPalette,blendPopup,state] {
    [quickPalette] quickPalette[0] = 0;
    [blendPopup] blendPopup[0] = 0;
    [state] if (state[10]==4) { [state] state[10] = 0; }
    [] return 1;
}

unverified proc uiRadialX(i,radius) uses [] {
    [radius] var slant = (radius*707+500)/1000;
    [i,radius,slant] return i==0 ? radius : i==4 ? -radius :
        i==1 || i==7 ? slant : i==3 || i==5 ? -slant : 0;
}

unverified proc uiRadialHit(x,y) uses [quickPalette,uiAngle] {
    [x,quickPalette] var dx = x-quickPalette[1];
    [y,quickPalette] var dy = y-quickPalette[2];
    [dx,dy] var distance2 = dx*dx+dy*dy;
    [distance2] if (distance2<961 || distance2>17689) { [] return 0; }
    [distance2,uiAngle,dx,dy] return (distance2<5929 ? 1 : 9)+(uiAngle(dx,dy)+96)/192%8;
}

unverified proc popupEvent(kind,x,y,w,h) uses [quickPalette,uiClamp,uiRadialHit,state,dismissPickers,uiSwatch,choosePreset,paintUp] {
    [kind] if (kind==3) {
        [quickPalette] if (quickPalette[0]) { [dismissPickers] return dismissPickers(); }
        [paintUp] paintUp();
        [dismissPickers] dismissPickers();
        [quickPalette] quickPalette[0] = 1;
        [quickPalette,uiClamp,x,w] quickPalette[1] = uiClamp(x,141,w-141);
        [quickPalette,uiClamp,y,h] quickPalette[2] = uiClamp(y,141,h-141);
        [quickPalette] quickPalette[3] = 0;
        [quickPalette,x] quickPalette[4] = x;
        [quickPalette,y] quickPalette[5] = y;
        [state] state[10] = 4;
        [] return 1;
    }
    [quickPalette] if (!quickPalette[0]) { [] return 0; }
    [uiRadialHit,x,y] var pick = uiRadialHit(x,y);
    [kind] if (kind==7 || kind==5) {
        [quickPalette,pick] if (quickPalette[3]==pick) { [] return 0; }
        [quickPalette,pick] quickPalette[3] = pick;
        [] return 1;
    }
    [kind] if (kind==4) {
        [state] state[10] = 0;
        [quickPalette,x] var dx = x-quickPalette[4];
        [quickPalette,y] var dy = y-quickPalette[5];
        [dx,dy] if (dx*dx+dy*dy<64) { [quickPalette] quickPalette[3] = 0; [] return 1; }
    } else {
        [kind] if (kind!=1) { [] return 0; }
    }
    [pick] if (pick) {
        [pick] if (pick<=8) { [state,uiSwatch,pick] state[1] = uiSwatch(pick-1); }
        else {
            [choosePreset,pick] choosePreset(pick-9);
        }
        [state,pick] if (pick>8 || (state[3]<4 || state[3]==6)) { [state] state[3] = 0; }
    }
    [dismissPickers] return dismissPickers();
}

unverified proc drawPopup(w,h) uses [quickPalette,disk,uiRadialX,uiSwatch,state,uiPresetActive,uiStroke,uiToolIcon] {
    [quickPalette,w,h] if (!quickPalette[0] || w<282 || h<282) { [] return 0; }
    [quickPalette] var x = quickPalette[1];
    [quickPalette] var y = quickPalette[2];
    [quickPalette] var hover = quickPalette[3];
    [disk,x,y] disk(x,y+2,134,1052949);
    [disk,x,y] disk(x,y,133,6448746);
    [disk,x,y] disk(x,y,132,2434600);
    [disk,x,y] disk(x,y,78,4671823);
    [disk,x,y] disk(x,y,77,1710877);
    [state] var current = state[1];
    [] var i = 0;
    [i] while (i<8) {
        [uiRadialX,x,i] var cx = x+uiRadialX(i,54);
        [uiRadialX,y,i] var cy = y+uiRadialX((i+2)%8,54);
        [uiSwatch,i] var c = uiSwatch(i);
        [disk,cx,cy,hover,i,current,c] disk(cx,cy,19,hover==i+1 ? 16777215 : current==c ? 7715308 : 3750462);
        [disk,cx,cy] disk(cx,cy,17,1710877);
        [disk,cx,cy,c] disk(cx,cy,15,c);
        [uiRadialX,x,i] var bx = x+uiRadialX(i,105);
        [uiRadialX,y,i] var by = y+uiRadialX((i+2)%8,105);
        [uiPresetActive,i] var chosen = uiPresetActive(i);
        [disk,bx,by,hover,i,chosen] disk(bx,by,23,hover==i+9 ? 16777215 : chosen ? 7715308 : 4671823);
        [disk,bx,by,chosen,hover,i] disk(bx,by,21,chosen || hover==i+9 ? 2773364 : 1710877);
        [uiStroke,bx,by,i] uiStroke(bx,by,i);
        [i] i = i+1;
    }
    [disk,x,y] disk(x,y,28,12041670);
    [disk,x,y,current] disk(x,y,26,current);
    [current] var lightness = current/65536*3+current/256%256*6+current%256;
    [uiToolIcon,x,y,lightness,state] return uiToolIcon(x,y,state[3],lightness>1440 ? 1710877 : 16777215);
}
