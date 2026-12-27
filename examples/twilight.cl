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
