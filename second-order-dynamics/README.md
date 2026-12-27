# Second-Order Dynamics: Numerical and Block-Diagram Modeling

```math
3\ddot{x}+5\dot{x}+5x=1,\qquad x(0)=\dot{x}(0)=0,\qquad x(\infty)=0.2
```

[Calculation (PDF)](mathcad-numerical-solution.pdf) · [Circuit (PDF)](multisim-block-diagram.pdf) · [Multisim source](second-order-model.ms14)

This project models the response of a second-order system to a constant unit input, using Mathcad and NI Multisim. The numerical calculation and a two-integrator feedback model provide complementary views of the same dynamics.

## Model and method

The model is `3 x'' + 5 x' + 5 x = 1`, with zero initial position and velocity. It is written as two first-order states: `x' = v` and `v' = (1 - 5v - 5x)/3`.

Mathcad uses `rkfixed` over 0 to 10 with a 10,000-step parameter, then plots position, velocity and acceleration. The Multisim model uses a summing block, gains and two cascaded integrators, with feedback from the state signals.

## Outputs

![Analytical step response](result.png)

The dashed reference is the steady position **0.2**, obtained by setting both derivatives to zero. The screenshot below shows the separate Multisim run.

The worksheets show the state response and acceleration over the simulation interval. The Multisim schematic provides a block-diagram implementation of the same second-order model.

![Multisim transient response](multisim-transient-response.png)

Both plots show a damped transient: position approaches 0.2, while velocity and acceleration approach zero. The steady-state value follows from `5x = 1`. The plots are qualitatively consistent; no numerical error comparison is claimed. Multisim voltage traces represent the model's state signals.

## Artifacts

[Mathcad numerical solution and plot](mathcad-numerical-solution.pdf) | [Multisim block diagram](multisim-block-diagram.pdf) | [Multisim transient plot](multisim-transient-response.png)

The Multisim 14 design file is included alongside these exports. The Mathcad artifact is a PDF export, not an editable worksheet.
