// Screen geometry is shared by the painter and all pointer tests.
// [0..3] card left/top/width/height, [4..7] image (local coordinates),
// [8] controls column. A drag can continue all the way outside its track.
buffer fxBox[9];
unverified proc fxLayout(w,h) uses [uiClamp,docWidth,docHeight,fxBox] {
    [uiClamp,w] var width = uiClamp(w-64,812,1088);
    [uiClamp,h] var height = uiClamp(h-64,510,648);
    [fxBox,w,width] fxBox[0] = (w-width)/2;
    [fxBox,h,height] fxBox[1] = (h-height)/2;
    [fxBox,width] fxBox[2] = width;
    [fxBox,height] fxBox[3] = height;
    [fxBox,width] fxBox[8] = width-291;
    [width] var mw = width-332;
    [height] var mh = height-144;
    [docWidth] var dw = docWidth();
    [docHeight] var dh = docHeight();
    [mw,mh,dw,dh,uiClamp] var iw = uiClamp((mh*dw+dh/2)/dh,1,mw);
    [mw,mh,dw,dh,uiClamp] var ih = uiClamp((mw*dh+dw/2)/dw,1,mh);
    [fxBox,mw,iw] fxBox[4] = 21+(mw-iw)/2;
    [fxBox,mh,ih] fxBox[5] = 64+(mh-ih)/2;
    [fxBox,iw] fxBox[6] = iw;
    [fxBox,ih] fxBox[7] = ih;
    [] return 1;
}

unverified proc fxName(kind) uses [tr] {
    [tr,kind] return kind==1 ? tr("色調調整","Tone") : kind==2 ? tr("反相","Invert") :
        kind==3 ? tr("灰階","Grayscale") : kind==4 ? tr("復古棕褐","Sepia") :
        kind==5 ? tr("色彩平衡","RGB gains") : kind==6 ? tr("臨界值","Threshold") :
        kind==7 ? tr("色階分離","Posterize") : tr("雙色調","Duotone");
}

unverified proc fxPreset(index,light) uses [state,uiBackdrop] {
    [index] if (index==0) { [light] return light ? 16765815 : 1907520; }
    [index] if (index==1) { [light] return light ? 9437144 : 990534; }
    [index] if (index==2) { [light] return light ? 16756404 : 3213637; }
    [index] if (index==3) { [light] return light ? 16774586 : 6376803; }
    [light,uiBackdrop,state] return light ? 16777215-uiBackdrop[0] : state[1];
}

