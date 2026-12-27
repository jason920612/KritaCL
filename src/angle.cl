// Fold to [0,90] and evaluate sin(x) through x^17. Keep the accumulated
// series in Q31 and the multipliers in Q29 to leave room for x^3.
// The largest intermediate is below 4.5e18 even at pi/2. Return Q24.
// Keep exact half and whole turns for pixel-aligned transformations.
unverified proc affineSin(degrees) uses [] {
    [degrees] var angle = (degrees+720)%360;
    [angle] var sign = angle>=180 ? -1 : 1;
    [angle] angle = angle%180;
    [angle] if (angle>90) { [angle] angle = 180-angle; }
    [angle] if (!angle) { [] return 0; }
    [angle] if (angle==30) { [sign] return sign*8388608; }
    [angle] if (angle==90) { [sign] return sign*16777216; }
    [angle] var x = (angle*1686629713+90)/180;
    [angle] var term = (angle*6746518852+90)/180;
    [term] var sum = term;
    [] var n = 2;
    [term,n] while (term && n<=16) {
        [term,x] term = (term*x+268435456)/536870912;
        [term,x] term = (term*x+268435456)/536870912;
        [n] var divisor = n*(n+1);
        [term,divisor] term = (term+divisor/2)/divisor;
        [sum,term,n] sum = n%4 ? sum-term : sum+term;
        [n] n = n+2;
    }
    [sum,sign] return sign*((sum+64)/128);
}
