// Brush choice is separate from the legacy round-brush style number.
// Rendering uses a frozen copy of its three controls for the whole stroke.
// [0] selection [1] drawing engine [2] initialized [3] preview pointer
// [4..5] bounds [6] maximum opacity [7..9] previous position and radius
// [10] angle [11..15] alpha lock, symmetry, slot, destination and ink
// [16..18] preview controls [19] previous full-flow opacity [20] paint limit
// [21..23] live controls [24] peak fill strength [25] current flow
buffer art[26];
buffer artValues[24];
buffer artReady[8];

unverified proc artActive() uses [art] { [art] return art[0]; }
unverified proc artName(kind) uses [tr] {
    [kind] if (kind==1) { [tr] return tr("鬃毛","Bristle"); }
    [kind] if (kind==2) { [tr] return tr("排線","Hatching"); }
    [kind] if (kind==3) { [tr] return tr("素描","Sketch"); }
    [kind] if (kind==4) { [tr] return tr("曲線","Curve"); }
    [kind] if (kind==5) { [tr] return tr("動態","Dyna"); }
    [kind] if (kind==6) { [tr] return tr("方格","Grid"); }
    [kind] if (kind==7) { [tr] return tr("形狀","Shape"); }
    [tr] return tr("速繪","Quick");
}

unverified proc artLabel(kind,i) uses [tr] {
    [kind] if (kind==1) { [i,tr] return i==0 ? tr("毛束數","Tufts") : i==1 ? tr("毛躁度 (%)","Roughness (%)") : tr("拖曳 (%)","Drag (%)"); }
    [kind] if (kind==2) { [i,tr] return i==0 ? tr("角度 (°)","Angle (°)") : i==1 ? tr("間距 (px)","Spacing (px)") : tr("線寬 (px)","Width (px)"); }
    [kind] if (kind==3) { [i,tr] return i==0 ? tr("線寬 (px)","Width (px)") : i==1 ? tr("連線距離 (px)","Link radius (px)") : tr("連線率 (%)","Link rate (%)"); }
    [kind] if (kind==4) { [i,tr] return i==0 ? tr("線寬 (px)","Width (px)") : i==1 ? tr("歷史長度","History length") : tr("曲線濃度 (%)","Curve opacity (%)"); }
    [kind] if (kind==5) { [i,tr] return i==0 ? tr("質量 (%)","Mass (%)") : i==1 ? tr("阻力 (%)","Drag (%)") : tr("筆寬 (%)","Width (%)"); }
    [kind] if (kind==6) { [i,tr] return i==0 ? tr("格寬 (px)","Cell size (px)") : i==1 ? tr("留白 (%)","Gap (%)") : tr("圓角 (%)","Corners (%)"); }
    [kind] if (kind==7) { [i,tr] return i==0 ? tr("外框寬度 (px)","Outline (px)") : i==1 ? tr("填色濃度 (%)","Fill opacity (%)") : tr("平滑度 (%)","Smoothing (%)"); }
    [i,tr] return i==0 ? tr("硬度 (%)","Hardness (%)") : i==1 ? tr("流量 (%)","Flow (%)") : tr("間距 (%)","Spacing (%)");
}

unverified proc artMin(kind,i) uses [] {
    [kind] if (kind==1) { [i] return i==0 ? 3 : i==1 ? 0 : 0; }
    [kind] if (kind==2) { [i] return i==0 ? 0 : i==1 ? 2 : 1; }
    [kind] if (kind==3) { [i] return i==0 ? 1 : i==1 ? 8 : 0; }
    [kind] if (kind==4) { [i] return i==0 ? 1 : i==1 ? 4 : 1; }
    [kind] if (kind==5) { [i] return i==0 ? 1 : i==1 ? 1 : 4; }
    [kind] if (kind==6) { [i] return i==0 ? 3 : i==1 ? 0 : 0; }
    [kind] if (kind==7) { [i] return i==0 ? 0 : i==1 ? 1 : 0; }
    [i] return i==0 ? 0 : i==1 ? 1 : 1;
}

unverified proc artMax(kind,i) uses [] {
    [kind] if (kind==1) { [i] return i==0 ? 24 : i==1 ? 100 : 90; }
    [kind] if (kind==2) { [i] return i==0 ? 179 : i==1 ? 60 : 12; }
    [kind] if (kind==3) { [i] return i==0 ? 12 : i==1 ? 180 : 100; }
    [kind] if (kind==4) { [i] return i==0 ? 20 : i==1 ? 48 : 100; }
    [kind] if (kind==5) { [i] return i==0 ? 100 : i==1 ? 98 : 100; }
    [kind] if (kind==6) { [i] return i==0 ? 80 : i==1 ? 80 : 100; }
    [kind] if (kind==7) { [i] return i==0 ? 20 : i==1 ? 100 : 90; }
    [i] return i==0 ? 100 : i==1 ? 100 : 180;
}

unverified proc artDefault(kind,i) uses [] {
    [kind] if (kind==1) { [i] return i==0 ? 12 : i==1 ? 40 : 35; }
    [kind] if (kind==2) { [i] return i==0 ? 45 : i==1 ? 9 : 2; }
    [kind] if (kind==3) { [i] return i==0 ? 1 : i==1 ? 64 : 65; }
    [kind] if (kind==4) { [i] return i==0 ? 3 : i==1 ? 12 : 45; }
    [kind] if (kind==5) { [i] return i==0 ? 35 : i==1 ? 55 : 35; }
    [kind] if (kind==6) { [i] return i==0 ? 14 : i==1 ? 20 : 24; }
    [kind] if (kind==7) { [i] return i==0 ? 2 : i==1 ? 75 : 35; }
    [i] return i==0 ? 100 : i==1 ? 100 : 10;
}

unverified proc artReset(kind) uses [artValues,artDefault,artReady] {
    [kind] if (kind<1 || kind>8) { [] return 0; }
    [] var i = 0;
    [i] while (i<3) {
        [artValues,kind,i,artDefault] artValues[(kind-1)*3+i] = artDefault(kind,i);
        [i] i = i+1;
    }
    [artReady,kind] artReady[kind-1] = 1;
    [] return 1;
}
unverified proc artStored(kind,i) uses [artReady,artReset,artValues] {
    [kind,i] if (kind<1 || kind>8 || i<0 || i>2) { [] return 0; }
    [artReady,kind] if (!artReady[kind-1]) { [artReset,kind] artReset(kind); }
    [artValues,kind,i] return artValues[(kind-1)*3+i];
}
unverified proc artParam(kind,i) uses [art,artStored] {
    [i] if (i<0 || i>2) { [] return 0; }
    [art,kind] if (art[1]==kind && kind) { [art,i] return art[3] ? art[16+i] : art[21+i]; }
    [artStored,kind,i] return artStored(kind,i);
}
unverified proc artValid(kind,i,value) uses [artMin,artMax] {
    [kind,i,value,artMin,artMax] return kind>=1 && kind<=8 && i>=0 && i<=2 &&
        value>=artMin(kind,i) && value<=artMax(kind,i);
}
unverified proc artSet(kind,i,value) uses [artValid,artReady,artReset,artValues] {
    [artValid,kind,i,value] if (!artValid(kind,i,value)) { [] return 0; }
    [artReady,kind] if (!artReady[kind-1]) { [artReset,kind] artReset(kind); }
    [artValues,kind,i,value] artValues[(kind-1)*3+i] = value;
    [] return 1;
}
