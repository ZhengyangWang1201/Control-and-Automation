PROGRAM PLC_PRG_ST
VAR
    startFactory : R_TRIG;
    startSCADA : R_TRIG;
    resetFactory : R_TRIG;
    resetSCADA : R_TRIG;
    running : BOOL;
    validMode : BOOL;
    modeChanged : BOOL;
    lastManual : BOOL;
    initDone : BOOL;
    resetPulse : BOOL;
    flow : FB_SortingFlow;
END_VAR

SCADA_Pre();
(* Both sources are sampled every scan, even while a stop is active. *)
startFactory(CLK := GVL.start);
startSCADA(CLK := GVL_SCADA.start_from_scada);
resetFactory(CLK := GVL.resetBtn);
resetSCADA(CLK := GVL_SCADA.res);
resetPulse := initDone AND (resetFactory.Q OR resetSCADA.Q);
validMode := GVL.autoMode XOR GVL.manualMode;
modeChanged := GVL.manualMode <> lastManual;
GVL_SCADA.blockCode := 0;
IF NOT GVL.emergencyStop THEN
    GVL_SCADA.blockCode := 1;
ELSIF NOT GVL.stopBtn THEN
    GVL_SCADA.blockCode := 2;
ELSIF GVL_SCADA.stop_from_scada THEN
    GVL_SCADA.blockCode := 3;
ELSIF NOT validMode THEN
    GVL_SCADA.blockCode := 4;
ELSIF GVL.ioPaused OR GVL.ioReset OR NOT GVL_SCADA.speedOK THEN
    GVL_SCADA.blockCode := 5;
ELSIF flow.QueueFull THEN
    GVL_SCADA.blockCode := 6;
ELSIF modeChanged OR NOT initDone THEN
    GVL_SCADA.blockCode := 7;
END_IF;
GVL_SCADA.ready := GVL_SCADA.blockCode = 0;
IF NOT GVL_SCADA.ready THEN
    running := FALSE;
ELSIF startFactory.Q OR startSCADA.Q THEN
    running := TRUE;
    IF startFactory.Q THEN
        GVL_SCADA.lastStart := 1;
    ELSE
        GVL_SCADA.lastStart := 2;
    END_IF;
END_IF;
flow(Run := running, Manual := GVL.manualMode, Reset := resetPulse, ClearScene := GVL.ioReset, Scale := GVL_SCADA.scaleUsed);
IF flow.SingleDone OR flow.QueueFull THEN
    running := FALSE;
END_IF;
GVL_SCADA.queueFault := flow.QueueFull;
IF flow.QueueFull THEN
    GVL_SCADA.blockCode := 6;
    GVL_SCADA.ready := FALSE;
END_IF;
GVL.entryconv := running;
GVL.exitconv := running;
GVL.sorter1belt := running;
GVL.sorter2belt := running;
GVL.sorter3belt := running;
GVL.sorter1turn := running AND flow.Divert1;
GVL.sorter2turn := running AND flow.Divert2;
GVL.sorter3turn := running AND flow.Divert3;
GVL.emitterEnable := running AND (GVL.autoMode OR flow.SingleFeed);
GVL.runLight := running;
GVL.stopLight := NOT running;
GVL.resetLight := GVL_SCADA.resetEffective;
GVL_SCADA.isRunning := running;
lastManual := GVL.manualMode;
initDone := TRUE;
SCADA_Post();