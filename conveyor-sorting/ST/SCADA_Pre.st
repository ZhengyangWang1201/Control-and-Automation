PROGRAM SCADA_Pre
VAR
    seenScale : BOOL;
END_VAR

(* Normalize signals. Factory stop and emergency inputs are normally high. *)
GVL_SCADA.startF := GVL.start;
GVL_SCADA.startS := GVL_SCADA.start_from_scada;
GVL_SCADA.stopF := NOT GVL.stopBtn;
GVL_SCADA.stopS := GVL_SCADA.stop_from_scada;
GVL_SCADA.resetF := GVL.resetBtn;
GVL_SCADA.resetS := GVL_SCADA.res;
GVL_SCADA.startEffective := GVL_SCADA.startF OR GVL_SCADA.startS;
GVL_SCADA.resetEffective := GVL_SCADA.resetF OR GVL_SCADA.resetS;
GVL_SCADA.stopHealthy := NOT (GVL_SCADA.stopF OR GVL_SCADA.stopS);
GVL_SCADA.emergencyHealthy := GVL.emergencyStop;
IF GVL.ioScale > 0.0 THEN
    seenScale := TRUE;
END_IF;
GVL_SCADA.scaleLinked := seenScale;
IF seenScale OR (GVL.ioScale < 0.0) THEN
    GVL_SCADA.scaleUsed := GVL.ioScale;
ELSE
    GVL_SCADA.scaleUsed := 0.0;
END_IF;
GVL_SCADA.speedOK := (GVL_SCADA.scaleUsed >= 0.1) AND (GVL_SCADA.scaleUsed <= 4.0);