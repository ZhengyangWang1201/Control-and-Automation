% Run all three models from one command. Parameters are stored in the models.
lab3Folder = fileparts(mfilename('fullpath'));
lab3Models = {'lab3_fill_verified','lab3_stop_verified','lab3_pid_verified'};
lab3Runs = struct;
figure('Name','Tank volume control','Color','white');
lab3Layout = tiledlayout(3,1);
lab3Targets = [60 50 60];
lab3Titles = {'Filling','Volume cutoff','Closed loop'};
for lab3Index = 1:numel(lab3Models)
    lab3Name = lab3Models{lab3Index};
    load_system(fullfile(lab3Folder,[lab3Name '.slx']));
    lab3Runs.(lab3Name) = sim(lab3Name);
    lab3Trace = lab3Runs.(lab3Name).Vtank;
    fprintf('%s: t = %.4f s, V = %.4f m^3\n',lab3Name,lab3Trace.Time(end),lab3Trace.Data(end));
    assert(all(isfinite(lab3Trace.Data(:))) && abs(lab3Trace.Data(end)-lab3Targets(lab3Index))<0.05);
    expectedTime=[30 24.914691315 75];
    assert(abs(lab3Trace.Time(end)-expectedTime(lab3Index))<0.01);
    lab3Axes = nexttile(lab3Layout);
    plot(lab3Axes,lab3Trace.Time,lab3Trace.Data,'LineWidth',1.5);
    yline(lab3Axes,lab3Targets(lab3Index),'--');
    grid(lab3Axes,'on');
    ylabel(lab3Axes,'Volume (m^3)');
    title(lab3Axes,lab3Titles{lab3Index});
end
xlabel(lab3Axes,'Time (s)');

exportgraphics(gcf,fullfile(lab3Folder,'volumes.png'),'Resolution',150);
