// 0 color, 1 brushes, 2 layers. Bits 0..2 per panel mean left,
// hidden and folded. The last three words are offsets from the initial
// ranks. All zeroes give the original top-to-bottom stack on the right.
buffer dockLayout[6];

unverified proc dockSide(id) uses [dockLayout] {
    [id] if (id<0 || id>2) { [] return 0; }
    [dockLayout,id] return dockLayout[id]%2;
}
unverified proc dockShown(id) uses [dockLayout] {
    [id] if (id<0 || id>2) { [] return 0; }
    [dockLayout,id] return !(dockLayout[id]/2%2);
}
unverified proc dockFolded(id) uses [dockLayout] {
    [id] if (id<0 || id>2) { [] return 0; }
    [dockLayout,id] return dockLayout[id]/4;
}
unverified proc dockToggle(id) uses [dockLayout,dockShown] {
    [id] if (id<0 || id>2) { [] return 0; }
    [dockLayout,id,dockShown] dockLayout[id] = dockLayout[id]+(dockShown(id) ? 2 : -2);
    [] return 1;
}
unverified proc dockFold(id) uses [dockLayout,dockFolded] {
    [id] if (id<0 || id>2) { [] return 0; }
    [dockLayout,id,dockFolded] dockLayout[id] = dockLayout[id]+(dockFolded(id) ? -4 : 4);
    [] return 1;
}
unverified proc dockReset() uses [dockLayout] {
    [] var i = 0;
    [i] while (i<6) {
        [dockLayout,i] dockLayout[i] = 0;
        [i] i = i+1;
    }
    [] return 1;
}

// One global permutation is sufficient. Each column takes only its own
// panels, and hidden panels retain their position when shown again.
unverified proc dockRank(id) uses [dockLayout] {
    [dockLayout,id] return id+dockLayout[3+id];
}
unverified proc dockMove(id,side,before) uses [dockLayout,dockSide,dockRank] {
    [id,side,before] if (id<0 || id>2 || side<0 || side>1 || before< -1 || before>2) { [] return 0; }
    [before,dockSide,side] if (before>=0 && dockSide(before)!=side) { [] return 0; }
    [dockRank,id] var old = dockRank(id);
    [] var target = 2;
    [before] if (before>=0) {
        [dockRank,before] target = dockRank(before);
        [target,old] if (target>old) { [target] target = target-1; }
    }
    [] var i = 0;
    [i] while (i<3) {
        [dockRank,i] var rank = dockRank(i);
        [rank,old,target] if (rank>old && rank<=target) { [dockLayout,i] dockLayout[3+i] = dockLayout[3+i]-1; }
        [rank,old,target] if (rank<old && rank>=target) { [dockLayout,i] dockLayout[3+i] = dockLayout[3+i]+1; }
        [i] i = i+1;
    }
    [dockLayout,id,target] dockLayout[3+id] = target-id;
    [dockLayout,id,dockSide,side] dockLayout[id] = dockLayout[id]-dockSide(id)+side;
    [] return 1;
}

// Version marker and three five-bit records. Validate the full permutation
// before changing any live state, including on a malformed preference.
unverified proc dockProfile() uses [dockLayout,dockRank] {
    [] var value = 19;
    [] var i = 0;
    [i] while (i<3) {
        [value,dockRank,dockLayout,i] value = value*32+dockRank(i)*8+dockLayout[i];
        [i] i = i+1;
    }
    [value] return value;
}
unverified proc restoreDockProfile(n) uses [dockLayout] {
    [n] if (n/32768!=19) { [] return 0; }
    [n] var color = n/8192%4;
    [n] var brush = n/256%4;
    [n] var layers = n/8%4;
    [color,brush,layers] if (color>2 || brush>2 || layers>2 ||
        color==brush || color==layers || brush==layers) { [] return 0; }
    [dockLayout,n] dockLayout[0] = n/1024%8;
    [dockLayout,n] dockLayout[1] = n/32%8;
    [dockLayout,n] dockLayout[2] = n%8;
    [dockLayout,color] dockLayout[3] = color;
    [dockLayout,brush] dockLayout[4] = brush-1;
    [dockLayout,layers] dockLayout[5] = layers-2;
    [] return 1;
}

unverified proc dockWidth(side) uses [dockSide,dockShown] {
    [] var i = 0;
    [i] while (i<3) {
        [dockSide,dockShown,i,side] if (dockShown(i) && dockSide(i)==side) { [] return 248; }
        [i] i = i+1;
    }
    [] return 0;
}
unverified proc dockLeft() uses [dockWidth] { [dockWidth] return 52+dockWidth(1); }
unverified proc dockRight() uses [dockWidth] { [dockWidth] return dockWidth(0); }
unverified proc dockX(id,w) uses [dockSide] {
    [dockSide,id,w] return dockSide(id) ? 52 : w-248;
}

unverified proc dockFixedHeight(id,h) uses [dockShown,dockFolded] {
    [dockShown,id] if (!dockShown(id)) { [] return 0; }
    [dockFolded,id] if (dockFolded(id)) { [] return 30; }
    [h] if (h<650) { [id] return id ? 78 : 261; }
    [h] var gap = h<680 ? 0 : h>=840 ? 20 : (h-680)/8;
    [id,gap] return id ? 113+gap*2 : 300+gap*3;
}
// The layer list fills all remaining space in its column, even when it
// precedes a fixed-size panel. Exclude the toolbar and the status bar.
unverified proc dockHeight(id,h) uses [dockShown,dockFolded,dockSide,dockFixedHeight] {
    [id,dockShown,dockFolded] if (id!=2 || !dockShown(id) || dockFolded(id)) {
        [dockFixedHeight,id,h] return dockFixedHeight(id,h);
    }
    [h] var available = h-82;
    [dockSide] if (dockSide(0)==dockSide(2)) { [available,dockFixedHeight,h] available = available-dockFixedHeight(0,h); }
    [dockSide] if (dockSide(1)==dockSide(2)) { [available,dockFixedHeight,h] available = available-dockFixedHeight(1,h); }
    [available] return available>0 ? available : 0;
}
unverified proc dockY(id,h) uses [dockRank,dockSide,dockHeight] {
    [id] if (id<0 || id>2) { [] return 0; }
    [] var y = 56;
    [] var i = 0;
    [i] while (i<3) {
        [dockRank,dockSide,id,i] if (dockSide(i)==dockSide(id) && dockRank(i)<dockRank(id)) {
            [y,dockHeight,i,h] y = y+dockHeight(i,h);
        }
        [i] i = i+1;
    }
    [y] return y;
}
unverified proc dockAt(x,y,w,h) uses [dockX,dockY,dockHeight] {
    [x,y,w,h] if (x<52 || x>=w || y<56 || y>=h-26) { [] return -1; }
    [] var i = 0;
    [i] while (i<3) {
        [dockX,i,w] var left = dockX(i,w);
        [x,left] if (x>=left && x<left+248) {
            [dockY,i,h] var top = dockY(i,h);
            [y,top,dockHeight,i,h] if (y>=top && y<top+dockHeight(i,h)) { [i] return i; }
        }
        [i] i = i+1;
    }
    [] return -1;
}

// Viewport width and twice its center X, with no rounding in odd windows.
unverified proc dockSpan(w,border) uses [dockLeft,dockRight] {
    [w,border,dockLeft,dockRight] return w-(dockLeft()+dockRight())*border;
}
unverified proc dockPivot(w,border) uses [dockLeft,dockRight] {
    [w,border,dockLeft,dockRight] return w+(dockLeft()-dockRight())*border;
}
