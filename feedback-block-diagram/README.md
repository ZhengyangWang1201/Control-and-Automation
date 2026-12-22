# Feedback Block-Diagram Reduction

This project reduces a linear feedback network from input x1 to branch output x3 and compares the original block diagram with two equivalent transfer-function models in Simulink.

## Model

The reduction gives H(s) = W3(1 + W2) / (1 + W2 + W1 W2 + W3).

With W1 = 10, W2 = 1/s and W3 = 1/(0.1s + 1), H(s) = (s + 1)/(0.1s² + 3.1s + 11).

## Comparison

A unit step and zero initial conditions were used to compare the original network and two equivalents.
The source report records a maximum absolute difference of 3.75 × 10⁻¹⁶ over 2,001 samples.

![Simulink model and equivalent branches](model.png)

![Step-response comparison](step-response-comparison.png)

## Model file

[MEO_PR2_V2.slx](MEO_PR2_V2.slx) — open in MATLAB/Simulink to inspect the model and its block parameters.
