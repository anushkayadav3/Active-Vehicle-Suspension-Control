
%% RANDOM ROAD PROFILE
clc;
close all;

% Time settings
Ts = 0.01;
t = (0:Ts:5)';

% Generate repeatable random road irregularities
rng(10);

% Random road heights
raw_road = 0.01 * randn(size(t));

% Smooth the road to avoid unrealistic sharp jumps
road_height = movmean(raw_road, 15);

% Road remains flat before 1 second
road_height(t < 1) = 0;

% Create signal for Simulink
road_random = timeseries(road_height, t);

% Display road profile
figure;
plot(t, road_height, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Road Height (m)');
title('Random Road Profile');
