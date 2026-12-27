function verify_lab2
root=fileparts(mfilename('fullpath'));out=fullfile(root,'output');
m='Lab2_V3_Physical_Pendulum';load_system(fullfile(out,[m '.slx']));mw=get_param(m,'ModelWorkspace');
L=mw.evalin('L');mb=mw.evalin('mBob');rr=mw.evalin('rRod');
rho=mw.evalin('rhoRod');rb=mw.evalin('rBob');b=mw.evalin('b');g=mw.evalin('g');
theta0=deg2rad(mw.evalin('theta0'));
mr=rho*pi*rr^2*L;
I=mb*(L^2+2*rb^2/5)+mr*(L^2/3+rr^2/4);
C=g*(mb*L+mr*L/2);
simout=sim(m);
q=simout.get('theta1'); t=q.Time; q=q.Data(:);
f=@(~,x)[x(2);(-C*sin(x(1))-b*x(2))/I];
[~,state]=ode45(f,t,[theta0;0],odeset('RelTol',1e-10,'AbsTol',1e-12));
err=max(abs(q-state(:,1)));
assert(abs(q(1)-theta0)<1e-7,'Initial angle is inconsistent.');
assert(err<1e-4,'Multibody result differs from the physical equation.');
assert(all(isfinite(q)),'Simulation contains nonfinite angles.');
tol=.02*theta0; idx=find(abs(q)>tol,1,'last');
if isempty(idx),ts=0;elseif idx==numel(q),ts=NaN;
else
    u=abs(q(idx));v=abs(q(idx+1));
    ts=t(idx)+(t(idx+1)-t(idx))*(u-tol)/(u-v);
end
assert(t(end)>=9.999 && isfinite(ts),'Incomplete run or no settling');
writetable(table(t,q,state(:,1),VariableNames={'time_s','theta_simscape_rad','theta_equation_rad'}), ...
    fullfile(out,'simulation_check.csv'));
save(fullfile(out,'simulation_results.mat'),'simout','I','C','mr','err','ts');
fid=fopen(fullfile(out,'validation.txt'),'w','n','UTF-8');
fprintf(fid,'MATLAB %s\nModel: %s\nSimulated duration: %.3f s\nInitial angle: %.9f deg\nRod mass: %.9f kg\nTotal inertia: %.9f kg*m^2\nDamping: %.6f N*m*s/rad\nMax angle error versus nonlinear physical equation: %.9g rad\n2%% settling time (interpolated): %.6f s\nSimulation status: PASSED\n', ...
    version,m,t(end),rad2deg(q(1)),mr,I,b,err,ts);
fclose(fid);

set_param(m,'SimulationCommand','update');

fprintf('VERIFIED: max error %.9g rad, settling time %.6f s\n',err,ts);
end
