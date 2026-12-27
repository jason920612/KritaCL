// All URLs are inside the document test's private temporary directory.
// Mimic successful panel binding, then exercise the no-panel Save path.
unverified proc checkProjectFile(dir) uses [newCanvas,afterOpen,msg,msg1,msg2,ns,classOf,saveORA,bindSavedProject,savedFileMatches,updateSavedProject,shapeDraw,fileOperation,projectDirty,readProjectFile,loadORA,load32,layerPointer,rasterOffset,paintUndo,paintRedo,projectFile,draftWrite,draftEnd] {
    [msg1,dir,ns] var first = msg1(dir,"URLByAppendingPathComponent:",ns("甲.ora"));
    [msg1,dir,ns] var second = msg1(dir,"URLByAppendingPathComponent:",ns("乙.ora"));
    [newCanvas] if (newCanvas(16,12)!=1) { [] return 1; }
    [afterOpen] afterOpen(9,900,580);
    [updateSavedProject,saveORA,first,bindSavedProject,savedFileMatches] if (updateSavedProject() ||
        !saveORA(first) || !bindSavedProject(first) || !savedFileMatches()) { [] return 2; }
    [readProjectFile,first] var blank = readProjectFile(first);
    [shapeDraw,projectDirty,draftWrite,dir,savedFileMatches] if (!shapeDraw(8,2,1,7,5,0,16711680,100) ||
        !projectDirty() || !draftWrite(dir) || !savedFileMatches()) { [] return 3; }
    [fileOperation,projectDirty,savedFileMatches,paintUndo,paintRedo] if (fileOperation(7)!=1 || projectDirty() ||
        !savedFileMatches() || !paintUndo() || !projectDirty() || !paintRedo() || projectDirty()) { [] return 4; }
    [draftEnd] draftEnd();
    [readProjectFile,first] var painted = readProjectFile(first);
    [painted,msg1,blank,loadORA,first,projectFile,load32,layerPointer,rasterOffset] if (!painted ||
        msg1(blank,"isEqualToData:",painted) || !loadORA(first) || projectFile[0] ||
        load32(layerPointer(0),rasterOffset(3,3))!=4294901760) { [] return 5; }
    // A file at the same path with the same contents is still a different
    // project identity if it was replaced by an independent atomic writer.
    [bindSavedProject,first,shapeDraw,msg2,painted] if (!bindSavedProject(first) ||
        !shapeDraw(8,8,6,14,11,0,255,100) || !msg2(painted,"writeToURL:atomically:",first,1)) { [] return 6; }
    [savedFileMatches,updateSavedProject,projectDirty,msg1,painted,readProjectFile,first] if (savedFileMatches() ||
        updateSavedProject()!= -2 || !projectDirty() || !msg1(painted,"isEqualToData:",readProjectFile(first))) { [] return 7; }
    [saveORA,second,bindSavedProject,fileOperation,msg1,painted,readProjectFile,first] if (!saveORA(second) ||
        !bindSavedProject(second) || fileOperation(7)!=1 || !msg1(painted,"isEqualToData:",readProjectFile(first))) { [] return 8; }
    [msg,classOf] var manager = msg(classOf("NSFileManager"),"defaultManager");
    [msg2,manager,second,updateSavedProject,readProjectFile] if (!msg2(manager,"removeItemAtURL:error:",second,0) ||
        updateSavedProject()!= -2 || readProjectFile(second)) { [] return 9; }
    [newCanvas,updateSavedProject] if (newCanvas(10,10)!=1 || updateSavedProject()) { [] return 10; }
    [] return 0;
}

unverified proc checkMirrorView(url) uses [setViewAngle,viewAngle,docWidth,docHeight,newCanvas,afterOpen,shapeDraw,saveORA,loadORA,toggleMirrorView,mirroredView,nudge,paintUndo,projectDirty,load32,layerPointer,rasterOffset,exportImage,loadImageDocument,enterVectorEdit,vectorAdd,vectorGet] {
    [newCanvas] if (newCanvas(27,18)!=1) { [] return 11; }
    [afterOpen] afterOpen(9,900,580);
    [shapeDraw,saveORA,loadORA,url] if (!shapeDraw(8,4,2,6,4,0,255,100) ||
        !saveORA(url) || !loadORA(url)) { [] return 12; }
    [mirroredView,toggleMirrorView,projectDirty] if (mirroredView() || !toggleMirrorView() ||
        !mirroredView() || projectDirty()) { [] return 13; }
    [nudge,load32,layerPointer,rasterOffset,paintUndo,projectDirty] if (!nudge(0,3) ||
        load32(layerPointer(0),rasterOffset(8,3))!=4278190335 || load32(layerPointer(0),rasterOffset(5,3)) ||
        !paintUndo() || projectDirty()) { [] return 14; }
    // A tilted, mirrored view must never become a destructive transform
    // when exporting, writing an ORA or handing a new file to the app.
    [setViewAngle,viewAngle,projectDirty,saveORA,loadORA,url,load32,layerPointer,rasterOffset] if (!setViewAngle(-37,900,580) ||
        viewAngle()!= -37 || projectDirty() || !saveORA(url) || !loadORA(url) ||
        load32(layerPointer(0),rasterOffset(5,3))!=4278190335) { [] return 18; }
    [exportImage,loadImageDocument,url,load32,layerPointer,rasterOffset,docWidth,docHeight] if (!exportImage(url,0,100) ||
        !loadImageDocument(url,0) || docWidth()!=27 || docHeight()!=18 || load32(layerPointer(0),rasterOffset(5,3))!=4278190335 ||
        load32(layerPointer(0),rasterOffset(21,3))!=4294967295) { [] return 15; }
    [afterOpen] afterOpen(16,900,580);
    [viewAngle] if (viewAngle()) { [] return 19; }
    [enterVectorEdit,vectorAdd,nudge,vectorGet] if (!enterVectorEdit() ||
        !vectorAdd(8,10,3,15,6,0,65280,100) || !nudge(1,3) || vectorGet(0,1)!=7) { [] return 16; }
    [toggleMirrorView,mirroredView] if (!toggleMirrorView() || mirroredView()) { [] return 17; }
    [afterOpen] afterOpen(9,900,580);
    [] return 0;
}
