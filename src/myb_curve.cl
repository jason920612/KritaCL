// Q16 samples for the active MyPaint brush. Each setting occupies
// one base and three rows [count, x0, y0, ...], each up to 64 knots.
// The stroke path needs no Foundation objects or temporary allocations.
buffer mybTable[7760];

unverified proc mybBase(index) uses [mybTable] {
    [index,mybTable] return index>=0 && index<20 ? mybTable[index*388] : 0;
}

// Select the first segment whose right endpoint reaches the input.
// Equal X values create a jump immediately after the shared coordinate.
// Outside the knot range extend the nearest segment, as MyPaint does.
unverified proc mybLine(row,x) uses [mybTable] {
    [mybTable,row] var n = mybTable[row];
    [n] if (n<2) { [] return 0; }
    [x] x = x< -1073741824 ? -1073741824 : x>1073741824 ? 1073741824 : x;
    [row] var p = row+1;
    [row,n] var last = row+2*n-3;
    [p,last,x,mybTable] while (p<last && x>mybTable[p+2]) { [p] p = p+2; }
    [mybTable,p] var y = mybTable[p+1];
    [mybTable,p] var dx = mybTable[p+2]-mybTable[p];
    [dx] if (!dx) { [y] return y; }
    // Both factors fit +/- 2^31. Round once after interpolation.
    [x,mybTable,p,y] var delta = (x-mybTable[p])*(mybTable[p+3]-y);
    [delta,dx,y] var result = y+(delta+(delta<0 ? -(dx/2) : dx/2))/dx;
    [result] return result< -1073741824 ? -1073741824 : result>1073741824 ? 1073741824 : result;
}

unverified proc mybValue(index,pressure,speed1,speed2) uses [mybTable,mybLine] {
    [index] if (index<0 || index>=20) { [] return 0; }
    [index] var pos = index*388;
    [mybTable,pos] var value = mybTable[pos];
    [mybTable,pos] if (mybTable[pos+1]) {
        [value,mybLine,pos,pressure] value = value+mybLine(pos+1,pressure<0 ? 0 : pressure>65536 ? 65536 : pressure);
    }
    [mybTable,pos] if (mybTable[pos+130]) { [value,mybLine,pos,speed1] value = value+mybLine(pos+130,speed1); }
    [mybTable,pos] if (mybTable[pos+259]) { [value,mybLine,pos,speed2] value = value+mybLine(pos+259,speed2); }
    [value] return value< -1073741824 ? -1073741824 : value>1073741824 ? 1073741824 : value;
}
