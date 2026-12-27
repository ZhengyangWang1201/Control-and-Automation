# Four-outlet conveyor sorting

The controller accepts cabinet and HMI commands, tracks up to 64 workpieces and keeps outlet counts separate from routing state. A missing speed link blocks startup. A normal count reset preserves parts already in transit.

![Recorded outlet counts and HMI agreement](result.png)

The four final counts are **5 + 7 + 2 + 12 = 26**. The counter increased by 20 during the recording. [Individual outlet histories](counts.png)

```math
\Delta t_{belt}=k\Delta t,\qquad N_{HMI}=\sum_{i=1}^{4} n_i
```

The [recorded virtual-line log](counts.csv) starts at six items and ends at 26. The four counters sum to the displayed total in all 43 records. This check alone cannot detect missed physical items.

## Reproduce the checks

Run `python verify.py` from the project directory. The [offline harness](verify.py) checks the bundled source hashes before translating the supported Structured Text subset. All 23 scenarios passed, including stop priority, manual feed, pause, 1× to 3× transitions and queue overflow. Python arithmetic and a simulated clock limit the scope of the checks. Native CODESYS compilation and OPC UA integration are separate tests.

[Controller](ST/PLC_PRG_ST.st) · [Tracking](ST/FB_SortingFlow.st) · [Statistics](ST/FB_SortingStats.st) · [HMI inputs](ST/SCADA_Pre.st) · [HMI outputs](ST/SCADA_Post.st)

The source export targets a simulated line. A complete runtime configuration and physical safety system are outside this example.
