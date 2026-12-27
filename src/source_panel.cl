// One window, one private source thumbnail. Never issue IDs, switch the
// active layer or write the layer stack while previewing a candidate.
// 0 cache, 1 revision, 2 destination index (-1 new), 3 destination slot,
// 4 source index, 5/6 offset, 7 include masks, 8 ghost, 9/10 document,
// 11/12 fit, 13/14 panel, 15 drag, 16/17 down, 18/19 starting offset,
// 20 valid, 21/22 master and effects, 23..26 clip, 27/28 translation,
// 29/30 cache key, 31 layer count, 32 initially active slot.
buffer sourceUI[33];

unverified proc sourcePanelEnd() uses [sourceUI,memFree] {
    [sourceUI] if (sourceUI[0]) { [memFree,sourceUI] memFree(sourceUI[0]); }
    [] var i = 0;
    [i] while (i<33) { [sourceUI,i] sourceUI[i] = 0; [i] i = i+1; }
    [] return 0;
}
unverified proc sourcePanelLive() uses [sourceUI,revision,docWidth,docHeight,layerCount,layerSlot,layerActive,cloneLayerKind] {
    [sourceUI,revision,docWidth,docHeight,layerCount,layerSlot,layerActive,cloneLayerKind] return sourceUI[0] && revision[0]==sourceUI[1] && docWidth()==sourceUI[9] && docHeight()==sourceUI[10] &&
        layerCount()==sourceUI[31] && layerSlot(layerActive())==sourceUI[32] &&
        (sourceUI[2]<0 || (layerSlot(sourceUI[2])==sourceUI[3] && cloneLayerKind(sourceUI[3])));
}
unverified proc sourceAllowed(i) uses [layerSlot,cloneLayerAccept,sourceUI,cloneLayerPack] {
    [layerSlot,i] var p = layerSlot(i);
    [p,cloneLayerAccept,sourceUI,cloneLayerPack] return p>=0 && cloneLayerAccept(sourceUI[3],p,cloneLayerPack(0,0,0));
}
unverified proc sourcePanelStart(index) uses [layerSlot,sourceUI,cloneLayerKind,layerCount,validExtent,docWidth,docHeight,swapVerifyLayers,memAlloc,revision,layerActive,cloneLayerOffset,cloneLayerSource,sourceAllowed] {
    [layerSlot,index] var p = layerSlot(index);
    [sourceUI,index,cloneLayerKind,p,layerCount,validExtent,docWidth,docHeight,swapVerifyLayers] if (sourceUI[0] || index< -1 || (index>=0 && !cloneLayerKind(p)) || layerCount()<1 ||
        !validExtent(docWidth(),docHeight()) || !swapVerifyLayers()) { [] return 0; }
    [sourceUI,memAlloc] sourceUI[0] = memAlloc(480*320*4);
    [sourceUI] if (!sourceUI[0]) { [] return 0; }
    [sourceUI,revision] sourceUI[1] = revision[0];
    [sourceUI,index] sourceUI[2] = index;
    [sourceUI,p] sourceUI[3] = p;
    [sourceUI] sourceUI[4] = -1;
    [sourceUI] sourceUI[8] = 1;
    [docWidth] var w = docWidth();
    [docHeight] var h = docHeight();
    [sourceUI,w] sourceUI[9] = w;
    [sourceUI,h] sourceUI[10] = h;
    [w,h] var dw = w*320>h*480 ? 480 : (w*320+h/2)/h;
    [w,h] var dh = w*320>h*480 ? (h*480+w/2)/w : 320;
    [sourceUI,dw] sourceUI[11] = dw ? dw : 1;
    [sourceUI,dh] sourceUI[12] = dh ? dh : 1;
    [sourceUI] sourceUI[29] = -1;
    [sourceUI,layerCount] sourceUI[31] = layerCount();
    [sourceUI,layerSlot,layerActive] sourceUI[32] = layerSlot(layerActive());
    [index] if (index>=0) {
        [cloneLayerOffset,p] var d = cloneLayerOffset(p);
        [sourceUI,d] sourceUI[5] = d%32768-16384;
        [sourceUI,d] sourceUI[6] = d/32768%32768-16384;
        [sourceUI,d] sourceUI[7] = d>=1073741824;
        [cloneLayerSource,index] var old = cloneLayerSource(index);
        [sourceAllowed,old] if (sourceAllowed(old)) { [sourceUI,old] sourceUI[4] = old; }
    } else {
        [layerActive] var src = layerActive();
        [sourceAllowed,src] if (!sourceAllowed(src)) {
            [layerCount] src = layerCount()-1;
            [src,sourceAllowed] while (src>=0 && !sourceAllowed(src)) { [src] src = src-1; }
        }
        [sourceUI,src] sourceUI[4] = src;
    }
    [] return 1;
}
// Resolve the chain once per source, intersecting the valid extent at
// every hop. Inverse offsets alone would expose previously cropped ink.
unverified proc sourceResolve(p,effects) uses [sourceUI,layerCount,cloneLayerKind,cloneLayerOffset,cloneLayerTarget,slotFilter] {
    [sourceUI] var w = sourceUI[9];
    [sourceUI] var h = sourceUI[10];
    [] var left = 0;
    [] var top = 0;
    [w] var right = w;
    [h] var bottom = h;
    [] var tx = 0;
    [] var ty = 0;
    [layerCount] var n = layerCount();
    [cloneLayerKind,p] while (cloneLayerKind(p)) {
        [effects,n] if (effects || n<1) { [] return 0; }
        [cloneLayerOffset,p] var d = cloneLayerOffset(p);
        [tx,d] tx = tx+d%32768-16384;
        [ty,d] ty = ty+d/32768%32768-16384;
        [tx,left] if (tx>left) { [tx] left = tx; }
        [ty,top] if (ty>top) { [ty] top = ty; }
        [tx,w,right] if (tx+w<right) { [tx,w] right = tx+w; }
        [ty,h,bottom] if (ty+h<bottom) { [ty,h] bottom = ty+h; }
        [d] effects = d>=1073741824;
        [cloneLayerTarget,p] p = cloneLayerTarget(p);
        [n] n = n-1;
    }
    [p,slotFilter] if (p<0 || slotFilter(p)) { [] return 0; }
    [sourceUI,p] sourceUI[21] = p;
    [sourceUI,effects] sourceUI[22] = effects;
    [sourceUI,left] sourceUI[23] = left;
    [sourceUI,top] sourceUI[24] = top;
    [sourceUI,right] sourceUI[25] = right;
    [sourceUI,bottom] sourceUI[26] = bottom;
    [sourceUI,tx] sourceUI[27] = tx;
    [sourceUI,ty] sourceUI[28] = ty;
    [] return 1;
}
unverified proc sourceSample(x,y) uses [sourceUI,cloneLayerInk,tilePixel] {
    [sourceUI,x,y] if (!sourceUI[0] || x<sourceUI[23] || y<sourceUI[24] || x>=sourceUI[25] || y>=sourceUI[26]) { [] return 0; }
    [y,sourceUI,x] var at = 4*((y-sourceUI[28])*sourceUI[9]+x-sourceUI[27]);
    [sourceUI] var p = sourceUI[21];
    [sourceUI,cloneLayerInk,p,at,tilePixel] return sourceUI[22] ? cloneLayerInk(p,at) : tilePixel(p,at);
}
unverified proc sourceThumbnail() uses [sourceUI,layerSlot,cloneLayerAccept,cloneLayerPack,sourceResolve,store32,sourceSample] {
    [sourceUI] var src = sourceUI[4];
    [sourceUI] var mask = sourceUI[7];
    [layerSlot,src] var p = layerSlot(src);
    [cloneLayerAccept,sourceUI,p,cloneLayerPack,mask] if (!cloneLayerAccept(sourceUI[3],p,cloneLayerPack(0,0,mask))) { [] return 0; }
    [src,sourceUI,mask] if (src==sourceUI[29] && mask==sourceUI[30]) { [] return 1; }
    [sourceResolve,p,mask] if (!sourceResolve(p,mask)) { [] return 0; }
    [sourceUI] var w = sourceUI[11];
    [sourceUI] var h = sourceUI[12];
    [] var y = 0;
    [y,h] while (y<h) {
        [y,sourceUI,h] var sy = (2*y+1)*sourceUI[10]/(2*h);
        [] var x = 0;
        [x,w] while (x<w) {
            [x,sourceUI,w] var sx = (2*x+1)*sourceUI[9]/(2*w);
            [store32,sourceUI,y,w,x,sourceSample,sx,sy] store32(sourceUI[0],4*(y*w+x),sourceSample(sx,sy));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [sourceUI,src] sourceUI[29] = src;
    [sourceUI,mask] sourceUI[30] = mask;
    [] return 1;
}
unverified proc sourceScale(delta,n,d) uses [] {
    [delta,n,d] return (delta*n+(delta<0 ? 0-d/2 : d/2))/d;
}
// Dragging translates a cached thumbnail. On release, sample document
// coordinates directly so even a one-pixel move has the right phase.
unverified proc sourceFrame(root) uses [sourceUI,memAlloc,sourceScale,load32,sourceSample,clipOver,brushMix,store32,fxPaper,fillBitmap,msg1,fillWidget] {
    [sourceUI] var w = sourceUI[11];
    [sourceUI] var h = sourceUI[12];
    [memAlloc,w,h] var out = memAlloc(w*h*4);
    [out] if (!out) { [] return 0; }
    [sourceUI] var dx = sourceUI[5];
    [sourceUI] var dy = sourceUI[6];
    [sourceScale,dx,w,sourceUI] var u = sourceScale(dx,w,sourceUI[9]);
    [sourceScale,dy,h,sourceUI] var v = sourceScale(dy,h,sourceUI[10]);
    [sourceUI,dx,dy] var quick = sourceUI[15] || (!dx && !dy);
    [sourceUI,dx,dy] var ghost = sourceUI[8] && (dx || dy);
    [] var y = 0;
    [y,h] while (y<h) {
        [y,sourceUI,h,dy] var sy = (2*y+1)*sourceUI[10]/(2*h)-dy;
        [] var x = 0;
        [x,w] while (x<w) {
            [] var color = 0;
            [y,w,x] var at = 4*(y*w+x);
            [sourceUI] if (sourceUI[20]) {
                [quick] if (quick) {
                    [x,u,y,v,w,h] if (x>=u && y>=v && x-u<w && y-v<h) { [load32,sourceUI,y,v,w,x,u] color = load32(sourceUI[0],4*((y-v)*w+x-u)); }
                } else { [sourceSample,x,sourceUI,w,dx,sy] color = sourceSample((2*x+1)*sourceUI[9]/(2*w)-dx,sy); }
                [ghost,color] if (ghost && color<4278190080) {
                    [load32,sourceUI,at] var prior = load32(sourceUI[0],at);
                    [prior] if (prior) { [clipOver,brushMix,prior,color] color = clipOver(brushMix(0,prior,62),color); }
                }
            }
            [store32,out,at,fxPaper,color,x,y] store32(out,at,fxPaper(color,x,y));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [fillBitmap,out,w,h] var image = fillBitmap(out,w,h);
    [msg1,fillWidget,root,image] msg1(fillWidget(root,30),"setImage:",image);
    [image] return image!=0;
}


unverified proc sourceMenu(root) uses [fillPopup,tr,msg1,msg,ns,layerCount,layerSlot,generatedKind,sourceUI,slotFilter,sourceAllowed,capture,num,put,finish,layerName] {
    [fillPopup,root,tr] var menu = fillPopup(root,1,516,382,297,tr("來源圖層","Source layer"));
    [menu] if (!menu) { [] return 0; }
    [msg1,menu] msg1(menu,"setAutoenablesItems:",0);
    [msg1,msg,menu] msg1(msg(menu,"cell"),"setLineBreakMode:",4);
    [msg1,menu,ns,tr] msg1(menu,"addItemWithTitle:",ns(tr("選擇來源圖層…","Choose a source layer…")));
    [msg1,menu] msg1(msg1(menu,"itemAtIndex:",0),"setEnabled:",0);
    [layerCount] var n = layerCount();
    [] var available = 0;
    [n] var i = n;
    [i] while (i) {
        [i] i = i-1;
        [layerSlot,i] var p = layerSlot(i);
        [generatedKind,p] var kind = generatedKind(p);
        [p,sourceUI,slotFilter] var allowed = p!=sourceUI[3] && !slotFilter(p);
        [allowed,kind] if (allowed && kind!=1) { [] available = 1; }
        // For large stacks, defer long chain checks to the selection
        // change. Always validate the candidate again before applying.
        [allowed,kind,n] if (allowed && kind==1 && n<=256) { [sourceAllowed,i] allowed = sourceAllowed(i); }
        [capture] capture(); [num,i] num(i+1); [put] put("    ");
        [kind] if (kind==1) { [put,tr] put(tr("連動 · ","Clone · ")); }
        [kind] if (kind==2) { [put,tr] put(tr("檔案 · ","File · ")); }
        [kind] if (kind==3) { [put,tr] put(tr("填充 · ","Fill · ")); }
        [msg1,ns,finish,layerName,i] var title = msg1(ns(finish()),"stringByAppendingString:",layerName(i));
        [msg1,menu,title] msg1(menu,"addItemWithTitle:",title);
        [msg1,menu,n,i] var item = msg1(menu,"itemAtIndex:",n-i);
        [msg1,item,allowed] msg1(item,"setEnabled:",allowed);
        [msg1,item,title] msg1(item,"setToolTip:",title);
    }
    [msg1,menu,sourceUI,n] msg1(menu,"selectItemAtIndex:",sourceUI[4]<0 ? 0 : n-sourceUI[4]);
    [msg1,menu,available] msg1(menu,"setEnabled:",available);
    [menu] return menu;
}
unverified proc sourceBuild(root) uses [msg,msgV,classOf,vec,msg1,dynControl,ns,tr,sourceMenu,tintTitle,capture,num,docWidth,put,docHeight,dynCaption,finish,tintToggle,fillField,matteButton,dynButton,sourceUI,tintTargets,fillWidget] {
    [msg,msgV,classOf,vec] var image = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(18,90,480,320)),"autorelease");
    [msg1,image] msg1(image,"setImageScaling:",2);
    [msg1,image] msg1(image,"setWantsLayer:",1);
    [msg,image] var layer = msg(image,"layer");
    [msgV,layer,vec] msgV(layer,"setCornerRadius:",0,0,0,0,vec(9,0,0,0));
    [msg1,layer] msg1(layer,"setMasksToBounds:",1);
    [msg1,layer,msg,classOf] msg1(layer,"setBackgroundColor:",msg(msg(classOf("NSColor"),"textBackgroundColor"),"CGColor"));
    [dynControl,root,image,ns,tr,sourceMenu] if (!dynControl(root,image,30,ns(tr("拖曳移動連動圖層","Drag to move the clone"))) || !sourceMenu(root)) { [] return 0; }
    [tintTitle,root,tr] tintTitle(root,18,423,tr("位置預覽","Position preview"));
    [capture] capture(); [num,docWidth] num(docWidth()); [put] put(" × "); [num,docHeight] num(docHeight()); [put] put(" px");
    [dynCaption,root,finish] var dims = dynCaption(root,35,307,422,191,0,finish());
    [msg1,dims] msg1(dims,"setAlignment:",2);
    [tintTitle,root,tr] tintTitle(root,519,423,tr("來源圖層","Source layer"));
    [tintToggle,root,tr] tintToggle(root,2,519,349,292,tr("包含來源遮罩","Include source masks"));
    [dynCaption,root] dynCaption(root,32,520,323,290,0,"");
    [tintTitle,root,tr] tintTitle(root,519,280,tr("位移（像素）","Offset in pixels"));
    [] var i = 0;
    [i] while (i<2) {
        [i] var y = 239-39*i;
        [i,tr] var title = i ? tr("垂直 Y","Vertical Y") : tr("水平 X","Horizontal X");
        [dynCaption,root,i,y,title] dynCaption(root,36+i,520,y+2,92,0,title);
        [fillField,root,i,y,title] if (!fillField(root,-20-i,614,y,100,title)) { [] return 0; }
        [msg1,fillWidget,root,i] msg1(fillWidget(root,-20-i),"setAlignment:",2);
        [] var j = 0;
        [j] while (j<2) {
            [matteButton,root,i,j,y] var b = matteButton(root,8+2*i+j,718+47*j,y-4,49,j ? "+" : "−");
            [i,j,tr] var action = i ? (j ? tr("向下移一像素","Move down one pixel") : tr("向上移一像素","Move up one pixel")) :
                j ? tr("向右移一像素","Move right one pixel") : tr("向左移一像素","Move left one pixel");
            [msg1,b,ns,action] msg1(b,"setAccessibilityLabel:",ns(action));
            [msg1,b,ns,action] msg1(b,"setToolTip:",ns(action));
            [j] j = j+1;
        }
        [i] i = i+1;
    }
    [matteButton,root,tr] matteButton(root,4,512,151,141,tr("位移歸零","Reset offset"));
    [matteButton,root,tr] matteButton(root,5,654,151,162,tr("更新預覽","Preview"));
    [tintToggle,root,tr] tintToggle(root,3,519,113,293,tr("淡顯來源原位","Show source as a guide"));
    [dynCaption,root,tr] dynCaption(root,34,520,88,290,0,tr("輔助影像只在預覽中顯示。","The faint guide stays in this preview."));
    [dynCaption,root] dynCaption(root,31,18,53,794,0,"");
    [dynCaption,root,tr] dynCaption(root,33,18,17,492,0,tr("在預覽中拖曳移動，按住 Shift 可限制為單一方向。","Drag in the preview to move. Hold Shift to constrain to one axis."));
    [dynButton,root,tr,sourceUI] if (!dynButton(root,6,550,126,tr("取消","Cancel")) ||
        !dynButton(root,7,680,136,sourceUI[2]<0 ? tr("建立連動","Create clone") : tr("套用","Apply"))) { [] return 0; }
    [tintTargets,root] return tintTargets(root);
}
unverified proc sourceStatus(root) uses [sourceUI,layerSlot,cloneLayerTarget,cloneLayerOffset,cloneLayerPack,msg1,fillWidget,tintNote,tr,msg] {
    [sourceUI] var dx = sourceUI[5];
    [sourceUI] var dy = sourceUI[6];
    [sourceUI] var missing = sourceUI[4]<0;
    [sourceUI] var valid = sourceUI[20];
    [layerSlot,sourceUI] var p = layerSlot(sourceUI[4]);
    [valid,sourceUI,p,cloneLayerTarget,cloneLayerOffset,cloneLayerPack,dx,dy] var same = valid && sourceUI[2]>=0 && p==cloneLayerTarget(sourceUI[3]) &&
        cloneLayerOffset(sourceUI[3])==cloneLayerPack(dx,dy,sourceUI[7]);
    [msg1,fillWidget,root,valid] msg1(fillWidget(root,7),"setEnabled:",valid);
    [missing] if (missing) {
        [msg,fillWidget,root] if (!msg(fillWidget(root,1),"isEnabled")) {
            [tintNote,root,tr] return tintNote(root,tr("沒有可用的來源。請先取消並建立繪圖層，再重新設定連動。",
                "No source is available. Cancel and add a paint layer before linking."),1);
        }
        [sourceUI] if (sourceUI[2]>=0) { [tintNote,root,tr] return tintNote(root,tr("來源已失效。請選擇新來源以重新連動，或取消以保留原設定。",
            "Source unavailable. Choose a replacement or cancel to keep the existing link."),1); }
        [tintNote,root,tr] return tintNote(root,tr("請選擇可用的來源。調整圖層和來源失效的連動圖層無法使用。",
            "Choose a valid source. Adjustment layers and broken links are unavailable."),1);
    }
    [valid] if (!valid) { [tintNote,root,tr] return tintNote(root,tr("此來源會造成循環、來源失效或不支援的連動。請改選其他圖層。",
        "This link is circular, broken or unsupported. Choose another layer."),1); }
    [dx,sourceUI,dy] if (dx>=sourceUI[9] || dx<=0-sourceUI[9] || dy>=sourceUI[10] || dy<=0-sourceUI[10]) {
        [tintNote,root,tr] return tintNote(root,tr("連動圖層完全在畫布外，請調整位移或歸零。","The clone is outside the canvas. Change or reset the offset."),1);
    }
    [same] if (same) { [tintNote,root,tr] return tintNote(root,tr("目前與原設定相同。變更來源、遮罩或位移後即可套用。","No changes yet. Adjust the source, masks or offset to apply."),0); }
    [tintNote,root,tr] return tintNote(root,tr("來源內容變更時會同步更新。連動圖層保留獨立的不透明度與混合模式。",
        "Source edits update the clone. Its opacity and blend mode remain independent."),0);
}
unverified proc sourceRefresh(root) uses [sourcePanelLive,sourceUI,cloneLayerKind,layerSlot,msg1,fillWidget,ns,tr,sourceThumbnail,sourceStatus,sourceFrame,tintNote,fillNumber] {
    [sourcePanelLive] if (!sourcePanelLive()) { [] return 0; }
    [sourceUI] var src = sourceUI[4];
    [cloneLayerKind,layerSlot,src] var chain = cloneLayerKind(layerSlot(src));
    [chain] if (chain) { [sourceUI] sourceUI[7] = 0; }
    [msg1,fillWidget,root,sourceUI] msg1(fillWidget(root,2),"setState:",sourceUI[7]);
    [msg1,fillWidget,root,src,chain] msg1(fillWidget(root,2),"setEnabled:",src>=0 && !chain);
    [msg1,fillWidget,root,sourceUI] msg1(fillWidget(root,3),"setState:",sourceUI[8]);
    [msg1,fillWidget,root,ns,src,tr,chain] msg1(fillWidget(root,32),"setStringValue:",ns(src<0 ? tr("請先選擇來源圖層。","Select a source layer first.") :
        chain ? tr("連動來源僅能取用內容。","A clone source supplies its content only.") :
        tr("勾選後套用來源的遮罩與效果。","Enable to use the source’s masks and effects.")));
    [msg1,fillWidget,root,src] msg1(fillWidget(root,-20),"setEnabled:",src>=0);
    [msg1,fillWidget,root,src] msg1(fillWidget(root,-21),"setEnabled:",src>=0);
    [] var tag = 3;
    [tag] while (tag<=11) {
        [tag] if (tag!=6 && tag!=7) { [msg1,fillWidget,root,tag,src] msg1(fillWidget(root,tag),"setEnabled:",src>=0); }
        [tag] tag = tag+1;
    }
    [fillWidget,root,sourceUI,fillNumber] fillNumber(fillWidget(root,-20),sourceUI[5]);
    [fillWidget,root,sourceUI,fillNumber] fillNumber(fillWidget(root,-21),sourceUI[6]);
    [sourceUI,sourceThumbnail] sourceUI[20] = sourceThumbnail();
    [sourceStatus,root] sourceStatus(root);
    [sourceFrame,root] if (!sourceFrame(root)) {
        [msg1,fillWidget,root] msg1(fillWidget(root,7),"setEnabled:",0);
        [tintNote,root,tr] return tintNote(root,tr("無法建立預覽，請重試或取消。","Preview unavailable. Try again or cancel."),1);
    }
    [] return 1;
}
unverified proc sourceWindow(index) uses [sourcePanelStart,msg,classOf,dimension,sourceUI,msgV,vec,sourcePanelEnd,msg1,ns,tr,sourceBuild,sourceRefresh,fillWidget] {
    [sourcePanelStart,index] if (!sourcePanelStart(index)) { [] return 0; }
    [msg,classOf] var screen = msg(classOf("NSScreen"),"mainScreen");
    [dimension,screen] var width = dimension(screen,"visibleFrame",2);
    [dimension,screen] var height = dimension(screen,"visibleFrame",3);
    [height] var h = height>0 && height<502 ? height-40 : 462;
    [width,h] if (width>0 && width<h*828/462+10) { [width] h = (width-10)*462/828; }
    [h] if (h<260) { [] h = 260; }
    [sourceUI,h] sourceUI[13] = h*828/462;
    [sourceUI,h] sourceUI[14] = h;
    [msgV,msg,classOf,vec,sourceUI,h] var window = msgV(msg(classOf("NSPanel"),"alloc"),"initWithContentRect:styleMask:backing:defer:",1,2,0,0,vec(0,0,sourceUI[13],h));
    [window] if (!window) { [sourcePanelEnd] return sourcePanelEnd(); }
    [msg1,window] msg1(window,"setReleasedWhenClosed:",0);
    [msg,window] msg(window,"autorelease");
    [msg1,window,classOf,ns] msg1(window,"setAppearance:",msg1(classOf("NSAppearance"),"appearanceNamed:",ns("NSAppearanceNameDarkAqua")));
    [msg1,window,ns,index,tr] msg1(window,"setTitle:",ns(index<0 ? tr("新增連動圖層","New Clone Layer") : tr("編輯連動圖層","Edit Clone Layer")));
    [msg,window] var root = msg(window,"contentView");
    [h] if (h!=462) { [msgV,root,vec] msgV(root,"setBoundsSize:",0,0,0,0,vec(828,462,0,0)); }
    [sourceBuild,root,sourceRefresh] if (!sourceBuild(root) || !sourceRefresh(root)) { [sourcePanelEnd] return sourcePanelEnd(); }
    [msg1,window,fillWidget,root] msg1(window,"setInitialFirstResponder:",fillWidget(root,1));
    [window] return window;
}

unverified proc sourceLimit(n) uses [] {
    [n] return n< -15360 ? -15360 : n>15360 ? 15360 : n;
}
// 0 cancel, 1 continue editing, 2 successfully committed.
unverified proc sourceRespond(root,code) uses [sourcePanelLive,matteParseNumber,fillWidget,msg,layerCount,layerSlot,cloneLayerKind,cloneLayerPack,msg1,sourceUI,tintNote,tr,sourceLimit,cloneLayerAccept,sourceRefresh,cloneLayerTarget,cloneLayerOffset,cloneLayerAdd,cloneLayerSet] {
    [root,sourcePanelLive,code] if (!root || !sourcePanelLive() || code==6) { [] return 0; }
    [code] if ((code<1 || code>11) && code!= -20 && code!= -21) { [] return 1; }
    [code,matteParseNumber,fillWidget,root] var x = code==4 ? 0 : matteParseNumber(fillWidget(root,-20));
    [code,matteParseNumber,fillWidget,root] var y = code==4 ? 0 : matteParseNumber(fillWidget(root,-21));
    [msg,fillWidget,root] var selected = msg(fillWidget(root,1),"indexOfSelectedItem");
    [selected,layerCount] var src = selected>0 ? layerCount()-selected : -1;
    [layerSlot,src] var p = layerSlot(src);
    [cloneLayerKind,p,msg,fillWidget,root] var mask = !cloneLayerKind(p) && msg(fillWidget(root,2),"state")==1;
    [cloneLayerPack,x,y,mask] if (!cloneLayerPack(x,y,mask)) {
        [msg1,fillWidget,root,sourceUI,layerCount] msg1(fillWidget(root,1),"selectItemAtIndex:",sourceUI[4]<0 ? 0 : layerCount()-sourceUI[4]);
        [msg1,fillWidget,root,sourceUI] msg1(fillWidget(root,2),"setState:",sourceUI[7]);
        [msg1,fillWidget,root,sourceUI] msg1(fillWidget(root,3),"setState:",sourceUI[8]);
        [tintNote,root,tr] return tintNote(root,tr("水平與垂直位移需為 −15360 至 15360 之間的整數。","Enter a whole offset from −15360 to 15360 for each axis."),1);
    }
    [code] if (code==8 || code==9) { [sourceLimit,x,code] x = sourceLimit(x+(code==8 ? -1 : 1)); }
    [code] if (code==10 || code==11) { [sourceLimit,y,code] y = sourceLimit(y+(code==10 ? -1 : 1)); }
    [sourceUI,src] sourceUI[4] = src;
    [sourceUI,x] sourceUI[5] = x;
    [sourceUI,y] sourceUI[6] = y;
    [sourceUI,mask] sourceUI[7] = mask;
    [sourceUI,msg,fillWidget,root] sourceUI[8] = msg(fillWidget(root,3),"state")==1;
    [cloneLayerPack,x,y,mask] var params = cloneLayerPack(x,y,mask);
    [code,cloneLayerAccept,sourceUI,p,params] if (code!=7 || !cloneLayerAccept(sourceUI[3],p,params)) { [sourceRefresh,root] return sourceRefresh(root); }
    [sourceUI] var index = sourceUI[2];
    [index,p,cloneLayerTarget,sourceUI,params,cloneLayerOffset] if (index>=0 && p==cloneLayerTarget(sourceUI[3]) && params==cloneLayerOffset(sourceUI[3])) { [sourceRefresh,root] return sourceRefresh(root); }
    [index,cloneLayerAdd,src,x,y,mask,cloneLayerSet] var ok = index<0 ? cloneLayerAdd(src,x,y,mask) : cloneLayerSet(index,src,x,y,mask);
    [ok] if (ok) { [] return 2; }
    [sourcePanelLive] if (!sourcePanelLive()) { [] return 0; }
    [tintNote,root,tr] return tintNote(root,tr("無法套用連動設定。請檢查來源和可用記憶體。","Could not apply the link. Check the source and available memory."),1);
}
// Coordinates are in preview points with a top-left origin. Keep the
// starting offset, so rounding cannot drift as drag events accumulate.
unverified proc sourcePointer(root,type,x,y,shift) uses [sourcePanelLive,matteParseNumber,fillWidget,cloneLayerPack,sourceUI,sourceRespond,sourceLimit,sourceScale,sourceStatus,sourceFrame,fillNumber] {
    [sourcePanelLive] if (!sourcePanelLive()) { [] return 0; }
    [type] if (type==1) {
        [x,y] if (x<0 || y<0 || x>=480 || y>=320) { [] return 1; }
        [matteParseNumber,fillWidget,root] var dx = matteParseNumber(fillWidget(root,-20));
        [matteParseNumber,fillWidget,root] var dy = matteParseNumber(fillWidget(root,-21));
        [cloneLayerPack,dx,dy,sourceUI] if (!cloneLayerPack(dx,dy,0) || dx!=sourceUI[5] || dy!=sourceUI[6]) {
            [sourceRespond,root] if (!sourceRespond(root,5)) { [] return 0; }
            [cloneLayerPack,dx,dy] if (!cloneLayerPack(dx,dy,0)) { [] return 1; }
        }
        [sourceUI] if (!sourceUI[20]) { [] return 1; }
        [sourceUI] sourceUI[15] = 1;
        [sourceUI,x] sourceUI[16] = x;
        [sourceUI,y] sourceUI[17] = y;
        [sourceUI] sourceUI[18] = sourceUI[5];
        [sourceUI] sourceUI[19] = sourceUI[6];
        [] return 1;
    }
    [sourceUI,type] if (!sourceUI[15] || (type!=6 && type!=2)) { [] return 1; }
    [x,sourceUI] var a = x-sourceUI[16];
    [y,sourceUI] var b = y-sourceUI[17];
    [shift] if (shift) {
        [a,b] if ((a<0 ? -a : a)>=(b<0 ? -b : b)) { [] b = 0; }
        else { [] a = 0; }
    }
    [sourceLimit,sourceUI,sourceScale,a] var u = sourceLimit(sourceUI[18]+sourceScale(a,sourceUI[9],sourceUI[11]));
    [sourceLimit,sourceUI,sourceScale,b] var v = sourceLimit(sourceUI[19]+sourceScale(b,sourceUI[10],sourceUI[12]));
    [type,u,sourceUI,v] if (type==6 && u==sourceUI[5] && v==sourceUI[6]) { [] return 1; }
    [sourceUI,type] sourceUI[15] = type==6;
    [sourceUI,u] sourceUI[5] = u;
    [sourceUI,v] sourceUI[6] = v;
    [fillWidget,root,u,fillNumber] fillNumber(fillWidget(root,-20),u);
    [fillWidget,root,v,fillNumber] fillNumber(fillWidget(root,-21),v);
    [sourceStatus,root] sourceStatus(root);
    [sourceFrame,root] return sourceFrame(root);
}
unverified proc sourcePending(root) uses [fillWidget,msg,msg1,sourceRespond] {
    [fillWidget,root] var sink = fillWidget(root,99);
    [msg,sink] var code = msg(sink,"integerValue");
    [code] if (!code) { [] return 1; }
    [msg1,sink] msg1(sink,"setIntegerValue:",0);
    [sourceRespond,root,code] return sourceRespond(root,code);
}
unverified proc sourceDispatch(window,root,event) uses [msg,msg1,host,fillWidget,sourceRespond,dimension,sourceUI,sourcePointer,sourcePending] {
    [msg,event] var type = msg(event,"type");
    [type,msg,event] if (type==13 && !msg(event,"window")) { [msg1,host,event] msg1(host[0],"sendEvent:",event); [] return 1; }
    [msg,event,window] if (msg(event,"window")!=window) { [] return 1; }
    [type] if (type==10) {
        [msg,event] var key = msg(event,"keyCode");
        [key] if (key==53) { [] return 0; }
        [key] if (key==36 || key==76) {
            [msg,fillWidget,root] if (msg(fillWidget(root,-20),"currentEditor") || msg(fillWidget(root,-21),"currentEditor")) {
                [msg1,window] msg1(window,"makeFirstResponder:",0);
                [msg1,fillWidget,root] msg1(fillWidget(root,99),"setIntegerValue:",0);
                [sourceRespond,root] return sourceRespond(root,5);
            }
            [sourceRespond,root] return sourceRespond(root,7);
        }
    }
    [type] if (type==1 || type==2 || type==6) {
        [dimension,event,sourceUI] var x = dimension(event,"locationInWindow",0)*828/sourceUI[13]-18;
        [dimension,event,sourceUI] var y = 409-dimension(event,"locationInWindow",1)*462/sourceUI[14];
        [sourceUI,x,y] if (sourceUI[15] || (x>=0 && y>=0 && x<480 && y<320)) {
            [type] if (type==1) {
                [msg1,window] msg1(window,"makeFirstResponder:",0);
                [msg1,fillWidget,root] msg1(fillWidget(root,99),"setIntegerValue:",0);
            }
            [sourcePointer,root,type,x,y,msg,event] return sourcePointer(root,type,x,y,msg(event,"modifierFlags")/131072%2);
        }
    }
    [msg1,window,event] msg1(window,"sendEvent:",event);
    [sourcePending,root] return sourcePending(root);
}
// Restrict input to this window while borrowing source layers. Controls
// share the private invocation target used by the colorize editor.
unverified proc sourceModal(window) uses [msg,msg1,host,load64,symbol,sourcePanelLive,classOf,msgV,qvec,msg4,sourcePending,sourceDispatch] {
    [msg,window] var root = msg(window,"contentView");
    [msg,window] msg(window,"center");
    [msg1,host,window] var session = msg1(host[0],"beginModalSessionForWindow:",window);
    [session] if (!session) { [] return 0; }
    [msg1,window] msg1(window,"makeKeyAndOrderFront:",0);
    [load64,symbol] var mode = load64(symbol("NSModalPanelRunLoopMode"));
    [] var result = 1;
    [result,sourcePanelLive] while (result==1 && sourcePanelLive()) {
        [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
        [msg,window] msg(window,"displayIfNeeded");
        [msgV,classOf,qvec] var until = msgV(classOf("NSDate"),"dateWithTimeIntervalSinceNow:",0,0,0,0,qvec(24,0,0,0));
        [msg4,host,until,mode] var event = msg4(host[0],"nextEventMatchingMask:untilDate:inMode:dequeue:",-1,until,mode,1);
        [sourcePending,root] result = sourcePending(root);
        [result,event] if (result==1 && event) { [sourceDispatch,window,root,event] result = sourceDispatch(window,root,event); }
        [msg,pool] msg(pool,"drain");
    }
    [msg1,host,session] msg1(host[0],"endModalSession:",session);
    [result] return result==2;
}
unverified proc sourceClonePanel(parent,index) uses [sourceUI,msg,classOf,sourceWindow,sourceModal,sourcePanelEnd,host,msg1] {
    [sourceUI] if (sourceUI[0]) { [] return 0; }
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [sourceWindow,index] var window = sourceWindow(index);
    [] var result = 0;
    [window] if (window) {
        [sourceModal,window] result = sourceModal(window);
        [msg,window] msg(window,"close");
        [sourcePanelEnd] sourcePanelEnd();
        [parent,host] var target = parent ? parent : host[1];
        [target,msg1,classOf] if (target && !msg1(target,"isKindOfClass:",classOf("NSWindow"))) { [msg,target] target = msg(target,"window"); }
        [msg1,target] msg1(target,"makeKeyAndOrderFront:",0);
    }
    [msg,pool] msg(pool,"drain");
    [result] return result;
}
