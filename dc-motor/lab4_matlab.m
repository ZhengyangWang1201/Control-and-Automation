function values = lab4_matlab(p, caseID, t, backEmf)
% Columns are current, speed, angle, electromagnetic torque, and supply voltage.
arguments
    p struct
    caseID (1,1) double {mustBeMember(caseID,[1 2 3])}
    t (:,1) double
    backEmf (1,1) double = p.Ke
end
loadTorque = p.Mc*(caseID >= 2);
options = odeset('RelTol', 2e-9, 'AbsTol', [1e-10 1e-7 1e-7 1e-8 1e-8]);
[~, states] = ode15s(@rates, t, zeros(5,1), options);
voltage = p.OpenVoltage*ones(size(t));
if caseID == 3
    [voltage,~,~] = regulator(states(:,2),states(:,4),states(:,5));
end
values = [states(:,1:3), p.Km*states(:,1), voltage];

    function dx = rates(~,x)
        [v, dz, df] = deal(p.OpenVoltage,0,0);
        if caseID == 3
            [v,dz,df] = regulator(x(2),x(4),x(5));
        end
        dx = [(v-p.R*x(1)-backEmf*x(2))/p.L;
              (p.Km*x(1)-loadTorque)/p.J;
               x(2); dz; df];
    end

    function [v,dz,df] = regulator(speed,z,filter)
        e = p.Reference-speed;
        df = p.N*(e-filter);
        raw = p.Bias + p.P*e + p.I*z + p.D*df;
        v = min(p.MaxVoltage,max(p.MinVoltage,raw));
        dz = e;
        dz((raw > p.MaxVoltage & e > 0) | (raw < p.MinVoltage & e < 0)) = 0;
    end
end
