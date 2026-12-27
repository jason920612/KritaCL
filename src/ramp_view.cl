// A separate fit-to-window proof keeps both endpoints reachable even
// when the working canvas is zoomed or rotated. All coordinates below
// are logical points. The canvas is never resampled into document data.
// [left,top,width,height,sidebar origin,spacing]
buffer rampBox[6];

unverified proc rampLayout(w,h) uses [rampBox,docWidth,docHeight,uiClamp] {
    [w,h] if (w<500 || h<180) { [] return 0; }
    [w] var span = w-316;
    [span] var width = span-48;
    [h] var height = h-140;
    [docWidth] var cols = docWidth();
    [docHeight] var rows = docHeight();
    [width,rows,cols,height] if (width*rows>height*cols) {
        [height,cols,rows] width = (height*cols+rows/2)/rows;
    } else { [width,rows,cols] height = (width*rows+cols/2)/cols; }
    [width] if (!width) { [] width = 1; }
    [height] if (!height) { [] height = 1; }
    [rampBox,span,width] rampBox[0] = (span-width)/2;
    [rampBox,h,height] rampBox[1] = (h+16-height)/2;
    [rampBox,width] rampBox[2] = width;
    [rampBox,height] rampBox[3] = height;
    [rampBox,span] rampBox[4] = span+22;
    [rampBox,h,uiClamp] rampBox[5] = uiClamp((h-580)/12,0,22);
    [] return 1;
}

unverified proc rampRow(id) uses [rampBox] {
    [rampBox] var gap = rampBox[5];
    [id,gap] return id==0 ? 68+gap/2 : id==1 ? 92+gap :
        id==2 ? 163+2*gap : id==3 ? 201+3*gap :
        id==4 ? 224+4*gap : id==5 ? 292+5*gap :
        id==6 ? 342+6*gap : id==7 ? 394+7*gap :
        id==8 ? 428+8*gap : id==9 ? 462+9*gap :
        id==10 ? 495+10*gap : 521+11*gap;
}

unverified proc rampGuidePoint(end,vertical) uses [rampBox,rampEdit,docWidth,docHeight] {
    [vertical,docWidth,docHeight] var n = vertical ? docHeight() : docWidth();
    [n,vertical,docWidth] if (n==1 && vertical && docWidth()==1) {
        [rampBox,end] return rampBox[1]+(1+2*end)*rampBox[3]/4;
    }
    [rampBox,vertical,rampEdit,end,n] return rampBox[vertical]+(2*rampEdit[2+end*2+vertical]+1)*rampBox[vertical+2]/(2*n);
}
unverified proc rampLocation(index) uses [rampAt,ramp] {
    [ramp,rampAt,index] return ramp[4] ? 1000-rampAt[index] : rampAt[index];
}
unverified proc rampMarker(index,vertical) uses [rampLocation,rampGuidePoint] {
    [rampLocation,index] var t = rampLocation(index);
    [rampGuidePoint,vertical,t] return (rampGuidePoint(0,vertical)*(1000-t)+rampGuidePoint(1,vertical)*t+500)/1000;
}
unverified proc rampHandle(x,y,index,focus) uses [disk,rampRGB] {
    [focus] var radius = focus ? 11 : 8;
    [disk,x,y,radius] disk(x,y,radius+1,658963);
    [disk,x,y,radius,focus] disk(x,y,radius,focus ? 7072767 : 16251384);
    [disk,x,y,radius] disk(x,y,radius-2,1645860);
    [disk,x,y,radius,rampRGB,index] return disk(x,y,radius-3,rampRGB[index]);
}
unverified proc rampAxisGuide() uses [rampGuidePoint,rampMarker,ramp,rampHandle,line] {
    [rampGuidePoint] var x0 = rampGuidePoint(0,0);
    [rampGuidePoint] var y0 = rampGuidePoint(0,1);
    [rampGuidePoint] var x1 = rampGuidePoint(1,0);
    [rampGuidePoint] var y1 = rampGuidePoint(1,1);
    [line,x0,y0,x1,y1] line(x0,y0,x1,y1,3,1645860);
    [line,x0,y0,x1,y1] line(x0,y0,x1,y1,1,16777215);
    [] var i = 0;
    [i,ramp] while (i<ramp[0]) {
        [i,ramp] if (i!=ramp[1]) { [rampHandle,rampMarker,i] rampHandle(rampMarker(i,0),rampMarker(i,1),i,0); }
        [i] i = i+1;
    }
    [ramp] i = ramp[1];
    [rampHandle,rampMarker,i] return rampHandle(rampMarker(i,0),rampMarker(i,1),i,1);
}

