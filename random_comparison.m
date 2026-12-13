
%% RANDOM ROAD - FINAL CONTROLLER COMPARISON

clc;
clear;
close all;

%% 1. Load the four saved simulation results

load('passive_random_results.mat','passive_random_results');
load('pid_random_results.mat','pid_random_results');
load('pp_random_results.mat','pp_random_results');
load('lqr_random_results.mat','lqr_random_results');

disp('All four random-road results loaded!');

%% 2. Extract the saved signals

acc = {
    passive_random_results.acc_passive
    pid_random_results.acc_pid
    pp_random_results.acc_pp
    lqr_random_results.acc_lqr
};

susp = {
    passive_random_results.susp_passive
    pid_random_results.susp_pid
    pp_random_results.susp_pp
    lqr_random_results.susp_lqr
};

tire = {
    passive_random_results.tire_passive
    pid_random_results.tire_pid
    pp_random_results.tire_pp
    lqr_random_results.tire_lqr
};

controllers = {'Passive';'PID';'Pole Placement';'LQR'};

%% 3. Body acceleration comparison

figure('Name','Random Road - Body Acceleration');

hold on;
for k = 1:4
    plot(acc{k}.Time, acc{k}.Data, 'LineWidth',1.3);
end
hold off;

grid on;
xlabel('Time (s)');
ylabel('Body Acceleration (m/s^2)');
title('Random Road - Body Acceleration Comparison');
legend(controllers,'Location','best');
xlim([0 5]);

exportgraphics(gcf,'Random_Body_Acceleration.png', ...
    'Resolution',300);

%% 4. Suspension deflection comparison

figure('Name','Random Road - Suspension Deflection');

hold on;
for k = 1:4
    plot(susp{k}.Time, susp{k}.Data, 'LineWidth',1.3);
end
hold off;

grid on;
xlabel('Time (s)');
ylabel('Suspension Deflection (m)');
title('Random Road - Suspension Deflection Comparison');
legend(controllers,'Location','best');
xlim([0 5]);

exportgraphics(gcf,'Random_Suspension_Deflection.png', ...
    'Resolution',300);

%% 5. Tire deflection comparison

figure('Name','Random Road - Tire Deflection');

hold on;
for k = 1:4
    plot(tire{k}.Time, tire{k}.Data, 'LineWidth',1.3);
end
hold off;

grid on;
xlabel('Time (s)');
ylabel('Tire Deflection (m)');
title('Random Road - Tire Deflection Comparison');
legend(controllers,'Location','best');
xlim([0 5]);

exportgraphics(gcf,'Random_Tire_Deflection.png', ...
    'Resolution',300);

%% 6. Calculate numerical performance

peak_acc = zeros(4,1);
rms_acc = zeros(4,1);
peak_susp = zeros(4,1);
rms_susp = zeros(4,1);
peak_tire = zeros(4,1);
rms_tire = zeros(4,1);

for k = 1:4

    a = acc{k}.Data(:);
    ta = acc{k}.Time(:);

    s = susp{k}.Data(:);
    ts = susp{k}.Time(:);

    d = tire{k}.Data(:);
    td = tire{k}.Time(:);

    % Peak absolute values
    peak_acc(k) = max(abs(a));
    peak_susp(k) = max(abs(s));
    peak_tire(k) = max(abs(d));

    % Time-weighted RMS over the full simulation
    rms_acc(k) = sqrt(trapz(ta,a.^2)/(ta(end)-ta(1)));
    rms_susp(k) = sqrt(trapz(ts,s.^2)/(ts(end)-ts(1)));
    rms_tire(k) = sqrt(trapz(td,d.^2)/(td(end)-td(1)));

end

%% 7. Create the final results table

Results_Random = table(controllers, ...
    peak_acc,rms_acc, ...
    peak_susp,rms_susp, ...
    peak_tire,rms_tire, ...
    'VariableNames', ...
    {'Controller', ...
     'Peak_Acceleration_mps2', ...
     'RMS_Acceleration_mps2', ...
     'Peak_Suspension_m', ...
     'RMS_Suspension_m', ...
     'Peak_Tire_m', ...
     'RMS_Tire_m'});

disp(' ');
disp('RANDOM ROAD CONTROLLER COMPARISON');
disp(Results_Random);

%% 8. Save the comparison table

writetable(Results_Random, ...
    'Random_Road_Comparison.xlsx');

disp('Random-road comparison table saved!');
disp('All three comparison graphs saved!');
ax = gca;
ax.Toolbar.Visible = 'off';