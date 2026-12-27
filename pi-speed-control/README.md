# Motor speed control with a PI regulator

The step response reached **12.5000 rad/s** at 2 s. The largest speed difference between the transfer-function solution and forward Euler integration was **0.01308 rad/s** over that interval.

```math
C(s)=0.5+\frac{2.5}{s},\qquad J\dot\omega=ci-M_L
```

![Speed and absolute difference](result.png)

The peak difference occurs during startup, before the speed settles. [All four signals](step.png)

Run [PR4_V2](PR4_V2.m) from this directory in MATLAB R2025b. The script checks closed-loop poles and four signal error bounds. It writes step.csv for the comparison and modes.csv for the reversal and load-disturbance runs. The integration step is 0.1 ms.
