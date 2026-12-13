
%% ACTUATOR FORCE COMPARISON - RANDOM ROAD

clc;
clear;
close all;

%% Load saved results
load('pid_force_results.mat','pid_force_results');
load('pp_force_results.mat','pp_force_results');
load('lqr_force_results.mat','lqr_force_results');

%% Extract actuator force signals
force_pid = pid_force_results.force_pid;
force_pp = pp_force_results.force_pp;
force_lqr = lqr_force_results.force_lqr;

%% Plot all three controllers
figure;

plot(force_pid.Time,force_pid.Data,'LineWidth',1.5);
hold on;
plot(force_pp.Time,force_pp.Data,'LineWidth',1.5);
plot(force_lqr.Time,force_lqr.Data,'LineWidth',1.5);

grid on;
xlabel('Time (s)');
ylabel('Actuator Force (N)');
title('Random Road - Actuator Force Comparison');
legend('PID','Pole Placement','LQR','Location','best');
xlim([0 5]);
hold off;

%% Calculate numerical results
forces = {force_pid,force_pp,force_lqr};
controllers = {'PID';'Pole Placement';'LQR'};

peak_force = zeros(3,1);
rms_force = zeros(3,1);

for k = 1:3
    t = forces{k}.Time(:);
    u = forces{k}.Data(:);

    peak_force(k) = max(abs(u));
    rms_force(k) = sqrt(trapz(t,u.^2)/(t(end)-t(1)));
end

%% Create comparison table
Force_Results = table(controllers,peak_force,rms_force, ...
    'VariableNames', ...
    {'Controller','Peak_Force_N','RMS_Force_N'});

disp('ACTUATOR FORCE COMPARISON');
disp(Force_Results);

%% Save Excel table
writetable(Force_Results,'Actuator_Force_Comparison.xlsx');

%% Save graph
ax = gca;
ax.Toolbar.Visible = 'off';

exportgraphics(gcf,'Actuator_Force_Comparison.png', ...
    'Resolution',300);

disp('Actuator force comparison saved!');
