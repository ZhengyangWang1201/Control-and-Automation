# Tank volume control

Three independent simulations use the same tank to compare timed filling, volume cutoff and closed-loop regulation.

| Mode | End time | Final volume |
| --- | ---: | ---: |
| [Timed fill](lab3_fill_verified.slx) | 30 s | 60.0000 m³ |
| [Cutoff](lab3_stop_verified.slx) | 24.9147 s | 50.0000 m³ |
| [PI control](lab3_pid_verified.slx) | 75 s | 60.0301 m³ |

![Three simulated tank trajectories](result.png)

Orange dots mark the table entries. Each panel has its own time axis. [Original MATLAB output](volumes.png)

```math
\dot V=Q_{in}-Q_{out},\qquad u(t)=12e(t)+0.35\int_0^t e(\xi)\,d\xi
```

Run [run_lab3](run_lab3.m) in MATLAB R2025b with Simulink and the required physical modeling libraries. The script checks that samples are finite, final volume is within 0.05 m³ of each target and stop time is within 0.01 s of the recorded reference.
