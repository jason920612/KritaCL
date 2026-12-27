// Reject junk after a number and missing values. The sentinel 1001 is
// outside all three user ranges.
unverified proc transformNumber(field,low,high) uses [msg,msg1] {
    [msg,field] var s = msg(field,"stringValue");
    [msg,s] var n = msg(s,"length");
    [n] if (!n || n>5) { [] return 1001; }
    [msg1,s] var neg = msg1(s,"characterAtIndex:",0)==45;
    [neg] var i = neg;
    [i,n] if (i>=n) { [] return 1001; }
    [] var value = 0;
    [i,n] while (i<n) {
        [msg1,s,i] var c = msg1(s,"characterAtIndex:",i);
        [c] if (c<48 || c>57) { [] return 1001; }
        [value,c] value = value*10+c-48;
        [i] i = i+1;
    }
    [neg] if (neg) { [value] value = -value; }
    [value,low,high] return value<low || value>high ? 1001 : value;
}

unverified proc transformField(container,y,title,initial) uses [msg1,classOf,ns,msgV,vec] {
    [msg1,classOf,ns,title] var caption = msg1(classOf("NSTextField"),"labelWithString:",ns(title));
    [msgV,caption,vec,y] msgV(caption,"setFrame:",0,0,0,0,vec(0,y,220,24));
    [msg1,container,caption] msg1(container,"addSubview:",caption);
    [msg1,classOf,ns,initial] var field = msg1(classOf("NSTextField"),"textFieldWithString:",ns(initial));
    [msgV,field,vec,y] msgV(field,"setFrame:",0,0,0,0,vec(223,y,89,25));
    [msg1,container,field] msg1(container,"addSubview:",field);
    [field] return field;
}

unverified proc transformPanel() uses [paintUp,state,classOf,msg,msg1,msg3,msgV,ns,vec,transformField,transformNumber,affineLayer] {
    [paintUp] paintUp();
    [state] state[10] = 0;
    [msg,classOf] var alert = msg(msg(classOf("NSAlert"),"new"),"autorelease");
    [msg1,alert,ns] msg1(alert,"setMessageText:",ns("縮放與旋轉"));
    [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("以選取範圍或畫布中心為基準。超出範圍的部分會裁切。請先解除 Alpha 鎖定。"));
    [msg,msgV,classOf,vec] var view = msg(msgV(msg(classOf("NSView"),"alloc"),"initWithFrame:",0,0,0,0,vec(0,0,320,142)),"autorelease");
    [transformField,view] var width = transformField(view,108,"寬度 %（1–1000）","100");
    [transformField,view] var height = transformField(view,75,"高度 %（1–1000）","100");
    [transformField,view] var angle = transformField(view,42,"順時針角度（−360 至 360）","0");
    [msg3,classOf,ns] var linear = msg3(classOf("NSButton"),"checkboxWithTitle:target:action:",ns("雙線性插值（關閉可保留像素邊緣）"),0,0);
    [msgV,linear,vec] msgV(linear,"setFrame:",0,0,0,0,vec(0,5,318,26));
    [msg1,linear] msg1(linear,"setState:",1);
    [msg1,view,linear] msg1(view,"addSubview:",linear);
    [msg1,alert,view] msg1(alert,"setAccessoryView:",view);
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("套用"));
    [msg1,alert,ns] msg1(alert,"addButtonWithTitle:",ns("取消"));
    [msg1,msg,alert,width] msg1(msg(alert,"window"),"setInitialFirstResponder:",width);
    [msg,alert] while (msg(alert,"runModal")==1000) {
        [transformNumber,width] var sx = transformNumber(width,1,1000);
        [transformNumber,height] var sy = transformNumber(height,1,1000);
        [transformNumber,angle] var degrees = transformNumber(angle,-360,360);
        [sx,sy,degrees] if (sx<=1000 && sy<=1000 && degrees<=360) {
            [affineLayer,sx,sy,degrees,msg,linear] return affineLayer(sx,sy,degrees,msg(linear,"state")==1);
        }
        [msg1,alert,ns] msg1(alert,"setInformativeText:",ns("請輸入範圍內的整數。"));
    }
    [] return 0;
}
