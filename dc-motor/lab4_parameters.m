function p = lab4_parameters()
% Laboratory 4, variant 3. SI units throughout.
p.R = 3.8;
p.L = 32e-6;
p.J = 3.8e-7;
p.Km = 8.1e-4;
p.Ke = 7.9e-4;
p.Mc = 5.3e-4;
p.Reference = 22000;
p.OpenVoltage = 5;
p.MinVoltage = 2;
p.MaxVoltage = 40;
p.StopTime = 20;
p.P = 0.032;
p.I = 0.0005;
p.D = 1e-6;
p.N = 40;
p.Bias = p.Ke*p.Reference + p.R*p.Mc/p.Km;
end
