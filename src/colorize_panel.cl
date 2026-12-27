// One modal editor owns the draft until Cancel or a successful commit.
// 0 draft, 1 owner, 2 RGB, 3 radius, 4 tool, 5 show hints, 6 show fill,
// 7 redo, 8 magnification, 9/10 pan, 11 last point, 12 gesture,
// 13/14 last drag, 15/16 origin, 17/18 scaled size, 19 display buffer.
// 20 spacebar, 21/22 physical window size, 23 scroll accumulator.
// The canvas occupies (18,94) .. (544,526) in unflipped panel points.
buffer tintUI[24];

unverified proc tintEndPanel() uses [tintUI,tintDrop,memFree] {
    [tintUI] if (tintUI[0]) { [tintDrop,tintUI] tintDrop(tintUI[0]); }
    [tintUI] if (tintUI[19]) { [memFree,tintUI] memFree(tintUI[19]); }
    [] var i = 0;
    [i] while (i<24) { [tintUI,i] tintUI[i] = 0; [i] i = i+1; }
    [] return 0;
}
unverified proc tintLive() uses [tintUI,revision,load64,layerSlot,layerActive] {
    [tintUI,revision,load64,layerSlot,layerActive] return tintUI[0] && revision[0]==load64(tintUI[0]+88) && tintUI[1]==layerSlot(layerActive());
}
unverified proc tintFit() uses [load64,tintUI] {
    [load64,tintUI] var w = load64(tintUI[0]+8);
    [load64,tintUI] var h = load64(tintUI[0]+16);
    [] var rw = 526;
    [] var rh = 432;
    [w,rh,h,rw] if (w*rh>h*rw) { [h,rw,w] rh = (h*rw+w/2)/w; }
    else { [w,rh,h] rw = (w*rh+h/2)/h; }
    [] var i = 0;
    [i] while (i<2) {
        [i] var box = i ? 432 : 526;
        [i,rh,rw] var size = i ? rh : rw;
        [size,tintUI] size = (size ? size : 1)*tintUI[8];
        [size,box] var limit = size>box ? (size-box)/2 : 0;
        [tintUI,i] var move = tintUI[9+i];
        [move,limit] move = move>limit ? limit : move< -limit ? -limit : move;
        [tintUI,i,move] tintUI[9+i] = move;
        [tintUI,i,box,size,move] tintUI[15+i] = (box-size)/2+move;
        [tintUI,i,size] tintUI[17+i] = size;
        [i] i = i+1;
    }
    [] return 1;
}
// Redraw just the viewport, even on 8K documents. A thin outline makes
// same-colour hints visible over their fill. Transparency uses a hatch.
unverified proc tintFrame() uses [tintUI,load64,tintHints,tintWhite,load32,colorizePreviewPixel,fxPaper,store32,snapshot,msgV,msg,classOf,vec,releaseImage] {
    [tintUI] var d = tintUI[0];
    [load64,d] var src = load64(d);
    [load64,d] var w = load64(d+8);
    [load64,d] var h = load64(d+16);
    [tintUI,tintHints,d] var marks = tintUI[5] ? tintHints(d) : 0;
    [tintUI,load64,d] var fill = tintUI[6] ? load64(d+48) : 0;
    [tintWhite,d] var white = tintWhite(d);
    [tintUI] var out = tintUI[19];
    [tintUI] var left = tintUI[15];
    [tintUI] var top = tintUI[16];
    [tintUI] var rw = tintUI[17];
    [tintUI] var rh = tintUI[18];
    [] var y = 0;
    [y] while (y<432) {
        [y,top,h,rh] var sy = (2*(y-top)+1)*h/(2*rh);
        [] var x = 0;
        [x] while (x<526) {
            [] var rgb = 4279901476;
            [x,left,y,top,rw,rh] if (x>=left && y>=top && x<left+rw && y<top+rh) {
                [x,left,w,rw] var sx = (2*(x-left)+1)*w/(2*rw);
                [sy,w,sx] var at = (sy*w+sx)*4;
                [load32,src,at] var ink = load32(src,at);
                [marks,load32,at] var hint = marks ? load32(marks,at) : 0;
                [hint] if (hint) {
                    [hint,x,y] rgb = hint==1 ? ((x+y)/4%2 ? 4294967295 : 4280761187) : hint;
                    [hint,sx,sy,load32,marks,at,w] if (hint!=1 && (sx==0 || sy==0 || !load32(marks,at-4) || !load32(marks,at-4*w))) {
                        [rgb] rgb = (rgb/256%256)>150 ? 4281284936 : 4294967295;
                    }
                } else {
                    [fill] if (fill) { [colorizePreviewPixel,ink,load32,fill,at,white] ink = colorizePreviewPixel(ink,load32(fill,at),white); }
                    [fxPaper,ink,x,y] rgb = fxPaper(ink,x,y);
                }
            }
            [store32,out,y,x,rgb] store32(out,4*(y*526+x),rgb);
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [snapshot,out] var ref = snapshot(out,526,432);
    [ref] if (!ref) { [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(526,432,0,0));
    [releaseImage,ref] releaseImage(ref);
    [msg,image] return msg(image,"autorelease");
}
unverified proc tintShow(root) uses [tintLive,tintFrame,msg1] {
    [tintLive] if (!tintLive()) { [] return 0; }
    [tintFrame] var image = tintFrame();
    [image] if (!image) { [] return 0; }
    [msg1,root,image] msg1(msg1(root,"viewWithTag:",30),"setImage:",image);
    [] return 1;
}
unverified proc tintSwatch(i) uses [] {
    [i] if (i<8) {
        [i] return i==0 ? 16767908 : i==1 ? 16757107 : i==2 ? 16742769 : i==3 ? 15226498 :
            i==4 ? 11438300 : i==5 ? 8093905 : i==6 ? 5812434 : 6860970;
    }
    [i] return i==8 ? 16381647 : i==9 ? 14067828 : i==10 ? 7718021 : i==11 ? 2801838 :
        i==12 ? 4270253 : i==13 ? 2377051 : i==14 ? 1645616 : 16777215;
}
unverified proc tintNote(root,text,warning) uses [msg1,ns,msg,classOf] {
    [msg1,root] var field = msg1(root,"viewWithTag:",31);
    [msg1,field,ns,text] msg1(field,"setStringValue:",ns(text));
    [msg1,field,msg,classOf,warning] msg1(field,"setTextColor:",msg(classOf("NSColor"),warning ? "systemOrangeColor" : "secondaryLabelColor"));
    [] return 1;
}
unverified proc tintTitle(root,x,y,text) uses [dynCaption,msg1,msgV,classOf,vec,msg] {
    [dynCaption,root,x,y,text] var field = dynCaption(root,50,x,y,270,0,text);
    [msg1,field,msgV,classOf,vec] msg1(field,"setFont:",msgV(classOf("NSFont"),"boldSystemFontOfSize:",0,0,0,0,vec(14,0,0,0)));
    [msg1,field,msg,classOf] msg1(field,"setTextColor:",msg(classOf("NSColor"),"labelColor"));
    [field] return field;
}
unverified proc tintSegment(root,code,x,y,w) uses [msg,msgV,classOf,vec,msg1,tr,msg2,ns,dynControl] {
    [msg,msgV,classOf,vec,x,y,w] var s = msg(msgV(msg(classOf("NSSegmentedControl"),"alloc"),"initWithFrame:",0,0,0,0,vec(x,y,w,30)),"autorelease");
    [code] var n = code==1 ? 4 : 2;
    [msg1,s,n] msg1(s,"setSegmentCount:",n);
    [] var i = 0;
    [i,n] while (i<n) {
        [code,i,tr] var title = code==2 ? (i ? tr("預覽","Preview") : tr("原稿","Source")) :
            i==0 ? tr("提示筆","Draw") : i==1 ? tr("透明","Clear") : i==2 ? tr("擦除","Erase") : tr("換色","Recolor");
        [msg2,s,ns,title,i] msg2(s,"setLabel:forSegment:",ns(title),i);
        [msgV,s,i,vec,w,n] msgV(s,"setWidth:forSegment:",i,0,0,0,vec((w-12)/n,0,0,0));
        [i] i = i+1;
    }
    [dynControl,root,s,code,ns,tr] return dynControl(root,s,code,ns(code==1 ? tr("提示工具","Hint tool") : tr("檢視方式","View")));
}
unverified proc tintToggle(root,code,x,y,w,text) uses [msg3,classOf,ns,msgV,vec,dynControl] {
    [msg3,classOf,ns,text] var box = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns(text),0,0);
    [msgV,box,vec,x,y,w] msgV(box,"setFrame:",0,0,0,0,vec(x,y,w,22));
    [dynControl,root,box,code,ns,text] return dynControl(root,box,code,ns(text));
}
unverified proc tintSlider(root,i,y,text) uses [msg,msgV,classOf,vec,msg1,dynCaption,dynControl,ns] {
    [msg,msgV,classOf,vec,y] var s = msg(msgV(msg(classOf("NSSlider"),"alloc"),"initWithFrame:",0,0,0,0,vec(652,y-3,148,26)),"autorelease");
    [msgV,s,vec,i] msgV(s,"setMinValue:",0,0,0,0,vec(i==0 || i==4,0,0,0));
    [msgV,s,vec,i] msgV(s,"setMaxValue:",0,0,0,0,vec(i==0 ? 128 : i==5 ? 32 : 255,0,0,0));
    [msg1,s] msg1(s,"setContinuous:",0);
    [msgV,s,vec] msgV(s,"setAltIncrementValue:",0,0,0,0,vec(1,0,0,0));
    [dynCaption,root,i,y,text] dynCaption(root,60+i,564,y,87,0,text);
    [dynCaption,root,i,y] var n = dynCaption(root,70+i,800,y,40,2,"");
    [msg1,n] msg1(n,"setAlignment:",2);
    [dynControl,root,s,i,ns,text] return dynControl(root,s,-20-i,ns(text));
}

// All input is routed through this panel. Instead of ending the modal
// session when a control fires, let its NSInvocation write the action
// code into a private target. This also works for nested mask editors.
unverified proc tintTargets(root) uses [dynCaption,msg1,msg,sel] {
    [dynCaption,root] var sink = dynCaption(root,99,0,0,1,0,"");
    [msg1,sink] msg1(sink,"setHidden:",1);
    [msg,root] var items = msg(root,"subviews");
    [] var i = 0;
    [i,msg,items] while (i<msg(items,"count")) {
        [msg1,items,i] var button = msg1(items,"objectAtIndex:",i);
        [msg,button] if (msg(button,"tag")<=14) {
            [msg,button] var invocation = msg(button,"target");
            [invocation] if (!invocation) { [] return 0; }
            [msg1,invocation,sink] msg1(invocation,"setTarget:",sink);
            [msg1,invocation,sel] msg1(invocation,"setSelector:",sel("setIntegerValue:"));
        }
        [i] i = i+1;
    }
    [sink] return sink;
}
unverified proc tintChip(root,i) uses [msg3,classOf,ns,tintSwatch,msgV,vec,msg1,msg,rgba,colorHex,dynControl] {
    [msg3,classOf,ns] var chip = msg3(classOf("NSButton"),"buttonWithTitle:target:action:",ns(""),0,0);
    [tintSwatch,i] var rgb = tintSwatch(i);
    [msgV,chip,vec,i] msgV(chip,"setFrame:",0,0,0,0,vec(565+i%8*35,376-i/8*32,29,26));
    [msg1,chip] msg1(chip,"setBordered:",0);
    [msg1,chip] msg1(chip,"setWantsLayer:",1);
    [msg,chip] var layer = msg(chip,"layer");
    [msgV,layer,vec] msgV(layer,"setCornerRadius:",0,0,0,0,vec(6,0,0,0));
    [msgV,classOf,rgba,rgb] var color = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb));
    [msg1,layer,msg,color] msg1(layer,"setBackgroundColor:",msg(color,"CGColor"));
    [msg1,layer,msg,classOf,rgb] msg1(layer,"setBorderColor:",msg(msg(classOf("NSColor"),rgb==16777215 ? "systemTealColor" : "whiteColor"),"CGColor"));
    [msg1,chip,ns,colorHex,rgb] msg1(chip,"setToolTip:",ns(colorHex(rgb)));
    [dynControl,root,chip,i,ns,colorHex,rgb] return dynControl(root,chip,-40-i,ns(colorHex(rgb)));
}
unverified proc tintBuild(root) uses [msg,msgV,classOf,vec,msg1,dynControl,ns,tr,tintSegment,tintToggle,matteButton,tintTitle,dynCaption,tintSlider,tintChip,layerName,layerActive,dynButton,tintTargets] {
    [msg,msgV,classOf,vec] var image = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(18,94,526,432)),"autorelease");
    [msg1,image] msg1(image,"setImageScaling:",3);
    [msg1,image] msg1(image,"setWantsLayer:",1);
    [msg1,msg,image] msg1(msg(image,"layer"),"setMasksToBounds:",1);
    [dynControl,root,image,ns,tr,tintSegment,tintToggle,matteButton] if (!dynControl(root,image,30,ns(tr("上色提示畫布","Color hint canvas"))) ||
        !tintSegment(root,2,15,534,184) || !tintToggle(root,3,209,538,125,tr("顯示提示","Show hints")) ||
        !matteButton(root,10,343,532,51,"−") || !matteButton(root,11,392,532,51,"+") ||
        !matteButton(root,12,441,532,108,tr("符合視窗","Fit"))) { [] return 0; }
    [tintTitle,root,tr] tintTitle(root,563,538,tr("提示工具","Hint tools"));
    [tintSegment,root] if (!tintSegment(root,1,559,501,287)) { [] return 0; }
    [dynCaption,root] dynCaption(root,32,564,474,280,0,"");
    [tintSlider,root,tr] tintSlider(root,0,445,tr("半徑 px","Radius px"));
    [tintTitle,root,tr] tintTitle(root,563,413,tr("筆色","Hint color"));
    [msg,msgV,classOf,vec] var sample = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(667,412,34,24)),"autorelease");
    [msg1,sample] msg1(sample,"setWantsLayer:",1);
    [msgV,msg,sample,vec] msgV(msg(sample,"layer"),"setCornerRadius:",0,0,0,0,vec(6,0,0,0));
    [dynControl,root,sample,ns,tr] dynControl(root,sample,35,ns(tr("目前筆色","Current hint color")));
    [matteButton,root,tr] matteButton(root,9,707,408,139,tr("色碼","Hex color"));
    [] var i = 0;
    [i] while (i<16) {
        [tintChip,root,i] if (!tintChip(root,i)) { [] return 0; }
        [i] i = i+1;
    }
    [tintSlider,root,tr] tintSlider(root,1,309,tr("紅","Red"));
    [tintSlider,root,tr] tintSlider(root,2,281,tr("綠","Green"));
    [tintSlider,root,tr] tintSlider(root,3,253,tr("藍","Blue"));
    [tintTitle,root,tr] tintTitle(root,563,215,tr("辨識線稿","Line detection"));
    [tintSlider,root,tr] tintSlider(root,4,183,tr("閾值","Threshold"));
    [tintSlider,root,tr] tintSlider(root,5,153,tr("補缺口 px","Gap px"));
    [tintToggle,root,tr] tintToggle(root,4,565,118,277,tr("移除原稿白紙底色","Remove white paper"));
    [dynCaption,root] var name = dynCaption(root,33,18,65,380,0,"");
    [msg1,msg,name] msg1(msg(name,"cell"),"setLineBreakMode:",4);
    [msg1,name,layerName,layerActive] msg1(name,"setStringValue:",layerName(layerActive()));
    [msg1,name,msg] msg1(name,"setToolTip:",msg(name,"stringValue"));
    [dynCaption,root] var zoom = dynCaption(root,36,400,65,144,0,"");
    [msg1,zoom] msg1(zoom,"setAlignment:",2);
    [dynCaption,root,tr] dynCaption(root,37,564,63,282,0,tr("按住 Option 點提示取色，滾輪縮放。","Option-click to sample. Scroll to zoom."));
    [dynCaption,root,tr] dynCaption(root,34,564,84,282,0,tr("放大後按右鍵拖曳，或按住空白鍵平移。","Pan with right drag or Space + drag."));
    [dynCaption,root] dynCaption(root,31,18,42,824,0,"");
    [dynButton,root,tr] if (!dynButton(root,5,12,153,tr("復原上筆","Undo stroke")) ||
        !dynButton(root,8,166,174,tr("更新預覽","Update preview")) ||
        !dynButton(root,6,582,123,tr("取消","Cancel")) ||
        !dynButton(root,7,705,141,tr("套用","Apply"))) { [] return 0; }
    [tintTargets,root] return tintTargets(root);
}
unverified proc tintInk(root,rgb) uses [tintUI,msg,msg1,msgV,vec,tintSwatch,ns,colorHex,tr,classOf,rgba] {
    [tintUI,rgb] tintUI[2] = rgb;
    [msg1,root] var sample = msg1(root,"viewWithTag:",35);
    [msgV,classOf,rgba,rgb] var color = msgV(classOf("NSColor"),"colorWithSRGBRed:green:blue:alpha:",0,0,0,0,rgba(rgb));
    [msg1,msg,sample,color] msg1(msg(sample,"layer"),"setBackgroundColor:",msg(color,"CGColor"));
    [msg1,sample,ns,colorHex,rgb] msg1(sample,"setAccessibilityValue:",ns(colorHex(rgb)));
    [tintUI] if (tintUI[4]!=3) { [tintUI] tintUI[4] = 0; }
    [] var i = 0;
    [i] while (i<16) {
        [msg,msg1,root,i] var layer = msg(msg1(root,"viewWithTag:",-40-i),"layer");
        [msgV,layer,vec,tintSwatch,i,rgb] msgV(layer,"setBorderWidth:",0,0,0,0,vec(tintSwatch(i)==rgb ? 3 : 0,0,0,0));
        [i] i = i+1;
    }
    [msg1,root] var custom = msg1(root,"viewWithTag:",9);
    [msg1,custom,ns,colorHex,rgb] msg1(custom,"setTitle:",ns(colorHex(rgb)));
    [msg1,custom,ns,colorHex,rgb] msg1(custom,"setAccessibilityValue:",ns(colorHex(rgb)));
    [msg1,custom,ns,tr] msg1(custom,"setToolTip:",ns(tr("輸入色碼或從最近顏色選取","Enter a hex code or choose a recent color")));
    [] return 1;
}
unverified proc tintReadouts(root) uses [tintUI,msg1,tintWhite,load64,ns,tr,tintNote,uiValue] {
    [tintUI] var d = tintUI[0];
    [tintUI,load64,d] var scale = (tintUI[17]*100+load64(d+8)/2)/load64(d+8);
    [msg1,root,ns,uiValue,scale] msg1(msg1(root,"viewWithTag:",36),"setStringValue:",ns(uiValue(scale,"%")));
    [tintUI] var mode = tintUI[4];
    [tintUI] var rgb = tintUI[2];
    [msg1,root,mode] msg1(msg1(root,"viewWithTag:",1),"setSelectedSegment:",mode);
    [msg1,root,tintUI] msg1(msg1(root,"viewWithTag:",2),"setSelectedSegment:",tintUI[6]);
    [msg1,root,tintUI] msg1(msg1(root,"viewWithTag:",3),"setState:",tintUI[5]);
    [msg1,root,tintWhite,d] msg1(msg1(root,"viewWithTag:",4),"setState:",tintWhite(d));
    [msg1,root,load64,d] msg1(msg1(root,"viewWithTag:",5),"setEnabled:",load64(d+64)!=0);
    [msg1,root] var toggle = msg1(root,"viewWithTag:",5);
    [ns,tintUI,tr] var undoTitle = ns(tintUI[7] ? tr("重做上筆","Redo stroke") : tr("復原上筆","Undo stroke"));
    [msg1,toggle,undoTitle] msg1(toggle,"setTitle:",undoTitle);
    [msg1,toggle,undoTitle] msg1(toggle,"setAccessibilityLabel:",undoTitle);
    [msg1,root,tintUI] msg1(msg1(root,"viewWithTag:",10),"setEnabled:",tintUI[8]>1);
    [msg1,root,tintUI] msg1(msg1(root,"viewWithTag:",11),"setEnabled:",tintUI[8]<64);
    [msg1,root,mode] msg1(msg1(root,"viewWithTag:",-20),"setEnabled:",mode!=3);
    [msg1,root,ns,mode,tr] msg1(msg1(root,"viewWithTag:",32),"setStringValue:",ns(mode==0 ? tr("在每塊封閉區域內畫一小筆。","Mark each enclosed area with a color.") :
        mode==1 ? tr("畫上斜紋，讓這一區保持透明。","Hatch areas to keep them transparent.") :
        mode==2 ? tr("只擦除提示，不會改動線稿。","Erase hints without changing the ink.") :
        tr("選好新色，點一下要換色的提示。","Pick a color, then click a connected hint.")));
    [] var i = 0;
    [i] while (i<6) {
        [i,tintUI,rgb,load64,d] var value = i==0 ? tintUI[3] : i==1 ? rgb/65536 : i==2 ? rgb/256%256 : i==3 ? rgb%256 : load64(d+24+(i-4)*8);
        [msg1,root,i,value] msg1(msg1(root,"viewWithTag:",-20-i),"setIntegerValue:",value);
        [msg1,root,i,value] msg1(msg1(root,"viewWithTag:",70+i),"setIntegerValue:",value);
        [i] i = i+1;
    }
    [load64,d] if (load64(d+48) && !load64(d+56)) {
        [tintNote,root,tr] return tintNote(root,tr("提示或設定已變更。按「更新預覽」重新上色，套用時也會自動更新。","Changes pending. Update preview to see the new fill, or apply to recalculate."),1);
    }
    [load64,d] if (!load64(d+48)) {
        [tintNote,root,tr] return tintNote(root,tr("先在各區畫提示，背景用透明筆，再按「更新預覽」。","Draw hints inside the shapes, mark the background transparent, then update the preview."),0);
    }
    [tintNote,root,tr] return tintNote(root,tr("預覽已更新。若顏色溢出，請增加補缺口值或降低閾值。","Preview updated. If a color leaks, increase the gap size or lower the threshold."),0);
}

