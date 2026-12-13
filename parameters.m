%% Active Vehicle Suspension Project
% Quarter-car model parameters

clear;
clc;
close all;

% Masses
Ms = 250;       % Sprung mass / car body mass (kg)
Mu = 40;        % Unsprung mass / wheel mass (kg)

% Suspension
Ks = 16000;     % Suspension spring stiffness (N/m)
Cs = 1000;      % Suspension damping coefficient (N*s/m)

% Tyre
Kt = 190000;    % Tyre stiffness (N/m)
%% State-space model

A = [0              1              0                   0;
    -Ks/Ms         -Cs/Ms          Ks/Ms              Cs/Ms;
     0              0              0                   1;
     Ks/Mu          Cs/Mu         -(Ks+Kt)/Mu         -Cs/Mu];

Bu = [0;
      1/Ms;
      0;
     -1/Mu];

Br = [0;
      0;
      0;
      Kt/Mu];
B = [Bu Br];
C = eye(4);

D = zeros(4,2);
sys = ss(A,B,C,D);
Co = ctrb(A,Bu);

rank_Co = rank(Co)
C = [eye(4);
    -Ks/Ms  -Cs/Ms  Ks/Ms  Cs/Ms];

D = [zeros(4,2);
     1/Ms  0];

%% PID Controller Design

% Output we want PID to control: body displacement zs
C_pid = [1 0 0 0];

% Direct feedthrough from actuator force u to zs
D_pid = 0;

% Plant from actuator force u to body displacement zs
plant_pid = ss(A, Bu, C_pid, D_pid);

% Automatically obtain PID gains
Cpid = pidtune(plant_pid,'PID');

% Display controller
Cpid

% Extract individual gains
Kp = Cpid.Kp;
Ki = Cpid.Ki;
Kd = Cpid.Kd;

Kp
Ki
Kd
%% POLE PLACEMENT CONTROLLER

% Check open-loop poles
open_loop_poles = eig(A)

% Choose desired closed-loop poles
desired_poles = [-4+8i -4-8i -15+70i -15-70i];

% Calculate pole-placement feedback gain
Kpp = place(A,Bu,desired_poles);

% Display gain
Kpp

% Verify closed-loop poles
closed_loop_poles_pp = eig(A-Bu*Kpp)
%% LQR CONTROLLER

Q = diag([1000 100 100 10]);

R = 0.01;

Klqr = lqr(A,Bu,Q,R);

% Display LQR gain
Klqr

% Check closed-loop poles
closed_loop_poles_lqr = eig(A-Bu*Klqr)
