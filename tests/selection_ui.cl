// Drive the same AppKit command callback as a real menu click.
unverified proc clickSelectTest(tag) uses [msg,msg1,selectionItems,eventAction] {
    [selectionItems,msg] var menu = msg(selectionItems[0],"menu");
    [msg1,menu,tag] var index = msg1(menu,"indexOfItemWithTag:",tag);
    [menu,index] if (!menu || index<0) { [] return 0; }
    [msg1,menu,index] msg1(menu,"performActionForItemAtIndex:",index);
    [eventAction] return eventAction(960,620);
}

// Compare actual CG output to inverse pointer mapping, including a hole,
// disjoint regions, off-center bounds, and the clip used by shape previews.
unverified proc checkMaskPixels(scale,clip) uses [beginUI,beginOverlayClip,concatView,drawToolOverlay,selectionMaskUI,rect,endOverlayClip,abiCall,symbol,surface,viewSample,selectionContains,load32,finishUI] {
    [beginUI,scale] if (!beginUI(960,620,scale)) { [] return 0; }
    [beginOverlayClip] beginOverlayClip(0,0,960,620);
    [concatView] concatView(620);
    [clip] if (clip) {
        [selectionMaskUI] selectionMaskUI(620,1);
        [rect] rect(0,0,960,620,16777215);
    } else { [drawToolOverlay] drawToolOverlay(960,620); }
    [endOverlayClip] endOverlayClip();
    [abiCall,symbol,surface] var pixels = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [pixels] var ok = pixels!=0;
    [] var y = 219;
    [ok,y] while (ok && y<402) {
        [] var x = 389;
        [ok,x] while (ok && x<572) {
            [viewSample,selectionContains,x,y] var inside = selectionContains(viewSample(x,y,0),viewSample(x,y,1));
            [load32,pixels,x,y,scale] var alpha = load32(pixels,4*scale*(960*scale*y+x))/16777216;
            [inside,clip,alpha] ok = inside ? (clip ? alpha==255 : alpha>0 && alpha<255) : !alpha;
            [x] x = x+4;
        }
        [y] y = y+4;
    }
    [finishUI,ok] return finishUI() && ok;
}

// A row through the cutout has four edge pixels. Both dash colors
// must occur on the outer contour, while the artwork stays untinted.
unverified proc checkBrushContour() uses [beginUI,drawToolOverlay,abiCall,symbol,surface,load32,finishUI] {
    [beginUI] if (!beginUI(960,620,1)) { [] return 0; }
    [drawToolOverlay] drawToolOverlay(960,620);
    [surface,abiCall,symbol] var pixels = abiCall(symbol("CGBitmapContextGetData"),surface[0],0,0,0,0,0,0);
    [] var edges = 0;
    [] var white = 0;
    [] var dark = 0;
    [] var y = 276;
    [pixels,y] while (pixels && y<290) {
        [] var x = 376;
        [x] while (x<544) {
            [load32,pixels,x,y] var color = load32(pixels,4*(960*y+x));
            [color] if (color) {
                [edges] edges = edges+1;
                [color] if (color==4294967295) { [white] white = white+1; }
                [color] if (color==4279243029) { [dark] dark = dark+1; }
            }
            [x] x = x+1;
        }
        [y] y = y+1;
    }
    [finishUI,edges,white,dark] return finishUI() && edges==56 && white && dark && white+dark==edges;
}

// Exercise every zoom on full-size and very thin selections. Even after
// rounding both axes up, the overlay must fit a single 36 MiB bitmap.
unverified proc checkOutlineScales(cols,rows) uses [selectionOutlineScale] {
    [] var zoom = 1;
    [zoom] while (zoom<=800) {
        [selectionOutlineScale,cols,rows,zoom] var scale = selectionOutlineScale(cols,rows,zoom);
        [cols,scale] var w = (cols*scale+99)/100;
        [rows,scale] var h = (rows*scale+99)/100;
        [scale,zoom,w,h,cols,rows] if (scale<1 || (cols*rows<=9437184 && scale<(zoom<100 ? zoom : 100)) || scale>zoom ||
            w>8192 || h>8192 || w*h>9437184) { [] return 0; }
        // Oversize documents use every available percentage point.
        [cols,rows,scale,zoom] if (cols*rows>9437184 && scale<zoom &&
            ((cols*(scale+1)+99)/100)*((rows*(scale+1)+99)/100)<=9437184) { [] return 0; }
        [zoom] zoom = zoom+1;
    }
    [] return 1;
}

