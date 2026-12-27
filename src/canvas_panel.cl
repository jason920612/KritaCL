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
unverified proc canvasSizeToken(ow,oh,w,h,keep) uses [maxCanvasSide,validExtent,aspectSide] {
    [validExtent,ow,oh,w,h,maxCanvasSide] if (!validExtent(ow,oh) || w<1 || h<1 || w>maxCanvasSide() || h>maxCanvasSide()) { [] return 0; }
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

unverified proc anchorName(i) uses [tr] {
    [tr,i] return i==0 ? tr("左上","Top Left") : i==1 ? tr("上方","Top") : i==2 ? tr("右上","Top Right") :
        i==3 ? tr("左側","Left") : i==4 ? tr("置中","Center") : i==5 ? tr("右側","Right") :
        i==6 ? tr("左下","Lower Left") : i==7 ? tr("下方","Bottom") : tr("右下","Lower Right");
}
unverified proc canvasAnchors(view) uses [tr,msg,msg1,msg2,msgV,vec,ns,classOf,anchorName] {
    [tr,msg1,classOf,ns] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("固定位置（依原圖方向）","Anchor in original image")));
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
    [tr,msg1,grid,ns] msg1(grid,"setAccessibilityLabel:",ns(tr("固定位置","Anchor")));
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

unverified proc canvasSampler(view) uses [tr,msg,msg1,msgV,vec,ns,classOf] {
    [tr,msg1,classOf,ns] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(tr("取樣方式","Sampling")));
    [caption] if (!caption) { [] return 0; }
    [msgV,caption,vec] msgV(caption,"setFrame:",0,0,0,0,vec(0,8,105,21));
    [msg1,view,caption] msg1(view,"addSubview:",caption);
    [msg,msgV,classOf,vec] var list = msg(msgV(msg(classOf("NSPopUpButton"),"alloc"),
        "initWithFrame:pullsDown:",0,0,0,0,vec(106,5,210,28)),"autorelease");
    [list] if (!list) { [] return 0; }
    [tr,msg1,list,ns] msg1(list,"addItemWithTitle:",ns(tr("最鄰近法（像素畫）","Nearest (pixel art)")));
    [tr,msg1,list,ns] msg1(list,"addItemWithTitle:",ns(tr("雙線性插值（平滑）","Bilinear (smooth)")));
    [tr,msg1,list,ns] msg1(list,"setAccessibilityLabel:",ns(tr("取樣方式","Sampling")));
    [msg1,list] msg1(list,"selectItemAtIndex:",1);
    [msg1,view,list] msg1(view,"addSubview:",list);
    [list] return list;
}

// Convert the requested pixel count to tenths of a millimeter, rounding
// at display time. Screen zoom never changes the intended print size.
unverified proc putMillimeters(pixels,ppi) uses [num,put] {
    [pixels,ppi] var tenths = (pixels*254000+ppi/2)/ppi;
    [tenths] if (!tenths) { [put] put("<0.1"); [] return 1; }
    [tenths,num] num(tenths/10);
    [tenths] if (tenths%10) {
        [put] put(".");
        [num,tenths] num(tenths%10);
    }
    [] return 1;
}

unverified proc putPrintSize(w,h) uses [putResolution,docXRes,docYRes,putMillimeters,put] {
    [putResolution,docXRes] putResolution(docXRes());
    [docXRes,docYRes] if (docXRes()!=docYRes()) {
        [put] put(" × ");
        [putResolution,docYRes] putResolution(docYRes());
    }
    [put] put(" ppi · ");
    [putMillimeters,w,docXRes] putMillimeters(w,docXRes());
    [put] put(" × ");
    [putMillimeters,h,docYRes] putMillimeters(h,docYRes());
    [put] put(" mm");
    [] return 1;
}

unverified proc canvasIntro(scale) uses [tr,capture,num,put,finish,docWidth,docHeight,putPrintSize] {
    [capture] capture();
    [tr,put] put(tr("目前為 ","Current size "));
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put] put(" px · ");
    [putPrintSize,docWidth,docHeight] putPrintSize(docWidth(),docHeight());
    [tr,put,scale] put(scale ? tr("\n所有圖層與向量物件都會一起縮放。","\nAll layers and vector objects will scale together.") :
        tr("\n新增區域的圖層像素為透明，套用後會解除選取。","\nNew areas are transparent. Applying clears the selection."));
    [tr,put] put(tr("\n每邊 1 至 7680 像素，總計最多 33,177,600 像素。","\nEach side can be 1 to 7680 pixels, up to 33,177,600 pixels in total."));
    [finish] return finish();
}

