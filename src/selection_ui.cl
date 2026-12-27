// The selection belongs to the workspace. Menu state and preview textures
// stay separate from the document, layer undo history and exported pixels.
buffer selectionItems[17];
unverified proc installSelectionMenu(bar) uses [menuGroup,menuItem,selectionItems,msg1,msg,classOf,tr] {
    [menuGroup,bar,tr] var group = menuGroup(bar,tr("選取","Select"));
    [msg1,group] msg1(group,"setAutoenablesItems:",0);
    [selectionItems,menuItem,group,tr] selectionItems[0] = menuItem(group,tr("矩形選取  Rectangle","Rectangular Selection"),"r",0,370);
    [selectionItems,menuItem,group,tr] selectionItems[1] = menuItem(group,tr("橢圓選取  Ellipse","Elliptical Selection"),"r",131072,371);
    [selectionItems,menuItem,group,tr] selectionItems[2] = menuItem(group,tr("套索選取  Lasso","Lasso"),"a",0,372);
    [selectionItems,menuItem,group,tr] selectionItems[3] = menuItem(group,tr("魔棒選取相連區域  Magic Wand","Magic Wand"),"w",0,373);
    [selectionItems,menuItem,group,tr] selectionItems[4] = menuItem(group,tr("選取所有相近色  Similar Color","Select Similar Colors"),"w",131072,374);
    [menuItem,group,tr] menuItem(group,tr("設定容差  Tolerance…","Set Tolerance…"),"",0,379);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [selectionItems,menuItem,group,tr] selectionItems[5] = menuItem(group,tr("取代選取範圍  Replace","Replace Selection"),"",0,375);
    [selectionItems,menuItem,group,tr] selectionItems[6] = menuItem(group,tr("加入選取範圍  Add","Add to Selection"),"",0,376);
    [selectionItems,menuItem,group,tr] selectionItems[7] = menuItem(group,tr("減去選取範圍  Subtract","Subtract from Selection"),"",0,377);
    [selectionItems,menuItem,group,tr] selectionItems[8] = menuItem(group,tr("保留交集  Intersect","Intersect with Selection"),"",0,378);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [selectionItems,menuItem,group,tr] selectionItems[10] = menuItem(group,tr("選取圖層非透明像素  Select Opaque","Select Opaque Pixels"),"a",1179648,381);
    [selectionItems,menuItem,group,tr] selectionItems[9] = menuItem(group,tr("反向選取  Invert","Invert Selection"),"i",1179648,380);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [selectionItems,menuItem,group,tr] selectionItems[11] = menuItem(group,tr("羽化選區  Feather…","Feather…"),"",0,382);
    [selectionItems,menuItem,group,tr] selectionItems[12] = menuItem(group,tr("擴大  Grow…","Grow…"),"",0,383);
    [selectionItems,menuItem,group,tr] selectionItems[13] = menuItem(group,tr("縮小  Shrink…","Shrink…"),"",0,384);
    [selectionItems,menuItem,group,tr] selectionItems[14] = menuItem(group,tr("邊框  Border…","Border…"),"",0,385);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [selectionItems,menuItem,group,tr] selectionItems[15] = menuItem(group,tr("復原選取  Undo Selection","Undo Selection"),"z",1572864,386);
    [selectionItems,menuItem,group,tr] selectionItems[16] = menuItem(group,tr("重做選取  Redo Selection","Redo Selection"),"z",1703936,387);
    [] return 1;
}

unverified proc refreshSelectionMenu() uses [selectionItems,marquee,state,msg1,selection,canSelectUndo,canSelectRedo] {
    [] var i = 0;
    [i] while (i<9) {
        [msg1,selectionItems,i,marquee,state] msg1(selectionItems[i],"setState:",
            i<5 ? state[3]==6 && marquee[0]==i : marquee[1]==i-5);
        [i] i = i+1;
    }
    [state] var raster = !state[19];
    [i] while (i<15) {
        [msg1,selectionItems,i,raster,selection] msg1(selectionItems[i],"setEnabled:",raster && (i<11 || selection[0]));
        [i] i = i+1;
    }
    [msg1,selectionItems,raster,canSelectUndo] msg1(selectionItems[15],"setEnabled:",raster && canSelectUndo());
    [msg1,selectionItems,raster,canSelectRedo] msg1(selectionItems[16],"setEnabled:",raster && canSelectRedo());
    [] return 1;
}

