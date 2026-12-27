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

// Save the extra engine controls separately. Old profiles keep working,
// and a malformed extension cannot partially apply its fields.
unverified proc engineProfile() uses [sprayFlow,smudgeLoad,pencilGrain,pressureCurve,smoothLevel,brushSpacing,brushSymmetry] {
    [sprayFlow,smudgeLoad,pencilGrain] var packed = ((17*128+sprayFlow())*128+smudgeLoad())*128+pencilGrain();
    [packed,pressureCurve,smoothLevel,brushSpacing,brushSymmetry] return (((packed*4+pressureCurve())*4+
        smoothLevel())*512+brushSpacing())*4+brushSymmetry();
}
unverified proc restoreEngineProfile(value) uses [applyEngineSettings,setBrushSymmetry,setBrushSpacing,setSmoothLevel,setPressureCurve] {
    [value] if (value<=0) { [] return 0; }
    [value] var spacing = value/4%512;
    [value] var smooth = value/2048%4;
    [value] var curve = value/8192%4;
    [value] var packed = value/32768;
    [packed,spacing,smooth,curve] if (packed/2097152!=17 || spacing>300 || smooth>2 || curve>2) { [] return 0; }
    [applyEngineSettings,packed] if (!applyEngineSettings(packed/16384%128,packed/128%128,packed%128)) { [] return 0; }
    [setBrushSymmetry,value] setBrushSymmetry(value%4);
    [setBrushSpacing,spacing] setBrushSpacing(spacing);
    [setSmoothLevel,smooth] setSmoothLevel(smooth);
    [setPressureCurve,curve] return setPressureCurve(curve);
}
// Keep an independent version marker for effects. Invalid values never
// alter the v1 brush data or any of the three effect settings.
unverified proc effectProfile() uses [waterWetness,particleCount,customStrength] {
    [waterWetness,particleCount,customStrength] return ((18*128+waterWetness())*128+particleCount())*128+customStrength();
}
unverified proc restoreEffectProfile(packed) uses [applyEffectSettings] {
    [packed] if (packed/2097152!=18) { [] return 0; }
    [applyEffectSettings,packed] return applyEffectSettings(packed/16384%128,packed/128%128,packed%128);
}
// Layout and gradients are independent of the active brush. A missing
// or invalid tip must not block restoration or saving of either one.
unverified proc readBrushSettings(defaults) uses [msg1,ns,restoreDockProfile,rampLoadBank,restoreBrushProfile,restoreEngineProfile,restoreEffectProfile,installBrushProgram,kpRestoreChoice,dynLoad,artLoad,artActive,mybRestoreChoice] {
    [dynLoad,defaults] dynLoad(defaults);
    [restoreDockProfile,msg1,defaults,ns] restoreDockProfile(msg1(defaults,"integerForKey:",ns("KritaCL.Dock.v1")));
    [rampLoadBank,defaults] rampLoadBank(defaults);
    // A saved but inactive ART1 bank restores its controls only.
    [restoreBrushProfile,defaults,msg1,ns] if (!restoreBrushProfile(defaults,
        msg1(defaults,"integerForKey:",ns("KritaCL.Brush.v1")))) { [artLoad,defaults,artActive,mybRestoreChoice] return (artLoad(defaults) && artActive()) || mybRestoreChoice(defaults); }
    [restoreEngineProfile,msg1,defaults,ns] restoreEngineProfile(msg1(defaults,"integerForKey:",ns("KritaCL.Engines.v1")));
    [restoreEffectProfile,msg1,defaults,ns] restoreEffectProfile(msg1(defaults,"integerForKey:",ns("KritaCL.Effects.v1")));
    [msg1,defaults,ns] var formula = msg1(defaults,"objectForKey:",ns("KritaCL.Formula.v1"));
    [formula] if (formula) { [installBrushProgram,formula] installBrushProgram(formula,0); }
    [kpRestoreChoice,defaults] kpRestoreChoice(defaults);
    [artLoad,defaults] artLoad(defaults);
    [artActive] if (!artActive()) { [mybRestoreChoice,defaults] mybRestoreChoice(defaults); }
    [] return 1;
}
unverified proc storeBrushSettings(defaults) uses [dockProfile,rampSaveBank,effectProfile,brushSource,msg1,msg2,ns,encodeBrushProfile,engineProfile,tipReady,tipStore,kpSaveChoice,dynSave,artSave,mybSaveChoice] {
    [defaults] if (!defaults) { [] return 0; }
    [msg2,defaults,dockProfile,ns] msg2(defaults,"setInteger:forKey:",dockProfile(),ns("KritaCL.Dock.v1"));
    [rampSaveBank,defaults] var saved = rampSaveBank(defaults);
    [tipReady,tipStore,defaults] if (tipReady() && !tipStore(defaults)) { [] return 0; }
    [msg2,defaults,effectProfile,ns] msg2(defaults,"setInteger:forKey:",effectProfile(),ns("KritaCL.Effects.v1"));
    [brushSource] if (brushSource[0]) {
        [msg2,defaults,brushSource,ns] msg2(defaults,"setObject:forKey:",brushSource[0],ns("KritaCL.Formula.v1"));
    } else { [msg1,defaults,ns] msg1(defaults,"removeObjectForKey:",ns("KritaCL.Formula.v1")); }
    [msg2,defaults,engineProfile,ns] msg2(defaults,"setInteger:forKey:",engineProfile(),ns("KritaCL.Engines.v1"));
    [msg2,defaults,encodeBrushProfile,ns] msg2(defaults,"setInteger:forKey:",encodeBrushProfile(),ns("KritaCL.Brush.v1"));
    [kpSaveChoice,defaults] kpSaveChoice(defaults);
    [defaults,saved,artSave] saved = artSave(defaults) && saved;
    [mybSaveChoice,defaults,saved] saved = mybSaveChoice(defaults) && saved;
    [dynSave,defaults,saved] return dynSave(defaults) && saved;
}
unverified proc loadBrushProfile() uses [msg,classOf,readBrushSettings,kpShelfLoad,kpShelfURL,mybShelfLoad,mybShelfURL] {
    [kpShelfLoad,kpShelfURL] kpShelfLoad(kpShelfURL(0));
    [mybShelfLoad,mybShelfURL] mybShelfLoad(mybShelfURL());
    [readBrushSettings,msg,classOf] return readBrushSettings(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
}
unverified proc saveBrushProfile() uses [msg,classOf,storeBrushSettings] {
    [storeBrushSettings,msg,classOf] return storeBrushSettings(msg(classOf("NSUserDefaults"),"standardUserDefaults"));
}
