// The MyPaint bank uses the freehand tool. Other tool modes can still
// use their line or erasing behavior while a preset remains selected.
// 0 selected shelf index (one based), 1 stroke, 2 preview, 3 target
// 4..9 width, height, mirrors, layer lock, ink, opacity
// 10..13 pigment for the four independent mirrored paths
// 14..19 size, actual radius (Q8), pressure (Q16), time, phase, dabs
// 20..23 filtered speed (Q16) and mapped speed inputs
// 24..27 maximum pressure, active contact, accumulated dab time and travel
buffer myb[28];
buffer mybParam[20];

unverified proc mybActive() uses [myb] { [myb] return myb[0]; }
unverified proc mybRelease() uses [myb] {
    [] var i = 1;
    [i] while (i<28) { [myb,i] myb[i] = 0; [i] i = i+1; }
    [] return 1;
}
unverified proc mybDrop() uses [myb,mybRelease] {
    [myb] myb[0] = 0;
    [myb] if (!myb[1]) { [mybRelease] mybRelease(); }
    [] return 1;
}
