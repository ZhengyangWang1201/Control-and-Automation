FUNCTION_BLOCK FB_SortingStats
VAR_INPUT
    C1 : DINT;
    C2 : DINT;
    C3 : DINT;
    C4 : DINT;
END_VAR
VAR_OUTPUT
    Total : LINT;
    P1 : REAL;
    P2 : REAL;
    P3 : REAL;
    P4 : REAL;
END_VAR
VAR
    denom : REAL;
END_VAR

Total := DINT_TO_LINT(C1) + DINT_TO_LINT(C2) + DINT_TO_LINT(C3) + DINT_TO_LINT(C4);
IF Total > 0 THEN
    denom := LINT_TO_REAL(Total);
    P1 := 100.0 * DINT_TO_REAL(C1) / denom;
    P2 := 100.0 * DINT_TO_REAL(C2) / denom;
    P3 := 100.0 * DINT_TO_REAL(C3) / denom;
    P4 := 100.0 * DINT_TO_REAL(C4) / denom;
ELSE
    P1 := 0.0;
    P2 := 0.0;
    P3 := 0.0;
    P4 := 0.0;
END_IF;