// A wand selection spanning A4 used to stall the first brush overlay
// at 100% and when reducing a magnified view back to native dimensions.
unverified proc checkA4Outline(w,h,zoom,flip) uses [createCanvas,selectWand,setCanvasZoom,selectionOutline,abiCall,symbol] {
    [createCanvas,w,h,selectWand] if (createCanvas(w,h,1)!=1 || !selectWand(0,0,0,0,0)) { [] return 0; }
    [setCanvasZoom,zoom] setCanvasZoom(zoom);
    [selectionOutline,w,h,flip] var image = selectionOutline(w,h,flip);
    [image,abiCall,symbol,w,h] return image && abiCall(symbol("CGImageGetWidth"),image,0,0,0,0,0,0)==w &&
        abiCall(symbol("CGImageGetHeight"),image,0,0,0,0,0,0)==h;
}

unverified proc checkSelectionUI() uses [state,marquee,selection,selectionContains,selectionTolerance,selectMap,clickSelectTest,refreshSelectionMenu,selectionItems,msg,keyEvent,pointerEvent,docWidth,docHeight,setCanvasZoom,checkMaskPixels,checkBrushContour,lassoSize,beginUI,drawToolOverlay,finishUI,layerPointer,rasterOffset,store32,viewSample,controlResize,historyCursor,checkOutlineScales,checkA4Outline] {
    // The caller supplies a fresh document and native menu.
    [historyCursor] var edits = historyCursor[1];
    [setCanvasZoom] setCanvasZoom(400);
    [state,docWidth] state[5] = 480-2*docWidth();
    [state,docHeight] state[6] = 310-2*docHeight();
    [clickSelectTest,marquee,state] if (!clickSelectTest(370) || state[3]!=6 || marquee[0]) { [] return 1201; }
    [pointerEvent] if (!pointerEvent(1,400,240,960,620) || !pointerEvent(2,520,360,960,620)) { [] return 1202; }
    [clickSelectTest,pointerEvent,selection] if (!clickSelectTest(377) || !pointerEvent(1,420,270,960,620) ||
        !pointerEvent(2,444,294,960,620) || selection[5]!=2) { [] return 1203; }
    [pointerEvent,marquee] if (!pointerEvent(1,482,27,960,620) || marquee[1]!=1 ||
        !pointerEvent(1,548,300,960,620) || !pointerEvent(2,564,342,960,620)) { [] return 1204; }
    [refreshSelectionMenu] refreshSelectionMenu();
    [msg,selectionItems] if (!msg(selectionItems[0],"state") || !msg(selectionItems[6],"state") || msg(selectionItems[7],"state")) { [] return 1205; }
    [checkMaskPixels] if (!checkMaskPixels(1,0)) { [] return 1206; }
    [keyEvent,checkBrushContour] if (!keyEvent(11,0,960,620) || !checkBrushContour() ||
        !keyEvent(15,0,960,620)) { [] return 1221; }
    [state] state[20] = 1;
    [checkMaskPixels] if (!checkMaskPixels(2,0)) { [] return 1207; }
    [state] state[21] = 90;
    [checkMaskPixels] if (!checkMaskPixels(1,0) || !checkMaskPixels(2,1)) { [] return 1208; }
    [state] state[20] = 0;
    [state] state[21] = 0;
    [clickSelectTest,marquee,pointerEvent] if (!clickSelectTest(378) || !clickSelectTest(371) || marquee[0]!=1 ||
        !pointerEvent(1,400,240,960,620) || !pointerEvent(2,520,360,960,620)) { [] return 1209; }
    [selectionContains,viewSample,checkMaskPixels] if (selectionContains(viewSample(402,242,0),viewSample(402,242,1)) ||
        !checkMaskPixels(1,0)) { [] return 1210; }
    [selectMap] var version = selectMap[1];
    [clickSelectTest,keyEvent,pointerEvent,lassoSize] if (!clickSelectTest(375) || !keyEvent(0,0,960,620) ||
        !pointerEvent(1,410,245,960,620) || !pointerEvent(6,500,245,960,620) ||
        !pointerEvent(6,410,340,960,620) || lassoSize[0]!=3) { [] return 1211; }
    [beginUI] if (!beginUI(960,620,1)) { [] return 1212; }
    [drawToolOverlay] drawToolOverlay(960,620);
    [finishUI,keyEvent,pointerEvent,selectMap,version,lassoSize] if (!finishUI() || !keyEvent(53,0,960,620) || lassoSize[0] ||
        pointerEvent(2,410,340,960,620) || selectMap[1]!=version) { [] return 1213; }
    // The in-flight path keeps its tool even if the next tool changes.
    [clickSelectTest,pointerEvent,keyEvent,selectionContains,viewSample] if (!clickSelectTest(372) ||
        !pointerEvent(1,410,245,960,620) || !pointerEvent(6,500,245,960,620) || !keyEvent(15,0,960,620) ||
        !pointerEvent(2,410,340,960,620) || !selectionContains(viewSample(430,265,0),viewSample(430,265,1)) ||
        selectionContains(viewSample(485,315,0),viewSample(485,315,1))) { [] return 1214; }
    [clickSelectTest,selectionContains,viewSample,keyEvent] if (!clickSelectTest(380) ||
        selectionContains(viewSample(430,265,0),viewSample(430,265,1)) || !keyEvent(34,1179648,960,620) ||
        !selectionContains(viewSample(430,265,0),viewSample(430,265,1))) { [] return 1215; }
    [clickSelectTest,selectionTolerance,pointerEvent] if (!clickSelectTest(373) || selectionTolerance()!=24 ||
        !pointerEvent(1,649,28,900,580) || selectionTolerance()!=0 ||
        !pointerEvent(2,718,28,900,580) || selectionTolerance()!=255 ||
        !pointerEvent(1,649,28,960,620) || !pointerEvent(2,649,28,960,620) ||
        selectionTolerance()!=0) { [] return 1216; }
    [layerPointer] var dst = layerPointer(0);
    [viewSample] var x = viewSample(480,310,0);
    [viewSample] var y = viewSample(480,310,1);
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x,y),4294967295);
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x+2,y),4294967295);
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x+3,y),16777216);
    [pointerEvent,selectionContains,x,y,state] if (!pointerEvent(1,480,310,960,620) || state[10] ||
        !selectionContains(x,y) || selectionContains(x+2,y)) { [] return 1217; }
    [keyEvent,pointerEvent,selectionContains,x,y] if (!keyEvent(13,131072,960,620) || !pointerEvent(1,480,310,960,620) ||
        !selectionContains(x+2,y) || selectionContains(x+3,y)) { [] return 1218; }
    [clickSelectTest,selectionContains,x,y] if (!clickSelectTest(381) || !selectionContains(x+3,y) || selectionContains(x+1,y)) { [] return 1219; }
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x,y),0);
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x+2,y),0);
    [store32,dst,rasterOffset,x,y] store32(dst,rasterOffset(x+3,y),0);
    [marquee] marquee[2] = 0;
    [keyEvent,historyCursor,edits,selection] if (!keyEvent(2,1048576,960,620) || !keyEvent(15,0,960,620) ||
        !keyEvent(11,0,960,620) || historyCursor[1]!=edits || selection[0]) { [] return 1220; }
    [checkOutlineScales] if (!checkOutlineScales(7680,1) || !checkOutlineScales(1,7680) ||
        !checkOutlineScales(7680,4320) || !checkOutlineScales(3508,4961) ||
        !checkOutlineScales(4096,2304) || !checkOutlineScales(2304,4096) ||
        !checkOutlineScales(2480,3508) || !checkOutlineScales(3508,2480)) { [] return 1222; }
    [checkA4Outline] if (!checkA4Outline(2480,3508,100,0) || !checkA4Outline(3508,2480,800,1)) { [] return 1223; }
    [controlResize] controlResize(960,620);
    [] return 0;
}
