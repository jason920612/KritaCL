// Test half-open panel edges and the viewport at an odd window width.
unverified proc checkDockBounds(h) uses [dockAt,dockX,dockY,dockHeight,dockSide,dockFolded,dockShown,dockLeft,dockRight,dockSpan,dockPivot] {
    [] var i = 0;
    [] var left = 0;
    [] var right = 0;
    [] var layerColumn = 0;
    [i] while (i<3) {
        [i,dockX] var x = dockX(i,901);
        [i,dockY,h] var y = dockY(i,h);
        [i,dockHeight,h] var size = dockHeight(i,h);
        [i,dockShown] if (dockShown(i)) {
            [size,dockFolded,i] if (size<30 || (size==30)!=dockFolded(i)) { [] return 901; }
            [i,dockSide] if (dockSide(i)==dockSide(2)) {
                [layerColumn,size] layerColumn = layerColumn+size;
            }
            [y,size,h] if (y<56 || y+size>h-26) { [] return 902; }
            [x,y,h,i,size,dockAt] if (dockAt(x,y,901,h)!=i || dockAt(x+247,y+size-1,901,h)!=i) { [] return 903; }
            [x,y,h,i,size,dockAt] if (dockAt(x-1,y,901,h)==i || dockAt(x+248,y,901,h)==i ||
                dockAt(x,y-1,901,h)==i || dockAt(x,y+size,901,h)==i) { [] return 904; }
            [i,dockSide] if (dockSide(i)) { [] left = 248; } else { [] right = 248; }
        } else {
            [size] if (size) { [] return 905; }
        }
        [i] i = i+1;
    }
    [dockShown,dockFolded,layerColumn,h] if (dockShown(2) && !dockFolded(2) && layerColumn!=h-82) { [] return 905; }
    [left,right,dockLeft,dockRight] if (dockLeft()!=52+left || dockRight()!=right) { [] return 906; }
    [left,right,dockSpan,dockPivot] if (dockSpan(901,0)!=901 || dockPivot(901,0)!=901 ||
        dockSpan(901,1)!=849-left-right || dockPivot(901,1)!=953+left-right) { [] return 907; }
    [] return 0;
}

// Check every possible destination including the wrong-side targets.
unverified proc checkDockMove(n,i,side,before) uses [restoreDockProfile,dockMove,dockRank,dockSide,dockShown,dockFolded,dockProfile] {
    [restoreDockProfile,n] restoreDockProfile(n);
    [i,dockShown] var visible = dockShown(i);
    [i,dockFolded] var folded = dockFolded(i);
    [before,dockSide,side] var ok = before<0 || dockSide(before)==side;
    [i,side,before,dockMove,ok] if (dockMove(i,side,before)!=ok) { [] return 908; }
    [ok] if (!ok) { [n,dockProfile] return n==dockProfile() ? 0 : 909; }
    [dockSide,i,side,dockShown,visible,dockFolded,folded] if (dockSide(i)!=side ||
        dockShown(i)!=visible || dockFolded(i)!=folded) { [] return 910; }
    [before,i,dockRank] if (before>=0 && before!=i && dockRank(before)!=dockRank(i)+1) { [] return 911; }
    [before,i,dockRank] if (before<0 && dockRank(i)!=2) { [] return 912; }
    [dockProfile,restoreDockProfile] if (!restoreDockProfile(dockProfile())) { [] return 913; }
    [] return 0;
}

// Six rank permutations and eight independent states per panel give
// 3072 valid profiles. Every invalid record must leave the layout alone.
unverified proc checkDockGeometry() uses [dockProfile,restoreDockProfile,dockFold,dockFolded,dockShown,dockToggle,dockReset,dockY,dockHeight,checkDockBounds,checkDockMove] {
    [dockReset] dockReset();
    [dockProfile] var initial = dockProfile();
    [dockY,dockHeight] if (dockY(0,580)!=56 || dockY(1,580)!=317 || dockY(2,580)!=395 ||
        dockHeight(2,580)!=159 || dockY(1,840)!=416 || dockY(2,840)!=569) { [] return 914; }
    [] var n = 19*32768-1;
    [] var total = 0;
    [n] while (n<=20*32768) {
        [dockProfile] var prev = dockProfile();
        [restoreDockProfile,n] if (restoreDockProfile(n)) {
            [dockProfile,n] if (dockProfile()!=n) { [] return 915; }
            [total] total = total+1;
            [] var h = 580;
            [h] while (h<=1280) {
                [checkDockBounds,h] var result = checkDockBounds(h);
                [result] if (result) { [result] return result; }
                [h] h = h==580 ? 649 : h==649 ? 650 : h==650 ? 680 : h==680 ? 736 : h==736 ? 840 : h+440;
            }
            [] var i = 0;
            [i] while (i<3) {
                [n,restoreDockProfile] restoreDockProfile(n);
                [i,dockShown] var visible = dockShown(i);
                [i,dockFolded] var folded = dockFolded(i);
                [i,dockToggle,dockFold,dockShown,visible,dockFolded,folded] if (!dockToggle(i) || !dockFold(i) ||
                    dockShown(i)==visible || dockFolded(i)==folded || !dockToggle(i) || !dockFold(i)) { [] return 916; }
                [n,dockProfile] if (n!=dockProfile()) { [] return 917; }
                [] var selector = 0;
                [selector] while (selector<8) {
                    [checkDockMove,n,i,selector] var status = checkDockMove(n,i,selector/4,selector%4-1);
                    [status] if (status) { [status] return status; }
                    [selector] selector = selector+1;
                }
                [i] i = i+1;
            }
        } else {
            [prev,dockProfile] if (prev!=dockProfile()) { [] return 918; }
        }
        [n] n = n+1;
    }
    [total] if (total!=3072) { [] return 919; }
    [dockReset] dockReset();
    [dockProfile,initial] return initial==dockProfile() ? 0 : 920;
}
