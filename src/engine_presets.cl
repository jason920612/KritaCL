// Switching presets changes the active tool, size and opacity only.
// Symmetry, pressure, spacing and each engine's tuning remain independent.
unverified proc useEnginePreset(style) uses [state,paintUp,leaveVectorMode,dismissPickers,setBrushStyle] {
    [style] if (style<5 || style>10) { [] return 0; }
    [paintUp] paintUp();
    [leaveVectorMode] leaveVectorMode();
    [dismissPickers] dismissPickers();
    [setBrushStyle,style] setBrushStyle(style);
    [state,style] state[0] = style==5 ? 28 : style==6 ? 18 : style==7 ? 3 : style==8 ? 32 : style==9 ? 24 : 22;
    [state,style] state[2] = style==5 ? 85 : style==6 ? 80 : style==7 ? 95 : style==8 ? 68 : style==9 ? 90 : 100;
    [state] state[3] = 0;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state,style] state[26] = style>=8 ? 2 : 1;
    [] return 1;
}
