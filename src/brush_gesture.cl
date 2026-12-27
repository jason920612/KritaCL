// Shift + left drag changes one pixel of diameter per horizontal view
// point. Measure from the press, so zoom, reflection and clipped values
// cannot change the direction or introduce drift on the return trip.
// Drag 7 owns state[22..24] (view X/Y, original radius) until mouse-up.
unverified proc sizeGesture(kind,mods,x,y,w,h) uses [state,cursorInside,uiClamp] {
    [state] if (state[10]==7) {
        [kind] if (kind!=6 && kind!=2) { [] return 0; }
        [state,x] var dx = x-state[22];
        [state,uiClamp,dx] state[0] = uiClamp(state[24]+dx/2,1,100);
        [kind] if (kind==2) { [state] state[10] = 0; }
        [] return 1;
    }
    // Bits 17..20 are Shift, Control, Option and Command. Ignore Caps
    // Lock and device-specific bits, including left/right Shift identity.
    [kind,mods,state] if (kind!=1 || mods/131072%16!=1 || state[10] || state[13] ||
        state[19] || (state[3]!=0 && state[3]!=1)) { [] return 0; }
    [cursorInside,x,y,w,h] if (!cursorInside(x,y,w,h)) { [] return 0; }
    [state,x] state[22] = x;
    [state,y] state[23] = y;
    [state] state[24] = state[0];
    [state] state[10] = 7;
    [] return 1;
}

unverified proc cancelSizeGesture() uses [state] {
    [state] if (state[10]!=7) { [] return 0; }
    [state] state[0] = state[24];
    [state] state[10] = 0;
    [] return 1;
}
