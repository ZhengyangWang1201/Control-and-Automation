FUNCTION_BLOCK FB_SortingFlow
VAR_INPUT
    Run : BOOL;
    Manual : BOOL;
    Reset : BOOL;
    ClearScene : BOOL;
    Scale : REAL;
END_VAR
VAR_OUTPUT
    SingleDone : BOOL;
    SingleFeed : BOOL;
    Divert1 : BOOL;
    Divert2 : BOOL;
    Divert3 : BOOL;
    QueueFull : BOOL;
END_VAR
VAR
    lane : INT;
    slot : INT;
    freeSlot : INT;
    tickNow : UDINT;
    tickPrev : UDINT;
    elapsedMs : REAL;
    manualMs : REAL;
    priorVision : DINT;
    wasMoving : BOOL;
    sampled : BOOL;
    completed : BOOL;
    captured : BOOL;
    purge : BOOL;
    outlet : ARRAY[1..4] OF DINT;
    priorOutlet : ARRAY[1..4] OF DINT;
    counts : ARRAY[1..4] OF DINT;
    kind : ARRAY[1..64] OF INT;
    ageMs : ARRAY[1..64] OF REAL;
    busy : ARRAY[1..64] OF BOOL;
    armMs : ARRAY[1..3] OF REAL;
    targetMs : ARRAY[1..3] OF REAL;
END_VAR

(* Milliseconds of simulated belt travel. No travel during stop or pause. *)
targetMs[1] := 1875.0;
targetMs[2] := 4167.0;
targetMs[3] := 6459.0;
tickNow := TIME_TO_UDINT(TIME());
elapsedMs := 0.0;
IF Run AND wasMoving AND (tickNow >= tickPrev) THEN
    elapsedMs := UDINT_TO_REAL(tickNow - tickPrev) * Scale;
END_IF;
tickPrev := tickNow;
wasMoving := Run;
purge := ClearScene OR (Reset AND QueueFull AND NOT Run);
outlet[1] := GVL.chute1;
outlet[2] := GVL.chute2;
outlet[3] := GVL.chute3;
outlet[4] := GVL.straightVision;
completed := FALSE;
IF Reset OR ClearScene THEN
    GVL_SCADA.inputEvents := 0;
    GVL_SCADA.wrongExit := 0;
END_IF;
(* A sustained reading is one event. A changed nonzero code is also a new item. *)
FOR lane := 1 TO 4 DO
    IF Reset OR ClearScene THEN
        counts[lane] := 0;
    ELSIF sampled AND (outlet[lane] > 0) AND (outlet[lane] <> priorOutlet[lane]) THEN
        IF ((lane < 4) AND (outlet[lane] = INT_TO_DINT(lane))) OR ((lane = 4) AND (outlet[lane] >= 4) AND (outlet[lane] <= 6)) THEN
            IF counts[lane] < 2147483647 THEN
                counts[lane] := counts[lane] + 1;
            END_IF;
            completed := TRUE;
        ELSIF GVL_SCADA.wrongExit < 2147483647 THEN
            GVL_SCADA.wrongExit := GVL_SCADA.wrongExit + 1;
        END_IF;
    END_IF;
    priorOutlet[lane] := outlet[lane];
END_FOR;
FOR lane := 1 TO 3 DO
    armMs[lane] := MAX(0.0, armMs[lane] - elapsedMs);
    IF purge OR (outlet[lane] = INT_TO_DINT(lane)) THEN
        armMs[lane] := 0.0;
    END_IF;
END_FOR;
IF purge THEN
    QueueFull := FALSE;
    FOR slot := 1 TO 64 DO
        busy[slot] := FALSE;
    END_FOR;
ELSIF Run THEN
    freeSlot := 0;
    FOR slot := 1 TO 64 DO
        IF busy[slot] THEN
            ageMs[slot] := ageMs[slot] + elapsedMs;
            lane := kind[slot];
            IF ageMs[slot] >= targetMs[lane] THEN
                armMs[lane] := 1600.0;
                busy[slot] := FALSE;
            END_IF;
        END_IF;
        IF (NOT busy[slot]) AND (freeSlot = 0) THEN
            freeSlot := slot;
        END_IF;
    END_FOR;
    IF (GVL.visionsen >= 1) AND (GVL.visionsen <= 6) AND (GVL.visionsen <> priorVision) THEN
        IF (NOT Reset) AND (GVL_SCADA.inputEvents < 2147483647) THEN
            GVL_SCADA.inputEvents := GVL_SCADA.inputEvents + 1;
        END_IF;
        IF GVL.visionsen <= 3 THEN
            IF freeSlot = 0 THEN
                QueueFull := TRUE;
            ELSE
                busy[freeSlot] := TRUE;
                kind[freeSlot] := DINT_TO_INT(GVL.visionsen);
                ageMs[freeSlot] := 0.0;
            END_IF;
        END_IF;
    END_IF;
END_IF;
IF Run OR purge THEN
    priorVision := GVL.visionsen;
END_IF;
sampled := TRUE;
IF NOT Run OR NOT Manual OR purge THEN
    captured := FALSE;
    manualMs := 0.0;
ELSE
    manualMs := manualMs + elapsedMs;
    IF GVL.visionsen <> 0 THEN
        captured := TRUE;
    END_IF;
END_IF;
SingleDone := Run AND Manual AND (completed OR (manualMs >= 18000.0));
SingleFeed := Run AND Manual AND NOT captured AND (manualMs < 800.0);
Divert1 := armMs[1] > 0.0;
Divert2 := armMs[2] > 0.0;
Divert3 := armMs[3] > 0.0;
GVL.count1 := counts[1];
GVL.count2 := counts[2];
GVL.count3 := counts[3];
GVL.count4 := counts[4];