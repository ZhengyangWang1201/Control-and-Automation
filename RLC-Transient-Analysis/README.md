# RLC switching transient

A capacitor initially at **125 V** discharges through a second-order network. The current starts at zero, briefly reverses and settles at **1.667 A**.

![Computed capacitor voltage and inductor current](response.png)

## From the circuit to the response

The source network reduces to $`E_e=62.5\,\mathrm{V}`$ and $`R_e=12.5\,\Omega`$. With $`R=25\,\Omega`$, $`L=80\,\mathrm{mH}`$ and $`C=80\,\mu\mathrm{F}`$, Kirchhoff's laws give

```math
C\frac{du_C}{dt}=i_L-\frac{u_C}{R},\qquad
L\frac{di_L}{dt}=E_e-R_e i_L-u_C.
```

The poles are $`-328.125\pm j355.962`$ per second. The real part gives a decay time of **3.048 ms**. At equilibrium the derivatives vanish, so

```math
i_L(\infty)=\frac{E_e}{R+R_e}=1.667\,\mathrm{A},\qquad u_C(\infty)=R i_L(\infty)=41.667\,\mathrm{V}.
```

The chart is a fresh calculation from these equations over 30 ms. The worksheet also contains the Laplace-domain and frequency-response calculations.

[View calculations (PDF)](rlc-transient-response.pdf) · [Editable Mathcad worksheet](rlc-transient-response.xmcd)

The PDF displays saved Mathcad regions. Open the XMCD in Mathcad to change parameters and recalculate.

Zhengyang Wang · Tomsk Polytechnic University

## Reproduce the calculation

Run `python verify.py` with NumPy installed. The [verification script](verify.py) compares a fourth-order Runge–Kutta integration with the analytical solution from the system poles over 30 ms.

| Steps | Max voltage difference | Max current difference |
| ---: | ---: | ---: |
| 600 | 1.583 × 10⁻⁷ V | 5.178 × 10⁻⁹ A |
| 1,200 | 9.784 × 10⁻⁹ V | 3.223 × 10⁻¹⁰ A |
| 2,400 | 6.081 × 10⁻¹⁰ V | 2.010 × 10⁻¹¹ A |

Halving the step reduces both differences by a factor close to 16, as expected for fourth-order integration. This checks numerical agreement within the model.
