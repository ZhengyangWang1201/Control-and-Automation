PROGRAM SCADA_Post
VAR
    stats : FB_SortingStats;
END_VAR

stats(C1 := GVL.count1, C2 := GVL.count2, C3 := GVL.count3, C4 := GVL.count4);
GVL_SCADA.total := stats.Total;
GVL_SCADA.per1 := stats.P1;
GVL_SCADA.per2 := stats.P2;
GVL_SCADA.per3 := stats.P3;
GVL_SCADA.per4 := stats.P4;