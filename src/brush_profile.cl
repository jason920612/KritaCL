// Keep brush preferences separate from document data. A single integer
// ensures another launch sees either the previous or the complete new set.
unverified proc loadBrushProfile() uses [msg,msg1,classOf,ns,decodeBrushProfile] {
    [msg,classOf] var defaults = msg(classOf("NSUserDefaults"),"standardUserDefaults");
    [decodeBrushProfile,msg1,defaults,ns] return decodeBrushProfile(msg1(defaults,"integerForKey:",ns("KritaCL.Brush.v1")));
}
unverified proc saveBrushProfile() uses [msg,msg2,classOf,ns,encodeBrushProfile] {
    [msg,classOf] var defaults = msg(classOf("NSUserDefaults"),"standardUserDefaults");
    [defaults] if (!defaults) { [] return 0; }
    [msg2,defaults,encodeBrushProfile,ns] msg2(defaults,"setInteger:forKey:",encodeBrushProfile(),ns("KritaCL.Brush.v1"));
    [] return 1;
}
