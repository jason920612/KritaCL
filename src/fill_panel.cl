// Private drafts. 0 selected kind, 1..3 owned records, 4..6 selected
// stops, 7 actual pixels, 8/9 foreground/background, 10/11 source
// size, 12..15 remembered custom rectangle, 16 accepted record,
// 17/18 real document dimensions, 19 starting revision.
buffer fillUI[20];
buffer fillRampSave[42];

unverified proc fillPanelEnd(accept) uses [fillUI,memFree] {
    [accept,fillUI] var result = accept ? fillUI[16] : 0;
    [accept,fillUI] if (!accept && fillUI[16]) { [memFree,fillUI] memFree(fillUI[16]); }
    [] var i = 0;
    [i] while (i<20) {
        [i,fillUI] if (i>0 && i<=3 && fillUI[i]) { [memFree,fillUI,i] memFree(fillUI[i]); }
        [fillUI,i] fillUI[i] = 0;
        [i] i = i+1;
    }
    [result] return result;
}
unverified proc fillPanelStart(record,kind,fg,bg,w,h) uses [fillUI,fillValid,validExtent,docWidth,docHeight,load32,fillNew,fillPanelEnd,fillAxis,copyMem,revision] {
    [fillUI,record,fillValid,validExtent,w,h] if (fillUI[0] || (record && !fillValid(record,208)) || !validExtent(w,h)) { [] return 0; }
    [record] if (record) { [load32,record] kind = load32(record,4); }
    [kind,fg,bg] if (kind<1 || kind>3 || fg<0 || fg>16777215 || bg<0 || bg>16777215) { [] return 0; }
    [fillUI,kind] fillUI[0] = kind;
    [fillUI,fg] fillUI[8] = fg;
    [fillUI,bg] fillUI[9] = bg;
    [fillUI,w] fillUI[10] = w;
    [fillUI,h] fillUI[11] = h;
    [fillUI,w] fillUI[14] = w;
    [fillUI,h] fillUI[15] = h;
    [fillUI,docWidth] fillUI[17] = docWidth();
    [fillUI,docHeight] fillUI[18] = docHeight();
    [fillUI,revision] fillUI[19] = revision[0];
    [] var i = 1;
    [i] while (i<=3) {
        [fillNew,i,fg,bg] var draft = fillNew(i,fg,bg);
        [draft] if (!draft) { [fillPanelEnd] return fillPanelEnd(0); }
        [fillUI,i,draft] fillUI[i] = draft;
        [i] if (i==2) { [fillAxis,draft,w] fillAxis(draft,0,0,w>1 ? w-1 : 1,0); }
        [record] if (record) {
            [i,kind] if (i==kind) { [copyMem,draft,record] copyMem(draft,record,208); }
            else { [copyMem,draft,record] copyMem(draft+8,record+8,16); }
        }
        [i] i = i+1;
    }
    [] return 1;
}
// No event dispatch and no document operations while the existing
// preset generator borrows the tool arrays. Restore even unused stops.
// 9 takes a snapshot of the current tool, including its geometry.
unverified proc fillPreset(s,pick) uses [fillGradient,fillRampSave,ramp,rampAt,rampRGB,rampAlpha,load32,rampPreset,fillUI] {
    [pick] if (pick==9) { [fillGradient,s] return fillGradient(s); }
    [pick] if (pick<1 || pick>8) { [] return 0; }
    [] var i = 0;
    [i] while (i<12) {
        [i] if (i<6) { [fillRampSave,i,ramp] fillRampSave[i] = ramp[i]; }
        [fillRampSave,i,rampAt] fillRampSave[6+i] = rampAt[i];
        [fillRampSave,i,rampRGB] fillRampSave[18+i] = rampRGB[i];
        [fillRampSave,i,rampAlpha] fillRampSave[30+i] = rampAlpha[i];
        [i] i = i+1;
    }
    [ramp,load32,s] ramp[2] = load32(s,40);
    [ramp,load32,s] ramp[3] = load32(s,44);
    [ramp,load32,s] ramp[4] = load32(s,48);
    [rampPreset,pick,fillUI,fillGradient,s] var ok = rampPreset(pick-1,fillUI[8],fillUI[9]) && fillGradient(s);
    [] i = 0;
    [i] while (i<12) {
        [i] if (i<6) { [ramp,i,fillRampSave] ramp[i] = fillRampSave[i]; }
        [rampAt,i,fillRampSave] rampAt[i] = fillRampSave[6+i];
        [rampRGB,i,fillRampSave] rampRGB[i] = fillRampSave[18+i];
        [rampAlpha,i,fillRampSave] rampAlpha[i] = fillRampSave[30+i];
        [i] i = i+1;
    }
    [ok] return ok;
}
// Insert beside the selection. If the adjacent gap is full, use the
// largest remaining gap. Endpoints are fixed at 0 and 1000.
unverified proc fillStopEdit(s,i,add) uses [load32,copyMem,store32,rampBetween,fillColor] {
    [load32,s] var n = load32(s,52);
    [load32,s,i,n] if (load32(s,4)!=2 || i<0 || i>=n) { [] return -1; }
    [add] if (!add) {
        [i,n] if (i==0 || i==n-1) { [] return -1; }
        [i] var row = i;
        [row,n] while (row<n-1) {
            [copyMem,s,row] copyMem(s+64+12*row,s+76+12*row,12);
            [row] row = row+1;
        }
        [n] var end = 64+12*(n-1);
        [store32,s,end] store32(s,end,0);
        [store32,s,end] store32(s,end+4,0);
        [store32,s,end] store32(s,end+8,0);
        [store32,s,n] store32(s,52,n-1);
        [i] return i-1;
    }
    [n] if (n>=12) { [] return -1; }
    [i,n] if (i==n-1) { [i] i = i-1; }
    [load32,s,i] var gap = load32(s,76+12*i)-load32(s,64+12*i);
    [gap] if (gap<2) {
        [] var k = 0;
        [k,n] while (k<n-1) {
            [load32,s,k] var span = load32(s,76+12*k)-load32(s,64+12*k);
            [span,gap] if (span>gap) { [span] gap = span; [k] i = k; }
            [k] k = k+1;
        }
    }
    [gap] if (gap<2) { [] return -1; }
    [i] var at = 64+12*i;
    [gap] var delta = gap/2;
    [load32,s,at] var a = load32(s,at+8);
    [load32,s,at] var b = load32(s,at+20);
    [rampBetween,load32,s,at,a,b,gap,delta] var rgb = rampBetween(load32(s,at+4),a,load32(s,at+16),b,gap,delta)%16777216;
    [n] var j = n;
    [j,i] while (j>i+1) {
        [copyMem,s,j] copyMem(s+64+12*j,s+52+12*j,12);
        [j] j = j-1;
    }
    [store32,s,n] store32(s,52,n+1);
    [store32,s,at,load32,delta] store32(s,at+12,load32(s,at)+delta);
    [fillColor,s,i,rgb,a,gap,delta,b] fillColor(s,i+1,rgb,(a*(gap-delta)+b*delta+gap/2)/gap);
    [i] return i+1;
}
// Snapshot consumes the temporary BGRA buffer. NSImage owns the CGImage.
unverified proc fillBitmap(data,dw,dh) uses [snapshot,memFree,msgV,msg,classOf,vec,releaseImage] {
    [snapshot,data,dw,dh] var ref = snapshot(data,dw,dh);
    [memFree,data] memFree(data);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec,dw,dh] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(dw,dh,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}

