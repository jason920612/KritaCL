// Canvas and image dimensions are in document pixels. The panel has no
// side effects until a validated request reaches canvasChange.

// Anchor positions run left to right, starting in the top row. On odd
// differences, the extra pixel is added or removed at the right/bottom.
unverified proc anchorOffset(delta,position) uses [] {
    [delta,position] return position==0 ? 0 : position==2 ? delta : delta<0 ? -((-delta)/2) : delta/2;
}
unverified proc canvasPlacement(ow,oh,w,h,anchor) uses [validExtent,anchorOffset] {
    [anchor,validExtent,ow,oh,w,h] if (anchor<0 || anchor>8 || !validExtent(ow,oh) || !validExtent(w,h)) { [] return 0; }
    [anchorOffset,w,ow,anchor] var dx = anchorOffset(w-ow,anchor%3);
    [anchorOffset,h,oh,anchor] var dy = anchorOffset(h-oh,anchor/3);
    [dx,dy] return (dx+8192)*16384+dy+8192;
}

// Round the dependent side to the nearest pixel, keeping thin documents
// at least one pixel wide. Check the area only after resolving the ratio.
unverified proc aspectSide(value,oldSide,otherSide) uses [] {
    [value,oldSide,otherSide] var size = (value*otherSide+oldSide/2)/oldSide;
    [size] return size>0 ? size : 1;
}
// Positive values use setExtent's size encoding. Zero means out of range,
// -1 means two independently entered values conflict with the aspect lock.
unverified proc canvasSizeToken(ow,oh,w,h,keep) uses [validExtent,aspectSide] {
    [validExtent,ow,oh,w,h] if (!validExtent(ow,oh) || w<1 || h<1 || w>4096 || h>4096) { [] return 0; }
    [keep] if (keep) {
        [w,ow] if (w==ow) {
            [aspectSide,h,oh,ow] w = aspectSide(h,oh,ow);
        } else {
            [h,oh] if (h==oh) {
                [aspectSide,w,ow,oh] h = aspectSide(w,ow,oh);
            } else {
                [w,h,aspectSide,ow,oh] if (w!=aspectSide(h,oh,ow) && h!=aspectSide(w,ow,oh)) { [] return -1; }
            }
        }
    }
    [validExtent,w,h] return validExtent(w,h) ? w*8192+h : 0;
}

unverified proc anchorName(i) uses [] {
    [i] return i==0 ? "左上" : i==1 ? "上方" : i==2 ? "右上" :
        i==3 ? "左側" : i==4 ? "置中" : i==5 ? "右側" :
        i==6 ? "左下" : i==7 ? "下方" : "右下";
}
unverified proc canvasAnchors(view) uses [msg,msg1,msg2,msgV,vec,ns,classOf,anchorName] {
    [msg1,classOf,ns] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns("固定位置（依原圖方向）"));
    [caption] if (!caption) { [] return 0; }
    [msgV,caption,vec] msgV(caption,"setFrame:",0,0,0,0,vec(0,92,312,22));
    [msg1,view,caption] msg1(view,"addSubview:",caption);
    // A single native radio group gives each of the nine anchors its own
    // keyboard focus and label, with the center initially selected.
    [msg,msg1,classOf,ns] var cell = msg(msg1(msg(classOf("NSButtonCell"),"alloc"),"initTextCell:",ns("")),"autorelease");
    [cell] if (!cell) { [] return 0; }
    [msg1,cell] msg1(cell,"setButtonType:",4);
    [msg,msgV,classOf,cell,vec] var grid = msg(msgV(msg(classOf("NSMatrix"),"alloc"),
        "initWithFrame:mode:prototype:numberOfRows:numberOfColumns:",0,cell,3,3,vec(0,4,312,82)),"autorelease");
    [grid] if (!grid) { [] return 0; }
    [msgV,grid,vec] msgV(grid,"setIntercellSpacing:",0,0,0,0,vec(3,5,0,0));
    [msgV,grid,vec] msgV(grid,"setCellSize:",0,0,0,0,vec(102,24,0,0));
    [msg1,grid] msg1(grid,"setAllowsEmptySelection:",0);
    [msg1,grid,ns] msg1(grid,"setAccessibilityLabel:",ns("固定位置"));
    [] var i = 0;
    [i] while (i<9) {
        [msg2,grid,i] var button = msg2(grid,"cellAtRow:column:",i/3,i%3);
        [msg1,button,ns,anchorName,i] msg1(button,"setTitle:",ns(anchorName(i)));
        [i] i = i+1;
    }
    [msg2,grid] msg2(grid,"selectCellAtRow:column:",1,1);
    [msg1,view,grid] msg1(view,"addSubview:",grid);
    [grid] return grid;
}

