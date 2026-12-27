// The zero-initialized buffer gives useful defaults before preferences load.
// Offset grain by one so a smooth pencil (0%) remains a valid choice.
buffer engineSettings[6];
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

unverified proc waterWetness() uses [engineSettings] { [engineSettings] return engineSettings[3] ? engineSettings[3]-1 : 65; }
unverified proc particleCount() uses [engineSettings] { [engineSettings] return engineSettings[4] ? engineSettings[4] : 18; }
unverified proc customStrength() uses [engineSettings] { [engineSettings] return engineSettings[5] ? engineSettings[5] : 100; }

unverified proc setWaterWetness(value) uses [engineSettings] {
    [value] if (value<0 || value>100) { [] return 0; }
    [engineSettings,value] engineSettings[3] = value+1;
    [] return 1;
}
unverified proc setParticleCount(value) uses [engineSettings] {
    [value] if (value<1 || value>64) { [] return 0; }
    [engineSettings,value] engineSettings[4] = value;
    [] return 1;
}
unverified proc setCustomStrength(value) uses [engineSettings] {
    [value] if (value<1 || value>100) { [] return 0; }
    [engineSettings,value] engineSettings[5] = value;
    [] return 1;
}
unverified proc applyEffectSettings(water,count,strength) uses [setWaterWetness,setParticleCount,setCustomStrength] {
    [water,count,strength] if (water<0 || water>100 || count<1 || count>64 || strength<1 || strength>100) { [] return 0; }
    [setWaterWetness,water] setWaterWetness(water);
    [setParticleCount,count] setParticleCount(count);
    [setCustomStrength,strength] return setCustomStrength(strength);
}
