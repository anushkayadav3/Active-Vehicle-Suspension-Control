
%% FINAL COMPARISON - ACTIVE VEHICLE SUSPENSION
clc;
clear;
close all;

%% STEP 1: Load saved results

load('passive_results.mat','passive_results');
load('pid_results.mat','pid_results');
load('pp_results.mat','pp_results');
load('lqr_results.mat','lqr_results');

disp('All four simulation results loaded!');

%% STEP 2: Extract the three output signals

% Passive
acc_p = passive_results.acc_passive;
susp_p = passive_results.susp_passive;
tire_p = passive_results.tire_passive;

% PID
acc_pid = pid_results.acc_pid;
susp_pid = pid_results.susp_pid;
tire_pid = pid_results.tire_pid;

% Pole Placement
acc_pp = pp_results.acc_pp;
susp_pp = pp_results.susp_pp;
tire_pp = pp_results.tire_pp;

% LQR
acc_lqr = lqr_results.acc_lqr;
susp_lqr = lqr_results.susp_lqr;
tire_lqr = lqr_results.tire_lqr;

%% STEP 3: Body acceleration comparison

figure('Name','Body Acceleration Comparison');

plot(acc_p.Time, acc_p.Data,'LineWidth',1.5);
hold on;
plot(acc_pid.Time,acc_pid.Data,'LineWidth',1.5);
plot(acc_pp.Time,acc_pp.Data,'LineWidth',1.5);
plot(acc_lqr.Time,acc_lqr.Data,'LineWidth',1.5);

grid on;
xlabel('Time (s)');
ylabel('Body Acceleration (m/s^2)');
title('Body Acceleration Comparison');
legend('Passive','PID','Pole Placement','LQR');
xlim([0 5]);

%% STEP 4: Suspension deflection comparison

figure('Name','Suspension Deflection Comparison');

plot(susp_p.Time,susp_p.Data,'LineWidth',1.5);
hold on;
plot(susp_pid.Time,susp_pid.Data,'LineWidth',1.5);
plot(susp_pp.Time,susp_pp.Data,'LineWidth',1.5);
plot(susp_lqr.Time,susp_lqr.Data,'LineWidth',1.5);

grid on;
xlabel('Time (s)');
ylabel('Suspension Deflection (m)');
title('Suspension Deflection Comparison');
legend('Passive','PID','Pole Placement','LQR');
xlim([0 5]);

%% STEP 5: Tire deflection comparison

figure('Name','Tire Deflection Comparison');

plot(tire_p.Time,tire_p.Data,'LineWidth',1.5);
hold on;
plot(tire_pid.Time,tire_pid.Data,'LineWidth',1.5);
plot(tire_pp.Time,tire_pp.Data,'LineWidth',1.5);
plot(tire_lqr.Time,tire_lqr.Data,'LineWidth',1.5);

grid on;
xlabel('Time (s)');
ylabel('Tire Deflection (m)');
title('Tire Deflection Comparison');
legend('Passive','PID','Pole Placement','LQR');
xlim([0 5]);

%% STEP 6: Numerical performance measurements

controllers = {'Passive';'PID';'Pole Placement';'LQR'};

acc = {acc_p,acc_pid,acc_pp,acc_lqr};
susp = {susp_p,susp_pid,susp_pp,susp_lqr};
tire = {tire_p,tire_pid,tire_pp,tire_lqr};

peak_acc = zeros(4,1);
rms_acc = zeros(4,1);
peak_susp = zeros(4,1);
peak_tire = zeros(4,1);
recovery_time = NaN(4,1);

% The road bump ends at 1.2 seconds.
bump_end = 1.2;

for k = 1:4

    % Peak absolute values
    peak_acc(k) = max(abs(acc{k}.Data(:)));
    peak_susp(k) = max(abs(susp{k}.Data(:)));
    peak_tire(k) = max(abs(tire{k}.Data(:)));

    % Time-weighted RMS body acceleration
    t = acc{k}.Time(:);
    a = acc{k}.Data(:);

    rms_acc(k) = sqrt(trapz(t,a.^2)/(t(end)-t(1)));

    % Recovery time: after bump ends, all three outputs
    % must remain within 2% of their own peak magnitudes.

    signals = {acc{k},susp{k},tire{k}};
    last_violation = bump_end;

    for j = 1:3
        tj = signals{j}.Time(:);
        yj = signals{j}.Data(:);

        tolerance = 0.02*max(abs(yj));

        idx = find(tj >= bump_end & ...
                   abs(yj) > tolerance,1,'last');

        if ~isempty(idx)
            last_violation = max(last_violation,tj(idx));
        end
    end

    if last_violation < t(end)
        recovery_time(k) = last_violation-bump_end;
    end
end

%% STEP 7: Create comparison table

Results = table(controllers,peak_acc,rms_acc, ...
    peak_susp,peak_tire,recovery_time, ...
    'VariableNames', ...
    {'Controller','Peak_Acceleration_mps2', ...
     'RMS_Acceleration_mps2', ...
     'Peak_Suspension_Deflection_m', ...
     'Peak_Tire_Deflection_m', ...
     'Recovery_Time_s'});

disp(' ');
disp('FINAL CONTROLLER COMPARISON');
disp(Results);

%% STEP 8: Save comparison to Excel

writetable(Results,'Final_Comparison_Table.xlsx');

disp('Comparison table saved to Excel!');

%% STEP 9: Save the three graphs

figs = findall(groot,'Type','figure');

for k = 1:numel(figs)
    exportgraphics(figs(k), ...
        sprintf('Comparison_Graph_%d.png',k), ...
        'Resolution',300);
end

disp('All comparison graphs saved!');
