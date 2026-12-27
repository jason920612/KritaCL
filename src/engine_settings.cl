// The zero-initialized buffer gives useful defaults before preferences load.
// Offset grain by one so a smooth pencil (0%) remains a valid choice.
buffer engineSettings[3];
unverified proc sprayFlow() uses [engineSettings] { [engineSettings] return engineSettings[0] ? engineSettings[0] : 35; }
unverified proc smudgeLoad() uses [engineSettings] { [engineSettings] return engineSettings[1]; }
unverified proc pencilGrain() uses [engineSettings] { [engineSettings] return engineSettings[2] ? engineSettings[2]-1 : 65; }
unverified proc setSprayFlow(value) uses [engineSettings] {
    [value] if (value<1 || value>100) { [] return 0; }
    [engineSettings,value] engineSettings[0] = value;
    [] return 1;
}
unverified proc setSmudgeLoad(value) uses [engineSettings] {
    [value] if (value<0 || value>100) { [] return 0; }
    [engineSettings,value] engineSettings[1] = value;
    [] return 1;
}
unverified proc setPencilGrain(value) uses [engineSettings] {
    [value] if (value<0 || value>100) { [] return 0; }
    [engineSettings,value] engineSettings[2] = value+1;
    [] return 1;
}
unverified proc applyEngineSettings(flow,load,grain) uses [setSprayFlow,setSmudgeLoad,setPencilGrain] {
    [flow,load,grain] if (flow<1 || flow>100 || load<0 || load>100 || grain<0 || grain>100) { [] return 0; }
    [setSprayFlow,flow] setSprayFlow(flow);
    [setSmudgeLoad,load] setSmudgeLoad(load);
    [setPencilGrain,grain] return setPencilGrain(grain);
}