// Local canvas interaction. Scale around the pointer or viewport centre.
unverified proc tintZoom(code,x,y) uses [tintUI,tintFit] {
    [tintUI] var old = tintUI[8];
    [code,old] var next = code==12 ? 1 : code==10 ? old/2 : old*2;
    [next] if (next<1 || next>64) { [] return 0; }
    [tintUI,code,x,next,old] tintUI[9] = code==12 ? 0 : x-263-(x-263-tintUI[9])*next/old;
    [tintUI,code,y,next,old] tintUI[10] = code==12 ? 0 : y-216-(y-216-tintUI[10])*next/old;
    [tintUI,next] tintUI[8] = next;
    [tintFit] return tintFit();
}
unverified proc tintPointer(root,kind,x,y,hand,pick) uses [tintLive,tintUI,tintFit,tintShow,load64,colorizeQuarter,load32,tintHints,tintNote,tr,tintInk,tintReadouts,msg1,tintRecolor,floodQueue,tintBegin,tintStroke,tintFinish] {
    [tintLive] if (!tintLive()) { [] return 0; }
    [tintUI] var d = tintUI[0];
    [kind] var down = kind==1 || kind==3;
    [kind] var up = kind==2 || kind==4;
    // Recover from an interrupted drag, e.g. an app switch while drawing.
    [down,tintUI] if (down && tintUI[12]) {
        [tintUI] if (tintUI[12]==1) { [tintFinish,d] tintFinish(d,0); }
        [tintUI] tintUI[12] = 0;
    }
    [down] if (down) {
        [x,y] if (x<0 || x>=526 || y<0 || y>=432) { [] return 1; }
        [hand,kind] if (hand || kind==3) {
            [tintUI] tintUI[12] = 2;
            [tintUI,x] tintUI[13] = x;
            [tintUI,y] tintUI[14] = y;
            [] return 1;
        }
    }
    [tintUI] if (tintUI[12]==2) {
        [tintUI,x] tintUI[9] = tintUI[9]+x-tintUI[13];
        [tintUI,y] tintUI[10] = tintUI[10]+y-tintUI[14];
        [tintUI,x] tintUI[13] = x;
        [tintUI,y] tintUI[14] = y;
        [up] if (up) { [tintUI] tintUI[12] = 0; }
        [tintFit] tintFit();
        [tintShow,root] return tintShow(root);
    }
    [x,tintUI] var px = x-tintUI[15];
    [y,tintUI] var py = y-tintUI[16];
    [load64,d] var w = load64(d+8);
    [load64,d] var h = load64(d+16);
    [px,w] var u = (2*px+1)*w;
    [py,h] var v = (2*py+1)*h;
    [u,tintUI] var sx = u/(2*tintUI[17]);
    [v,tintUI] var sy = v/(2*tintUI[18]);
    [colorizeQuarter,u,tintUI,v] var point = colorizeQuarter(2*u/tintUI[17]-2,2*v/tintUI[18]-2);
    [tintUI] var mode = tintUI[4];
    [mode,tintUI] var color = mode==1 ? 1 : mode==2 ? 0 : 4278190080+tintUI[2];
    [down,tintUI] if (down && !tintUI[12]) {
        [px,py,sx,w,sy,h,point] if (px<0 || py<0 || sx>=w || sy>=h || !point) { [] return 1; }
        [pick] if (pick) {
            [load32,tintHints,d,w,sy,sx] var sample = load32(tintHints(d),4*(w*sy+sx));
            [sample] if (sample<4278190080) { [tintNote,root,tr] return tintNote(root,tr("按住 Option 點選一筆有顏色的提示。","Option-click a colored hint to sample it."),1); }
            [tintInk,root,sample] tintInk(root,sample%16777216);
            [tintReadouts,root] return tintReadouts(root);
        }
        [tintUI] tintUI[5] = 1;
        [msg1,root] msg1(msg1(root,"viewWithTag:",3),"setState:",1);
        [mode] if (mode==3) {
            [tintRecolor,d,sx,sy,color,floodQueue] var n = tintRecolor(d,sx,sy,color,floodQueue[0]);
            [n] if (n>0) { [tintUI] tintUI[7] = 0; }
            [tintReadouts,root] tintReadouts(root);
            [n] if (n==0) { [tintNote,root,tr] tintNote(root,tr("請換一種顏色，再點要換色的提示筆跡。","Choose a different color, then click an existing hint stroke."),1); }
            [n] if (n<0) { [tintNote,root,tr] tintNote(root,tr("記憶體不足，未能換色。","Not enough memory to recolor this hint."),1); }
            [tintShow,root] return tintShow(root);
        }
        [tintBegin,d] if (!tintBegin(d)) { [tintNote,root,tr] return tintNote(root,tr("記憶體不足，無法開始這一筆。","Not enough memory for another stroke."),1); }
        [tintUI,point] tintUI[11] = point;
        [tintUI] tintUI[12] = 1;
    }
    [tintUI] if (tintUI[12]!=1) { [] return 1; }
    [point,tintStroke,d,tintUI,color] var touched = point ? tintStroke(d,tintUI[11],point,tintUI[3],color) : 0;
    [point] if (point) { [tintUI,point] tintUI[11] = point; }
    [up,touched] if (up || touched<0) {
        [tintFinish,d,touched] if (tintFinish(d,touched>=0)) { [tintUI] tintUI[7] = 0; }
        [tintUI] tintUI[12] = 0;
        [tintReadouts,root] tintReadouts(root);
    }
    [down,touched] if (down || touched) { [tintShow,root] return tintShow(root); }
    [] return 1;
}
unverified proc tintHasFill(draft) uses [load64,load32] {
    [load64,draft] var ptr = load64(draft+48);
    [load64,draft] var total = 4*load64(draft+8)*load64(draft+16);
    [] var i = 0;
    [i,total] while (i<total) {
        [load32,ptr,i] if (load32(ptr,i)) { [] return 1; }
        [i] i = i+4;
    }
    [] return 0;
}
unverified proc tintRefreshFill(root,apply) uses [tintUI,tintNote,tr,msg,tintUpdate,revision,floodQueue,tintHasFill,matteTint,matteList,tintCommit,tintReadouts,tintShow] {
    [tintUI] var d = tintUI[0];
    [tintNote,root,tr] tintNote(root,tr("正在依原稿重新計算底色…","Calculating base colors from the source…"),0);
    [msg,root] msg(msg(root,"window"),"displayIfNeeded");
    [tintUpdate,d,revision,floodQueue] if (!tintUpdate(d,revision[0],floodQueue[0])) {
        [tintNote,root,tr] return tintNote(root,tr("無法更新上色。請確認記憶體足夠，或取消後再試一次。","Could not calculate the fill. Check available memory or cancel and reopen."),1);
    }
    [tintHasFill,d] var visible = tintHasFill(d);
    [apply,visible,matteTint,matteList,tintUI] if (apply && (visible || matteTint(matteList(tintUI[1])))) {
        [tintCommit,tintUI,d] if (tintCommit(tintUI[1],d)) { [tintUI] tintUI[0] = 0; [] return 2; }
        [tintNote,root,tr] return tintNote(root,tr("無法套用。請檢查遮罩容量與圖層狀態。","Could not apply. Check mask capacity and the layer state."),1);
    }
    [tintUI] tintUI[6] = 1;
    [tintReadouts,root] tintReadouts(root);
    [visible] if (!visible) {
        [tintNote,root,tr] tintNote(root,tr("尚無可填色的提示。請在空白區域畫一筆有顏色的提示，避開線稿。","No fill yet. Draw a colored hint away from the line art."),1);
    }
    [tintShow,root] return tintShow(root);
}
unverified proc tintRespond(root,code) uses [tintLive,tintUI,tintRefreshFill,msg,msg1,load64,tintSetWhite,tintSwap,askColor,tr,tintInk,tintZoom,tintSwatch,tintSettings,tintReadouts,tintShow] {
    [code,tintLive] if (code==6 || !tintLive()) { [] return 0; }
    [tintUI] if (tintUI[12]) { [] return 1; }
    [tintUI] var d = tintUI[0];
    [code] if (code==7 || code==8) { [tintRefreshFill,root,code] return tintRefreshFill(root,code==7); }
    [code] if (code==1) {
        [msg,msg1,root] var tool = msg(msg1(root,"viewWithTag:",1),"selectedSegment");
        [tool] if (tool>=0 && tool<4) { [tintUI,tool] tintUI[4] = tool; }
        [tintUI] tintUI[5] = 1;
    }
    [code] if (code==2) {
        [tintUI,msg,msg1,root] tintUI[6] = msg(msg1(root,"viewWithTag:",2),"selectedSegment")==1;
        [tintUI,load64,d] if (tintUI[6] && !load64(d+56)) { [tintRefreshFill,root] return tintRefreshFill(root,0); }
    }
    [code] if (code==3) { [tintUI,msg,msg1,root] tintUI[5] = msg(msg1(root,"viewWithTag:",3),"state")==1; }
    [code] if (code==4) { [tintSetWhite,d,msg,msg1,root] tintSetWhite(d,msg(msg1(root,"viewWithTag:",4),"state")==1); }
    [code,tintSwap,d] if (code==5 && tintSwap(d)) { [tintUI] tintUI[7] = !tintUI[7]; [tintUI] tintUI[5] = 1; }
    [code] if (code==9) {
        [askColor,tr,tintUI] var color = askColor(tr("提示筆色","Hint Color"),tintUI[2]);
        [color] if (color>=0) { [tintInk,root,color] tintInk(root,color); }
    }
    [code] if (code>=10 && code<=12) { [tintZoom,code] tintZoom(code,263,216); }
    [code] if (code<= -40 && code>= -55) { [tintInk,root,tintSwatch,code] tintInk(root,tintSwatch(-code-40)); }
    [code] if (code<= -20 && code>= -25) {
        [msg,msg1,root,code] var v = msg(msg1(root,"viewWithTag:",code),"integerValue");
        [code,v] if (code== -20 && v>=1 && v<=128) { [tintUI,v] tintUI[3] = v; }
        [code,v] if (code<= -21 && code>= -23 && v>=0 && v<=255) {
            [code] var power = code== -21 ? 65536 : code== -22 ? 256 : 1;
            [tintInk,root,tintUI,v,power] tintInk(root,tintUI[2]+(v-tintUI[2]/power%256)*power);
        }
        [code] if (code== -24) { [tintSettings,d,v,load64] tintSettings(d,v,load64(d+32)); }
        [code] if (code== -25) { [tintSettings,d,load64,v] tintSettings(d,load64(d+24),v); }
    }
    [tintReadouts,root] tintReadouts(root);
    [tintShow,root] return tintShow(root);
}