// Report the actual pixel losses, including asymmetric center crops and
// mixed operations that extend one axis while trimming the other.
unverified proc canvasReviewText(w,h,op,param) uses [putPrintSize,tr,capture,num,put,finish,docWidth,docHeight] {
    [capture] capture();
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put] put(" → ");
    [num,w] num(w);
    [put] put(" × ");
    [num,h] num(h);
    [put] put(" px\n");
    [putPrintSize,w,h] putPrintSize(w,h);
    [put] put("\n");
    [op] if (op) {
        [tr,put,op] put(op==1 ? tr("以最鄰近法縮放所有圖層。","Use nearest-neighbor sampling for all layers. ") : tr("以雙線性插值縮放所有圖層。","Use bilinear sampling for all layers. "));
        [tr,put] put(tr("向量物件也會依新尺寸調整。","Vector objects will scale with the image."));
    } else {
        [param] var dx = param/16384-8192;
        [param] var dy = param%16384-8192;
        [docWidth,dx,w] var right = docWidth()+dx-w;
        [docHeight,dy,h] var bottom = docHeight()+dy-h;
        [tr,put] put(tr("將從所有像素圖層裁去左側 ","Crop every paint layer by "));
        [num,dx] num(dx<0 ? -dx : 0);
        [tr,put] put(tr("、右側 "," px on the left, "));
        [num,right] num(right>0 ? right : 0);
        [tr,put] put(tr("、上方 "," px on the right, "));
        [num,dy] num(dy<0 ? -dy : 0);
        [tr,put] put(tr("、下方 "," px at the top and "));
        [num,bottom] num(bottom>0 ? bottom : 0);
        [tr,put] put(tr(" 像素。畫布外的向量物件仍會保留。"," px at the bottom. Vector objects outside the canvas are preserved."));
    }
    [tr,put] put(tr("\n套用後會解除選取。若本次變更超出復原預算，將無法復原。",
        "\nApplying clears the selection. Changes larger than the undo budget cannot be undone."));
    [finish] return finish();
}

unverified proc canvasReview(w,h,op,param) uses [tr,msg,msg1,ns,classOf,canvasReviewText] {
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [alert] if (!alert) { [] return -1; }
    [tr,msg1,alert,ns,op] msg1(alert,"setMessageText:",ns(op ? tr("確認縮放尺寸","Confirm Image Size") : tr("裁切超出畫布的像素？","Crop pixels outside the canvas?")));
    [msg1,alert,ns,canvasReviewText,w,h,op,param] msg1(alert,"setInformativeText:",ns(canvasReviewText(w,h,op,param)));
    [tr,msg1,alert,ns,op] msg1(alert,"addButtonWithTitle:",ns(op ? tr("縮放影像","Scale Image") : tr("裁切畫布","Crop Canvas")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("返回修改","Go Back")));
    [msg,alert] var answer = msg(alert,"runModal");
    [answer] return answer==1000 ? 1 : answer==1002 ? 2 : 0;
}