unverified proc canvasSampler(view) uses [msg,msg1,msgV,vec,ns,classOf] {
    [msg1,classOf,ns] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns("取樣方式"));
    [caption] if (!caption) { [] return 0; }
    [msgV,caption,vec] msgV(caption,"setFrame:",0,0,0,0,vec(0,8,105,21));
    [msg1,view,caption] msg1(view,"addSubview:",caption);
    [msg,msgV,classOf,vec] var list = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),
        "initWithFrame:pullsDown:",0,0,0,0,vec(106,5,210,28)),"autorelease");
    [list] if (!list) { [] return 0; }
    [msg1,list,ns] msg1(list,"addItemWithTitle:",ns("最鄰近法（像素畫）"));
    [msg1,list,ns] msg1(list,"addItemWithTitle:",ns("雙線性插值（平滑）"));
    [msg1,list,ns] msg1(list,"setAccessibilityLabel:",ns("取樣方式"));
    [msg1,list] msg1(list,"selectItemAtIndex:",1);
    [msg1,view,list] msg1(view,"addSubview:",list);
    [list] return list;
}

unverified proc canvasIntro(scale) uses [capture,num,put,finish,docWidth,docHeight] {
    [capture] capture();
    [put] put("目前為 ");
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put,scale] put(scale ? " 像素。所有圖層與向量物件都會一起縮放。" :
        " 像素。新增區域的圖層像素為透明，套用後會解除選取。");
    [put] put("\n每邊 1 至 4096 像素，總計最多 4,194,304 像素。");
    [finish] return finish();
}

// Report the actual pixel losses, including asymmetric center crops and
// mixed operations that extend one axis while trimming the other.
unverified proc canvasReviewText(w,h,op,param) uses [capture,num,put,finish,docWidth,docHeight] {
    [capture] capture();
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put] put(" → ");
    [num,w] num(w);
    [put] put(" × ");
    [num,h] num(h);
    [put] put(" 像素\n");
    [op] if (op) {
        [put,op] put(op==1 ? "以最鄰近法縮放所有圖層。" : "以雙線性插值縮放所有圖層。");
        [put] put("向量物件也會依新尺寸調整。");
    } else {
        [param] var dx = param/16384-8192;
        [param] var dy = param%16384-8192;
        [docWidth,dx,w] var right = docWidth()+dx-w;
        [docHeight,dy,h] var bottom = docHeight()+dy-h;
        [put] put("將從所有像素圖層裁去左側 ");
        [num,dx] num(dx<0 ? -dx : 0);
        [put] put("、右側 ");
        [num,right] num(right>0 ? right : 0);
        [put] put("、上方 ");
        [num,dy] num(dy<0 ? -dy : 0);
        [put] put("、下方 ");
        [num,bottom] num(bottom>0 ? bottom : 0);
        [put] put(" 像素。畫布外的向量物件仍會保留。");
    }
    [put] put("\n套用後會解除選取，可用 ⌘Z 復原。");
    [finish] return finish();
}

unverified proc canvasReview(w,h,op,param) uses [msg,msg1,ns,classOf,canvasReviewText] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [alert] if (!alert) { [] return -1; }
    [msg1,alert,ns,op] msg1(alert,"setMessageText:",ns(op ? "確認縮放尺寸" : "裁切超出畫布的像素？"));
    [msg1,alert,ns,canvasReviewText,w,h,op,param] msg1(alert,"setInformativeText:",ns(canvasReviewText(w,h,op,param)));
    [msg1,alert,ns,op] msg1(alert,"addButtonWithTitle:",ns(op ? "縮放影像" : "裁切畫布"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("返回修改"));
    [msg,alert] var answer = msg(alert,"runModal");
    [answer] return answer==1000 ? 1 : answer==1002 ? 2 : 0;
}

