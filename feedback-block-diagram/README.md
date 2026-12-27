# Feedback Block-Diagram Reduction

```math
H(s)=\frac{W_3(1+W_2)}{1+W_2+W_1W_2+W_3}=\frac{s+1}{0.1s^2+3.1s+11}
```

The unit-step response tends to $`H(0)=1/11`$.

This project reduces a linear feedback network from input x1 to branch output x3 and compares the original block diagram with two equivalent transfer-function models in Simulink.

## Model

The component models are $`W_1=10`$, $`W_2=1/s`$ and $`W_3=1/(0.1s+1)`$.

## Comparison

A unit step and zero initial conditions were used to compare the original network and two equivalents.
The source report records a maximum absolute difference of 3.75 × 10⁻¹⁶ over 2,001 samples.

![Simulink model and equivalent branches](model.png)

![Step response and peak deviation](result.png)

The right axis is scaled by 10⁻¹⁶. The visible differences are near floating-point precision. [2,001 samples](samples.csv) · [Original comparison](step-response-comparison.png)

## Model file

[MEO_PR2_V2.slx](MEO_PR2_V2.slx) — open in MATLAB/Simulink to inspect the model and its block parameters.
