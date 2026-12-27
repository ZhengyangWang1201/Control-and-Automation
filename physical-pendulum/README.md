# Physical pendulum

From a 56° release, the simulated angle entered and stayed within ±1.12° (2% of the initial angle) after **1.583 s**. The largest difference between the Simscape Multibody model and an independent ODE45 calculation was **1.60 × 10⁻⁹ rad** over ten seconds.

![Angle and numerical discrepancy](result.png)

[Full ten-second angle trace](comparison.png)

```math
J\ddot{\theta}+b\dot{\theta}+g(m_b L + m_r L/2)\sin\theta=0
```

The rod and bob both contribute to the inertia. The two solutions share physical parameters, so this comparison checks implementation agreement.

Run [verify_lab2](verify_lab2.m) from this folder with MATLAB R2025b, Simulink and Simscape Multibody. It loads the [model](output/Lab2_V3_Physical_Pendulum.slx), checks duration, initial angle, numerical agreement and settling, then writes the [validation record](output/validation.txt) and [paired samples](output/simulation_check.csv).
