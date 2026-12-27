// The brush docker becomes the path editor while the Pen is active or a
// path is selected. All commands are also in the Vector menu.
unverified proc curveButton(index) uses [curveDrawing,curveItem,vectorGet] {
    [curveDrawing] if (curveDrawing()) {
        [index] return index==0 ? 0 : index==1 ? 2 : index==2 ? 1 : index==3 ? 5 : index==4 ? 6 : 7;
    }
    [index,vectorGet,curveItem] return !index ? 5 : index==1 ? 6 : index==2 ? 4 : index==3 ? 2 :
        index==4 ? (vectorGet(curveItem(),0)==20 ? 3 : 0) : 7;
}
unverified proc curveAvailable(op) uses [curveSize,curveNode,vectorCount] {
    [curveSize] var n = curveSize();
    [op] if (!op) { [vectorCount] return vectorCount()<128; }
    [op] if (op==1) { [] return 1; }
    [op] if (op==2) { [n] return n>=2; }
    [op] if (op==3) { [n] return n>=2 && n<64; }
    [n,curveNode,op] return n>=2 && curveNode()>=0 && (op!=4 || n<64) && (op!=7 || n>2);
}
unverified proc curveButtonText(op) uses [vectorGet,curveItem,tr] {
    [op,vectorGet,curveItem,tr] return !op ? tr("新路徑","New") : op==1 ? tr("完成","Done") :
        op==2 ? (vectorGet(curveItem(),0)==21 ? tr("打開","Open") : tr("閉合","Close")) :
        op==3 ? tr("接續","Extend") : op==4 ? tr("插入節點","Insert") : op==5 ? tr("平滑","Smooth") :
        op==6 ? tr("尖角","Corner") : tr("刪除節點","Remove");
}
unverified proc curveHint() uses [curveDrawing,curveSize,tr,curveNode,vectorCount] {
    [curveDrawing] if (curveDrawing()) {
        [curveSize] var n = curveSize();
        [tr,n,vectorCount] return !n && vectorCount()>=128 ? tr("物件已滿，請先刪除物件","Object limit reached") :
            n>=64 ? tr("已達 64 點，可閉合或完成","64 nodes. Close or finish") :
            n<2 ? tr("點擊加節點，拖曳拉出曲線","Click to add, drag to curve") :
            tr("點起點閉合，按 Return 完成","Click first to close, ↩ to finish");
    }
    [curveNode,tr] return curveNode()<0 ? tr("選節點調整，拖曳線段移動","Select a node or drag the path") :
        tr("⌥ 拖曳拉出雙向控制柄","⌥ drag for paired handles");
}
unverified proc curvePanel(x,h) uses [dockY,dockHeight,curveButton,curveButtonText,curveAvailable,curveSize,curveHint,uiValue,uiRound,label,tr,english] {
    [dockY,h] var y = dockY(1,h);
    [dockHeight,h] var height = dockHeight(1,h);
    [height] var small = height<100;
    [small] var top = small ? 22 : 34;
    [height,top,small] var pitch = (height-top-(small ? 2 : 25))/2;
    [label,x,y,small,tr] label(x+21,y+(small ? 3 : 8),small ? 12 : 14,16053750,tr("貝茲路徑","Bézier Path"));
    [curveSize] var n = curveSize();
    [label,x,y,small,uiValue,n,tr] label(x+151,y+(small ? 3 : 9),12,7715308,uiValue(n,tr(" / 64 節點"," / 64 nodes")));
    [] var k = 0;
    [k] while (k<6) {
        [k,curveButton] var op = curveButton(k);
        [op,curveAvailable] var enabled = curveAvailable(op);
        [op,enabled] var accent = op==1 && enabled;
        [x,k] var bx = x+12+k%3*76;
        [y,top,k,pitch] var by = y+top+k/3*pitch;
        [uiRound,bx,by,pitch,enabled,accent] uiRound(bx,by,71,pitch-4,accent ? 7715308 : enabled ? 4146506 : 3158839);
        [op,english] var inset = english() ? (op==5 || op==7 ? 12 : op==4 ? 19 : op==3 || op==6 ? 15 : 19) : op==4 || op==7 ? 11 : !op ? 17 : 23;
        [label,bx,inset,by,pitch,accent,enabled,op,curveButtonText] label(bx+inset,by+(pitch-20)/2,12,
            accent ? 1251618 : enabled ? (op==7 ? 16756137 : 16053750) : 8159889,curveButtonText(op));
        [k] k = k+1;
    }
    [small] if (!small) { [label,x,y,height,curveHint] label(x+14,y+height-23,12,12041670,curveHint()); }
    [] return 1;
}
unverified proc curvePanelHit(x,y,h) uses [dockHeight,curveButton,curveAvailable,curveAction] {
    [dockHeight,h] var height = dockHeight(1,h);
    [height] var top = height<100 ? 22 : 34;
    [height,top] var pitch = (height-top-(height<100 ? 2 : 25))/2;
    [x,y,top,pitch] if (x<12 || x>=240 || y<top || y>=top+2*pitch ||
        (x-12)%76>=71 || (y-top)%pitch>=pitch-4) { [] return 1; }
    [curveButton,x,y,top,pitch] var op = curveButton((y-top)/pitch*3+(x-12)/76);
    [curveAvailable,op] if (curveAvailable(op)) { [curveAction,op] curveAction(op); }
    [] return 1;
}
unverified proc curveIcon(x,y,c) uses [line,disk,rect] {
    [line,x,y,c] line(x-10,y+8,x-8,y,2,c);
    [line,x,y,c] line(x-8,y,x-4,y-5,2,c);
    [line,x,y,c] line(x-4,y-5,x+2,y-7,2,c);
    [line,x,y,c] line(x+2,y-7,x+10,y-7,2,c);
    [line,x,y,c] line(x-10,y+8,x-10,y-7,1,c);
    [line,x,y,c] line(x-10,y-7,x+10,y-7,1,c);
    [disk,x,y,c] disk(x-10,y-7,2,c);
    [rect,x,y,c] rect(x-12,y+6,5,5,c);
    [rect,x,y,c] return rect(x+8,y-9,5,5,c);
}
