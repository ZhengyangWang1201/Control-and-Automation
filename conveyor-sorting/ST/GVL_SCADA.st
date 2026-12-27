{attribute 'qualified_only'}
VAR_GLOBAL
    start_from_scada : BOOL;
    stop_from_scada : BOOL;
    res : BOOL;
    startEffective : BOOL;
    stopHealthy : BOOL;
    resetEffective : BOOL;
    ready : BOOL;
    emergencyHealthy : BOOL;
    total : LINT;
    per1 : REAL;
    per2 : REAL;
    per3 : REAL;
    isRunning : BOOL;
    queueFault : BOOL;
    scaleLinked : BOOL;
    speedOK : BOOL;
    startF : BOOL;
    startS : BOOL;
    stopF : BOOL;
    stopS : BOOL;
    resetF : BOOL;
    resetS : BOOL;
    per4 : REAL;
    blockCode : INT;
    lastStart : INT;
    scaleUsed : REAL;
    inputEvents : DINT;
    wrongExit : DINT;
END_VAR