unverified proc selectionCommand(tag,w,h) uses [keyEvent,marquee,msg,msg1,msgV,ns,classOf,vec,transformField,transformNumber,uiValue,selectionTolerance,selectionAdjustCommand,tr] {
    [tag] if (tag>=382) { [selectionAdjustCommand,tag] return selectionAdjustCommand(tag); }
    [tag] if (tag<=374) {
        [keyEvent,tag,w,h] return keyEvent(tag<=371 ? 15 : tag==372 ? 0 : 13,
            tag==371 || tag==374 ? 131072 : 0,w,h);
    }
    [tag] if (tag<=378) { [marquee,tag] marquee[1] = tag-375; [] return 1; }
    [tag] if (tag>=380) { [keyEvent,tag,w,h] return keyEvent(tag==380 ? 34 : 0,1179648,w,h); }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("魔棒與相近色選取","Magic Wand and Similar Colors")));
    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("在目前圖層比對顏色與透明度。容差為 0 時只選取完全相同的像素。","Compare color and opacity on the active layer. Use a tolerance of 0 to select exact matches only.")));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,34)),"autorelease");
    [transformField,view,uiValue,selectionTolerance,tr] var field = transformField(view,5,tr("容差  Tolerance（0–255）","Tolerance (0–255)"),uiValue(selectionTolerance(),""));
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,field] var value = transformNumber(field,0,255);
        [value] if (value<=255) { [marquee,value] marquee[2] = value+1; [] return 1; }
        [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("請輸入 0 至 255 的整數。","Enter a whole number from 0 to 255.")));
    }
    [] return 1;
}

