# Control and automation

## Simulation and control

| Project | Result | Verification |
| --- | --- | --- |
| [Conveyor sorting](conveyor-sorting) | 23 offline PLC scenarios passed | [Structured Text checks](conveyor-sorting/verify.py) |
| [Tank regulation](tank-regulation) | 50 m³ cutoff at 24.9147 s | [Three Simulink runs](tank-regulation/run_lab3.m) |
| [DC motor](dc-motor) | Three operating cases across four models | [Comparison table](dc-motor/results/summary.csv) |
| [PI speed control](pi-speed-control) | 12.50 rad/s at 2 s | [Euler and transfer-function comparison](pi-speed-control/step.png) |
| [Physical pendulum](physical-pendulum) | 1.583 s settling time | [Simscape and ODE45](physical-pendulum/comparison.png) |

[![Tank regulation](tank-regulation/volumes.png)](tank-regulation)

## Circuit and feedback analysis

| Project | Result | Calculation or model |
| --- | --- | --- |
| [RLC transient](RLC-Transient-Analysis) | 3.048 ms decay time | [Worksheet preview](RLC-Transient-Analysis/rlc-transient-response.pdf) |
| [Feedback reduction](feedback-block-diagram) | Three responses agree within 3.75 × 10⁻¹⁶ | [Step response](feedback-block-diagram/step-response-comparison.png) |
| [LTI equivalence](lti-model-equivalence) | Maximum difference 1.29 × 10⁻⁹ | [Worksheet preview](lti-model-equivalence/lti-model-comparison.pdf) |
| [Second-order dynamics](second-order-dynamics) | Final position 0.2 | [Multisim diagram](second-order-dynamics/multisim-block-diagram.pdf) |

[![Computed RLC response](RLC-Transient-Analysis/response.png)](RLC-Transient-Analysis)
