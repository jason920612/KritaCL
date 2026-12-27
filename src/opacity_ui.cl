// A painted transparency mask is independent of a linked layer's Alpha
// and of the A/B/C visibility groups. Keep its controls on the paint row.
// 0 absent, 1 enabled, 2 disabled. Logical order can change after undo.
unverified proc opacityBadge(i) uses [layerSlot,slotMap,slotDisabled] {
    [layerSlot,i] var slot = layerSlot(i);
    [slot,slotMap] if (slot<0 || !slotMap(slot)) { [] return 0; }
    [slot,slotDisabled] return slotDisabled(slot) ? 2 : 1;
}

unverified proc opacityAvailable(id) uses [layerActive,opacityBadge,selection,opacityEditing,layerLock,layerId,stackInfo,state,slotFilter,layerSlot,matteEditOwner,matteCount,matteEffectKind,matteActive,mattePivot,matteList,matteHasEffects] {
    [id,state] if (id<0 || id>12 || state[19]) { [] return 0; }
    // Group editing must still offer Done, Solo and grayscale fills
    // even if the selected child has no transparency mask of its own.
    [opacityEditing,matteEditOwner] if (opacityEditing() && matteEditOwner()<0) {
        [id,selection] return id>=3 && id!=7 && (id!=9 || selection[0]);
    }
    [layerActive] var i = layerActive();
    [opacityBadge,i] var badge = opacityBadge(i);
    [badge] if (!badge) { [id,selection] return id<=1 || (id==2 && selection[0]); }
    [layerSlot,i] var p = layerSlot(i);
    [matteEffectKind,p,matteActive] if (matteEffectKind(p,matteActive(p))==3) { [id] return id==4 || id==8; }
    [matteEffectKind,p,matteActive] if (matteEffectKind(p,matteActive(p))==2) {
        [id,badge,mattePivot,matteList,p] return id==8 || (id==4 && (badge==1 || !mattePivot(matteList(p))));
    }
    [id] if (id<=2) { [] return 0; }
    [id] if (id==3) { [badge] return badge==1; }
    [id] if (id==7) { [badge,layerLock,layerId,i,stackInfo,slotFilter,layerSlot,matteCount,matteHasEffects,matteList,p] return badge==1 && !matteHasEffects(matteList(p)) && matteCount(p)==1 && !layerLock(i) && !slotFilter(layerSlot(i)) && layerId(i)!=stackInfo[2]; }
    [id] if (id==9) { [selection] return selection[0]; }
    [id] if (id>=10) { [opacityEditing] return opacityEditing(); }
    [] return 1;
}

// Settle a captured stroke before redirecting future samples. Entering the
// mask always selects the brush, but keeps foreground and brush settings.
unverified proc opacityUI(id) uses [opacityAvailable,paintUp,dismissPickers,cancelSelectionGesture,state,opacityCommand,opacityEditing,folderReveal,folderOf,layerActive] {
    [opacityAvailable,id] if (!opacityAvailable(id)) { [] return 0; }
    [paintUp] paintUp();
    [cancelSelectionGesture] cancelSelectionGesture();
    [dismissPickers] dismissPickers();
    [state] state[10] = 0;
    [opacityEditing] var prior = opacityEditing();
    [opacityCommand,id] var ok = opacityCommand(id);
    [prior,opacityEditing] if (!prior && opacityEditing()) {
        [state] state[13] = 0;
        [state] state[3] = 0;
        [folderReveal,folderOf,layerActive] folderReveal(folderOf(layerActive()));
    }
    [ok] return ok;
}

unverified proc opacityToolAllowed(tool) uses [opacityEditing] {
    [tool,opacityEditing] return tool<=3 || tool==6 || !opacityEditing();
}

// Bound work to 1600 byte samples per visible badge, even on a 4 MP
// document. Center four samples on each axis of a destination pixel.
// Uniform runs share a single draw call on white or black masks.
unverified proc opacityThumbnail(plane,x,y) uses [layerSlot,docWidth,docHeight,uiClamp,load32,rect,slotMap] {
    [layerSlot,plane] var slot = layerSlot(plane);
    [slot,slotMap] if (slot<0 || !slotMap(slot)) { [] return 0; }
    [slot,slotMap] var map = slotMap(slot);
    [docWidth] var cols = docWidth();
    [docHeight] var rows = docHeight();
    [cols,rows] var span = cols>rows ? cols : rows;
    [uiClamp,span,cols] var w = uiClamp((10*cols+span/2)/span,1,10);
    [uiClamp,span,rows] var h = uiClamp((10*rows+span/2)/span,1,10);
    [x,w] x = x+(10-w)/2;
    [y,h] y = y+(10-h)/2;
    [rect,x,y,w,h] rect(x-1,y-1,w+2,h+2,8883867);
    [] var row = 0;
    [row,h] while (row<h) {
        [] var first = 0;
        [] var tone = -1;
        [] var col = 0;
        [col,w] while (col<=w) {
            [] var gray = -1;
            [col,w] if (col<w) {
                [] var total = 0;
                [] var j = 0;
                [j] while (j<4) {
                    [row,j,rows,h,cols] var offset = (row*8+j*2+1)*rows/(8*h)*cols;
                    [] var i = 0;
                    [i] while (i<4) {
                        [total,load32,map,offset,col,i,cols,w] total = total+load32(map,offset+(col*8+i*2+1)*cols/(8*w))%256;
                        [i] i = i+1;
                    }
                    [j] j = j+1;
                }
                [total] gray = (total+8)/16;
            }
            [gray,tone] if (gray!=tone) {
                [col,first] if (col>first) { [rect,x,first,y,row,col,tone] rect(x+first,y+row,col-first,1,tone*65793); }
                [col] first = col;
                [gray] tone = gray;
            }
            [col] col = col+1;
        }
        [row] row = row+1;
    }
    [] return 1;
}