// Compare the original and staged selection over the same document crop.
// The two 152-point panes are rendered at 2x. Area sampling preserves faint
// edges when a large selection must be reduced to fit the preview.
unverified proc selectionProofPixels(dst,map,radius) uses [selection,selectionWeight,docWidth,docHeight,uiClamp,load32,store32] {
    [docWidth] var stride = docWidth();
    [uiClamp,selection,radius,stride] var x0 = uiClamp(selection[1]-radius-3,0,stride-1);
    [uiClamp,selection,radius,docHeight] var y0 = uiClamp(selection[2]-radius-3,0,docHeight()-1);
    [uiClamp,selection,radius,stride,x0] var cols = uiClamp(selection[3]+radius+4,1,stride)-x0;
    [uiClamp,selection,radius,docHeight,y0] var rows = uiClamp(selection[4]+radius+4,1,docHeight())-y0;
    [cols,rows] var span = cols>rows ? cols : rows;
    [uiClamp,cols,span] var w = uiClamp((304*cols+span/2)/span,1,304);
    [uiClamp,rows,span] var h = uiClamp((304*rows+span/2)/span,1,304);
    [w,h] var origin = (304-w)/2+(304-h)/2*640;
    [] var any = 0;
    [] var y = 0;
    [y,h] while (y<h) {
        [y0,y,rows,h] var top = y0+y*rows/h;
        [y0,y,rows,h] var bottom = y0+(y+1)*rows/h;
        [top,bottom] if (top==bottom) { [top] bottom = top+1; }
        [] var x = 0;
        [x,w] while (x<w) {
            [x0,x,cols,w] var left = x0+x*cols/w;
            [x0,x,cols,w] var right = x0+(x+1)*cols/w;
            [left,right] if (left==right) { [left] right = left+1; }
            [] var before = 0;
            [] var after = 0;
            [top] var row = top;
            [row,bottom] while (row<bottom) {
                [left] var col = left;
                [col,right] while (col<right) {
                    [before,selectionWeight,col,row] before = before+selectionWeight(col,row);
                    [after,map,load32,row,stride,col] after = after+load32(map,row*stride+col)%256;
                    [col] col = col+1;
                }
                [row] row = row+1;
            }
            [after] if (after) { [] any = 1; }
            [right,left,bottom,top] var count = (right-left)*(bottom-top);
            [origin,x,y] var offset = origin+640*y+x;
            [store32,dst,offset,before,count] store32(dst,4*offset,4278190080+65793*((before+count/2)/count));
            [store32,dst,offset,after,count] store32(dst,4*(offset+336),4278190080+65793*((after+count/2)/count));
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [any] return any ? 1 : 2;
}

// The temporary map is owned by this preview only. No live mask, cache
// revision, document pixels or history entries change before Apply.
unverified proc selectionProof(view,kind,radius) uses [selectAdjustedMap,memAlloc,memFree,selectionProofPixels,snapshot,msg,msgV,msg1,classOf,vec,releaseImage] {
    [selectAdjustedMap,kind,radius] var map = selectAdjustedMap(kind,radius);
    [map] if (!map) { [] return 0; }
    [memAlloc] var bytes = memAlloc(640*304*4);
    [bytes] if (!bytes) { [memFree,map] memFree(map); [] return 0; }
    [selectionProofPixels,bytes,map,radius] var result = selectionProofPixels(bytes,map,radius);
    [memFree,map] memFree(map);
    [snapshot,bytes] var ref = snapshot(bytes,640,304);
    [ref] if (!ref) { [memFree,bytes] memFree(bytes); [] return 0; }
    [msgV,msg,classOf,ref,vec] var image = msgV(msg(classOf("NSImage"),"alloc"),"initWithCGImage:size:",ref,0,0,0,vec(320,152,0,0));
    [msg1,view,image] msg1(view,"setImage:",image);
    [msg,image] msg(image,"release");
    [releaseImage,ref] releaseImage(ref);
    [memFree,bytes] memFree(bytes);
    [image,result] return image ? result : 0;
}

buffer selectionRadius[1]; // last applied pixel radius, zero means the initial 8
unverified proc selectionAdjustCommand(tag) uses [state,selection,paintUp,cancelSelectionGesture,dismissPickers,selectUndo,selectRedo,selectionRadius,msg,msg1,msgV,ns,classOf,vec,transformField,transformNumber,uiValue,selectionProof,selectAdjust,tr] {
    [state,tag,selection] if (state[19] || tag<382 || tag>387 || (tag<386 && !selection[0])) { [] return 0; }
    [paintUp] paintUp();
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [tag] if (tag==386) { [selectUndo] return selectUndo(); }
    [tag] if (tag==387) { [selectRedo] return selectRedo(); }
    [tag] var kind = tag-382;
    [selectionRadius] var radius = selectionRadius[0] ? selectionRadius[0] : 8;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,kind,tr] msg1(alert,"setMessageText:",ns(kind==0 ? tr("羽化選區  Feather","Feather Selection") :
        kind==1 ? tr("擴大選區  Grow","Grow Selection") : kind==2 ? tr("縮小選區  Shrink","Shrink Selection") : tr("選取邊框  Border","Selection Border")));
    [msg,msgV,classOf,vec] var panel = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,226)),"autorelease");
    [msg,msgV,classOf,vec] var preview = msg(msgV(msg(classOf("NSImageView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,33,320,152)),"autorelease");
    [msg1,preview,ns,tr] msg1(preview,"setAccessibilityLabel:",ns(tr("選區遮罩調整前後比較","Selection mask before and after adjustment")));
    [msg1,panel,preview] msg1(panel,"addSubview:",preview);
    [msg1,classOf,ns,tr] var before = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("目前選區","Current Selection")));
    [msg1,classOf,ns,tr] var after = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("預覽","Preview")));
    [msgV,before,vec] msgV(before,"setFrame:",0,0,0,0,vec(0,4,152,22));
    [msgV,after,vec] msgV(after,"setFrame:",0,0,0,0,vec(168,4,152,22));
    [msg1,before] msg1(before,"setAlignment:",1);
    [msg1,after] msg1(after,"setAlignment:",1);
    [msg1,panel,before] msg1(panel,"addSubview:",before);
    [msg1,panel,after] msg1(panel,"addSubview:",after);
    [transformField,panel,uiValue,radius,tr] var field = transformField(panel,197,tr("半徑  Radius（1–128 px）","Radius (1–128 px)"),uiValue(radius,""));
    [msg1,field,ns,tr] msg1(field,"setAccessibilityLabel:",ns(tr("選區半徑（像素）","Selection radius in pixels")));
    [alert,panel,preview,field] if (!alert || !panel || !preview || !field) { [] return 1; }
    [msg1,alert,panel] msg1(alert,"setAccessoryView:",panel);
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,alert,ns,tr] msg1(alert,"addButtonWithTitle:",ns(tr("預覽","Preview")));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [] var update = 1;
    [] var running = 1;
    [running] while (running) {
        [update] if (update) {
            [selectionProof,preview,kind,radius] var proof = selectionProof(preview,kind,radius);
            [msg1,after,ns,uiValue,radius,tr] msg1(after,"setStringValue:",msg1(ns(tr("預覽  ·  ","Preview  ·  ")),"stringByAppendingString:",ns(uiValue(radius," px"))));
            [proof] if (!proof) { [msg1,preview] msg1(preview,"setImage:",0); }
            [msg1,alert,ns,proof,tr] msg1(alert,"setInformativeText:",ns(!proof ? tr("無法建立預覽，請調整半徑後再試。","Couldn’t create a preview. Try a different radius.") :
                proof==2 ? tr("調整後的選區為空白。套用後會取消選取。","The result is empty. Applying this change will clear the selection.") :
                tr("白色代表完全選取，灰色愈亮，選取強度愈高。變更半徑後，按「預覽」比較結果。","White pixels are fully selected. Lighter grays indicate a stronger selection. Click Preview after changing the radius to compare the results.")));
            [] update = 0;
        }
        [msg,alert] var choice = msg(alert,"runModal");
        [choice] if (choice!=1000 && choice!=1002) { [] return 1; }
        [transformNumber,field] radius = transformNumber(field,1,128);
        [radius] if (radius>128) {
            [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("請輸入 1 至 128 的整數像素。","Enter a whole number from 1 to 128 pixels.")));
        } else {
            [choice] if (choice==1002) { [] update = 1; } else {
                [selectAdjust,kind,radius] if (selectAdjust(kind,radius)) {
                    [selectionRadius,radius] selectionRadius[0] = radius;
                    [] running = 0;
                } else {
                    [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr("無法套用調整。請變更半徑後再試。","Couldn’t adjust the selection. Try a different radius.")));
                }
            }
        }
    }
    [] return 1;
}