// Show the two motif colors or all gradient stops in editing order,
// regardless of how the fill is placed or clipped on the page.
unverified proc fillBar(plan,index) uses [memAlloc,load32,store32,fxPaper,fillBitmap] {
    [memAlloc] var data = memAlloc(201*18*4);
    [data] if (!data) { [] return 0; }
    [load32,plan] var kind = load32(plan,4);
    [] var x = 0;
    [x] while (x<201) {
        [kind,load32,plan,x] var color = kind==2 ? load32(plan,272+4*x*640) : load32(plan,kind==3 && x>=100 ? 212 : 208);
        [] var y = 0;
        [y] while (y<18) {
            [store32,data,y,x,fxPaper,color] store32(data,4*(201*y+x),fxPaper(color,x,y));
            [y] y = y+1;
        }
        [x] x = x+1;
    }
    [kind] if (kind==2) {
        [] var i = 0;
        [i,load32,plan] while (i<load32(plan,52)) {
            [load32,plan,i] var pos = (load32(plan,64+12*i)+2)/5;
            [i,index] var notch = i==index ? 9 : 5;
            [] var row = 0;
            [row,notch] while (row<notch) {
                [i,index,row] var d = i==index ? row/2 : row/3;
                [d] var j = 0-d;
                [j,d] while (j<=d) {
                    [pos,j] if (pos+j>=0 && pos+j<201) {
                        [store32,data,notch,row,pos,j,d] store32(data,4*(201*(18-notch+row)+pos+j),j==d || j==0-d ? 4278190080 : 4294967295);
                    }
                    [j] j = j+1;
                }
                [row] row = row+1;
            }
            [i] i = i+1;
        }
    }
    [fillBitmap,data] return fillBitmap(data,201,18);
}
// Stagger samples within the source footprint for reduced previews.
// Average premultiplied channels before adding the transparency grid.
unverified proc fillMini(plan,x,y,dw,dh,n) uses [fillUI,fillPixel] {
    [n] var count = n*n;
    [count] var denom = 2*count;
    [count] var alpha = count/2;
    [alpha] var r = alpha;
    [alpha] var g = alpha;
    [alpha] var b = alpha;
    [] var i = 0;
    [i,count] while (i<count) {
        [x,denom,n,i,fillUI,dw] var px = (x*denom+2*(n*(i%n)+i/n)+1)*fillUI[10]/(denom*dw);
        [y,denom,n,i,fillUI,dh] var py = (y*denom+2*(n*(i/n)+n-1-i%n)+1)*fillUI[11]/(denom*dh);
        [fillPixel,plan,px,py] var p = fillPixel(plan,px,py);
        [alpha,p] alpha = alpha+p/16777216;
        [r,p] r = r+p/65536%256;
        [g,p] g = g+p/256%256;
        [b,p] b = b+p%256;
        [i] i = i+1;
    }
    [alpha,count,r,g,b] return alpha/count*16777216+r/count*65536+g/count*256+b/count;
}
unverified proc fillPreview(root,s,actual) uses [fillUI,fillPrepare,load32,memAlloc,memFree,fillPixel,store32,fxPaper,fillMini,fillBar,msg1,fillWidget,fillBitmap] {
    [fillUI] var w = fillUI[10];
    [fillUI] var h = fillUI[11];
    [fillPrepare,s] var plan = fillPrepare(s);
    [plan] if (!plan) { [] return 0; }
    [] var dw = 400;
    [] var dh = 276;
    [] var left = 0;
    [] var top = 0;
    [actual] if (actual) {
        [dw,w] if (dw>w) { [w] dw = w; }
        [dh,h] if (dh>h) { [h] dh = h; }
        [load32,s] var bounded = load32(s,16)!=0;
        [bounded,load32,s,w,dw] left = (bounded ? load32(s,8)-16384+load32(s,16)/2 : w/2)-dw/2;
        [bounded,load32,s,h,dh] top = (bounded ? load32(s,12)-16384+load32(s,20)/2 : h/2)-dh/2;
        [left,w,dw] left = left<0 ? 0 : left>w-dw ? w-dw : left;
        [top,h,dh] top = top<0 ? 0 : top>h-dh ? h-dh : top;
    } else {
        [w,dh,h,dw] if (w*dh>h*dw) { [h,dw,w] dh = (h*dw+w/2)/w; }
        else { [w,dh,h] dw = (w*dh+h/2)/h; }
        [dw] if (!dw) { [] dw = 1; }
        [dh] if (!dh) { [] dh = 1; }
    }
    [actual,w,dw,h,dh,load32,s] var mini = !actual && (w>dw || h>dh) && (load32(s,4)>1 || load32(s,16));
    [load32,s,w,dw,h,dh] var rate = load32(s,4)==3 && (w>=3*dw || h>=3*dh) ? 3 : 2;
    [memAlloc,dw,dh] var data = memAlloc(dw*dh*4);
    [data] if (!data) { [memFree,plan] memFree(plan); [] return 0; }
    [] var y = 0;
    [y,dh] while (y<dh) {
        [actual,top,y,h,dh] var sy = actual ? top+y : (2*y+1)*h/(2*dh);
        [] var x = 0;
        [x,dw] while (x<dw) {
            [actual,left,x,w,dw] var sx = actual ? left+x : (2*x+1)*w/(2*dw);
            [fillPixel,plan,sx,sy,mini,fillMini,x,y,dw,dh,rate] var color = mini ? fillMini(plan,x,y,dw,dh,rate) : fillPixel(plan,sx,sy);
            [store32,data,dw,y,x,fxPaper,color] store32(data,4*(dw*y+x),fxPaper(color,x,y));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [fillBar,plan,fillUI] var bar = fillBar(plan,fillUI[fillUI[0]+3]);
    [memFree,plan] memFree(plan);
    [msg1,fillWidget,root,bar] msg1(fillWidget(root,47),"setImage:",bar);
    [fillBitmap,data,dw,dh] return fillBitmap(data,dw,dh);
}

// Control tags follow dynControl. Positive tags 1..14 and negative tags
// invoke the modal responder. All controls live in the outer event pool.
unverified proc fillWidget(root,tag) uses [msg1] {
    [msg1,root,tag] return msg1(root,"viewWithTag:",tag);
}
// Avoid AppKit's grouping separators in editable numeric fields.
// Keep the same decimal syntax that matteParseNumber accepts.
unverified proc fillNumber(field,value) uses [capture,num,msg1,ns,finish] {
    [capture] capture(); [num,value] num(value);
    [msg1,field,ns,finish] msg1(field,"setStringValue:",ns(finish()));
    [field] return field;
}
unverified proc fillField(root,tag,x,y,w,title) uses [msg1,classOf,ns,msgV,vec,dynControl] {
    [msg1,classOf,ns] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(""));
    [msgV,field,vec,x,y,w] msgV(field,"setFrame:",0,0,0,0,vec(x,y,w,25));
    [msg1,field,tag] msg1(field,"setAlignment:",tag== -20 ? 1 : 2);
    [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),"monospacedDigitSystemFontOfSize:weight:",0,0,0,0,vec(13,0,0,0)));
    [dynControl,root,field,tag,ns,title] return dynControl(root,field,tag,ns(title));
}
unverified proc fillPopup(root,tag,x,y,w,title) uses [msg,msgV,classOf,vec,dynControl,ns] {
    [msg,msgV,classOf,vec,x,y,w] var popup = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),"initWithFrame:pullsDown:",0,0,0,0,vec(x,y,w,30)),"autorelease");
    [dynControl,root,popup,tag,ns,title] return dynControl(root,popup,tag,ns(title));
}
unverified proc fillSegment(root,tag,x,y,w) uses [msg,msgV,classOf,vec,msg1,tr,msg2,ns,dynControl] {
    [msg,msgV,classOf,vec,x,y,w] var seg = msg(msgV(msg(classOf("NSSegmentedControl"),"alloc"),"initWithFrame:",0,0,0,0,vec(x,y,w,30)),"autorelease");
    [tag] var n = tag==1 ? 3 : 2;
    [msg1,seg,n] msg1(seg,"setSegmentCount:",n);
    [] var i = 0;
    [i,n] while (i<n) {
        [tag,i,tr] var title = tag==1 ? (i==0 ? tr("純色","Solid") : i==1 ? tr("漸層","Gradient") : tr("圖樣","Pattern")) :
            i ? tr("實際像素","Actual pixels") : tr("符合視窗","Fit");
        [msg2,seg,ns,title,i] msg2(seg,"setLabel:forSegment:",ns(title),i);
        [msgV,seg,i,vec,w,n] msgV(seg,"setWidth:forSegment:",i,0,0,0,vec((w-12)/n,0,0,0));
        [i] i = i+1;
    }
    [dynControl,root,seg,tag,ns,tr] return dynControl(root,seg,tag,ns(tag==1 ? tr("填充類型","Fill type") : tr("預覽比例","Preview scale")));
}
unverified proc fillPickName(i) uses [tr,rampTitle] {
    [i] if (i<3) { [i,tr] return i==0 ? tr("選用漸層…","Load gradient…") :
        i==1 ? tr("前景到背景","Foreground to background") : tr("前景到透明","Foreground to transparent"); }
    [i,rampTitle,tr] return i<9 ? rampTitle(i-1) : tr("載入目前漸層工具設定","From current gradient tool");
}
unverified proc fillPatternName(i) uses [tr] {
    [i,tr] return i==0 ? tr("棋盤","Checks") : i==1 ? tr("條紋","Stripes") : i==2 ? tr("圓點","Dots") :
        i==3 ? tr("格線","Grid") : tr("菱形","Diamonds");
}
unverified proc fillGeoLabel(i,isRamp) uses [tr] {
    [i] if (i==0) { [isRamp,tr] return isRamp ? tr("起點 X","Start X") : tr("原點 X","Origin X"); }
    [i] if (i==1) { [isRamp,tr] return isRamp ? tr("起點 Y","Start Y") : tr("原點 Y","Origin Y"); }
    [i] if (i==2) { [isRamp,tr] return isRamp ? tr("終點 X","End X") : tr("週期寬","Repeat W"); }
    [i] if (i==3) { [isRamp,tr] return isRamp ? tr("終點 Y","End Y") : tr("週期高","Repeat H"); }
    [i,tr] return i==4 ? tr("順時針 °","Angle °") : tr("寬度 %","Width %");
}
unverified proc fillChipRGB(i) uses [fillUI] {
    [i,fillUI] return i<2 ? fillUI[8+i] : i==2 ? 16757597 : i==3 ? 16414704 : i==4 ? 12010699 :
        i==5 ? 7162070 : i==6 ? 2113962 : i==7 ? 9284704 : i==8 ? 1383214 : 16777215;
}
unverified proc fillChip(root,i) uses [fillChipRGB,msg3,classOf,ns,msgV,vec,msg1,msg,rgba,colorHex,tr,dynControl] {
    [fillChipRGB,i] var rgb = fillChipRGB(i);
    [msg3,classOf,ns] var chip = msg3(classOf("NSButton"),"buttonWithTitle:target:action:",ns(""),0,0);
    [msgV,chip,vec,i] msgV(chip,"setFrame:",0,0,0,0,vec(448+i*38,410,31,26));
    [msg1,chip] msg1(chip,"setBordered:",0);
    [msg1,chip] msg1(chip,"setWantsLayer:",1);
    [msg,chip] var layer = msg(chip,"layer");
    [msgV,layer,vec] msgV(layer,"setCornerRadius:",0,0,0,0,vec(6,0,0,0));
    [msgV,classOf,rgba,rgb] var color = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb));
    [msg1,layer,msg,color] msg1(layer,"setBackgroundColor:",msg(color,"CGColor"));
    [ns,colorHex,rgb] var title = ns(colorHex(rgb));
    [msg1,chip,i,ns,tr,title] msg1(chip,"setToolTip:",i==0 ? ns(tr("前景色","Foreground")) : i==1 ? ns(tr("背景色","Background")) : title);
    [dynControl,root,chip,i,title] return dynControl(root,chip,-60-i,title);
}
unverified proc fillLayout(root) uses [fillSegment,msg,msgV,classOf,vec,msg1,dynControl,ns,tr,capture,num,fillUI,put,dynCaption,finish,tintTitle,tintToggle,fillField,fillPopup,matteButton,fillChip,fillPickName,fillGeoLabel,dynButton] {
    [fillSegment,root] if (!fillSegment(root,1,16,525,409) || !fillSegment(root,2,190,191,234)) { [] return 0; }
    [msg,msgV,classOf,vec] var image = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(20,230,400,276)),"autorelease");
    [msg1,image] msg1(image,"setImageScaling:",2);
    [msg1,image] msg1(image,"setWantsLayer:",1);
    [msg,image] var layer = msg(image,"layer");
    [msgV,layer,vec] msgV(layer,"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
    [msg1,layer] msg1(layer,"setMasksToBounds:",1);
    [msg1,layer,msg,classOf] msg1(layer,"setBackgroundColor:",msg(msg(classOf("NSColor"),"textBackgroundColor"),"CGColor"));
    [dynControl,root,image,ns,tr] if (!dynControl(root,image,30,ns(tr("填充預覽","Fill preview")))) { [] return 0; }
    [capture] capture(); [num,fillUI] num(fillUI[10]); [put] put(" × "); [num,fillUI] num(fillUI[11]); [put] put(" px");
    [dynCaption,root,finish] dynCaption(root,31,20,195,162,0,finish());
    [tintTitle,root,tr] tintTitle(root,20,160,tr("填充範圍","Fill area"));
    [tintToggle,root,tr] tintToggle(root,3,242,160,178,tr("填滿整張畫布","Entire canvas"));
    [] var i = 0;
    [i] while (i<4) {
        [i,tr] var title = i==0 ? "X" : i==1 ? "Y" : i==2 ? tr("寬度 px","Width px") : tr("高度 px","Height px");
        [i] var x = 20+211*(i%2);
        [i] var y = 121-36*(i/2);
        [dynCaption,root,i,x,y,title] dynCaption(root,32+i,x,y+2,90,0,title);
        [fillField,root,i,x,y,title] fillField(root,-30-i,x+94,y,94,title);
        [i] i = i+1;
    }
    [tintTitle,root,tr] tintTitle(root,447,529,tr("顏色與透明度","Color & opacity"));
    [msg,msgV,classOf,vec] var bar = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(623,530,201,18)),"autorelease");
    [msg1,bar] msg1(bar,"setImageScaling:",2);
    [msg1,bar] msg1(bar,"setWantsLayer:",1);
    [msgV,msg,bar,vec] msgV(msg(bar,"layer"),"setCornerRadius:",0,0,0,0,vec(5,0,0,0));
    [msg1,msg,bar] msg1(msg(bar,"layer"),"setMasksToBounds:",1);
    [dynControl,root,bar,ns,tr] if (!dynControl(root,bar,47,ns(tr("使用中的色彩","Fill colors")))) { [] return 0; }
    [fillPopup,root,tr] fillPopup(root,4,444,487,207,tr("目前顏色","Selected color"));
    [matteButton,root,tr] matteButton(root,-2,656,486,84,tr("新增","Add"));
    [matteButton,root,tr] matteButton(root,-3,740,486,90,tr("移除","Remove"));
    [matteButton,root,tr] matteButton(root,5,442,445,78,tr("選色","Pick"));
    [fillField,root,tr] fillField(root,-20,528,449,108,tr("十六進位色碼","Hex color"));
    [dynCaption,root,tr] dynCaption(root,36,647,451,101,0,tr("不透明度 %","Opacity %"));
    [fillField,root,tr] fillField(root,-21,757,449,67,tr("不透明度 %","Opacity %"));
    [] i = 0;
    [i] while (i<10) { [fillChip,root,i] if (!fillChip(root,i)) { [] return 0; } [i] i = i+1; }
    [dynCaption,root,tr] dynCaption(root,37,448,373,266,0,tr("色標位置（0–1000）","Stop position (0–1000)"));
    [fillField,root,tr] fillField(root,-22,728,371,96,tr("色標位置","Stop position"));
    [dynCaption,root,tr] dynCaption(root,38,448,373,375,0,tr("前兩格為目前前景色和背景色。","The first two swatches use your foreground and background."));
    [dynCaption,root] var head = dynCaption(root,39,448,331,365,0,"");
    [msg1,head,msgV,classOf,vec] msg1(head,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(14,0,0,0)));
    [msg1,head,msg,classOf] msg1(head,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [fillPopup,root,tr] var presets = fillPopup(root,8,444,291,380,tr("載入漸層","Load gradient"));
    [] i = 0;
    [i] while (i<10) { [msg1,presets,ns,fillPickName,i] msg1(presets,"addItemWithTitle:",ns(fillPickName(i))); [i] i = i+1; }
    [fillPopup,root,tr] fillPopup(root,9,444,254,184,tr("形狀","Shape"));
    [fillPopup,root,tr] var spread = fillPopup(root,10,640,254,187,tr("重複方式","Spread"));
    [msg1,spread,ns,tr] msg1(spread,"addItemWithTitle:",ns(tr("延伸端色","Extend ends")));
    [msg1,spread,ns,tr] msg1(spread,"addItemWithTitle:",ns(tr("重複","Repeat")));
    [msg1,spread,ns,tr] msg1(spread,"addItemWithTitle:",ns(tr("鏡射","Reflect")));
    [tintToggle,root,tr] tintToggle(root,11,448,218,230,tr("反轉漸層","Reverse gradient"));
    [] i = 0;
    [i] while (i<6) {
        [i] var gx = 448+193*(i%2);
        [i] var gy = i>=4 ? 213 : 175-39*(i/2);
        [dynCaption,root,i,gx,gy] dynCaption(root,40+i,gx,gy+2,87,0,"");
        [fillField,root,i,gx,gy,fillGeoLabel] fillField(root,-40-i,gx+88,gy,94,fillGeoLabel(i,0));
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<4) {
        [i,tr] var channel = i==0 ? tr("紅","Red") : i==1 ? tr("綠","Green") : i==2 ? tr("藍","Blue") : tr("不透明度","Opacity");
        [i] var lineY = 281-48*i;
        [dynCaption,root,i,lineY,channel] dynCaption(root,70+i,448,lineY,76,0,channel);
        [msg,msgV,classOf,vec,lineY] var slider = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(526,lineY-3,236,26)),"autorelease");
        [msgV,slider,vec,i] msgV(slider,"setMaxValue:",0,0,0,0,vec(i==3 ? 100 : 255,0,0,0));
        [msg1,slider] msg1(slider,"setContinuous:",0);
        [dynControl,root,slider,i,ns,channel] dynControl(root,slider,-70-i,ns(channel));
        [dynCaption,root,i,lineY] dynCaption(root,80+i,773,lineY,50,2,"");
        [i] i = i+1;
    }
    [dynCaption,root] dynCaption(root,46,448,93,380,0,"");
    [dynCaption,root] dynCaption(root,29,20,47,803,0,"");
    [dynButton,root,tr] return dynButton(root,13,12,128,tr("重設此類型","Reset type")) &&
        dynButton(root,12,142,152,tr("更新預覽","Preview")) &&
        dynButton(root,6,586,115,tr("取消","Cancel")) &&
        dynButton(root,7,702,130,tr("套用","Apply"));
}

