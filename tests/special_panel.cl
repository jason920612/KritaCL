// Exercise the native controls while hidden. Only Cancel is dispatched
// here so a live clone snapshot, if any, remains untouched.
unverified proc checkSpecialControls(root) uses [msg,msg1,sel,ns,dimension,specialValue,specialRespond,specialName] {
    [msg1,root] var modes = msg1(root,"viewWithTag:",1);
    [msg1,root] var image = msg1(root,"viewWithTag:",40);
    [msg,image] var preview = msg(image,"image");
    [modes,msg,preview,dimension,specialValue,root] if (!modes || msg(modes,"segmentCount")!=5 || !preview ||
        dimension(preview,"size",0)!=248 || dimension(preview,"size",1)!=184 || specialValue(root,1)!=1 ||
        specialValue(root,10)!=75 || specialValue(root,11)!=0 || specialValue(root,12)!=45) { [] return 3961; }
    [] var i = 1;
    [i] while (i<=12) {
        [msg1,root,i] var control = msg1(root,"viewWithTag:",i);
        [control,msg,sel] if (!control || msg(control,"action")!=sel("invoke") ||
            msg(msg(control,"target"),"selector")!=sel("stopModalWithCode:")) { [] return 3962; }
        [i] i = i==1 ? 4 : i==4 ? 6 : i==7 ? 10 : i+1;
    }
    [] i = 0;
    [i] while (i<5) {
        [msg1,modes,i] msg1(modes,"setSelectedSegment:",i);
        [specialRespond,root,msg1,modes,i,ns,specialName,msg,image,preview] if (!specialRespond(root,1) ||
            !msg1(msg1(modes,"labelForSegment:",i),"isEqualToString:",ns(specialName(i+1))) ||
            !msg(image,"image") || msg(image,"image")==preview ||
            !msg(msg(msg1(root,"viewWithTag:",41),"stringValue"),"length") ||
            msg(msg1(root,"viewWithTag:",11),"isHidden")!=(i<4) ||
            msg(msg1(root,"viewWithTag:",12),"isHidden")!=(i<4)) { [] return 3963; }
        [msg,image] preview = msg(image,"image");
        [i] i = i+1;
    }
    [msg1,root] msg1(msg1(root,"viewWithTag:",10),"setIntegerValue:",1);
    [msg1,root] msg1(msg1(root,"viewWithTag:",11),"setIntegerValue:",270);
    [msg1,root] msg1(msg1(root,"viewWithTag:",12),"setIntegerValue:",0);
    [specialRespond,root,msg1,msg,ns,image] if (!specialRespond(root,12) ||
        !msg1(msg(image,"accessibilityLabel"),"isEqualToString:",ns("#80FF00")) ||
        !msg1(msg(msg1(root,"viewWithTag:",30),"stringValue"),"isEqualToString:",ns("1%")) ||
        !msg1(msg(msg1(root,"viewWithTag:",31),"stringValue"),"isEqualToString:",ns("270°"))) { [] return 3964; }
    [msg1,modes] msg1(modes,"setSelectedSegment:",1);
    [specialRespond,root] if (!specialRespond(root,1)) { [] return 3965; }
    [msg1,modes] msg1(modes,"setSelectedSegment:",4);
    [specialRespond,root,specialValue] if (!specialRespond(root,1) || specialValue(root,12) ||
        specialValue(root,11)!=270 || specialRespond(root,6)) { [] return 3966; }
    [] return 0;
}

unverified proc checkSpecialPanel() uses [special,surface,msg,classOf,specialWindow,checkSpecialControls,specialValue] {
    [surface] var ctx = surface[0];
    [surface] var height = surface[1];
    [special] var kind = special[0];
    [special] var strength = special[1];
    [special] var angle = special[2];
    [special] var elevation = special[3];
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [specialWindow] var window = specialWindow(0,0,0,0);
    [msg,window] var root = msg(window,"contentView");
    [root,msg,window,checkSpecialControls] var status = !root || msg(window,"isVisible") ? 3960 : checkSpecialControls(root);
    [msg,window] msg(window,"close");
    [specialWindow] window = specialWindow(5,100,359,0);
    [msg,window] root = msg(window,"contentView");
    [status,root,specialValue] if (!status && (!root || specialValue(root,1)!=5 || specialValue(root,10)!=100 ||
        specialValue(root,11)!=359 || specialValue(root,12)!=0)) { [] status = 3967; }
    [msg,window] msg(window,"close");
    [msg,pool] msg(pool,"drain");
    [special,kind,strength,angle,elevation,surface,ctx,height] if (special[0]!=kind || special[1]!=strength ||
        special[2]!=angle || special[3]!=elevation || surface[0]!=ctx || surface[1]!=height) { [] return 3968; }
    [status] return status;
}
