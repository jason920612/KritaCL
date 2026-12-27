// Tangent-space normals use +X right, +Y up and +Z toward the viewer.
// Krita maps signed X and Y to red and green. Blue is the nonnegative
// depth sin(elevation), from 0 on the surface to 1 facing the viewer.
// Encode directly at the destination alpha to round just once.
unverified proc normalPacked(alpha,x,y,z,length) uses [] {
    [length] if (!length) { [alpha] return alpha*16777216+(alpha+1)/2*65792+alpha; }
    [x,length,alpha] var r = ((x+length)*alpha+length)/(2*length);
    [y,length,alpha] var g = ((y+length)*alpha+length)/(2*length);
    [z,length,alpha] var b = (z*alpha+length/2)/length;
    [alpha,r,g,b] return alpha*16777216+r*65536+g*256+b;
}

// Azimuth is clockwise from screen right. Reflect the vector as well
// as the dab. Products of two Q24 sines give signed Q48 coordinates.
unverified proc normalInk(azimuth,elevation,branch) uses [affineSin,normalPacked] {
    [azimuth] var angle = (azimuth%360+360)%360;
    [elevation] var tilt = elevation<0 ? 0 : elevation>90 ? 90 : elevation;
    [affineSin,tilt] var plane = affineSin(90-tilt);
    [plane,affineSin,angle] var x = plane*affineSin(90+angle);
    [plane,affineSin,angle] var y = -plane*affineSin(angle);
    [affineSin,tilt] var z = affineSin(tilt)*16777216;
    [normalPacked,branch,x,y,z] return normalPacked(255,branch%2 ? -x : x,branch>=2 ? -y : y,z,281474976710656);
}

// Decode a signed X or Y axis still weighted by its alpha. The middle
// byte of an odd alpha represents zero, including 128 at full opacity.
unverified proc normalAxis(value,alpha) uses [] {
    [value,alpha] if (!value || value>=alpha) { [value,alpha] return value ? alpha : -alpha; }
    [value,alpha] var v = 2*value-alpha;
    [v] return v==1 || v== -1 ? 0 : v;
}

unverified proc normalMix(base,ink,coverage,locked) uses [normalAxis,normalPacked] {
    [base] var a = base/16777216;
    [ink] var b = ink/16777216;
    [coverage,locked,a,b,base,ink] if (coverage<=0 || (locked && !a) || !b || (base==ink && a==255)) { [base] return base; }
    [coverage,b] var t = coverage>=255 ? b : (coverage*b+127)/255;
    [t] if (!t) { [base] return base; }
    [locked,a,t] var alpha = locked ? a : (a*(255-t)+255*t+127)/255;
    // A fully opaque replacement is already an encoded unit normal.
    [t,alpha] if (t==255 && alpha==255) { [ink] return ink; }
    // Use a common denominator for the premultiplied vector sum. With
    // alpha lock, both directions carry the same destination opacity.
    [b,t] var old = b*(255-t);
    [locked,a,t] var fresh = (locked ? a : 255)*t;
    [normalAxis,base,a,old,ink,b,fresh] var x = normalAxis(base/65536%256,a)*old+normalAxis(ink/65536%256,b)*fresh;
    [normalAxis,base,a,old,ink,b,fresh] var y = normalAxis(base/256%256,a)*old+normalAxis(ink/256%256,b)*fresh;
    // Blue is already the alpha-weighted depth. Clamping to alpha
    // also excludes hidden colour on a fully transparent surface.
    [base,a,old,ink,b,fresh] var z = (base%256<a ? base%256 : a)*old+(ink%256<b ? ink%256 : b)*fresh;
    // Normalize with six guard bits. Even 3*(64*255^3)^2 fits Int64.
    // The L1 norm bounds the root from above for Newton iteration.
    [x] x = x*64;
    [y] y = y*64;
    [z] z = z*64;
    [x,y,z] var square = x*x+y*y+z*z;
    [x,y,z] var length = (x<0 ? -x : x)+(y<0 ? -y : y)+z;
    [length] while (length) {
        [length,square] var next = (length+square/length)/2;
        [next,length] if (next>=length) { [normalPacked,alpha,x,y,z,length] return normalPacked(alpha,x,y,z,length); }
        [next] length = next;
    }
    // A fully cancelled vector has no direction. Use the flat normal.
    [normalPacked,alpha] return normalPacked(alpha,0,0,0,0);
}
