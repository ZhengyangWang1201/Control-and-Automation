# Control and automation

## Simulation and control

| Project | Result | Verification |
| --- | --- | --- |
| [Conveyor sorting](conveyor-sorting) | 43 samples agree · 26 items at the end | [Counts](conveyor-sorting/result.png) · [23 tests](conveyor-sorting/verify.py) |
| [Tank regulation](tank-regulation) | 50 m³ cutoff at 24.9147 s | [Three endpoints](tank-regulation/result.png) |
| [DC motor](dc-motor) | No load at 20 s · 6,328.22 vs 6,172.14 rad/s | [All 12 speeds](dc-motor/result.png) |
| [PI speed control](pi-speed-control) | 12.5000 rad/s at 2 s | [Euler and transfer-function comparison](pi-speed-control/result.png) |
| [Physical pendulum](physical-pendulum) | 1.583 s to stay within ±1.12° | [Simscape and ODE45](physical-pendulum/result.png) |

### Tank volume at the end of each run

[![Tank regulation](tank-regulation/result.png)](tank-regulation)

## Circuit and feedback analysis

| Project | Result | Calculation or model |
| --- | --- | --- |
| [RLC transient](RLC-Transient-Analysis) | 41.667 V and 1.667 A at equilibrium | [Worksheet preview](RLC-Transient-Analysis/rlc-transient-response.pdf) |
| [Feedback reduction](feedback-block-diagram) | Peak difference 3.75 × 10⁻¹⁶ | [Step response](feedback-block-diagram/result.png) |
| [LTI equivalence](lti-model-equivalence) | Maximum difference 1.29 × 10⁻⁹ | [Response and error](lti-model-equivalence/result.png) |
| [Second-order dynamics](second-order-dynamics) | Steady position 0.2 | [Step response](second-order-dynamics/result.png) |

### RLC switching response

| Signal | Initial value | Steady value | Settling time (±2%) |
| --- | ---: | ---: | ---: |
| Capacitor voltage | 125 V | 41.667 V | 15.367 ms |
| Inductor current | 0 A | 1.667 A | 13.926 ms |

Both signals have a **3.048 ms decay constant**. At that time, each oscillation envelope retains 36.8% of its initial amplitude.

[![Computed RLC response](RLC-Transient-Analysis/response.png)](RLC-Transient-Analysis)