unverified proc tintWindow(owner) uses [tintUI,tintBeginEdit,docWidth,docHeight,memAlloc,tintEndPanel,tintFit,msg,classOf,dimension,msgV,vec,msg1,ns,matteTint,matteList,tr,load64,tintBuild,tintInk,state,tintUpdate,revision,floodQueue,tintReadouts,tintShow,tintNote] {
    [tintUI] if (tintUI[0]) { [] return 0; }
    [tintBeginEdit,owner] var draft = tintBeginEdit(owner);
    [draft] if (!draft) { [] return 0; }
    [tintUI,draft] tintUI[0] = draft;
    [tintUI,owner] tintUI[1] = owner;
    [tintUI,docWidth,docHeight] tintUI[3] = (docWidth()>docHeight() ? docWidth() : docHeight())/150+1;
    [tintUI] tintUI[5] = 1;
    [tintUI] tintUI[8] = 1;
    [tintUI,memAlloc] tintUI[19] = memAlloc(526*432*4);
    [tintUI] if (!tintUI[19]) { [tintEndPanel] return tintEndPanel(); }
    [tintFit] tintFit();
    [msg,classOf] var screen = msg(classOf("NSScreen"),"mainScreen");
    [dimension,screen] var width = dimension(screen,"visibleFrame",2);
    [dimension,screen] var height = dimension(screen,"visibleFrame",3);
    [height] var h = height>0 && height<620 ? height-40 : 580;
    [width,h] if (width>0 && width<h*860/580+10) { [width] h = (width-10)*580/860; }
    [h] if (h<300) { [] h = 300; }
    [tintUI,h] tintUI[21] = 860*h/580;
    [tintUI,h] tintUI[22] = h;
    [msgV,msg,classOf,vec,tintUI,h] var window = msgV(msg(classOf("NSPanel"),"alloc"),"initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,tintUI[21],h));
    [window] if (!window) { [tintEndPanel] return tintEndPanel(); }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [matteTint,matteList,owner] var row = matteTint(matteList(owner));
    [msg1,window,ns,row,tr,load64] msg1(window,"setTitle:",ns(!row ? tr("新增上色遮罩","Add Colorize Mask") :
        load64(row+8) ? tr("編輯上色遮罩","Edit Colorize Mask") : tr("編輯上色遮罩 · 已停用","Edit Colorize Mask · Disabled")));
    [msg,window] var root = msg(window,"contentView");
    [h] if (h!=580) { [msgV,root,vec] msgV(root,"setBoundsSize:",0,0,0,0,vec(860,580,0,0)); }
    [tintBuild,root] if (!tintBuild(root)) { [tintEndPanel] return tintEndPanel(); }
    [tintInk,root,state] tintInk(root,state[1]);
    [row] if (row) { [tintUI,tintUpdate,draft,revision,floodQueue] tintUI[6] = tintUpdate(draft,revision[0],floodQueue[0])!=0; }
    [tintReadouts,root] tintReadouts(root);
    [tintShow,root] if (!tintShow(root)) { [tintEndPanel] return tintEndPanel(); }
    [row,tintUI] if (row && !tintUI[6]) { [tintNote,root,tr] tintNote(root,tr("無法計算預覽，請再按「更新預覽」。","Could not calculate the fill. Try Update preview again."),1); }
    [window] return window;
}

// Consume only events for the editor. No main-window key command or
// document mouse event may run while a draft borrows the layer plane.
unverified proc tintDispatch(window,root,event) uses [msg,msg1,host,tintUI,tintRespond,dimension,tintZoom,tintReadouts,tintShow,tintPointer,tintPending] {
    [msg,event] var type = msg(event,"type");
    [type,msg,event] if (type==13 && !msg(event,"window")) { [msg1,host,event] msg1(host[0],"sendEvent:",event); [] return 1; }
    [msg,event,window] if (msg(event,"window")!=window) { [] return 1; }
    [type] if (type==10 || type==11) {
        [msg,event] var key = msg(event,"keyCode");
        [key] if (key==49) { [tintUI,type] tintUI[20] = type==10; [] return 1; }
        [type] if (type==10) {
            [key] if (key==53) { [] return 0; }
            [key] if (key==36 || key==76) { [tintRespond,root] return tintRespond(root,7); }
            [msg,event] if (msg(event,"modifierFlags")/1048576%2) {
                [key,msg,event] if (key==6 && !msg(event,"isARepeat")) { [tintRespond,root] return tintRespond(root,5); }
                [key] if (key==24 || key==27 || key==29) { [tintRespond,root,key] return tintRespond(root,key==24 ? 11 : key==27 ? 10 : 12); }
                [] return 1;
            }
        }
    }
    [type] if (type==1 || type==2 || type==3 || type==4 || type==6 || type==7 || type==22) {
        [dimension,event,tintUI] var x = dimension(event,"locationInWindow",0)*860/tintUI[21]-18;
        [dimension,event,tintUI] var y = 525-dimension(event,"locationInWindow",1)*580/tintUI[22];
        [tintUI,x,y] if (tintUI[12] || (x>=0 && y>=0 && x<526 && y<432)) {
            [type] if (type==22) {
                [dimension,event] var dy = dimension(event,"scrollingDeltaY",0);
                [msg,event] if (msg(event,"hasPreciseScrollingDeltas")) {
                    [msg,event] if (msg(event,"momentumPhase")) { [] return 1; }
                    [msg,event,dy,tintUI] if (msg(event,"phase")==1 || dy*tintUI[23]<0) { [tintUI] tintUI[23] = 0; }
                    [tintUI,dy] tintUI[23] = tintUI[23]+dy;
                    [tintUI] if (tintUI[23]<28 && tintUI[23]> -28) { [] return 1; }
                    [tintUI] dy = tintUI[23];
                    [tintUI] tintUI[23] = 0;
                }
                [tintUI,dy,tintZoom,x,y] if (!tintUI[12] && dy && tintZoom(dy>0 ? 11 : 10,x,y)) { [tintReadouts,root] tintReadouts(root); [tintShow,root] return tintShow(root); }
                [] return 1;
            }
            [tintPointer,root,type,x,y,tintUI,msg,event] return tintPointer(root,type,x,y,tintUI[20],msg(event,"modifierFlags")/524288%2);
        }
    }
    [msg1,window,event] msg1(window,"sendEvent:",event);
    [tintPending,root] return tintPending(root);
}
// VoiceOver and other accessibility actions can invoke an NSControl
// directly, without an NSEvent. Also consume the target on idle turns.
unverified proc tintPending(root) uses [msg1,msg,tintRespond] {
    [msg1,root] var sink = msg1(root,"viewWithTag:",99);
    [msg,sink] var code = msg(sink,"integerValue");
    [code] if (!code) { [] return 1; }
    [msg1,sink] msg1(sink,"setIntegerValue:",0);
    [tintRespond,root,code] return tintRespond(root,code);
}
unverified proc tintModal(window) uses [msg,host,msg1,load64,symbol,classOf,tintLive,msg4,tintDispatch,msgV,qvec,tintPending] {
    [msg,window] var root = msg(window,"contentView");
    [msg,window] msg(window,"center");
    [host] var app = host[0];
    [msg1,app,window] var session = msg1(app,"beginModalSessionForWindow:",window);
    [session] if (!session) { [] return 0; }
    [msg1,window] msg1(window,"makeKeyAndOrderFront:",0);
    [load64,symbol] var mode = load64(symbol("NSModalPanelRunLoopMode"));
    [] var result = 1;
    [result,tintLive] while (result==1 && tintLive()) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg,window] msg(window,"displayIfNeeded");
        [msgV,classOf,qvec] var until = msgV(classOf("NSDate"),"dateWithTimeIntervalSinceNow:",0,0,0,0,qvec(24,0,0,0));
        [msg4,app,until,mode] var event = msg4(app,"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,until,mode,1);
        [tintPending,root] result = tintPending(root);
        [result,event] if (result==1 && event) { [tintDispatch,window,root,event] result = tintDispatch(window,root,event); }
        [msg,pool] msg(pool,"drain");
    }
    [msg1,app,session] msg1(app,"endModalSession:",session);
    [result] return result==2;
}
unverified proc tintPanel(parent,owner) uses [tintUI,msg,classOf,tintWindow,tintModal,tintEndPanel,tr,msg1,ns,host] {
    [tintUI] if (tintUI[0]) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [tintWindow,owner] var window = tintWindow(owner);
    [] var result = 0;
    [window] if (window) {
        [tintModal,window] result = tintModal(window);
        [msg,window] msg(window,"close");
        [tintEndPanel] tintEndPanel();
    } else {
        [tr] var warning = tr("上色遮罩需要可用的繪圖層及足夠記憶體。請確認遮罩容量或縮小畫布。","Use a paint layer with available mask capacity. Check memory or reduce the canvas size.");
        [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
        [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("無法開啟上色遮罩","Cannot open Colorize Mask")));
        [msg1,alert,ns,warning] msg1(alert,"setInformativeText:",ns(warning));
        [msg,alert] msg(alert,"runModal");
    }
    [parent,host] var target = parent ? parent : host[1];
    [target,msg1,classOf] if (target && !msg1(target,"isKindOfClass:",classOf("NSWindow"))) { [msg,target] target = msg(target,"window"); }
    [msg1,target] msg1(target,"makeKeyAndOrderFront:",0);
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
