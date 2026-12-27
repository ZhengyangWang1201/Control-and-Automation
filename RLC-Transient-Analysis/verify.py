"""Compare direct RK4 integration against the RLC matrix exponential (NumPy)."""
import numpy as np

# State order is capacitor voltage (V), inductor current (A).
R, L, C = 25.0, 0.08, 80e-6
A = np.array([[-1 / (R * C), 1 / C], [-1 / L, -12.5 / L]])
b = np.array([0.0, 62.5 / L])
steady = np.linalg.solve(A, -b)
initial = np.array([125.0, 0.0])
poles, vectors = np.linalg.eig(A)
weights = np.linalg.solve(vectors, initial - steady)


def rhs(state):
    return A @ state + b


def compare(steps):
    time = np.linspace(0, 0.03, steps + 1)
    h = time[1]
    modes = np.exp(np.outer(poles, time)) * weights[:, None]
    exact = steady[:, None] + (vectors @ modes).real
    numerical = np.empty_like(exact)
    numerical[:, 0] = initial
    for i in range(steps):
        x = numerical[:, i]
        k1 = rhs(x)
        k2 = rhs(x + h * k1 / 2)
        k3 = rhs(x + h * k2 / 2)
        k4 = rhs(x + h * k3)
        numerical[:, i + 1] = x + h * (k1 + 2*k2 + 2*k3 + k4) / 6
    return np.max(np.abs(numerical - exact), axis=1)


if __name__ == "__main__":
    print("Steady state (V, A)", steady)
    print("Poles (1/s)", poles)
    for count in (600, 1200, 2400):
        voltage, current = compare(count)
        print(f"{count} steps    max error {voltage:.4g} V, {current:.4g} A")
    np.testing.assert_allclose(steady, [125 / 3, 5 / 3])
    if voltage > 1e-8 or current > 1e-9:
        raise ArithmeticError("Check model parameters and integration step")
