// Hidden-window tests exercise presets and editing without ever calling
// artAccept or writing to the user's brush preferences.
unverified proc checkArtControls(root,values) uses [msg,msg1,ns,sel,dimension,load64,artName,artLabel,artMin,artMax,artParam,artDefault,artRespond] {
    [msg1,root] var tabs = msg1(root,"viewWithTag:",1);
    [msg1,root] var graph = msg1(root,"viewWithTag:",40);
    [msg,tabs,graph] if (!tabs || !graph || msg(tabs,"segmentCount")!=8 || msg(tabs,"selectedSegment")!=0) { [] return 3971; }
    [] var i = 1;
    [i] while (i<=12) {
        [msg1,root,i] var control = msg1(root,"viewWithTag:",i);
        [control,msg,sel] if (!control || msg(control,"action")!=sel("invoke") ||
            msg(msg(control,"target"),"selector")!=sel("stopModalWithCode:")) { [] return 3972; }
        [i] i = i==1 ? 4 : i==4 ? 6 : i==7 ? 10 : i+1;
    }
    [] var kind = 8;
    [kind] while (kind>0) {
        [msg1,tabs,kind] msg1(tabs,"setSelectedSegment:",kind-1);
        [artRespond,root,values,msg1,tabs,kind,ns,artName] if (!artRespond(root,values,1) ||
            !msg1(msg1(tabs,"labelForSegment:",kind-1),"isEqualToString:",ns(artName(kind)))) { [] return 3973; }
        [msg,graph] var image = msg(graph,"image");
        [image,dimension,msg,msg1,root] if (!image || dimension(image,"size",0)!=336 || dimension(image,"size",1)!=152 ||
            !msg(msg1(root,"viewWithTag:",45),"isHidden") || !msg(msg(msg1(root,"viewWithTag:",43),"stringValue"),"length")) { [] return 3974; }
        [] i = 0;
        [i] while (i<3) {
            [msg1,root,i] var slider = msg1(root,"viewWithTag:",10+i);
            [msg,slider,artParam,kind,i,dimension,artMin,artMax,msg1,root,ns,artLabel] if (
                msg(slider,"integerValue")!=artParam(kind,i) || dimension(slider,"minValue",0)!=artMin(kind,i) ||
                dimension(slider,"maxValue",0)!=artMax(kind,i) ||
                !msg1(msg(msg1(root,"viewWithTag:",20+i),"stringValue"),"isEqualToString:",ns(artLabel(kind,i)))) { [] return 3975; }
            [i] i = i+1;
        }
        [kind] kind = kind-1;
    }
    // Edit all three controls on the first brush. Move to the second
    // brush, restore its example, then return to the first draft.
    [] i = 0;
    [i] while (i<3) {
        [artParam,i,artMin,artMax] var value = artParam(1,i)==artMin(1,i) ? artMax(1,i) : artMin(1,i);
        [msg1,root,i,value] msg1(msg1(root,"viewWithTag:",10+i),"setIntegerValue:",value);
        [artRespond,root,values,i,load64,value] if (!artRespond(root,values,10+i) || load64(values+8*i)!=value) { [] return 3976; }
        [i] i = i+1;
    }
    [msg1,tabs] msg1(tabs,"setSelectedSegment:",1);
    [artRespond,root,values,msg,msg1,tabs,ns] if (!artRespond(root,values,1) ||
        !msg1(msg1(tabs,"labelForSegment:",0),"hasSuffix:",ns("•")) ||
        !msg(msg(msg1(root,"viewWithTag:",44),"stringValue"),"length")) { [] return 3977; }
    [msg1,root,artMax] msg1(msg1(root,"viewWithTag:",10),"setIntegerValue:",artMax(2,0));
    [artRespond,root,values,load64,artMax] if (!artRespond(root,values,10) || load64(values+24)!=artMax(2,0) ||
        !artRespond(root,values,4)) { [] return 3978; }
    [msg1,tabs] msg1(tabs,"setSelectedSegment:",0);
    [artRespond,root,values] if (!artRespond(root,values,1)) { [] return 3979; }
    [] i = 0;
    [i] while (i<3) {
        [load64,values,i,artDefault,artParam,msg,msg1,root] if (load64(values+24+8*i)!=artDefault(2,i) ||
            load64(values+8*i)==artParam(1,i) || msg(msg1(root,"viewWithTag:",10+i),"integerValue")!=load64(values+8*i)) { [] return 3980; }
        [i] i = i+1;
    }
    [artRespond,root,values] return artRespond(root,values,6) ? 3981 : 0;
}

unverified proc checkNaturalPanel() uses [msg,classOf,artActive,artParam,artDraft,artWindow,state,surface,checkArtControls,load64] {
    [state] var tool = state[3];
    [artActive] var active = artActive();
    [surface] var ctx = surface[0];
    [surface] var height = surface[1];
    [msg,classOf] var pool = msg(classOf("NSAutoreleasePool"),"new");
    [artDraft] var before = artDraft();
    [artDraft] var values = artDraft();
    [artWindow,values] var window = artWindow(0,values);
    [msg,window] var root = msg(window,"contentView");
    [before,root,msg,window,checkArtControls,values] var status = !before || !root || msg(window,"isVisible") ?
        3970 : checkArtControls(root,values);
    [msg,window] msg(window,"close");
    [] var i = 0;
    [status,i] while (!status && i<24) {
        [load64,before,i,artParam] if (load64(before+8*i)!=artParam(1+i/3,i%3)) { [] status = 3982; }
        [i] i = i+1;
    }
    [msg,pool] msg(pool,"drain");
    [status,tool,state,active,artActive,ctx,surface,height] if (!status && (tool!=state[3] || active!=artActive() ||
        ctx!=surface[0] || height!=surface[1])) { [] return 3983; }
    [status] return status;
}
