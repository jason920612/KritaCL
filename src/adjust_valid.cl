// Parameter order and bounds are shared by the editor and ORA reader.
// Unused fields must be zero so malformed or newer effects cannot silently
// change meaning. Every nonzero kind denotes a filter, never paint.
unverified proc adjustValid(kind,a,b,c) uses [] {
    [kind,a,b,c] if (kind<1 || kind>8 || a<0 || b<0 || c<0) { [] return 0; }
    [kind] if (kind==1 || kind==5) { [a,b,c] return a<=400 && b<=400 && c<=400; }
    [c] if (c) { [] return 0; }
    [kind] if (kind==8) { [a,b] return a<=16777215 && b<=16777215; }
    [b] if (b) { [] return 0; }
    [kind,a] return kind==6 ? a<=255 : kind==7 ? a>=2 && a<=256 : !a;
}