// 1 applied, 0 cancelled or unchanged, -1 unavailable or staging failed.
unverified proc canvasPanel(scale) uses [maxCanvasSide,tr,msg,msg1,msg3,msgV,vec,ns,classOf,canvasIntro,transformField,transformNumber,uiValue,docWidth,docHeight,canvasAnchors,canvasSampler,canvasSizeToken,canvasPlacement,canvasReview,canvasChange,matteFits] {
    [scale] if (scale!=0 && scale!=1) { [] return -1; }
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [tr,msg1,alert,ns,scale] msg1(alert,"setMessageText:",ns(scale ? tr("縮放影像","Scale Image") : tr("調整畫布大小","Resize Canvas")));
    [msg1,alert,ns,canvasIntro,scale] msg1(alert,"setInformativeText:",ns(canvasIntro(scale)));
    [scale] var base = scale ? 76 : 122;
    [msg,msgV,classOf,vec,base] var view = msg(msgV(msg(classOf("NSView"),"alloc"),
        "initWithFrame:",0,0,0,0,vec(0,0,320,base+66)),"autorelease");
    [docWidth] var ow = docWidth();
    [docHeight] var oh = docHeight();
    [tr,transformField,view,base,uiValue,ow] var width = transformField(view,base+35,tr("寬度（像素）","Width (px)"),uiValue(ow,""));
    [tr,transformField,view,base,uiValue,oh] var height = transformField(view,base,tr("高度（像素）","Height (px)"),uiValue(oh,""));
    [tr,msg1,width,ns] msg1(width,"setAccessibilityLabel:",ns(tr("寬度（像素）","Width (px)")));
    [tr,msg1,height,ns] msg1(height,"setAccessibilityLabel:",ns(tr("高度（像素）","Height (px)")));
    [] var lock = 0;
    [] var choice = 0;
    [scale] if (scale) {
        [tr,msg3,classOf,ns] lock = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns(tr("保持原始寬高比（只需修改其中一邊）","Keep aspect ratio (edit one dimension)")),0,0);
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
    [tr,msg1,alert,ns,scale] msg1(alert,"addButtonWithTitle:",ns(scale ? tr("下一步","Continue") : tr("調整畫布","Resize Canvas")));
    [tr,msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,width,maxCanvasSide] var w = transformNumber(width,1,maxCanvasSide());
        [transformNumber,height,maxCanvasSide] var h = transformNumber(height,1,maxCanvasSide());
        [canvasSizeToken,ow,oh,w,h,msg,lock] var size = canvasSizeToken(ow,oh,w,h,lock && msg(lock,"state")==1);
        [size] if (size<=0) {
            [tr,msg1,alert,ns,size,w,h,maxCanvasSide] msg1(alert,"setInformativeText:",ns(size<0 ?
                tr("寬高比與原圖不同。請只修改一邊，或取消勾選「保持原始寬高比」。","The aspect ratio changed. Edit one dimension or turn off “Keep aspect ratio”.") :
                w>maxCanvasSide() || h>maxCanvasSide() ?
                tr("寬度和高度都須為 1 到 7680 之間的整數。","Enter a whole number from 1 to 7680 for each dimension.") :
                tr("調整後尺寸超出限制。請縮小影像，使每邊最多 7680 像素，總計最多 33,177,600 像素。","Reduce the size so each side stays within 7680 pixels and the total stays within 33,177,600 pixels.")));
            [msg1,msg,alert,w,h,maxCanvasSide,width,height,ow] msg1(msg(alert,"window"),"makeFirstResponder:",
                w>maxCanvasSide() || (h<=maxCanvasSide() && w!=ow) ? width : height);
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
            [w,h,ow,oh,matteFits] if (w*h>ow*oh && !matteFits(w,h,0)) {
                [msg1,alert,ns,tr] msg1(alert,"setInformativeText:",ns(tr(
                    "這個尺寸的遮罩資料會超過專案的 640 MiB 上限。請縮小尺寸或減少遮罩與命名選區。",
                    "At this size the masks alone exceed the 640 MiB project limit. Reduce the dimensions or remove masks or saved selections.")));
            } else {
                [] var apply = 1;
                [scale,w,h,ow,oh] if (scale || w<ow || h<oh) {
                    [canvasReview,w,h,op,param] apply = canvasReview(w,h,op,param);
                }
                [apply] if (apply<=0) { [apply] return apply; }
                [apply] if (apply==1) { [canvasChange,w,h,op,param] return canvasChange(w,h,op,param) ? 1 : -1; }
                [msg1,alert,ns,canvasIntro,scale] msg1(alert,"setInformativeText:",ns(canvasIntro(scale)));
            }
        }
    }
    [] return 0;
}

// A print-density edit has no pixel payload. Keep both axes together in
// one paint history entry, including for imported non-square pixels.
unverified proc changePrintDensity(dx,dy) uses [validResolution,docXRes,docYRes,editBegin,setResolution,editCommit] {
    [dx,dy,validResolution,docXRes,docYRes] if (!validResolution(dx) || !validResolution(dy) ||
        (dx==docXRes() && dy==docYRes())) { [] return 0; }
    [editBegin] editBegin(-1);
    [setResolution,dx,dy] setResolution(dx,dy);
    [editCommit] return editCommit(0);
}

unverified proc printIntro() uses [capture,docWidth,docHeight,num,put,putPrintSize,tr,finish] {
    [capture] capture();
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put] put(" px\n");
    [putPrintSize,docWidth,docHeight] putPrintSize(docWidth(),docHeight());
    [put,tr] put(tr("\n變更解析度只會調整列印尺寸，保留全部像素。請以 ORA 或 KRA 儲存。",
        "\nChanging resolution adjusts the print size and keeps every pixel. Save as ORA or KRA."));
    [finish] return finish();
}