unverified proc fxGradient(x,y,w,h,dark,light) uses [rect] {
    [] var i = 0;
    [i,w] while (i<w) {
        [dark,light,i,w] var r = (dark/65536*(w-1-i)+light/65536*i)/(w-1);
        [dark,light,i,w] var g = (dark/256%256*(w-1-i)+light/256%256*i)/(w-1);
        [dark,light,i,w] var b = (dark%256*(w-1-i)+light%256*i)/(w-1);
        [rect,x,i,y,h,r,g,b] rect(x+i,y,1,h,r*65536+g*256+b);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc fxDuo(x,y) uses [label,tr,fxGradient,fxState,colorHex,fxPreset,uiRound,english] {
    [label,x,y,tr] label(x,y,12,12041670,tr("暗部","Shadows"));
    [label,x,y,tr,english] label(x+(english() ? 204 : 242),y,12,12041670,tr("亮部","Highlights"));
    [fxGradient,x,y,fxState] fxGradient(x,y+22,268,18,fxState[2],fxState[3]);
    [uiRound,x,y] uiRound(x,y+43,80,24,3750462);
    [uiRound,x,y] uiRound(x+188,y+43,80,24,3750462);
    [label,x,y,colorHex,fxState] label(x+8,y+46,13,15198192,colorHex(fxState[2]));
    [label,x,y,colorHex,fxState] label(x+196,y+46,13,15198192,colorHex(fxState[3]));
    [uiRound,x,y] uiRound(x+108,y+43,52,24,3750462);
    [label,x,y] label(x+126,y+44,15,15002110,"⇄");
    [] var i = 0;
    [i] while (i<5) {
        [x,i] var left = x+i*55;
        [fxPreset,i] var first = fxPreset(i,0);
        [fxPreset,i] var second = fxPreset(i,1);
        [fxState,first,second] var selected = fxState[2]==first && fxState[3]==second;
        [uiRound,left,y,selected] uiRound(left,y+77,48,27,selected ? 7715308 : 4474446);
        [fxGradient,left,y,first,second] fxGradient(left+3,y+80,42,21,first,second);
        [i] i = i+1;
    }
    [label,x,y,tr] return label(x,y+110,12,10002352,tr("最後一組使用前景色和背景色","Last pair uses foreground and background"));
}

unverified proc fxRows() uses [fxState] {
    [fxState] return fxState[1]==1 || fxState[1]==5 ? 3 : fxState[1]==6 || fxState[1]==7 ? 1 : 0;
}
unverified proc fxRowName(row) uses [fxState,tr] {
    [row] if (row==4) { [tr] return tr("不透明度","Opacity"); }
    [fxState] if (fxState[1]==1) { [row,tr] return row==1 ? tr("亮度增益","Gain") :
        row==2 ? tr("對比","Contrast") : tr("飽和度","Saturation"); }
    [fxState] if (fxState[1]==5) { [row,tr] return row==1 ? tr("紅色","Red") :
        row==2 ? tr("綠色","Green") : tr("藍色","Blue"); }
    [fxState,tr] return fxState[1]==6 ? tr("臨界值","Threshold") : tr("每色頻階數","Levels per channel");
}
unverified proc fxMax(row) uses [fxState] {
    [row,fxState] return row==4 ? 100 : fxState[1]==6 ? 255 : fxState[1]==7 ? 256 : 400;
}
unverified proc fxMin(row) uses [fxState] { [row,fxState] return row==1 && fxState[1]==7 ? 2 : 0; }
unverified proc fxRowTop(row) uses [fxBox] {
    [row,fxBox] return row==4 ? fxBox[3]-119 : 222+(row-1)*50;
}

unverified proc fxSlider(x,y,row) uses [fxState,fxMax,fxMin,label,fxRowName,uiValue,rect,disk] {
    [fxState,row] var value = fxState[1+row];
    [fxMax,row] var hi = fxMax(row);
    [fxMin,row] var lo = fxMin(row);
    [value,lo,hi] var offset = ((value-lo)*256+(hi-lo)/2)/(hi-lo);
    [fxState,row] var active = fxState[18]==row;
    [fxState,row] var accent = fxState[1]!=5 || row==4 ? 7715308 : row==1 ? 16747926 : row==2 ? 7915671 : 8300287;
    [label,x,y,fxRowName,row] label(x,y,13,14541029,fxRowName(row));
    [label,x,y,active,accent,uiValue,value,hi] label(x+226,y,13,active ? accent : 14541029,uiValue(value,hi==400 || hi==100 ? "%" : ""));
    [rect,x,y] rect(x+6,y+31,256,3,4671823);
    [offset] if (offset) { [rect,x,y,offset,accent] rect(x+6,y+31,offset,3,accent); }
    [disk,x,y,offset,active,accent] disk(x+6+offset,y+32,active ? 7 : 6,active ? accent : 14541029);
    [disk,x,y,offset] return disk(x+6+offset,y+32,3,2434600);
}

unverified proc fxChart(x,y) uses [fxBins,rect,line,label,tr,english] {
    [fxBins] var peak = fxBins[256];
    [peak] if (!peak) { [] return 0; }
    [label,x,y,tr] label(x,y,12,11977931,tr("亮度分布","Luminance"));
    [rect,x,y] rect(x+137,y+7,11,3,15791610);
    [label,x,y,tr] label(x+154,y,12,13092825,tr("前","Before"));
    [rect,x,y] rect(x+212,y+7,11,3,7715308);
    [label,x,y,tr,english] label(x+(english() ? 229 : 231),y,12,10476023,tr("後","After"));
    [rect,x,y] rect(x,y+22,268,56,1514786);
    [] var last = 0;
    [] var i = 0;
    [i] while (i<128) {
        [fxBins,i,peak] var old = (fxBins[i]*46+peak/2)/peak;
        [fxBins,i,peak] var current = (fxBins[128+i]*46+peak/2)/peak;
        [x,i] var col = x+6+2*i;
        [current] if (current) { [rect,col,y,current] rect(col,y+73-current,2,current,5748943); }
        [i,last,old] if (i && (last || old)) { [line,col,y,last,old] line(col-2,y+73-last,col,y+73-old,1,15462385); }
        [old] last = old;
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc fxControls(x,y) uses [fxChart,fxState,fxBox,fxName,label,uiRound,line,fxDuo,fxRows,fxRowTop,fxSlider,tr] {
    [] var i = 0;
    [i] while (i<8) {
        [x,i] var left = x+i%2*138;
        [y,i] var top = y+64+i/2*36;
        [fxState,i] var selected = fxState[1]==i+1;
        [uiRound,left,top,selected] uiRound(left,top,130,30,selected ? 7715308 : 3422010);
        [label,left,top,selected,fxName,i] label(left+12,top+6,13,selected ? 1251618 : 14541029,fxName(i+1));
        [i] i = i+1;
    }
    [fxState] if (fxState[1]==8) { [fxDuo,x,y] fxDuo(x,y+222); }
    [fxRows] var rows = fxRows();
    [rows,fxState] if (!rows && fxState[1]!=8) {
        [label,x,y,tr] label(x,y+236,13,12041670,tr("調整下方的不透明度來控制強度。","Use opacity below to control the strength."));
        [label,x,y,tr] label(x,y+266,13,12041670,tr("可在圖層面板加入遮罩。","Add a mask in the Layers panel."));
    }
    [] i = 1;
    [i,rows] while (i<=rows) {
        [fxSlider,x,y,fxRowTop,i] fxSlider(x,y+fxRowTop(i),i);
        [i] i = i+1;
    }
    [fxBox,rows,fxState] if (fxBox[3]>=(rows==3 || fxState[1]==8 ? 602 : 540)) {
        [fxChart,x,y,fxBox] fxChart(x,y+fxBox[3]-230);
    }
    [line,x,y,fxBox] line(x,y+fxBox[3]-134,x+268,y+fxBox[3]-134,1,4277333);
    [fxSlider,x,y,fxRowTop] return fxSlider(x,y+fxRowTop(4),4);
}

unverified proc fxImage(which,x,y,w,h) uses [snapshot,fxState,abiVec,gfx,surface,vec,releaseImage] {
    [snapshot,fxState,which] var image = snapshot(fxState[which],fxState[11],fxState[12]);
    [image] if (!image) { [] return 0; }
    [abiVec,gfx,surface,image,vec,x,y,w,h] abiVec(gfx[13],surface[0],image,0,0,0,0,vec(x,surface[1]-y-h,w,h));
    [releaseImage,image] releaseImage(image);
    [] return 1;
}

unverified proc fxProof(left,top) uses [fxBox,fxState,fxSample,fxImage,beginOverlayClip,endOverlayClip,label,tr,rect,disk,line,surface,uiRound] {
    [left,fxBox] var x = left+fxBox[4];
    [top,fxBox] var y = top+fxBox[5];
    [fxBox] var w = fxBox[6];
    [fxBox] var h = fxBox[7];
    [fxState] var step = fxState[7]>0 && fxState[7]<=4 ? 3 : 1;
    [fxSample,w,h,step] if (!fxSample((w+step-1)/step,(h+step-1)/step)) { [] return 0; }
    [fxState,w] var split = (fxState[6]*w+500)/1000;
    [fxImage,x,y,w,h] fxImage(14,x,y,w,h);
    [split] if (split) {
        [beginOverlayClip,x,surface,y,h,split] beginOverlayClip(x,surface[1]-y-h,split,h);
        [fxImage,x,y,w,h] fxImage(13,x,y,w,h);
        [endOverlayClip] endOverlayClip();
    }
    [split,h] if (split>90 && h>64) {
        [uiRound,x,y] uiRound(x+12,y+12,64,25,1514274);
        [label,x,y,tr] label(x+23,y+16,12,15660030,tr("調整前","Before"));
    }
    [split,w,h] if (w-split>90 && h>64) {
        [uiRound,x,w,y] uiRound(x+w-76,y+12,64,25,1514274);
        [label,x,w,y,tr] label(x+w-62,y+16,12,9300977,tr("調整後","After"));
    }
    [x,split] var mid = x+split;
    [y,h] var cy = y+h/2;
    [h,w] if (h>24 && w>6) {
        [rect,mid,y,h] rect(mid-1,y,2,h,16317179);
        [disk,mid,cy] disk(mid,cy,13,16317179);
        [line,mid,cy] line(mid-7,cy,mid-3,cy-4,2,1844263);
        [line,mid,cy] line(mid-7,cy,mid-3,cy+4,2,1844263);
        [line,mid,cy] line(mid+7,cy,mid+3,cy-4,2,1844263);
        [line,mid,cy] line(mid+7,cy,mid+3,cy+4,2,1844263);
    }
    [] return 1;
}

unverified proc drawAdjust(w,h) uses [fxLayout,fxBox,fxState,cg,qvec,vec,uiRound,rect,label,tr,english,fxProof,fxControls] {
    [fxLayout,w,h] fxLayout(w,h);
    [fxBox] var x = fxBox[0];
    [fxBox] var y = fxBox[1];
    [fxBox] var width = fxBox[2];
    [fxBox] var height = fxBox[3];
    [x,width] var right = x+width;
    [y,height] var base = y+height;
    [cg,qvec] cg(5,qvec(5,8,16,144));
    [cg,vec,w,h] cg(6,vec(0,0,w,h));
    [uiRound,x,y,width,height] uiRound(x-1,y-1,width+2,height+2,5002851);
    [uiRound,x,y,width,height] uiRound(x,y,width,height,2171948);
    [uiRound,x,y] uiRound(x+21,y+15,29,25,7715308);
    [label,x,y] label(x+28,y+17,14,1319199,"ƒx");
    [label,x,y,tr,fxState] label(x+61,y+15,17,15791610,fxState[0]==1 ? tr("新增濾鏡圖層","New Filter Layer") : tr("編輯濾鏡圖層","Edit Filter Layer"));
    [label,right,y,tr,english] label(right-(english() ? 247 : 175),y+19,12,11253440,tr("拖曳分隔線比較調整前後","Drag the divider to compare the results"));
    [rect,x,y,width] rect(x+1,y+53,width-2,1,3555143);
    [rect,x,y,width,height] rect(x+20,y+63,width-330,height-142,1053463);
    [fxProof,x,y] fxProof(x,y);
    [fxControls,x,y,fxBox] fxControls(x+fxBox[8],y);
    [rect,x,base,width] rect(x+1,base-63,width-2,1,3752523);
    [fxState] if (fxState[19]) {
        [label,x,base,tr] label(x+22,base-40,13,16749098,tr("無法套用，請取消後再試。","Unable to apply. Cancel and try again."));
    } else {
        [label,x,base,tr,fxState] label(x+22,base-40,13,11647941,
            fxState[20] ? tr("濾鏡目前隱藏或不透明度為零","The filter is hidden or its opacity is zero") :
            fxState[10] ? tr("選區將成為可繪製的遮罩","The selection becomes a paintable mask") :
            tr("效果會套用到同一群組內的下方圖層","Affects the layers below in the same group"));
    }
    [label,right,base,tr] label(right-299,base-40,13,12238802,tr("重設","Reset"));
    [uiRound,right,base] uiRound(right-228,base-48,94,33,3750462);
    [label,right,base,tr,english] label(right-(english() ? 204 : 196),base-41,14,15592945,tr("取消","Cancel"));
    [uiRound,right,base] uiRound(right-121,base-48,98,33,7715308);
    [label,right,base,tr,english] return label(right-(english() ? 90 : 86),base-41,14,1251618,tr("套用","Apply"));
}

unverified proc fxSetValue(row,value) uses [fxState,fxMin,fxMax,uiClamp] {
    [fxState,row] fxState[18] = row;
    [uiClamp,value,fxMin,row,fxMax] value = uiClamp(value,fxMin(row),fxMax(row));
    [fxState,row,value] if (fxState[1+row]!=value) {
        [fxState,row,value] fxState[1+row] = value;
        [fxState] fxState[15] = 1;
    }
    [] return 2;
}
unverified proc fxMove(x) uses [fxState,fxBox,uiClamp,fxSetValue,fxMax,fxMin] {
    [fxState] var row = fxState[7];
    [row] if (!row) { [] return 0; }
    [row] if (row==5) {
        [fxState,uiClamp,x,fxBox] fxState[6] = uiClamp(((x-fxBox[4])*1000+fxBox[6]/2)/fxBox[6],0,1000);
        [] return 2;
    }
    [uiClamp,x,fxBox] var pos = uiClamp(x-fxBox[8]-6,0,256);
    [fxMin,row] var lo = fxMin(row);
    [fxSetValue,row,lo,pos,fxMax] return fxSetValue(row,lo+(pos*(fxMax(row)-lo)+128)/256);
}

unverified proc fxPointer(kind,x,y,w,h) uses [askColor,tr,fxLayout,fxBox,fxState,fxMove,fxApply,fxCancel,fxChoose,fxRows,fxRowTop,fxPreset] {
    [kind] if (kind!=1 && kind!=2 && kind!=6) { [] return 0; }
    [fxLayout,w,h] fxLayout(w,h);
    [x,fxBox] x = x-fxBox[0];
    [y,fxBox] y = y-fxBox[1];
    [kind] if (kind!=1) {
        [fxMove,x] var result = fxMove(x);
        [kind] if (kind==2) { [fxState] fxState[7] = 0; }
        [result] return result;
    }
    [fxState] fxState[7] = 0;
    [y,fxBox] if (y>=fxBox[3]-48 && y<fxBox[3]-15) {
        [fxBox,x] var edge = fxBox[2]-x;
        [edge] if (edge>23 && edge<=121) { [fxApply] return fxApply() ? 1 : 2; }
        [edge] if (edge>134 && edge<=228) { [fxCancel] return fxCancel(); }
        [edge] if (edge>242 && edge<=311) {
            [fxState] fxState[5] = 100;
            [fxChoose,fxState] return fxChoose(fxState[1]);
        }
        [] return 0;
    }
    [x,y,fxBox] if (x>=fxBox[4]-12 && x<fxBox[4]+fxBox[6]+12 && y>=fxBox[5] && y<fxBox[5]+fxBox[7]) {
        [fxState] fxState[7] = 5;
        [fxMove,x] return fxMove(x);
    }
    [x,fxBox] var dx = x-fxBox[8];
    [dx] if (dx<0 || dx>=268) { [] return 0; }
    [y,dx] if (y>=64 && y<208 && (y-64)%36<30 && dx%138<130) {
        [y,dx] var chosen = 1+2*((y-64)/36)+dx/138;
        [fxState,chosen,fxChoose] return chosen==fxState[1] ? 0 : fxChoose(chosen);
    }
    [fxState] if (fxState[1]==8) {
        [y,dx] if (y>=265 && y<289 && (dx<80 || dx>=188)) {
            [dx] var which = dx<80 ? 2 : 3;
            [askColor,tr,which,fxState] var color = askColor(which==2 ? tr("暗部色彩","Shadow Color") :
                tr("亮部色彩","Highlight Color"),fxState[which]);
            [color] if (color>=0) { [fxState,which,color] fxState[which] = color; [fxState] fxState[15] = 1; }
            [] return 2;
        }
        [y,dx] if (y>=265 && y<289 && dx>=108 && dx<160) {
            [fxState] var tmp = fxState[2];
            [fxState] fxState[2] = fxState[3];
            [fxState,tmp] fxState[3] = tmp;
            [fxState] fxState[15] = 1;
            [] return 2;
        }
        [y,dx] if (y>=299 && y<326 && dx%55<48) {
            [fxState,fxPreset,dx] fxState[2] = fxPreset(dx/55,0);
            [fxState,fxPreset,dx] fxState[3] = fxPreset(dx/55,1);
            [fxState] fxState[15] = 1;
            [] return 2;
        }
    }
    [] var row = 1;
    [row] while (row<=4) {
        [fxRowTop,row] var top = fxRowTop(row);
        [row,fxRows,y,top] if ((row==4 || row<=fxRows()) && y>=top+18 && y<top+45) {
            [fxState,row] fxState[7] = row;
            [fxMove,x] return fxMove(x);
        }
        [row] row = row+1;
    }
    [] return 0;
}

unverified proc fxKey(key,mods,again) uses [fxState,fxCancel,fxApply,fxSetValue,fxRows] {
    [key,mods] if (key==53 || (mods/131072%16==8 && key==6)) { [fxCancel] return fxCancel(); }
    [key] if (key==36 || key==76) { [again,fxApply] return again ? 0 : fxApply() ? 1 : 2; }
    [fxState] var row = fxState[18];
    [key] if (key==48) {
        [fxState,row,fxRows] fxState[18] = row==4 && fxRows() ? 1 : row<fxRows() ? row+1 : 4;
        [] return 2;
    }
    [key] if (key>=123 && key<=126) {
        [mods,key] var delta = (mods/131072%2 ? 10 : 1)*(key==123 || key==125 ? -1 : 1);
        [fxSetValue,row,fxState,delta] return fxSetValue(row,fxState[row+1]+delta);
    }
    [] return 0;
}

unverified proc fxOpen(edit) uses [fxBegin,msg1,host,statusTitle] {
    [fxBegin,edit] if (!fxBegin(edit)) {
        [msg1,host,statusTitle,edit] msg1(host[1],"setTitle:",edit ?
            statusTitle("KritaCL   ·   請選擇濾鏡圖層","KritaCL   ·   Select a filter layer") :
            statusTitle("KritaCL   ·   請預留一個圖層位置","KritaCL   ·   Leave a free layer slot"));
    }
    [] return 1;
}

unverified proc fxResolve() uses [fxState,msg,classOf,msg1,ns,tr,fxApply,fxCancel] {
    [fxState] if (!fxState[0]) { [] return 1; }
    [fxState] fxState[7] = 0;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("套用濾鏡圖層的預覽？","Apply the filter preview?")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] var keep = msg1(alert,"addButtonWithTitle:",ns(tr("繼續調整","Keep Editing")));
    [msg1,keep,msg,ns] msg1(keep,"setKeyEquivalent:",msg(ns("%1B"),"stringByRemovingPercentEncoding"));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("捨棄預覽","Discard Preview")));
    [msg,alert] var answer = msg(alert,"runModal");
    [answer,fxApply,fxCancel] return answer==1000 ? fxApply() : answer==1002 ? fxCancel() : 0;
}