// A thumbnail of the actual equation helps distinguish similar modes.
buffer rampIcons[606];
unverified proc rampBadge(x,y,mode,active) uses [rampIcons,ramp,rampPrepare,rampPixel,rect,brushMix] {
    [ramp,mode] ramp[2] = mode;
    [mode] var start = mode*101;
    [rampIcons,start] if (!rampIcons[start]) { [rampPrepare,mode] rampPrepare(mode ? 5 : 0,5,10,5); }
    [] var j = 0;
    [j] while (j<10) {
        [] var i = 0;
        [i] while (i<10) {
            [start,i,j] var cell = start+1+10*j+i;
            [rampIcons,start] if (!rampIcons[start]) { [rampIcons,cell,rampPixel,i,j] rampIcons[cell] = rampPixel(i,j)%256; }
            [rampIcons,cell] var value = rampIcons[cell];
            [rect,x,i,y,j,brushMix,active,value] rect(x+i*2,y+j*2,2,2,brushMix(1316898,active ? 11659007 : 14607848,value));
            [i] i = i+1;
        }
        [j] j = j+1;
    }
    [rampIcons,start] rampIcons[start] = 1;
    [] return 1;
}
unverified proc rampModes(x) uses [rampRow,label,tr,ramp,rampCopy,rampPreset,uiRound,rampBadge,rampModeName,english] {
    [label,x,rampRow,tr] label(x,rampRow(0),14,16119541,tr("漸層形狀","Shape"));
    [ramp] var mode = ramp[2];
    [rampCopy] rampCopy(34,0);
    [rampPreset] rampPreset(0,0,16777215);
    [ramp] ramp[3] = 0;
    [ramp] ramp[4] = 0;
    [] var i = 0;
    [i] while (i<6) {
        [x,i] var left = x+i%3*93;
        [rampRow,i] var top = rampRow(1)+i/3*33;
        [uiRound,left,top,i,mode] uiRound(left,top,86,28,i==mode ? 2513283 : 3750462);
        [rampBadge,left,top,i,mode] rampBadge(left+5,top+4,i,i==mode);
        [label,left,top,english,i,rampModeName] label(left+(english() ? 29 : 40),top+6,english() ? 11 : 12,15988211,rampModeName(i));
        [i] i = i+1;
    }
    [rampCopy] rampCopy(34,1);
    [rampRow] var y = rampRow(2);
    [] i = 0;
    [i] while (i<4) {
        [i,ramp] var active = i==3 ? ramp[4] : i==ramp[3];
        [x,i] var bx = x+i*70;
        [uiRound,bx,y,active] uiRound(bx,y,62,26,active ? 2513283 : 3750462);
        [label,bx,y,english,i,tr] label(bx+(english() ? (i==0 ? 20 : 9) : 19),y+5,12,15857139,
            i==0 ? tr("延伸","Pad") : i==1 ? tr("重複","Repeat") : i==2 ? tr("來回","Reflect") : tr("反向","Reverse"));
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampPercent(value) uses [capture,num,put,finish] {
    [capture] capture();
    [num,value] num(value/10);
    [value] if (value%10) { [put] put("."); [num,value] num(value%10); }
    [put] put("%");
    [finish] return finish();
}

unverified proc rampSlider(x,y,kind) uses [label,tr,rect,disk,ramp,rampAt,rampAlpha,rampEdit,rampPercent] {
    [ramp] var index = ramp[1];
    [ramp,kind,index] var disabled = !kind && (!index || index==ramp[0]-1);
    [kind,rampAt,rampAlpha,index,rampEdit] var value = !kind ? rampAt[index] : kind==1 ? rampAlpha[index]*10 : rampEdit[6]*10;
    [label,x,y,tr,kind] label(x,y-9,12,14212064,!kind ? tr("位置","Position") :
        kind==1 ? tr("色標不透明度","Stop opacity") : tr("整體不透明度","Opacity"));
    [label,x,y,rampPercent,value,disabled] label(x+224,y-9,12,disabled ? 10527916 : 15790836,rampPercent(value));
    [x,value] var tip = x+88+(value*123+500)/1000;
    [rect,x,y] rect(x+88,y-2,123,4,5396057);
    [rect,x,y,tip,disabled] rect(x+88,y-2,tip-x-88,4,disabled ? 8818585 : 7715308);
    [disk,tip,y] disk(tip,y,7,1710877);
    [disk,tip,y,disabled] return disk(tip,y,6,disabled ? 10002343 : 16053750);
}

unverified proc rampStops(x) uses [rampRow,label,tr,ramp,rampTitle,rampPalettes,rampStrip,rampLocation,uiDot,rampRGB,rampHandle,uiRound,colorHex,english,rect,state,rampSlider] {
    [label,x,rampRow,tr] label(x,rampRow(3),14,16119541,tr("漸層預設","Presets"));
    [label,x,rampRow,rampTitle,ramp] label(x+195,rampRow(3)+1,12,9033471,rampTitle(ramp[5]));
    [rampPalettes,x,rampRow] rampPalettes(x,rampRow(4),70,30);
    [rampRow] var y = rampRow(5);
    [rampStrip,x,y,ramp] rampStrip(x+3,y,267,25,ramp[4]);
    [] var i = 0;
    [i,ramp] while (i<ramp[0]) {
        [i,ramp] if (i!=ramp[1]) { [uiDot,x,rampLocation,i,y,rampRGB] uiDot(x+3+(rampLocation(i)*266+500)/1000,y+27,rampRGB[i]); }
        [i] i = i+1;
    }
    [ramp] i = ramp[1];
    [rampHandle,x,rampLocation,i,y] rampHandle(x+3+(rampLocation(i)*266+500)/1000,y+27,i,1);
    [rampRow] y = rampRow(6);
    [uiRound,x,y] uiRound(x,y,106,29,3750462);
    [rect,x,y,rampRGB,i] rect(x+6,y+6,17,17,rampRGB[i]);
    [label,x,y,colorHex,rampRGB,i] label(x+29,y+6,13,16053750,colorHex(rampRGB[i]));
    [uiRound,x,y] uiRound(x+112,y,53,29,3750462);
    [rect,x,y,state] rect(x+116,y+8,13,13,state[1]);
    [label,x,y,tr,english] label(x+134,y+6,english() ? 11 : 12,16053750,tr("前景","FG"));
    [uiRound,x,y] uiRound(x+171,y,47,29,3750462);
    [label,x,y,ramp] label(x+187,y+2,18,ramp[0]<12 ? 16053750 : 8818585,"+");
    [uiRound,x,y] uiRound(x+225,y,47,29,3750462);
    [label,x,y,i,ramp] label(x+241,y+2,18,i && i<ramp[0]-1 ? 16053750 : 8818585,"−");
    [] i = 0;
    [i] while (i<3) { [rampSlider,x,rampRow,i] rampSlider(x,rampRow(7+i),i); [i] i = i+1; }
    [] return 1;
}

unverified proc rampFavorites(x) uses [label,rampRow,tr,rampStored,rampSwatch,rampTone,rampEdit,uiRound,english] {
    [rampRow] var y = rampRow(10);
    [label,x,y,tr] label(x,y,14,16119541,tr("收藏","Favorites"));
    [label,x,y,rampEdit,tr,english] label(x+(english() ? 81 : 95),y+1,11,rampEdit[24] ? 16766361 : 12041670,
        rampEdit[24] ? tr("再點一次覆蓋","Click again to replace") : tr("點＋儲存，⇧ 點選覆蓋","+ Save     ⇧ click to replace"));
    [rampRow] y = rampRow(11);
    [] var i = 0;
    [i] while (i<4) {
        [x,i] var left = x+i*70;
        [uiRound,left,y,rampEdit,i] uiRound(left,y,62,31,rampEdit[24]==i+1 ? 16766361 : rampEdit[15]==i+1 ? 7715308 : 3750462);
        [rampStored,i] if (rampStored(i)) {
            [] var j = 0;
            [j] while (j<56) {
                [rampTone,left,j,y,rampSwatch,i] rampTone(left+3+j,y+3,25,rampSwatch(i,j*1000/55),j);
                [j] j = j+1;
            }
        } else { [label,left,y] label(left+24,y+3,17,11845319,"+"); }
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc rampImage() uses [rampBox,rampEdit,rampCurrent,framePixels,docWidth,docHeight,rampBuf,rampProof,snapshot,transparentPaper,rect,abiVec,gfx,surface,vec,releaseImage] {
    [rampCurrent] if (!rampCurrent()) { [] return 0; }
    [rampEdit] var comparing = rampEdit[25] || (rampEdit[2]==rampEdit[4] && rampEdit[3]==rampEdit[5]);
    [comparing,rampEdit] if (!comparing && rampEdit[12]) {
        [rampProof,rampEdit] if (!rampProof(rampEdit[2],rampEdit[3],rampEdit[4],rampEdit[5],rampEdit[6],rampEdit[1])) { [] return 0; }
        [rampEdit] rampEdit[12] = 0;
    }
    [comparing,framePixels,rampBuf] var pixels = comparing ? framePixels() : rampBuf[1];
    [snapshot,pixels,comparing,docWidth,docHeight,rampBuf] var image = snapshot(pixels,comparing ? docWidth() : rampBuf[4],comparing ? docHeight() : rampBuf[5]);
    [image] if (!image) { [] return 0; }
    [rampBox] var x = rampBox[0];
    [rampBox] var y = rampBox[1];
    [rampBox] var w = rampBox[2];
    [rampBox] var h = rampBox[3];
    [rect,x,y,w,h] rect(x-1,y-1,w+2,h+2,855568);
    [transparentPaper] if (transparentPaper()) {
        [rect,x,y,w,h] rect(x,y,w,h,14474460);
        [] var j = 0;
        [j,h] while (j<h) {
            [j] var i = j/12%2*12;
            [i,w] while (i<w) {
                [rect,x,i,y,j,w,h] rect(x+i,y+j,w-i<12 ? w-i : 12,h-j<12 ? h-j : 12,11974326);
                [i] i = i+24;
            }
            [j] j = j+12;
        }
    }
    [abiVec,gfx,surface,image,vec,x,y,w,h] abiVec(gfx[13],surface[0],image,0,0,0,0,vec(x,surface[1]-y-h,w,h));
    [releaseImage,image] releaseImage(image);
    [] return 1;
}

unverified proc rampTop(w) uses [rect,uiToolIcon,label,tr,uiHistoryIcon,uiRound,rampEdit,english] {
    [rect,w] rect(0,0,w,55,2434600);
    [rect,w] rect(0,55,w,1,4671823);
    [uiToolIcon] uiToolIcon(31,27,5,7715308);
    [label,tr] label(54,17,16,16119541,tr("漸層編輯器","Gradient Editor"));
    [rect] rect(195,12,1,32,4671823);
    [uiHistoryIcon,rampEdit] uiHistoryIcon(222,28,1,rampEdit[22]>1 ? 14935786 : 6251629);
    [uiHistoryIcon,rampEdit] uiHistoryIcon(263,28,-1,rampEdit[22]<rampEdit[23] ? 14935786 : 6251629);
    [uiRound,rampEdit] uiRound(300,12,93,31,rampEdit[25] ? 2513283 : 3750462);
    [label,tr,english] label(english() ? 322 : 334,19,13,16053750,tr("原圖","Original"));
    [uiRound,rampEdit] uiRound(401,12,95,31,rampEdit[14] ? 3750462 : 2513283);
    [label,tr,english] label(english() ? 425 : 429,19,13,16053750,tr("控制線","Guides"));
    [uiRound,w] uiRound(w-329,11,118,33,3750462);
    [label,w,tr,english] label(w-(english() ? 305 : 309),18,13,16053750,tr("僅更新工具","Use in Tool"));
    [uiRound,w] uiRound(w-201,11,82,33,3750462);
    [label,w,tr,english] label(w-(english() ? 182 : 173),18,13,16053750,tr("取消","Cancel"));
    [uiRound,w] uiRound(w-109,11,90,33,2513283);
    [label,w,tr,english] return label(w-(english() ? 83 : 77),18,13,16053750,tr("套用","Apply"));
}

unverified proc drawRamp(w,h) uses [rampLayout,rect,rampBox,rampTop,rampModes,rampStops,rampFavorites,rampImage,rampEdit,rampAxisGuide,label,tr,english,drawLayerName,layerActive,uiDocumentSize,ramp] {
    [rampLayout,w,h] if (!rampLayout(w,h)) { [] return 0; }
    [rampBox] var pane = rampBox[4];
    [rect,w,h] rect(0,0,w,h,1710877);
    [rect,pane,h] rect(pane-22,56,316,h-56,2632493);
    [rect,pane,h] rect(pane-22,56,1,h-56,4671823);
    [rampTop,w] rampTop(w);
    [rampImage] if (!rampImage()) { [rampEdit] rampEdit[13] = 1; }
    [rampEdit] if (!rampEdit[14] && !rampEdit[25] && !rampEdit[13]) { [rampAxisGuide] rampAxisGuide(); }
    [rampModes,pane] rampModes(pane);
    [rampStops,pane] rampStops(pane);
    [rampFavorites,pane] rampFavorites(pane);
    [rect,h,w] rect(0,h-40,w-316,40,2434600);
    [drawLayerName,layerActive,h] drawLayerName(layerActive(),20,h-28,119,16053750);
    [rampEdit] if (rampEdit[13]) {
        [label,h,tr] return label(155,h-28,13,16750203,tr("無法更新預覽，請取消後重試","Preview unavailable. Cancel and retry."));
    }
    [w] if (w>=1120) { [label,w,h,uiDocumentSize] label(w-440,h-28,12,12041670,uiDocumentSize()); }
    [rampEdit] if (rampEdit[25]) {
        [label,h,tr] return label(155,h-28,13,9033471,tr("原圖比較中，點「原圖」返回預覽","Viewing the original. Click Original to resume."));
    }
    [label,h,w,tr,english,ramp] label(155,h-28,12,12041670,w<1120 && english() ? "Drag to redraw. Click the color strip to add stops." :
        ramp[2]>=4 ? tr("拖曳起點和方向，點色帶新增色標。來回可讓一圈往返兩色。","Drag to set the angle. Reflect fades back within one turn.") :
        tr("拖曳端點調整範圍，點色帶新增色標。按 Return 套用，Esc 取消。","Drag an endpoint. Click the strip to add a stop. Return applies, Esc cancels."));
    [] return 1;
}
