// Reframe the planet above the mountain range. Keep the night sky and
// dawn entirely opaque on separate layers. Only a painted mask controls
// their transition. Turning off the mask reveals the original deep sky.
unverified proc twilightArt(resource) uses [haloArt,memAlloc,memFree,docBytes,copyMem,paper,createCanvas,gradient,layerAdd,layerImport,selectBox,selectFeather,opacityCommand,deselect,opacityExit,setBrushStyle,paintDown,paintMove,paintUp,mountains,lake,shoreline,layerSelect,installLayerName,ns,msg1,classOf,saveORA,dockCommand,opacityUI,state,renderLandscapePreview] {
    [haloArt] if (!haloArt(2)) { [] return 0; }
    [memAlloc,docBytes] var sky = memAlloc(docBytes());
    [sky] if (!sky) { [] return 0; }
    [copyMem,paper,sky] copyMem(sky,paper[0]+140*4800,660*4800);
    [] var row = 0;
    [row] while (row<140) {
        [copyMem,sky,row,paper] copyMem(sky+(660+row)*4800,paper[0]+(799-row)*4800,4800);
        [row] row = row+1;
    }
    [createCanvas,gradient,layerAdd,layerImport,sky] var ok = createCanvas(1200,800,0)==1 &&
        gradient(320,50,600,465,7420566,16764555,100) && layerAdd() && layerImport(sky);
    [memFree,sky] memFree(sky);
    [ok,selectBox,selectFeather,opacityCommand,deselect] if (!ok || !selectBox(0,0,1199,300) ||
        !selectFeather(118) || !opacityCommand(2) || !deselect()) { [] return 0; }
    // Three brushed openings in the haze use real mask strokes. No color
    // samples from the opaque planet or the sunrise are overwritten.
    [setBrushStyle] setBrushStyle(2);
    [paintDown] paintDown(75,281,86,0,48,0);
    [paintMove] paintMove(430,327);
    [paintUp] paintUp();
    [paintDown] paintDown(765,325,93,0,42,0);
    [paintMove] paintMove(1310,221);
    [paintUp] paintUp();
    [paintDown] paintDown(242,236,41,0,27,0);
    [paintMove] paintMove(393,254);
    [paintUp] paintUp();
    [opacityExit] opacityExit();
    [mountains,lake,shoreline] if (!mountains(0,8540818,15837319) ||
        !mountains(1,4471682,13142711) || !mountains(2,2307935,5792662) ||
        !lake() || !shoreline()) { [] return 0; }
    [installLayerName,ns] installLayerName(0,ns("破曉"));
    [installLayerName,ns] installLayerName(1,ns("星空"));
    [installLayerName,ns] installLayerName(2,ns("晨霧"));
    [installLayerName,ns] installLayerName(3,ns("遠山"));
    [installLayerName,ns] installLayerName(4,ns("山脊"));
    [installLayerName,ns] installLayerName(5,ns("倒影"));
    [installLayerName,ns] installLayerName(6,ns("湖岸"));
    [installLayerName,ns] installLayerName(7,ns("松林"));
    [layerSelect] if (!layerSelect(1)) { [] return 0; }
    [resource] if (resource) {
        [saveORA,msg1,classOf,ns] return saveORA(msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/twilight.ora")));
    }
    [dockCommand] dockCommand(335,1440,760);
    [state] state[0] = 52;
    [state] state[1] = 0;
    [state] state[2] = 78;
    [opacityUI,renderLandscapePreview] return opacityUI(3) && renderLandscapePreview(1440,760,"build/mask.png");
}

// Publish the same work in two editable interchange formats. Reopen it and
// compare the sky, its coverage and the complete canvas byte for byte.
unverified proc twilightCopy(psd) uses [savePSD,loadPSD,msg1,classOf,ns,loadORA,layerCount,layerActive,stackInfo,layerSlot,docBytes,msg2,layerPointer,paper,saveKRA,loadKRA,symbol,abiCall,msg] {
    [msg1,classOf,ns] var src = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/twilight.ora"));
    [msg1,classOf,ns,psd] var dst = msg1(classOf("NSURL"),"fileURLWithPath:",ns(psd ? "build/twilight.psd" : "build/twilight.kra"));
    [loadORA,src,layerCount,layerActive] if (!loadORA(src) || layerCount()!=8 || layerActive()!=1) { [] return 0; }
    [stackInfo,layerSlot] var map = stackInfo[2468+layerSlot(1)];
    [map] if (!map) { [] return 0; }
    [docBytes] var n = docBytes();
    [msg2,classOf,map,n] var coverage = msg2(classOf("NSData"),"dataWithBytes:length:",map,n/4);
    [msg2,classOf,layerPointer,n] var sky = msg2(classOf("NSData"),"dataWithBytes:length:",layerPointer(1),n);
    [msg2,classOf,paper,n] var merged = msg2(classOf("NSData"),"dataWithBytes:length:",paper[0],n);
    [psd,savePSD,loadPSD,saveKRA,dst,loadKRA] var reopened = psd ?
        savePSD(dst) && loadPSD(dst,0) : saveKRA(dst) && loadKRA(dst);
    [reopened,layerCount,layerActive,n,docBytes] if (!reopened || layerCount()!=8 || layerActive()!=1 || n!=docBytes()) { [] return 0; }
    [stackInfo,layerSlot] map = stackInfo[2468+layerSlot(1)];
    [symbol] var compare = symbol("memcmp");
    [map,coverage,sky,merged,abiCall,compare,n,msg,layerPointer,paper] return map && coverage && sky && merged &&
        !abiCall(compare,map,msg(coverage,"bytes"),n/4,0,0,0,0) &&
        !abiCall(compare,layerPointer(1),msg(sky,"bytes"),n,0,0,0,0) &&
        !abiCall(compare,paper[0],msg(merged,"bytes"),n,0,0,0,0);
}

// Render the same bundled file and localized names used in the app.
unverified proc englishPreview() uses [uiLanguage,loadORA,ns,msg1,classOf,nameBundledLayers,dockCommand,state,opacityUI,renderLandscapePreview,opacityExit,layerSelect,useEnginePreset,timelineCommand] {
    [uiLanguage] uiLanguage[0] = 1;
    [loadORA,msg1,classOf,ns,nameBundledLayers] if (!loadORA(msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/twilight.ora"))) ||
        !nameBundledLayers(43)) { [] return 0; }
    [dockCommand] dockCommand(335,1440,760);
    [state] state[0] = 52;
    [state] state[1] = 0;
    [state] state[2] = 78;
    [opacityUI,renderLandscapePreview] if (!opacityUI(3) || !renderLandscapePreview(1440,760,"build/english.png") ||
        !renderLandscapePreview(900,580,"build/english-small.png")) { [] return 0; }
    [opacityExit] opacityExit();
    [layerSelect] layerSelect(4);
    [useEnginePreset] useEnginePreset(8);
    [timelineCommand] timelineCommand(0);
    [renderLandscapePreview] return renderLandscapePreview(1180,730,"build/english-timeline.png");
}

unverified proc fxExample() uses [msg1,classOf,ns,loadORA,layerSelect,resetSelection,fxBegin,fxChoose,renderLandscapePreview,fxState,fxApply,saveORA,adjustKind,layerActive,paintUndo,paintRedo,uiLanguage,fxCancel,layerOpacity] {
    [msg1,classOf,ns] var source = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/twilight.ora"));
    [msg1,classOf,ns] var target = msg1(classOf("NSURL"),"fileURLWithPath:",ns("build/dusk.ora"));
    [loadORA,source,layerSelect] if (!loadORA(source) || !layerSelect(7)) { [] return 0; }
    [resetSelection] resetSelection();
    [fxBegin,fxChoose,renderLandscapePreview,fxState] if (!fxBegin(0) || !fxChoose(8) ||
        !renderLandscapePreview(1320,800,"build/filters.png") || fxState[15]) { [] return 0; }
    [fxState] fxState[5] = 82;
    [fxApply,saveORA,target,paintUndo,paintRedo,loadORA,adjustKind,layerActive,layerOpacity] if (!fxApply() ||
        !saveORA(target) || !paintUndo() || !paintRedo() || !loadORA(target) ||
        adjustKind(layerActive())!=8 || layerOpacity(layerActive())!=82) { [] return 0; }
    [uiLanguage] uiLanguage[0] = 1;
    [fxBegin,fxChoose,renderLandscapePreview,fxCancel] return fxBegin(1) && fxChoose(5) &&
        renderLandscapePreview(900,580,"build/filters-small.png") && fxCancel();
}
