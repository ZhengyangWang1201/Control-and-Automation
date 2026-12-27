function summary = run_lab4(mode)
% RUN_LAB4 runs all three test cases in MATLAB, Simulink, and Simscape.
% RUN_LAB4('matlab') runs just the independent differential-equation model.
arguments
    mode (1,1) string {mustBeMember(mode,["all","matlab"])} = "all"
end
p = lab4_parameters();
base = fileparts(mfilename('fullpath'));
folder = fullfile(base,'results');
if mode == "matlab", folder = fullfile(base,'results_matlab'); end
if ~isfolder(folder), mkdir(folder); end
t = unique([0; logspace(-8,-3,160)'; (0.001:0.001:p.StopTime)']);
caseNames = ["5 V - no load","5 V - constant load","PID - constant load"];
modelNames = ["MATLAB", "Simulink", "Simscape (table Ke)", "Simscape (native Ke = Km)"];
targets = [p.OpenVoltage/p.Ke, (p.OpenVoltage-p.R*p.Mc/p.Km)/p.Ke, p.Reference];
if mode == "matlab", modelNames=modelNames(1); end
results = cell(numel(caseNames),numel(modelNames));
rows = cell(numel(results),11);
row = 0;
for k = 1:numel(caseNames)
    results{k,1} = lab4_matlab(p,k,t);
    if mode == "all"
        results{k,2} = runModel('Lab4_V3_Simulink',k,[]);
        results{k,3} = runModel('Lab4_V3_SimscapeElectrical',k,1);
        results{k,4} = runModel('Lab4_V3_SimscapeElectrical',k,0);
    end
    for j = 1:numel(modelNames)
        y = results{k,j};
        ref = results{k,1}(:,2);
        absError = abs(y(:,2)-ref);
        [maxError,idx] = max(absError);
        defined = abs(ref) >= 0.01*abs(targets(k));
        relError = max(100*absError(defined)./abs(ref(defined)));
        target = targets(k);
        if j==4 && k<3, target=target*p.Ke/p.Km; end
        [ts,overshoot] = transientMetrics(t,y(:,2),target);
        row = row+1;
        rows(row,:) = {caseNames(k),modelNames(j),y(end,2),y(end,1),y(end,4), ...
            ts,overshoot,maxError,t(idx),relError,max(y(:,1))};
        assert(abs(y(end,2)-target) < 0.003*target, 'Incorrect steady-state speed');
        if k>=2, assert(abs(y(end,4)-p.Mc) < 7e-7, 'Load torque not balanced'); end
        if k==3
            assert(all(y(:,5)>=p.MinVoltage-1e-8 & y(:,5)<=p.MaxVoltage+1e-8), 'Voltage exceeded limits');
        end
        if j==2 || j==3
            assert(maxError < 0.15, '%s velocity does not agree with MATLAB, max error %.5g',modelNames(j),maxError);
            assert(max(abs(y(:,1)-results{k,1}(:,1))) < 0.002, 'Armature current does not agree with MATLAB');
        end
        fprintf('%s / %s: speed %.6f rad/s, settle %.3f s, max error %.6g rad/s\n', ...
            caseNames(k),modelNames(j),y(end,2),ts,maxError);
    end
    plotCase(k,results(k,:),mode);
end
summary = cell2table(rows,'VariableNames',{'Case','Model','FinalSpeed_rad_s','FinalCurrent_A', ...
    'FinalTorque_Nm','Settling2pct_s','Overshoot_pct','MaxAbsSpeedError_rad_s', ...
    'TimeOfMaxError_s','MaxRelSpeedError_pct','PeakCurrent_A'});
writetable(summary,fullfile(folder,'summary.csv'));
save(fullfile(folder,'signals.mat'),'results','t','p','caseNames','modelNames','summary');
disp(summary);
fprintf('LAB4_ALL_REQUESTED_CASES_PASSED\n');

    function y = runModel(model,caseID,matchKe)
        load_system(fullfile(base,[model '.slx']));
        input = Simulink.SimulationInput(model);
        input = input.setBlockParameter([model '/Case'],'Value',num2str(caseID));
        if ~isempty(matchKe)
            input = input.setVariable('match_table_Ke',matchKe,'Workspace',model);
        end
        out = sim(input);
        series = out.get('motor_data');
        [time,index] = unique(series.Time,'last');
        data = squeeze(series.Data);
        assert(size(data,2)==5 && time(1)==0 && time(end)==p.StopTime, 'Incomplete simulation data');
        y = interp1(time,data(index,:),t,'pchip');
        assert(all(isfinite(y(:))), 'Nonfinite simulation output');
    end

    function plotCase(k,data,runMode)
        visible = 'off';
        if usejava('desktop'), visible = 'on'; end
        f = figure('Name',caseNames(k),'Visible',visible,'Color','white','Position',[60 60 1280 760]);
        tiles = tiledlayout(f,2,3,'TileSpacing','compact','Padding','compact');
        title(tiles,"Lab 4 | Variant 3 | " + caseNames(k),'FontWeight','bold');
        yLabels = ["Current (A)","Speed (rad/s)","Angle (rad)","Torque (N m)","Supply (V)"];
        palette = [0.09 0.20 0.28; 0.05 0.50 0.67; 0.68 0.27 0.10; 0.52 0.32 0.63];
        styles = {'-','--',':','-.'};
        for n=1:5
            ax = nexttile(tiles);
            hold(ax,'on'); grid(ax,'on');
            for j=1:numel(data)
                plot(ax,t,data{j}(:,n),styles{j},'Color',palette(j,:),'LineWidth',1.45);
            end
            xlabel(ax,'Time (s)'); ylabel(ax,yLabels(n));
            if n==2 && k==3, yline(ax,p.Reference,'k:','Target'); end
            if n==2, legend(ax,modelNames,'Location','southeast','FontSize',7); end
        end
        ax = nexttile(tiles);
        hold(ax,'on'); grid(ax,'on'); xlabel(ax,'Time (s)');
        if runMode == "all"
            for j=2:numel(data)
                plot(ax,t,abs(data{j}(:,2)-data{1}(:,2)),styles{j},'Color',palette(j,:),'LineWidth',1.45);
            end
            ylabel(ax,'Speed error vs MATLAB (rad/s)');
        else
            plot(ax,t,abs(data{1}(:,2)-targets(k)),'Color',palette(1,:),'LineWidth',1.45);
            ylabel(ax,'Speed deviation from target (rad/s)');
        end
        exportgraphics(f,fullfile(folder,sprintf('case_%d.png',k)),'Resolution',150);
        if strcmp(visible,'off'), close(f); end
    end
end

function [ts,over] = transientMetrics(t,speed,target)
% Entry into the 2% band with no subsequent exit within the test horizon.
last = find(abs(speed-target)>0.02*abs(target),1,'last');
if isempty(last)
    ts = t(1);
elseif last==numel(t)
    ts = NaN;
else
    ts = t(last+1);
end
over = 100*max(0,max(speed)-target)/abs(target);
end