// 1 applied, 0 cancelled or unchanged, -1 unavailable or staging failed.
unverified proc canvasPanel(scale) uses [msg,msg1,msg3,msgV,vec,ns,classOf,canvasIntro,transformField,transformNumber,uiValue,docWidth,docHeight,canvasAnchors,canvasSampler,canvasSizeToken,canvasPlacement,canvasReview,canvasChange] {
    [scale] if (scale!=0 && scale!=1) { [] return -1; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,scale] msg1(alert,"setMessageText:",ns(scale ? "縮放影像" : "調整畫布大小"));
    [msg1,alert,ns,canvasIntro,scale] msg1(alert,"setInformativeText:",ns(canvasIntro(scale)));
    [scale] var base = scale ? 76 : 122;
    [msg,msgV,classOf,vec,base] var view = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,base+66)),"autorelease");
    [docWidth] var ow = docWidth();
    [docHeight] var oh = docHeight();
    [transformField,view,base,uiValue,ow] var width = transformField(view,base+35,"寬度（像素）",uiValue(ow,""));
    [transformField,view,base,uiValue,oh] var height = transformField(view,base,"高度（像素）",uiValue(oh,""));
    [msg1,width,ns] msg1(width,"setAccessibilityLabel:",ns("寬度（像素）"));
    [msg1,height,ns] msg1(height,"setAccessibilityLabel:",ns("高度（像素）"));
    [] var lock = 0;
    [] var choice = 0;
    [scale] if (scale) {
        [msg3,classOf,ns] lock = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns("保持原始寬高比（只需修改其中一邊）"),0,0);
        [lock] if (!lock) { [] return -1; }
        [msgV,lock,vec] msgV(lock,"setFrame:",0,0,0,0,vec(0,42,315,24));
        [msg1,lock] msg1(lock,"setState:",1);
        [msg1,view,lock] msg1(view,"addSubview:",lock);
        [canvasSampler,view] choice = canvasSampler(view);
    } else {
        [canvasAnchors,view] choice = canvasAnchors(view);
    }
    [alert,view,width,height,choice] if (!alert || !view || !width || !height || !choice) { [] return -1; }
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns,scale] msg1(alert,"addButtonWithTitle:",ns(scale ? "下一步" : "調整畫布"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,width] var w = transformNumber(width,1,4096);
        [transformNumber,height] var h = transformNumber(height,1,4096);
        [canvasSizeToken,ow,oh,w,h,msg,lock] var size = canvasSizeToken(ow,oh,w,h,lock && msg(lock,"state")==1);
        [size] if (size<=0) {
            [msg1,alert,ns,size] msg1(alert,"setInformativeText:",ns(size<0 ?
                "寬高比與原圖不同。請只修改一邊，或取消勾選「保持原始寬高比」。" :
                "請輸入 1 到 4096 的整數。調整後每邊最多 4096 像素，總計最多 4,194,304 像素。"));
        } else {
            [size] w = size/8192;
            [size] h = size%8192;
            [ow,oh,w,h] if (w==ow && h==oh) { [] return 0; }
            [] var op = 0;
            [] var param = 0;
            [scale] if (scale) {
                [msg,choice] op = msg(choice,"indexOfSelectedItem")+1;
                [op] if (op<1 || op>2) { [] return -1; }
            } else {
                [msg,choice] var anchor = msg(choice,"selectedRow")*3+msg(choice,"selectedColumn");
                [canvasPlacement,ow,oh,w,h,anchor] param = canvasPlacement(ow,oh,w,h,anchor);
                [param] if (!param) { [] return -1; }
            }
            [] var apply = 1;
            [scale,w,h,ow,oh] if (scale || w<ow || h<oh) {
                [canvasReview,w,h,op,param] apply = canvasReview(w,h,op,param);
            }
            [apply] if (apply<=0) { [apply] return apply; }
            [apply] if (apply==1) { [canvasChange,w,h,op,param] return canvasChange(w,h,op,param) ? 1 : -1; }
            [msg1,alert,ns,canvasIntro,scale] msg1(alert,"setInformativeText:",ns(canvasIntro(scale)));
        }
    }
    [] return 0;
}