unverified proc printPanel() uses [paintUp,dismissPickers,state,cursorHide,msg,msg1,classOf,tr,ns,printIntro,msgV,vec,transformField,resolutionText,docXRes,docYRes,parseResolution,changePrintDensity] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("列印尺寸","Print Size")));
    [msg1,alert,ns,printIntro] msg1(alert,"setInformativeText:",ns(printIntro()));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,72)),"autorelease");
    [transformField,view,tr,resolutionText,docXRes] var a = transformField(view,39,tr("水平解析度（ppi）","Horizontal resolution (ppi)"),resolutionText(docXRes()));
    [transformField,view,tr,resolutionText,docYRes] var b = transformField(view,6,tr("垂直解析度（ppi）","Vertical resolution (ppi)"),resolutionText(docYRes()));
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,tr,ns] msg1(alert,"addButtonWithTitle:",ns(tr("套用","Apply")));
    [msg1,alert,tr,ns] msg1(alert,"addButtonWithTitle:",ns(tr("取消","Cancel")));
    [msg1,msg,alert,a] msg1(msg(alert,"window"),"setInitialFirstResponder:",a);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [parseResolution,msg,a] var dx = parseResolution(msg(a,"stringValue"));
        [parseResolution,msg,b] var dy = parseResolution(msg(b,"stringValue"));
        [dx,dy] if (dx && dy) {
            [changePrintDensity,dx,dy] changePrintDensity(dx,dy);
            [] return 1;
        }
        [msg1,alert,tr,ns] msg1(alert,"setInformativeText:",ns(tr("請輸入 1 至 1000000 ppi，例如 300 或 118.11。",
            "Enter a value between 1 and 1000000 ppi, such as 300 or 118.11.")));
    }
    [] return 1;
}

// A canvas operation owns its own alternate directory for each layer.
// Only include committed rows, never an in-progress transform.
unverified proc canvasSavedTiles() uses [canvasHistoryTiles] {
    [] var n = 0;
    [] var i = 0;
    [i] while (i<100) {
        [n,canvasHistoryTiles,i] n = n+canvasHistoryTiles(i);
        [i] i = i+1;
    }
    [n] return n;
}

unverified proc putTileAmount(count) uses [num,put,tr] {
    [num,count] num(count);
    [put,tr,count] put(tr(" 塊",count==1 ? " tile" : " tiles"));
    [put] put("  ·  ");
    [num,count] num(count*16);
    [put] put(" KiB\n");
    [] return 1;
}

unverified proc memoryReport() uses [tileDirBytes,tileCapacity,putSwapStatus,putHistoryStatus,tileCount,tileHistoryCount,canvasSavedTiles,tileTally,tileState,layerSlot,layerActive,tileProcessBytes,capture,put,num,tr,docWidth,docHeight,docTiles,putTileAmount,finish] {
    [tileCount] var live = tileCount();
    [tileHistoryCount,canvasSavedTiles] var saved = tileHistoryCount()+canvasSavedTiles();
    [layerSlot,layerActive] var p = layerSlot(layerActive());
    [p,tileTally,tileState,tileDirBytes,tileCapacity] var here = p<0 ? 0 : tileTally(tileState[0]+tileDirBytes()*p,tileCapacity());
    [tileProcessBytes] var bytes = tileProcessBytes(1);
    [capture] capture();
    [num,docWidth] num(docWidth());
    [put] put(" × ");
    [num,docHeight] num(docHeight());
    [put,tr] put(tr(" 像素\n目前圖層   "," px\nActive layer   "));
    [num,here] num(here);
    [put] put(" / ");
    [num,docTiles] num(docTiles());
    [put,tr] put(tr(" 塊\n\n圖層儲存   "," tiles\n\nLayer storage   "));
    [putTileAmount,live] putTileAmount(live);
    [put,tr] put(tr("復原與重做   ","Undo and redo   "));
    [putTileAmount,saved] putTileAmount(saved);
    [put,tr] put(tr("圖塊合計   ","All tiles   "));
    [putTileAmount,live,saved] putTileAmount(live+saved);
    [put] put("\n");
    [putSwapStatus] putSwapStatus();
    [put] put("\n");
    [putHistoryStatus] putHistoryStatus();
    [bytes] if (bytes) {
        [put,tr] put(tr("\nKritaCL 記憶體用量   ","\nKritaCL footprint   "));
        [num,bytes] num((bytes+524288)/1048576);
        [put] put(" MiB\n");
    }
    [put,tr] put(tr("\n每塊為 64 × 64 像素。圖塊合計僅含繪圖像素，另有遮罩、合成影像、暫存區和介面等用量。",
        "\nEach tile covers 64 × 64 pixels. Tile totals count paint pixels only. Masks, composites, working buffers and the interface use additional memory."));
    [finish] return finish();
}

unverified proc memoryPanel() uses [paintUp,dismissPickers,state,cursorHide,msg,msg1,classOf,tr,ns,memoryReport] {
    [paintUp] paintUp();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [cursorHide] cursorHide();
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns,tr] msg1(alert,"setMessageText:",ns(tr("記憶體用量","Memory Usage")));
    [msg1,alert,ns,memoryReport] msg1(alert,"setInformativeText:",ns(memoryReport()));
    [msg1,alert,tr,ns] msg1(alert,"addButtonWithTitle:",ns(tr("好","OK")));
    [msg,alert] msg(alert,"runModal");
    [] return 1;
}
