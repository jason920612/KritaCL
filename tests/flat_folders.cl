// Standalone archive fixtures expose two or twelve raster layers only.
// The folder integration suite exercises the full compositor and model.
unverified proc folderOf(i) uses [] { [] return 0; }
unverified proc folderParent(id) uses [] { [] return 0; }
unverified proc folderVisible(id) uses [] { [] return 1; }
unverified proc folderMode(id) uses [] { [] return 0; }
unverified proc folderOpacity(id) uses [] { [] return 100; }
unverified proc folderMask(id) uses [] { [] return 0; }
unverified proc folderName(id) uses [ns] { [ns] return ns("群組"); }
unverified proc folderInstall(id,parent,pct,mode,visible,mask,name) uses [] { [] return 1; }
unverified proc folderConnect(i,id) uses [] { [] return 1; }

// The isolated archive tests have no workspace selection. Full ORA
// selection round trips run with the production model and its history.
buffer selection[6];
buffer selectMap[3];
unverified proc applyMask(ptr,op) uses [memFree] { [memFree,ptr] memFree(ptr); [] return 0; }
unverified proc selectMarquee(x0,y0,x1,y1,ellipse) uses [] { [] return 0; }
unverified proc clearSelectionSteps() uses [] { [] return 0; }

// The lightweight codec fixtures have no attached transparency masks.
buffer stackInfo[16874];
unverified proc layerSlot(i) uses [] { [i] return i; }
unverified proc opacityAdopt(p,ptr,disabled) uses [memFree] { [memFree,ptr] memFree(ptr); [] return 1; }
