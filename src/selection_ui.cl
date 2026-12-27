// The selection belongs to the workspace. Menu state and preview textures
// stay separate from the document, layer undo history and exported pixels.
buffer selectionItems[9];
unverified proc installSelectionMenu(bar) uses [menuGroup,menuItem,selectionItems,msg1,msg,classOf] {
    [menuGroup,bar] var group = menuGroup(bar,"選取");
    [selectionItems,menuItem,group] selectionItems[0] = menuItem(group,"矩形選取  Rectangle","r",0,370);
    [selectionItems,menuItem,group] selectionItems[1] = menuItem(group,"橢圓選取  Ellipse","r",131072,371);
    [selectionItems,menuItem,group] selectionItems[2] = menuItem(group,"套索選取  Lasso","a",0,372);
    [selectionItems,menuItem,group] selectionItems[3] = menuItem(group,"魔棒選取相連區域  Magic Wand","w",0,373);
    [selectionItems,menuItem,group] selectionItems[4] = menuItem(group,"選取所有相近色  Similar Color","w",131072,374);
    [menuItem,group] menuItem(group,"設定容差  Tolerance…","",0,379);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [selectionItems,menuItem,group] selectionItems[5] = menuItem(group,"取代選取範圍  Replace","",0,375);
    [selectionItems,menuItem,group] selectionItems[6] = menuItem(group,"加入選取範圍  Add","",0,376);
    [selectionItems,menuItem,group] selectionItems[7] = menuItem(group,"減去選取範圍  Subtract","",0,377);
    [selectionItems,menuItem,group] selectionItems[8] = menuItem(group,"保留交集  Intersect","",0,378);
    [msg1,group,msg,classOf] msg1(group,"addItem:",msg(classOf("NSMenuItem"),"separatorItem"));
    [menuItem,group] menuItem(group,"選取圖層非透明像素  Select Opaque","a",1179648,381);
    [menuItem,group] menuItem(group,"反向選取  Invert","i",1179648,380);
    [] return 1;
}

unverified proc refreshSelectionMenu() uses [selectionItems,marquee,state,msg1] {
    [] var i = 0;
    [i] while (i<9) {
        [msg1,selectionItems,i,marquee,state] msg1(selectionItems[i],"setState:",
            i<5 ? state[3]==6 && marquee[0]==i : marquee[1]==i-5);
        [i] i = i+1;
    }
    [] return 1;
}

unverified proc selectionCommand(tag,w,h) uses [keyEvent,marquee,msg,msg1,msgV,ns,classOf,vec,transformField,transformNumber,uiValue,selectionTolerance] {
    [tag] if (tag<=374) {
        [keyEvent,tag,w,h] return keyEvent(tag<=371 ? 15 : tag==372 ? 0 : 13,
            tag==371 || tag==374 ? 131072 : 0,w,h);
    }
    [tag] if (tag<=378) { [marquee,tag] marquee[1] = tag-375; [] return 1; }
    [tag] if (tag>=380) { [keyEvent,tag,w,h] return keyEvent(tag==380 ? 34 : 0,1179648,w,h); }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("魔棒與相近色選取"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("在目前圖層比對顏色與透明度。容差為 0 時只選取完全相同的像素。"));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,34)),"autorelease");
    [transformField,view,uiValue,selectionTolerance] var field = transformField(view,5,"容差  Tolerance（0–255）",uiValue(selectionTolerance(),""));
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("套用"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,msg,alert,field] msg1(msg(alert,"window"),"setInitialFirstResponder:",field);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,field] var value = transformNumber(field,0,255);
        [value] if (value<=255) { [marquee,value] marquee[2] = value+1; [] return 1; }
        [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("請輸入 0 至 255 的整數。"));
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
                [load32,map,src,x] var inside = load32(map,src+x)%256;
                [store32,pixels,dst,flip,x,w,inside] store32(pixels,4*(dst+(flip ? w-1-x : x)),inside ? 4281570303 : 0);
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

// Rasterize at one sample per display point where possible. Project every
// boundary pixel, even when zoomed far out, so thin islands cannot vanish.
// Cap the cache at one document's worth of storage even at 800% zoom.
unverified proc selectionOutline(cols,rows,flip) uses [selectionEdge,selectMap,state,selection,docWidth,newBitmap,abiCall,symbol,gfx,maskStroke,load32,releaseImage] {
    [selectionEdge,selectMap,flip,state] if (selectionEdge[0] && selectionEdge[1]==selectMap[1] &&
        selectionEdge[2]==flip && selectionEdge[3]==state[4]) { [selectionEdge] return selectionEdge[0]; }
    [selectionEdge] if (selectionEdge[0]) {
        [releaseImage,selectionEdge] releaseImage(selectionEdge[0]);
        [selectionEdge] selectionEdge[0] = 0;
    }
    [state] var scale = state[4];
    [cols,scale] var w = (cols*scale+99)/100;
    [rows,scale] var h = (rows*scale+99)/100;
    [w,h] while (w*h>4194304 || w>8192 || h>8192) {
        [scale] scale = scale*3/4<100 ? 100 : scale*3/4;
        [cols,scale] w = (cols*scale+99)/100;
        [rows,scale] h = (rows*scale+99)/100;
    }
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
                [load32,map,pos] if (load32(map,pos)%256) {
                    [x,load32,map,pos] var l = !x || !(load32(map,pos-1)%256);
                    [x,cols,load32,map,pos] var r = x+1==cols || !(load32(map,pos+1)%256);
                    [y,load32,map,pos,stride] var t = !y || !(load32(map,pos-stride)%256);
                    [y,rows,load32,map,pos,stride] var b = y+1==rows || !(load32(map,pos+stride)%256);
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
