// The original four brush profiles keep their existing on-disk encoding.
// Custom style 4 extends the header to 16 or 17. Decode its color, size
// and smoothing via the corresponding round-brush profile, then activate
// the saved tip only after the bounded opacity mask is available.
unverified proc restoreBrushProfile(defaults,saved) uses [decodeBrushProfile,tipRestore,setBrushStyle,brushStyle,useSavedTip] {
    [brushStyle] var prior = brushStyle();
    [tipRestore,defaults] var ready = tipRestore(defaults);
    [setBrushStyle,prior] setBrushStyle(prior);
    [saved] var header = saved/16777216/16384;
    [header] if (header==16 || header==17) {
        [decodeBrushProfile,saved] if (!decodeBrushProfile(saved-8*16384*16777216)) { [] return 0; }
        [ready] if (ready) { [useSavedTip] useSavedTip(); }
        [] return 1;
    }
    [decodeBrushProfile,saved] return decodeBrushProfile(saved);
}
unverified proc loadBrushProfile() uses [msg,msg1,classOf,ns,restoreBrushProfile] {
    [msg,classOf] var defaults = msg(classOf("NSUserDefaults"),"standardUserDefaults");
    [restoreBrushProfile,defaults,msg1,ns] return restoreBrushProfile(defaults,
        msg1(defaults,"integerForKey:",ns("KritaCL.Brush.v1")));
}
unverified proc saveBrushProfile() uses [msg,msg2,classOf,ns,encodeBrushProfile,tipReady,tipStore] {
    [msg,classOf] var defaults = msg(classOf("NSUserDefaults"),"standardUserDefaults");
    [defaults] if (!defaults) { [] return 0; }
    [tipReady,tipStore,defaults] if (tipReady() && !tipStore(defaults)) { [] return 0; }
    [msg2,defaults,encodeBrushProfile,ns] msg2(defaults,"setInteger:forKey:",encodeBrushProfile(),ns("KritaCL.Brush.v1"));
    [] return 1;
}