unverified proc fillColorName(s,i) uses [load32,capture,put,tr,num,colorHex,ns,finish] {
    [load32,s] var kind = load32(s,4);
    [colorHex,load32,s,i] var hex = colorHex(load32(s,68+12*i));
    [capture] capture();
    [kind] if (kind==2) { [put,tr] put(tr("色標 ","Stop ")); [num,i] num(i+1); [put] put("   ·   "); }
    [kind] if (kind==3) { [put,i,tr] put(i ? tr("底色  ","Background  ") : tr("圖案  ","Motif  ")); }
    [kind] if (kind==1) { [put,tr] put(tr("純色  ","Solid  ")); }
    [put,hex] put(hex);
    [ns,finish] return ns(finish());
}
unverified proc fillSelectors(root) uses [fillUI,msg1,fillWidget,load32] {
    [fillUI] var kind = fillUI[0];
    [fillUI,kind] var s = fillUI[kind];
    [msg1,fillWidget,root,kind] msg1(fillWidget(root,1),"setSelectedSegment:",kind-1);
    [msg1,fillWidget,root,fillUI] msg1(fillWidget(root,2),"setSelectedSegment:",fillUI[7]);
    [msg1,fillWidget,root,load32,s] msg1(fillWidget(root,3),"setState:",!load32(s,16));
    [msg1,fillWidget,root,fillUI,kind] msg1(fillWidget(root,4),"selectItemAtIndex:",fillUI[kind+3]);
    [msg1,fillWidget,root] msg1(fillWidget(root,8),"selectItemAtIndex:",0);
    [kind] if (kind>1) { [msg1,fillWidget,root,load32,s] msg1(fillWidget(root,9),"selectItemAtIndex:",load32(s,40)); }
    [kind] if (kind==2) {
        [msg1,fillWidget,root,load32,s] msg1(fillWidget(root,10),"selectItemAtIndex:",load32(s,44));
        [msg1,fillWidget,root,load32,s] msg1(fillWidget(root,11),"setState:",load32(s,48));
    }
    [] return 1;
}
unverified proc fillOutline(root,s) uses [load32,fillWidget,fillUI,msg1,matteNotice,tr,fillNumber] {
    [load32,s] var w = load32(s,16);
    [load32,s] var h = load32(s,20);
    [load32,s] var x = load32(s,8)-16384;
    [load32,s] var y = load32(s,12)-16384;
    [] var i = 0;
    [i] while (i<4) {
        [fillWidget,root,i] var field = fillWidget(root,-30-i);
        [w] if (w) { [fillUI,i,x,y,w,h] fillUI[12+i] = i==0 ? x : i==1 ? y : i==2 ? w : h; }
        [msg1,field,w] msg1(field,"setEnabled:",w>0);
        [field,fillUI,i,fillNumber] fillNumber(field,fillUI[12+i]);
        [i] i = i+1;
    }
    [w,x,fillUI,y,h] if (w && (x>=fillUI[10] || y>=fillUI[11] || x+w<=0 || y+h<=0)) {
        [matteNotice,root,tr] return matteNotice(root,tr("填充範圍完全在畫布外，請調整 X 或 Y 以顯示內容。","The fill lies outside the canvas. Change X or Y to make it visible."),1);
    }
    [matteNotice,root,tr] matteNotice(root,tr("方格表示透明區域。修改後按「更新預覽」，套用前不會變更圖層。","Checks show transparency. Preview changes before applying them to the layer."),0);
    [] return 1;
}
unverified proc fillControls(root,s) uses [load32,fillUI,fillWidget,msg,msg1,fillColorName,ns,colorHex,msgV,classOf,rgba,tr,rampModeName,fillPatternName,fillGeoLabel,fillSelectors,fillOutline,fillPreview,matteNotice,fillNumber] {
    [load32,s] var kind = load32(s,4);
    [kind] var isRamp = kind==2;
    [load32,s] var n = load32(s,52);
    [fillUI,kind] var index = fillUI[kind+3];
    [load32,s,index] var rgb = load32(s,68+12*index);
    [load32,s,index] var alpha = load32(s,72+12*index);
    [fillWidget,root] var field = fillWidget(root,4);
    [msg,field] msg(field,"removeAllItems");
    [] var i = 0;
    [i,n] while (i<n) { [msg1,field,fillColorName,s,i] msg1(field,"addItemWithTitle:",fillColorName(s,i)); [i] i = i+1; }
    [msg1,field,n] msg1(field,"setEnabled:",n>1);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,-2),"setHidden:",!isRamp);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,-3),"setHidden:",!isRamp);
    [msg1,fillWidget,root,n] msg1(fillWidget(root,-2),"setEnabled:",n<12);
    [msg1,fillWidget,root,index,n] msg1(fillWidget(root,-3),"setEnabled:",index>0 && index+1<n);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,37),"setHidden:",!isRamp);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,38),"setHidden:",isRamp);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,-22),"setHidden:",!isRamp);
    [msg1,fillWidget,root,index,n] msg1(fillWidget(root,-22),"setEnabled:",index>0 && index+1<n);
    [fillWidget,root,load32,s,index,fillNumber] fillNumber(fillWidget(root,-22),load32(s,64+12*index));
    [msg1,fillWidget,root,ns,colorHex,rgb] msg1(fillWidget(root,-20),"setStringValue:",ns(colorHex(rgb)));
    [fillWidget,root,alpha,fillNumber] fillNumber(fillWidget(root,-21),alpha);
    [fillWidget,root] var picker = fillWidget(root,5);
    [msg1,picker,msgV,classOf,rgba,rgb] msg1(picker,"setBezelColor:",msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb)));
    [msg1,picker,ns,colorHex,rgb] msg1(picker,"setAccessibilityValue:",ns(colorHex(rgb)));
    [msg1,fillWidget,root,ns,kind,tr,isRamp] msg1(fillWidget(root,39),"setStringValue:",ns(kind==1 ? tr("通道調整","Color channels") :
        isRamp ? tr("漸層與方向","Gradient & direction") : tr("重複圖樣","Repeating pattern")));
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,8),"setHidden:",!isRamp);
    [msg1,fillWidget,root,kind] msg1(fillWidget(root,9),"setHidden:",kind==1);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,10),"setHidden:",!isRamp);
    [msg1,fillWidget,root,isRamp] msg1(fillWidget(root,11),"setHidden:",!isRamp);
    [fillWidget,root] var shape = fillWidget(root,9);
    [msg,shape] msg(shape,"removeAllItems");
    [] i = 0;
    [i] while (i<6) {
        [isRamp,i] if (isRamp || i<5) { [msg1,shape,ns,isRamp,rampModeName,i,fillPatternName] msg1(shape,"addItemWithTitle:",ns(isRamp ? rampModeName(i) : fillPatternName(i))); }
        [kind,isRamp,i] var visible = kind==3 || (isRamp && i<4);
        [fillWidget,root,i] var input = fillWidget(root,-40-i);
        [fillWidget,root,i] var caption = fillWidget(root,40+i);
        [msg1,input,visible] msg1(input,"setHidden:",!visible);
        [msg1,caption,visible] msg1(caption,"setHidden:",!visible);
        [visible] if (visible) {
            [ns,fillGeoLabel,i,isRamp] var title = ns(fillGeoLabel(i,isRamp));
            [msg1,input,title] msg1(input,"setAccessibilityLabel:",title);
            [msg1,caption,title] msg1(caption,"setStringValue:",title);
            [load32,s,i] var val = load32(s,i<4 ? 24+4*i : 28+4*i);
            [input,i,isRamp,val,fillNumber] fillNumber(input,i<2 || isRamp ? val-16384 : val);
        }
        [i] i = i+1;
    }
    [] i = 0;
    [i] while (i<4) {
        [fillWidget,root,i] var slider = fillWidget(root,-70-i);
        [fillWidget,root,i] var readout = fillWidget(root,80+i);
        [msg1,fillWidget,root,i,kind] msg1(fillWidget(root,70+i),"setHidden:",kind!=1);
        [msg1,slider,kind] msg1(slider,"setHidden:",kind!=1);
        [msg1,readout,kind] msg1(readout,"setHidden:",kind!=1);
        [kind] if (kind==1) {
            [i,rgb,alpha] var value = i==0 ? rgb/65536 : i==1 ? rgb/256%256 : i==2 ? rgb%256 : alpha;
            [msg1,slider,value] msg1(slider,"setIntegerValue:",value);
            [msg1,readout,value] msg1(readout,"setIntegerValue:",value);
        }
        [i] i = i+1;
    }
    [msg1,fillWidget,root,ns,kind,tr,isRamp,load32,s] msg1(fillWidget(root,46),"setStringValue:",ns(kind==1 ?
        tr("可直接輸入色碼，例如 #FFAB55。","You can also enter a hex code, e.g. #FFAB55.") :
        isRamp && load32(s,40)>=4 ? tr("圓錐與螺旋會自動重複，可選擇鏡射。","Conical and spiral repeat unless reflected.") :
        isRamp ? tr("起點和終點使用畫布像素座標。","Start and end use canvas pixel coordinates.") :
        tr("週期以像素表示。旋轉以圖樣原點為中心。","Repeat size is in pixels. Rotate about the origin.")));
    [fillSelectors,root] fillSelectors(root);
    [fillOutline,root,s] fillOutline(root,s);
    [fillPreview,s,fillUI,root] var image = fillPreview(root,s,fillUI[7]);
    [msg1,fillWidget,root,image] msg1(fillWidget(root,30),"setImage:",image);
    [image] if (!image) { [matteNotice,root,tr] return matteNotice(root,tr("無法建立填充預覽，請檢查可用記憶體。","Could not preview the fill. Check available memory."),1); }
    [] return 1;
}
// Read all fields, including a pending field editor. No partial updates
// when a second field is invalid. Buttons edit an isolated trial record.
unverified proc fillCollect(root,s,code) uses [load32,fillUI,fillWidget,msg,parseColor,matteParseNumber,matteNotice,tr,fillColor,fillBox,store32,fillAxis,fillValid,fillPattern,fillChipRGB] {
    [load32,s] var kind = load32(s,4);
    [fillUI,kind] var i = fillUI[kind+3];
    [fillWidget,root] var hex = fillWidget(root,-20);
    [msg,hex] var editing = msg(hex,"currentEditor");
    [parseColor,editing,msg,hex] var rgb = parseColor(editing ? msg(editing,"string") : msg(hex,"stringValue"));
    [matteParseNumber,fillWidget,root] var alpha = matteParseNumber(fillWidget(root,-21));
    [rgb,alpha] if (rgb<0 || alpha<0 || alpha>100) {
        [matteNotice,root,tr] return matteNotice(root,tr("請輸入 6 位十六進位色碼和 0 至 100 之間的不透明度。","Use six hex digits and an opacity from 0 to 100."),1);
    }
    [code] if (code<= -60 && code>= -69) { [code,fillChipRGB] rgb = fillChipRGB(0-code-60); }
    [kind,code] if (kind==1 && code<= -70 && code>= -73) {
        [msg,fillWidget,root,code] var value = msg(fillWidget(root,code),"integerValue");
        [code] if (code== -73) { [value] alpha = value; }
        else {
            [code] var power = code== -70 ? 65536 : code== -71 ? 256 : 1;
            [rgb,value,power] rgb = rgb+(value-rgb/power%256)*power;
        }
    }
    [fillColor,s,i,rgb,alpha] if (!fillColor(s,i,rgb,alpha)) { [] return 0; }
    [msg,fillWidget,root] if (msg(fillWidget(root,3),"state")) {
        [fillBox,s] fillBox(s,0,0,0,0);
    } else {
        [matteParseNumber,fillWidget,root] var x = matteParseNumber(fillWidget(root,-30));
        [matteParseNumber,fillWidget,root] var y = matteParseNumber(fillWidget(root,-31));
        [matteParseNumber,fillWidget,root] var w = matteParseNumber(fillWidget(root,-32));
        [matteParseNumber,fillWidget,root] var h = matteParseNumber(fillWidget(root,-33));
        [fillBox,s,x,y,w,h] if (!fillBox(s,x,y,w,h) || !w) {
            [matteNotice,root,tr] return matteNotice(root,tr("X、Y 範圍為 −16384 至 16383，寬高為 1 至 7680 像素。","Use X and Y from −16384 to 16383 and dimensions from 1 to 7680 pixels."),1);
        }
    }
    [kind] if (kind==1) { [] return 1; }
    [matteParseNumber,fillWidget,root] var ax = matteParseNumber(fillWidget(root,-40));
    [matteParseNumber,fillWidget,root] var ay = matteParseNumber(fillWidget(root,-41));
    [matteParseNumber,fillWidget,root] var bx = matteParseNumber(fillWidget(root,-42));
    [matteParseNumber,fillWidget,root] var by = matteParseNumber(fillWidget(root,-43));
    [msg,fillWidget,root] var shape = msg(fillWidget(root,9),"indexOfSelectedItem");
    [kind] if (kind==2) {
        [matteParseNumber,fillWidget,root] var pos = matteParseNumber(fillWidget(root,-22));
        [i] var at = 64+12*i;
        [load32,s] var n = load32(s,52);
        [i,n,pos,load32,s,at] if (i>0 && i<n-1 && (pos<=load32(s,at-12) || pos>=load32(s,at+12))) {
            [matteNotice,root,tr] return matteNotice(root,tr("色標位置必須是相鄰兩個色標之間的整數。","Enter a whole position strictly between the two adjacent stops."),1);
        }
        [i,n] if (i>0 && i<n-1) { [store32,s,at,pos] store32(s,at,pos); }
        [fillAxis,s,ax,ay,bx,by] if (!fillAxis(s,ax,ay,bx,by)) {
            [matteNotice,root,tr] return matteNotice(root,tr("起點和終點不可相同。座標範圍為 −16384 至 16383。","Use two different endpoints with coordinates from −16384 to 16383."),1);
        }
        [store32,s,shape] store32(s,40,shape);
        [store32,s,msg,fillWidget,root] store32(s,44,msg(fillWidget(root,10),"indexOfSelectedItem"));
        [store32,s,msg,fillWidget,root] store32(s,48,msg(fillWidget(root,11),"state")==1);
        [fillValid,s] return fillValid(s,208);
    }
    [matteParseNumber,fillWidget,root] var angle = matteParseNumber(fillWidget(root,-44));
    [matteParseNumber,fillWidget,root] var duty = matteParseNumber(fillWidget(root,-45));
    [fillPattern,s,shape,ax,ay,bx,by,angle,duty] if (!fillPattern(s,shape,ax,ay,bx,by,angle,duty)) {
        [matteNotice,root,tr] return matteNotice(root,tr("原點 −16384 至 16383，週期 2 至 7680 像素，角度 0 至 359，寬度 1 至 99%。",
            "Origin −16384…16383, repeat 2…7680 px, angle 0…359°, width 1…99%."),1);
    }
    [] return 1;
}