unverified proc drawOpacityBadge(x,cy,badge,editing,plane) uses [uiRound,opacityThumbnail,line,label,english,tr,matteCount,layerSlot,uiValue,matteEffectKind,matteActive] {
    [badge,editing] var edge = editing ? 8372203 : badge==2 ? 6448746 : 5075136;
    [uiRound,x,cy,edge] uiRound(x+186,cy-9,41,18,edge);
    [uiRound,x,cy,editing] uiRound(x+187,cy-8,39,16,editing ? 2513283 : 2434600);
    [opacityThumbnail,plane,x,cy] opacityThumbnail(plane,x+190,cy-5);
    [badge] if (badge==2) { [line,x,cy] line(x+189,cy+6,x+201,cy-6,2,16700276); }
    [layerSlot,plane] var p = layerSlot(plane);
    [matteCount,p] var n = matteCount(p);
    [matteEffectKind,p,matteActive] var kind = matteEffectKind(p,matteActive(p));
    [kind,n] if (kind && n==1) {
        [label,x,cy,badge,kind] return label(x+204,cy-7,11,badge==2 ? 12041670 : 16777215,kind==3 ? "◈" : kind==1 ? "ƒx" : "↗");
    }
    [n] if (n>1) { [label,x,n,cy,uiValue] return label(x+(n<10 ? 209 : n<100 ? 206 : 203),cy-7,11,16777215,uiValue(n,"")); }
    [label,x,cy,badge,editing,english,tr] return label(x+202,cy-7,english() ? 9 : 11,badge==2 ? 12041670 : 16777215,
        badge==2 ? tr("停用","Off") : editing ? tr("編輯","Edit") : tr("遮罩","Mask"));
}

// Cursor feedback owns points 0–250. Even a 900-point window leaves a
// 335-point strip before the paper button for the target and exit action.
unverified proc opacityStatus(w,y) uses [state,uiRound,label,rect,layerActive,layerVisible,layerOpacity,folderOf,folderVisible,folderOpacity,folderParent,opacitySolo,tr,english,matteEditOwner] {
    [layerActive] var i = layerActive();
    [matteEditOwner] var owner = matteEditOwner();
    [owner,layerVisible,i,layerOpacity] var visible = owner<0 || (layerVisible(i) && layerOpacity(i));
    [owner,folderOf,i] var parent = owner<0 ? -owner : folderOf(i);
    [parent,visible] while (parent && visible) {
        [visible,folderVisible,folderOpacity,parent] visible = visible && folderVisible(parent) && folderOpacity(parent);
        [folderParent,parent] parent = folderParent(parent);
    }
    [opacitySolo] var solo = opacitySolo();
    [uiRound,y,visible,solo] uiRound(255,y+3,81,20,!visible ? 7618335 : solo ? 3704520 : 2513283);
    [label,y,visible,solo,tr,english,owner] label(263,y+5,english() && !visible ? 11 : 12,16777215,!visible ? (owner<0 ? tr("群組不可見","Group hidden") : tr("圖層不可見","Layer hidden")) :
        solo ? tr("灰階 Solo","Mask solo") : owner<0 ? tr("群組遮罩","Group mask") : tr("遮罩 Mask","Edit mask"));
    [] var j = 0;
    [j] while (j<2) {
        [j] var x = 342+j*72;
        [j] var color = j ? 16777215 : 0;
        [uiRound,x,y,state,color] uiRound(x,y+3,66,20,!state[3] && state[1]==color ? 3704520 : 3750462);
        [rect,x,y] rect(x+6,y+7,12,12,12041670);
        [rect,x,y,color] rect(x+7,y+8,10,10,color);
        [label,x,y,j,tr] label(x+23,y+5,12,16777215,j ? tr("白顯示","Show") : tr("黑隱藏","Hide"));
        [j] j = j+1;
    }
    [uiRound,y] uiRound(486,y+3,98,20,3750462);
    [label,y,tr] label(495,y+5,12,16777215,tr("結束遮罩  Esc","Exit mask  Esc"));
    [w] if (w>=1060) {
        [label,y,visible,solo,w,tr,english,owner] label(596,y+5,english() && w<1140 ? 11 : 12,12041670,!visible ? (owner<0 ? tr("請先顯示群組或提高不透明度","Show group or raise opacity") : tr("請先顯示圖層或提高不透明度","Show layer or raise opacity")) :
            solo ? tr("按「灰階」返回合成影像","Click solo to view all layers") :
            w>=1140 ? tr("按「遮罩」單獨檢視  ·  灰階控制透明度","Click Edit mask for grayscale view") : tr("按「遮罩」單獨檢視","Click Edit mask to solo"));
    }
    [] return 1;
}

unverified proc opacityStatusHit(x) uses [state,opacityUI] {
    [x] if (x>=255 && x<336) { [opacityUI] opacityUI(12); [] return 1; }
    [x] if (x>=486 && x<584) { [opacityUI] opacityUI(3); [] return 1; }
    [x] if ((x>=342 && x<408) || (x>=414 && x<480)) {
        [state,x] state[1] = x>=414 ? 16777215 : 0;
        [state] state[3] = 0;
        [state] state[13] = 0;
    }
    [] return 1;
}