// Use the same image for display and clipping a shape preview. Only its
// selected bounds need storage. Pan, backing scale, zoom and rotation are
// presentation transforms and never require a new scan of the map.
buffer selectionTexture[3]; // image, revision, mirror
unverified proc selectionImage(w,h,flip) uses [selectionTexture,selectMap,selection,docWidth,newBitmap,abiCall,symbol,gfx,store32,load32,releaseImage] {
    [selectionTexture,selectMap,flip] if (selectionTexture[0] && selectionTexture[1]==selectMap[1] &&
        selectionTexture[2]==flip) { [selectionTexture] return selectionTexture[0]; }
    [selectionTexture] if (selectionTexture[0]) {
        [releaseImage,selectionTexture] releaseImage(selectionTexture[0]);
        [selectionTexture] selectionTexture[0] = 0;
    }
    [newBitmap,w,h] var context = newBitmap(0,w,h);
    [context] if (!context) { [] return 0; }
    [abiCall,symbol,context] var pixels = abiCall(symbol("CGBitmapContextGetData"),context,0,0,0,0,0,0);
    [pixels] if (pixels) {
        [docWidth] var stride = docWidth();
        [selectMap] var map = selectMap[0];
        [] var y = 0;
        [y,h] while (y<h) {
            [selection,stride,y] var src = (selection[2]+y)*stride+selection[1];
            [y,w] var dst = y*w;
            [] var x = 0;
            [x,w] while (x<w) {
                // Premultiply the blue tint by the same coverage used for
                // clipping. A full pixel is opaque RGB (51, 147, 255).
                [load32,map,src,x] var a = load32(map,src+x)%256;
                [a] var color = a*16777216+((a*51+127)/255)*65536+((a*147+127)/255)*256+a;
                [store32,pixels,dst,flip,x,w,color] store32(pixels,4*(dst+(flip ? w-1-x : x)),color);
                [x] x = x+1;
            }
            [y] y = y+1;
        }
        [selectionTexture,abiCall,gfx,context] selectionTexture[0] = abiCall(gfx[3],context,0,0,0,0,0,0);
        [selectionTexture,selectMap] selectionTexture[1] = selectMap[1];
        [selectionTexture,flip] selectionTexture[2] = flip;
    }
    [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    [selectionTexture] return selectionTexture[0];
}

// Keep paint colors unchanged outside the contour. A horizontal run or
// vertical run is stamped just inside the selected side of the boundary.
// Use the long axis for the dash pattern, including on diagonal staircases.
buffer selectionEdge[4]; // image, revision, mirror, zoom
unverified proc maskStroke(pixels,stride,flip,x,y,count,vertical) uses [store32] {
    [vertical,x,y] var phase = vertical ? y : x;
    [y,stride,flip,x] var offset = y*stride+(flip ? stride-1-x : x);
    [vertical,stride,flip] var step = vertical ? stride : flip ? -1 : 1;
    [count] while (count>0) {
        [store32,pixels,offset,phase] store32(pixels,4*offset,phase/5%2 ? 4294967295 : 4279243029);
        [offset,step] offset = offset+step;
        [phase] phase = phase+1;
        [count] count = count-1;
    }
    [] return 1;
}

// Keep the outline cache within 36 MiB, independently of document size.
// For large selections use the highest zoom that fits below 100%.
unverified proc selectionOutlineScale(cols,rows,scale) uses [validExtent] {
    [validExtent,cols,rows,scale] if (!validExtent(cols,rows) || scale<1 || scale>800) { [] return 0; }
    [cols,rows] if (cols*rows>9437184) {
        [] var low = 1;
        [scale] var high = scale<100 ? scale : 100;
        [low,high] while (low<high) {
            [low,high] var mid = (low+high+1)/2;
            [cols,rows,mid] if (((cols*mid+99)/100)*((rows*mid+99)/100)<=9437184) { [mid] low = mid; }
            else { [mid] high = mid-1; }
        }
        [low] return low;
    }
    [scale] while (scale>100) {
        [cols,scale] var w = (cols*scale+99)/100;
        [rows,scale] var h = (rows*scale+99)/100;
        [w,h] if (w<=8192 && h<=8192 && w*h<=9437184) { [scale] return scale; }
        [scale] scale = scale*3/4<100 ? 100 : scale*3/4;
    }
    [scale] return scale;
}

// Rasterize at one sample per display point where possible. Project every
// boundary pixel, even when zoomed far out, so thin islands cannot vanish.
unverified proc selectionOutline(cols,rows,flip) uses [selectionOutlineScale,selectionEdge,selectMap,state,selection,docWidth,newBitmap,abiCall,symbol,gfx,maskStroke,load32,releaseImage,selectPeak] {
    [selectionEdge,selectMap,flip,state] if (selectionEdge[0] && selectionEdge[1]==selectMap[1] &&
        selectionEdge[2]==flip && selectionEdge[3]==state[4]) { [selectionEdge] return selectionEdge[0]; }
    [selectionEdge] if (selectionEdge[0]) {
        [releaseImage,selectionEdge] releaseImage(selectionEdge[0]);
        [selectionEdge] selectionEdge[0] = 0;
    }
    // Outline the half-strength contour. A faint selection still needs
    // a visible boundary even when no pixel reaches half strength.
    [selectPeak] var peak = selectPeak();
    [peak] var cut = peak<128 ? peak : 128;
    [selectionOutlineScale,cols,rows,state] var scale = selectionOutlineScale(cols,rows,state[4]);
    [scale] if (!scale) { [] return 0; }
    [cols,scale] var w = (cols*scale+99)/100;
    [rows,scale] var h = (rows*scale+99)/100;
    [newBitmap,w,h] var context = newBitmap(0,w,h);
    [context] if (!context) { [] return 0; }
    [abiCall,symbol,context] var pixels = abiCall(symbol("CGBitmapContextGetData"),context,0,0,0,0,0,0);
    [pixels] if (pixels) {
        [abiCall,symbol,pixels,w,h] abiCall(symbol("memset"),pixels,0,4*w*h,0,0,0,0);
        [docWidth] var stride = docWidth();
        [selectMap] var map = selectMap[0];
        [] var y = 0;
        [y,rows] while (y<rows) {
            [selection,stride,y] var src = (selection[2]+y)*stride+selection[1];
            [y,h,rows] var top = y*h/rows;
            [y,h,rows] var bottom = (y+1)*h/rows-1;
            [bottom,top] if (bottom<top) { [top] bottom = top; }
            [] var x = 0;
            [x,cols] while (x<cols) {
                [src,x] var pos = src+x;
                [load32,map,pos,cut] if (load32(map,pos)%256>=cut) {
                    [x,load32,map,pos,cut] var l = !x || load32(map,pos-1)%256<cut;
                    [x,cols,load32,map,pos,cut] var r = x+1==cols || load32(map,pos+1)%256<cut;
                    [y,load32,map,pos,stride,cut] var t = !y || load32(map,pos-stride)%256<cut;
                    [y,rows,load32,map,pos,stride,cut] var b = y+1==rows || load32(map,pos+stride)%256<cut;
                    [l,r,t,b] if (l || r || t || b) {
                        [x,w,cols] var left = x*w/cols;
                        [x,w,cols] var right = (x+1)*w/cols-1;
                        [right,left] if (right<left) { [left] right = left; }
                        [l] if (l) { [maskStroke,pixels,w,flip,left,top,bottom] maskStroke(pixels,w,flip,left,top,bottom-top+1,1); }
                        [r] if (r) { [maskStroke,pixels,w,flip,right,top,bottom] maskStroke(pixels,w,flip,right,top,bottom-top+1,1); }
                        [t] if (t) { [maskStroke,pixels,w,flip,left,top,right] maskStroke(pixels,w,flip,left,top,right-left+1,0); }
                        [b] if (b) { [maskStroke,pixels,w,flip,left,bottom,right] maskStroke(pixels,w,flip,left,bottom,right-left+1,0); }
                    }
                }
                [x] x = x+1;
            }
            [y] y = y+1;
        }
        [selectionEdge,abiCall,gfx,context] selectionEdge[0] = abiCall(gfx[3],context,0,0,0,0,0,0);
        [selectionEdge,selectMap] selectionEdge[1] = selectMap[1];
        [selectionEdge,flip] selectionEdge[2] = flip;
        [selectionEdge,state] selectionEdge[3] = state[4];
    }
    [abiCall,gfx,context] abiCall(gfx[2],context,0,0,0,0,0,0);
    [selectionEdge] return selectionEdge[0];
}

// Two continuous strokes keep long paths readable over both light and
// dark artwork. The closing edge previews the segment added on release.
unverified proc lassoGuide(h) uses [lassoSize,lassoX,lassoY,viewColumn,state,cg,rgba,qvec,abiCall,gfx,surface,disk] {
    [lassoSize] var count = lassoSize[0];
    [count] if (!count) { [] return 0; }
    [state] var zoom = state[4];
    [state,h] var top = (h-state[6])*256;
    [state] var left = state[5]*256;
    [] var pass = 0;
    [pass] while (pass<2) {
        [cg,rgba,pass,lassoSize] cg(8,rgba(pass ? (lassoSize[1] ? 16737883 : 16777215) : 1052949));
        [cg,qvec,pass] cg(9,qvec(pass ? 256 : 768,0,0,0));
        [] var i = 0;
        [i,count] while (i<=count) {
            [i,count] var j = i==count ? 0 : i;
            [viewColumn,lassoX,j,zoom,left] var x = left+(viewColumn(lassoX[j])*2+1)*zoom*128/100;
            [lassoY,j,zoom,top] var y = top-(lassoY[j]*2+1)*zoom*128/100;
            [cg,i,qvec,x,y] cg(i ? 11 : 10,qvec(x,y,0,0));
            [i] i = i+1;
        }
        [abiCall,gfx,surface] abiCall(gfx[12],surface[0],0,0,0,0,0,0);
        [pass] pass = pass+1;
    }
    [state,viewColumn,lassoX,zoom] var ax = state[5]+(viewColumn(lassoX[0])*2+1)*zoom/200;
    [state,lassoY,zoom] var ay = state[6]+(lassoY[0]*2+1)*zoom/200;
    [disk,ax,ay] disk(ax,ay,4,1052949);
    [disk,ax,ay] return disk(ax,ay,3,16777215);
}

// Called in the existing clipped, rotated overlay context. Mode 1 leaves
// the clipping path active until drawShapeGuide restores its graphics state.
unverified proc selectionMaskUI(h,mode) uses [selection,selectMap,mirroredView,selectionImage,selectionOutline,state,viewColumn,lassoGuide,abiCall,symbol,surface,abiVec,gfx,cg,qvec] {
    [mode] if (mode==2) { [lassoGuide,h] return lassoGuide(h); }
    [selection,selectMap] if (!selection[0] || selection[5]!=2 || !selectMap[0]) { [] return 0; }
    [mirroredView] var flip = mirroredView();
    [selection] var cols = selection[3]-selection[1]+1;
    [selection] var rows = selection[4]-selection[2]+1;
    [state,mode] var outline = !mode && state[3]!=6;
    [outline,selectionOutline,selectionImage,cols,rows,flip] var image = outline ?
        selectionOutline(cols,rows,flip) : selectionImage(cols,rows,flip);
    [image] if (!image) { [] return 0; }
    [state] var zoom = state[4]*256;
    [state,viewColumn,selection,flip,zoom] var x = state[5]*256+(viewColumn(selection[flip ? 3 : 1])*zoom+50)/100;
    [h,state,selection,zoom] var y = (h-state[6])*256-((selection[4]+1)*zoom+50)/100;
    [mode] if (!mode) {
        [abiCall,gfx,surface] abiCall(gfx[18],surface[0],0,0,0,0,0,0);
        [outline] if (!outline) { [cg,qvec] cg(21,qvec(82,0,0,0)); }
    }
    [qvec,x,y,cols,rows,zoom] var bounds = qvec(x,y,(cols*zoom+50)/100,(rows*zoom+50)/100);
    [abiCall,symbol,surface] abiCall(symbol("CGContextSetInterpolationQuality"),surface[0],1,0,0,0,0,0);
    [mode] if (mode) {
        [abiVec,symbol,surface,image,bounds] abiVec(symbol("CGContextClipToMask"),surface[0],image,0,0,0,0,bounds);
        [] return 1;
    }
    [abiVec,gfx,surface,image,bounds] abiVec(gfx[13],surface[0],image,0,0,0,0,bounds);
    [abiCall,gfx,surface] abiCall(gfx[20],surface[0],0,0,0,0,0,0);
    [] return 1;
}
