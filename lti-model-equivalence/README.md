# LTI Model Equivalence: Transfer Functions and State Space

A two-input, one-output linear time-invariant model is evaluated in two forms: an analytical transfer-function response and a state-space simulation. This project illustrates model conversion and numerical cross-checking using Mathcad.

## Model


```math
Y(s)=\frac{(2s+10)X_1(s)+5X_2(s)}{(s+2)(s+3)(s+5)}
```


The inputs are x1(t) = 0.5 exp(-t) and x2(t) = cos(2t), with zero initial state. The transfer functions share the denominator s^3 + 10s^2 + 31s + 30; their numerators are 2s + 10 and 5, respectively.

## Method and result

The analytical response is obtained by partial-fraction expansion. An equivalent state-space realization is integrated with Mathcad's fixed-step Runge-Kutta solver (rkfixed) over 0–10 s using 1,000 steps. On that grid the worksheet reports a maximum absolute difference of 1.294291 × 10^-9 between the two responses. This is a comparison for the stated inputs and grid, not a general error bound.

![Analytical and state-space response comparison](result.png)

The plot rounds the peak to **1.29 × 10⁻⁹**. [1,001 samples and stored differences](samples.csv)

## Files

[View calculations (PDF)](lti-model-comparison.pdf) · [Editable Mathcad worksheet](lti-model-comparison.xmcd)

The PDF displays saved Mathcad regions. Open the XMCD in Mathcad to change parameters and recalculate.



[Response comparison](response-comparison.png) — overlay of the two responses.

Developed as a course modelling exercise and presented here as a reproducible control-systems example.
