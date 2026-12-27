# DC motor model comparison

How much does the back-EMF assumption change simulated speed? The no-load MATLAB reference reached **6,328.22 rad/s** at 20 s. Using the motor block's native equality of torque and back-EMF constants gave **6,172.14 rad/s**. Using the specified back-EMF constant restored agreement.

```math
L\dot i=u-Ri-K_e\omega,\qquad J\dot\omega=K_m i-M_c
```

![Three operating cases, four speeds per case](result.png)

Compare rows A and D in the first panel for the no-load result. Each panel uses its own speed scale. [Loaded PID time histories](results/case_3.png)

Run [run_lab4](run_lab4.m) from this directory in MATLAB R2025b with Simulink and Simscape Electrical. The [parameter file](lab4_parameters.m) sets the load torque and motor constants. Three scenarios compare four representations. The matched-parameter comparisons check speed and current errors. The native model has a separate steady-state target in the open-loop cases.

[12 results](results/summary.csv) · [No load](results/case_1.png) · [Constant load](results/case_2.png) · [ODE model](lab4_matlab.m) · [Simulink](Lab4_V3_Simulink.slx) · [Simscape](Lab4_V3_SimscapeElectrical.slx)
