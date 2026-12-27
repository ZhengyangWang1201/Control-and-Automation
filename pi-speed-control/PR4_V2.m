% MEO, practical work 4, variant 2. Run from this folder.
clearvars
R=5.163; L=.046; J=.05; c=1.053; K=13.8; T=.01;
a=9.8; b=9.8*.4*.2; P=.5; Ki=2.5;
D=[L*J R*J c^2]; C=[P Ki];
den=conv([T 1 0],D)+[0 0 0 b*K*c*C];
num={a*conv(conv(C,[T 1]),D), a*K*J*conv(C,[1 0]),a*K*c*C,a*b*K*c*C};
h=.0001;t=(0:h:6)';n=numel(t);u=ones(n,3);u(t>=2,2)=-1;
M=zeros(n,3);M(t>=2 & t<4,3)=1;
% States in rows, three independent operating modes in columns.
x=zeros(4,3);Y=zeros(n,4,3);
for j=1:n
    e=a*u(j,:)-b*x(4,:);v=P*e+x(1,:);
    Y(j,:,:)=reshape([v;x(3,:);x(4,:);b*x(4,:)],1,4,3);
    dx=[Ki*e;(K*v-x(2,:))/T;(x(2,:)-R*x(3,:)-c*x(4,:))/L;(c*x(3,:)-M(j,:))/J];
    x=x+h*dx;
end
k=1:20001;ts=t(k);exact=zeros(numel(k),4);
for j=1:4
    [r,p]=residue(num{j},[den 0]);
    exact(:,j)=real(exp(ts*p.')*r);
end
err=max(abs(exact-Y(k,:,1)),[],1);
disp(den);disp(roots(den));disp(err);disp(Y(end,:,1));
assert(all(real(roots(den))<0) && max(err)<.1)
step=array2table([ts exact Y(k,:,1)],'VariableNames',{'t','PI_TF','I_TF','omega_TF','feedback_TF','PI_Euler','I_Euler','omega_Euler','feedback_Euler'});
writetable(step,'step.csv')
modes=array2table([t u(:,2) Y(:,2:3,2) M(:,3) Y(:,2:3,3)],'VariableNames',{'t','U_rev','I_rev','omega_rev','M_load','I_load','omega_load'});
writetable(modes,'modes.csv')
figure('Visible','off','Color','w','Position',[100 100 1100 720]);tiledlayout(2,2)
names={'U_{reg}, V','I, A','\omega, rad/s','U_{fb}, V'};
for j=1:4
 nexttile;plot(ts,exact(:,j),'LineWidth',1.5);hold on;plot(ts(1:200:end),Y(1:200:20001,j,1),'ro');grid on;xlabel('t, s');ylabel(names{j});legend('TF','Euler')
end
exportgraphics(gcf,'step.png','Resolution',160);close(gcf)
