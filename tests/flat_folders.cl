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
