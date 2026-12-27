// Switching presets changes the active tool, size and opacity only.
// Symmetry, pressure, spacing and each engine's tuning remain independent.
unverified proc useEnginePreset(style) uses [state,paintUp,leaveVectorMode,dismissPickers,setBrushStyle] {
    [style] if (style<5 || style>7) { [] return 0; }
    [paintUp] paintUp();
    [leaveVectorMode] leaveVectorMode();
    [dismissPickers] dismissPickers();
    [setBrushStyle,style] setBrushStyle(style);
    [state,style] state[0] = style==5 ? 28 : style==6 ? 18 : 3;
    [state,style] state[2] = style==5 ? 85 : style==6 ? 80 : 95;
    [state] state[3] = 0;
    [state] state[10] = 0;
    [state] state[13] = 0;
    [state] state[26] = 1;
    [] return 1;
}
