// Interpolate premultiplied channels independently with the same four
// nonnegative weights. The weights sum to 2^32, so one final rounding
// keeps every channel <= alpha and avoids a dark transparent fringe.
unverified proc affineBlend(a,b,c,d,fx,fy) uses [] {
    [a,b,c,d] if (a==b && a==c && a==d) { [a] return a; }
    [fx,fy] var wa = (65536-fx)*(65536-fy);
    [fx,fy] var wb = fx*(65536-fy);
    [fx,fy] var wc = (65536-fx)*fy;
    [fx,fy] var wd = fx*fy;
    [a,b,c,d,wa,wb,wc,wd] var alpha = (a/16777216*wa+b/16777216*wb+
        c/16777216*wc+d/16777216*wd+2147483648)/4294967296;
    [alpha] if (!alpha) { [] return 0; }
    [a,b,c,d,wa,wb,wc,wd] var red = (a/65536%256*wa+b/65536%256*wb+
        c/65536%256*wc+d/65536%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var green = (a/256%256*wa+b/256%256*wb+
        c/256%256*wc+d/256%256*wd+2147483648)/4294967296;
    [a,b,c,d,wa,wb,wc,wd] var blue = (a%256*wa+b%256*wb+c%256*wc+d%256*wd+2147483648)/4294967296;
    [alpha,red,green,blue] return alpha*16777216+red*65536+green*256+blue;
}
