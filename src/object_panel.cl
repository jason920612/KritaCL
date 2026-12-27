// Vector mode has its own z-order and selection. Never send a click on an
// object row to the layer underneath it. Topmost objects appear first.
buffer objectList[4]; // top row, active + 1, count, height
unverified proc objectRows(h) uses [dockHeight,uiClamp] {
    [dockHeight,uiClamp,h] return uiClamp((dockHeight(2,h)-34)/31,1,128);
}
unverified proc objectOffset(h) uses [objectList,objectRows,vectorCount,vectorSelected,uiClamp,dockHeight] {
    [objectRows,h] var rows = objectRows(h);
    [vectorCount] var n = vectorCount();
    [vectorSelected] var id = vectorSelected()+1;
    [dockHeight,h] var height = dockHeight(2,h);
    [n,rows] if (n<=rows) { [objectList] objectList[0] = 0; }
    else {
        [objectList,id,n,height] if (id && (objectList[1]!=id || objectList[2]!=n || objectList[3]!=height)) {
            [objectList,n,id,rows,uiClamp] objectList[0] = uiClamp(objectList[0],n-id-rows+1,n-id);
        }
        [objectList,n,rows,uiClamp] objectList[0] = uiClamp(objectList[0],0,n-rows);
    }
    [objectList,id] objectList[1] = id;
    [objectList,n] objectList[2] = n;
    [objectList,height] objectList[3] = height;
    [objectList] return objectList[0];
}
unverified proc objectScroll(delta,h) uses [objectOffset,objectRows,vectorCount,objectList,uiClamp] {
    [objectOffset,h] var old = objectOffset(h);
    [vectorCount,objectRows,h] var limit = vectorCount()-objectRows(h);
    [limit] if (limit<=0) { [] return 0; }
    [objectList,uiClamp,old,delta,limit] objectList[0] = uiClamp(old+(delta>0 ? -1 : 1),0,limit);
    [objectList,old] return old!=objectList[0];
}
unverified proc objectScrollTo(y,h) uses [uiLayerY,objectRows,vectorCount,objectList,uiClamp,objectOffset] {
    [objectOffset,h] objectOffset(h);
    [vectorCount,objectRows,h] var limit = vectorCount()-objectRows(h);
    [limit] if (limit<=0) { [] return 0; }
    [objectRows,h] var length = 31*objectRows(h)-3;
    [length,vectorCount,objectRows,h,uiClamp] var thumb = uiClamp(length*objectRows(h)/vectorCount(),12,length-1);
    [uiLayerY,y,h,thumb] var pos = y-uiLayerY(h)-32-thumb/2;
    [objectList,uiClamp,pos,limit,length,thumb] objectList[0] = uiClamp((pos*limit+(length-thumb)/2)/(length-thumb),0,limit);
    [] return 1;
}
unverified proc objectAction(op) uses [vectorMode,vectorSelected,vectorCount,vectorDuplicate,vectorArrange,vectorDelete,enterVectorEdit,vectorSelect,vectorReadStyle] {
    [vectorSelected] var i = vectorSelected();
    [vectorMode,i,op] if (!vectorMode() || i<0 || op<0 || op>5) { [] return 0; }
    [op,vectorDuplicate,vectorArrange,vectorCount,vectorDelete,i] var ok = op==0 ? vectorDuplicate() :
        op==3 ? vectorDelete() : vectorArrange(op==4 ? vectorCount()-1 : op==5 ? 0 : op==1 ? i+1 : i-1);
    [ok] if (!ok) { [] return 0; }
    [op,vectorCount] if (op==3 && vectorCount()) {
        [vectorSelect,vectorCount,i] vectorSelect(i<vectorCount() ? i : i-1);
    }
    [enterVectorEdit] enterVectorEdit();
    [vectorReadStyle] vectorReadStyle();
    [] return 1;
}
unverified proc objectHit(x,y,h) uses [uiLayerY,objectAction,objectOffset,objectRows,vectorCount,vectorSelect,enterVectorEdit,uiPicker,objectScrollTo] {
    [y,h,uiLayerY] var dy = y-uiLayerY(h);
    [dy] if (dy<32) {
        [x,dy] if (x>=100 && x<236 && dy>=2 && dy<30) { [objectAction,x] objectAction((x-100)/34); }
        [] return 1;
    }
    [x] if (x>=229) {
        [objectScrollTo,y,h] if (objectScrollTo(y,h)) { [uiPicker] uiPicker[4] = 8; [] return 9; }
        [] return 1;
    }
    [dy] var row = (dy-32)/31;
    [vectorCount,objectOffset,h,row] var i = vectorCount()-1-objectOffset(h)-row;
    [row,objectRows,h,i,x] if (row<objectRows(h) && i>=0 && x>=8) {
        [vectorSelect,i] vectorSelect(i);
        [enterVectorEdit] enterVectorEdit();
    }
    [] return 1;
}
unverified proc objectTitle(i) uses [capture,num,put,finish,vectorGet,tr] {
    [vectorGet,i] var kind = vectorGet(i,0);
    [capture] capture();
    [put,kind,tr,vectorGet,i] put(kind==7 ? tr("直線","Line") : kind==8 ? tr("矩形","Rectangle") :
        kind==9 ? tr("橢圓","Ellipse") : kind==20 ? tr("開放曲線","Open Path") :
        vectorGet(i,5) ? tr("封閉輪廓","Outline") : tr("實心曲線","Filled Path"));
    [put] put("  ");
    [num,i] num(i+1);
    [finish] return finish();
}
unverified proc objectPanel(x,h) uses [uiLayerY,vectorCount,vectorSelected,vectorGet,uiRound,label,rect,line,tr,uiValue,objectOffset,objectRows,objectTitle,uiClamp,objectThumb] {
    [uiLayerY,h] var y = uiLayerY(h);
    [vectorCount] var n = vectorCount();
    [vectorSelected] var active = vectorSelected();
    [label,x,y,tr] label(x+20,y+7,13,16053750,tr("物件","Objects"));
    [label,x,y,n,uiValue] label(x+73,y+8,12,12041670,uiValue(n,""));
    [active,n] var c = active>=0 && n<128 ? 14935786 : 6448746;
    [uiRound,x,y,c] uiRound(x+110,y+8,12,12,c);
    [uiRound,x,y] uiRound(x+111,y+9,10,10,2829359);
    [uiRound,x,y,c] uiRound(x+114,y+12,12,12,c);
    [uiRound,x,y] uiRound(x+115,y+13,10,10,2829359);
    [active,n] c = active>=0 && active<n-1 ? 14935786 : 6448746;
    [line,x,y,c] line(x+145,y+19,x+151,y+13,2,c);
    [line,x,y,c] line(x+151,y+13,x+157,y+19,2,c);
    [active] c = active>0 ? 14935786 : 6448746;
    [line,x,y,c] line(x+179,y+13,x+185,y+19,2,c);
    [line,x,y,c] line(x+185,y+19,x+191,y+13,2,c);
    [active] c = active>=0 ? 14935786 : 6448746;
    [rect,x,y,c] rect(x+211,y+10,16,2,c);
    [rect,x,y,c] rect(x+216,y+7,6,2,c);
    [line,x,y,c] line(x+213,y+14,x+214,y+23,2,c);
    [line,x,y,c] line(x+214,y+23,x+224,y+23,2,c);
    [line,x,y,c] line(x+224,y+23,x+225,y+14,2,c);
    [objectRows,h] var rows = objectRows(h);
    [objectOffset,h] var offset = objectOffset(h);
    [n] if (!n) { [label,x,y,tr] return label(x+20,y+42,12,12041670,tr("按 J 開始繪製路徑","Press J to draw a path")); }
    [n,rows] if (n>rows) {
        [rows] var length = rows*31-3;
        [length,rows,n,uiClamp] var thumb = uiClamp(length*rows/n,12,length-1);
        [uiRound,x,y,length] uiRound(x+233,y+32,7,length,1710877);
        [uiRound,x,y,thumb,offset,n,rows,length] uiRound(x+233,y+32+(length-thumb)*offset/(n-rows),7,thumb,8883867);
    }
    [] var j = 0;
    [j,rows,offset,n] while (j<rows && j+offset<n) {
        [n,offset,j] var i = n-offset-j-1;
        [y,j] var top = y+32+31*j;
        [uiRound,x,top,i,active] uiRound(x+9,top,218,28,i==active ? 2901083 : 3555143);
        [uiRound,x,top] uiRound(x+16,top+4,32,20,1710877);
        [objectThumb,i,x,top] objectThumb(i,x+18,top+6);
        [label,x,top,i,objectTitle] label(x+57,top+6,12,16053750,objectTitle(i));
        [label,x,top,uiValue,vectorGet,i] label(x+182,top+6,12,14935786,uiValue(vectorGet(i,7),"%"));
        [j] j = j+1;
    }
    [] return 1;
}