// Return 1 to keep editing, 2 when an owned result is ready, 0 to cancel.
unverified proc fillRespond(root,code) uses [fillUI,docWidth,docHeight,fillNew,fillRead,matteNotice,tr,copyMem,fillAxis,fillCollect,msg,fillWidget,load32,askColor,fillColor,fillPreset,fillStopEdit,fillValid,memFree,fillSelectors,fillControls,matteParseNumber,fillBoxFits,revision] {
    [root,fillUI,code,docWidth,docHeight,revision] if (!root || !fillUI[0] || fillUI[16] || code==6 || code==0 || code>13 || code< -73 ||
        fillUI[17]!=docWidth() || fillUI[18]!=docHeight() || fillUI[19]!=revision[0]) { [] return 0; }
    [code] if (code<0 && !(code== -2 || code== -3 || (code<= -20 && code>= -22) || (code<= -30 && code>= -33) ||
        (code<= -40 && code>= -45) || code<= -60)) { [] return 0; }
    [fillUI] var kind = fillUI[0];
    [fillUI,kind] var s = fillUI[kind];
    [code,fillNew,kind,fillUI,fillRead,s] var trial = code==13 ? fillNew(kind,fillUI[8],fillUI[9]) : fillRead(s,208);
    [trial] if (!trial) {
        [matteNotice,root,tr] matteNotice(root,tr("記憶體不足，無法保留修改。","Not enough memory to keep this change."),1);
        [] return 1;
    }
    [fillUI,kind] var index = fillUI[kind+3];
    [kind] var nextKind = kind;
    [] var ok = 1;
    [code] if (code==13) {
        [] index = 0;
        [copyMem,trial,s] copyMem(trial+8,s+8,16);
        [kind] if (kind==2) { [fillAxis,trial,fillUI] fillAxis(trial,0,0,fillUI[10]>1 ? fillUI[10]-1 : 1,0); }
    } else {
        [fillCollect,root,trial,code] ok = fillCollect(root,trial,code);
    }
    [ok,code] if (ok && code==1) {
        [msg,fillWidget,root] nextKind = msg(fillWidget(root,1),"selectedSegment")+1;
        [nextKind] ok = nextKind>=1 && nextKind<=3;
    }
    [ok,code] if (ok && code==4) {
        [msg,fillWidget,root] index = msg(fillWidget(root,4),"indexOfSelectedItem");
        [index,load32,trial] ok = index>=0 && index<load32(trial,52);
    }
    [ok,code] if (ok && code==5) {
        [askColor,tr,load32,trial,index] var color = askColor(tr("填充色彩","Fill Color"),load32(trial,68+index*12));
        [color] if (color>=0) { [fillColor,trial,index,color,load32] ok = fillColor(trial,index,color,load32(trial,72+index*12)); }
    }
    [ok,code,kind] if (ok && code==8 && kind==2) {
        [msg,fillWidget,root] var pick = msg(fillWidget(root,8),"indexOfSelectedItem");
        [pick] if (pick) {
            [fillPreset,trial,pick] ok = fillPreset(trial,pick);
            [ok] if (!ok) { [matteNotice,root,tr] matteNotice(root,tr("請先在漸層工具設定有效的色標，或選用內建漸層。","Choose a preset or set up a valid gradient in the gradient tool first."),1); }
            [] index = 0;
        }
    }
    [ok,code] if (ok && (code== -2 || code== -3)) {
        [fillStopEdit,trial,index,code] index = fillStopEdit(trial,index,code== -2);
        [index] ok = index>=0;
        [ok] if (!ok) { [matteNotice,root,tr] matteNotice(root,tr("最多 12 個色標，不可移除兩端的色標。","Use up to 12 stops. The two endpoints cannot be removed."),1); }
    }
    [ok,fillValid,trial] if (!ok || !fillValid(trial,208)) {
        [memFree,trial] memFree(trial);
        [fillSelectors,root] fillSelectors(root);
        [] return 1;
    }
    [code] if (code==7) { [fillUI,trial] fillUI[16] = trial; [] return 2; }
    [code] if (code==2) { [fillUI,msg,fillWidget,root] fillUI[7] = msg(fillWidget(root,2),"selectedSegment")==1; }
    // Preserve a valid, unsubmitted custom rectangle while temporarily
    // following the whole canvas. An incomplete rectangle is discarded.
    [code,load32,s,trial] if (code==3 && load32(s,16) && !load32(trial,16)) {
        [matteParseNumber,fillWidget,root] var x = matteParseNumber(fillWidget(root,-30));
        [matteParseNumber,fillWidget,root] var y = matteParseNumber(fillWidget(root,-31));
        [matteParseNumber,fillWidget,root] var w = matteParseNumber(fillWidget(root,-32));
        [matteParseNumber,fillWidget,root] var h = matteParseNumber(fillWidget(root,-33));
        [w,fillBoxFits,x,y,h] if (w && fillBoxFits(x,y,w,h)) {
            [fillUI,x] fillUI[12] = x;
            [fillUI,y] fillUI[13] = y;
            [fillUI,w] fillUI[14] = w;
            [fillUI,h] fillUI[15] = h;
        }
    }
    [copyMem,s,trial] copyMem(s,trial,208);
    [memFree,trial] memFree(trial);
    [fillUI,kind,index] fillUI[kind+3] = index;
    [fillUI,nextKind] fillUI[0] = nextKind;
    [kind,nextKind] if (kind!=nextKind) { [copyMem,fillUI,nextKind,s] copyMem(fillUI[nextKind]+8,s+8,16); }
    [fillControls,root,fillUI,nextKind] fillControls(root,fillUI[nextKind]);
    [] return 1;
}
// Source geometry can differ from the active canvas after crop, scale or
// rotation. Only the draft borrows the source dimensions, never the app.
unverified proc fillWindowAt(record,initial,fg,bg,sourceW,sourceH) uses [fillPanelStart,msg,classOf,dimension,msgV,vec,fillPanelEnd,msg1,ns,tr,fillLayout,fillControls,fillUI,fillWidget] {
    [fillPanelStart,record,initial,fg,bg,sourceW,sourceH] if (!fillPanelStart(record,initial,fg,bg,sourceW,sourceH)) { [] return 0; }
    [msg,classOf] var screen = msg(classOf("NSScreen"),"mainScreen");
    [dimension,screen] var width = dimension(screen,"visibleFrame",2);
    [dimension,screen] var height = dimension(screen,"visibleFrame",3);
    [height] var h = height>0 && height<612 ? height-40 : 572;
    [width,h] if (width>0 && width<h*844/572+10) { [width] h = (width-10)*572/844; }
    [h] if (h<300) { [] h = 300; }
    [msgV,msg,classOf,vec,h] var window = msgV(msg(classOf("NSPanel"),"alloc"),"initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,h*844/572,h));
    [window] if (!window) { [fillPanelEnd] return fillPanelEnd(0); }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,record,tr] msg1(window,"setTitle:",ns(record ? tr("編輯填充圖層","Edit Fill Layer") : tr("新增填充圖層","New Fill Layer")));
    [msg,window] var root = msg(window,"contentView");
    [h] if (h!=572) { [msgV,root,vec] msgV(root,"setBoundsSize:",0,0,0,0,vec(844,572,0,0)); }
    [fillLayout,root,fillControls,fillUI] if (!fillLayout(root) || !fillControls(root,fillUI[fillUI[0]])) { [fillPanelEnd] return fillPanelEnd(0); }
    [msg1,window,fillWidget,root] msg1(window,"setInitialFirstResponder:",fillWidget(root,1));
    [window] return window;
}
unverified proc fillWindow(record,initial,fg,bg) uses [fillWindowAt,docWidth,docHeight] {
    [fillWindowAt,record,initial,fg,bg,docWidth,docHeight] return fillWindowAt(record,initial,fg,bg,docWidth(),docHeight());
}
// record is a borrowed, validated 208-byte definition, or 0 for New.
// The caller owns the returned 208-byte copy. No history, document or
// preference writes occur in this panel, including the Apply path.
unverified proc fillPanelAt(parent,record,initial,fg,bg,sourceW,sourceH) uses [fillUI,msg,classOf,msg1,host,fillRespond,fillPanelEnd,fillWindowAt] {
    [fillUI] if (fillUI[0]) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [record,initial,fg,bg,fillWindowAt,sourceW,sourceH] var window = fillWindowAt(record,initial,fg,bg,sourceW,sourceH);
    [] var result = 0;
    [window] if (window) {
        [msg,window] var root = msg(window,"contentView");
        [msg,window] msg(window,"center");
        [] var reply = 1;
        [reply] while (reply==1) {
            [msg,classOf] var turn = msg(classOf("NSAutoreleasePool"),"new");
            [msg1,host,window] var code = msg1(host[0],"runModalForWindow:",window);
            [fillRespond,root,code] reply = fillRespond(root,code);
            [msg,turn] msg(turn,"drain");
        }
        [msg,window] msg(window,"close");
        [fillPanelEnd,reply] result = fillPanelEnd(reply==2);
        [parent,host] var target = parent ? parent : host[1];
        [target,msg1,classOf] if (target && !msg1(target,"isKindOfClass:",classOf("NSWindow"))) { [msg,target] target = msg(target,"window"); }
        [msg1,target] msg1(target,"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
unverified proc fillPanel(parent,record,initial,fg,bg) uses [fillPanelAt,docWidth,docHeight] {
    [fillPanelAt,parent,record,initial,fg,bg,docWidth,docHeight] return fillPanelAt(parent,record,initial,fg,bg,docWidth(),docHeight());
}
