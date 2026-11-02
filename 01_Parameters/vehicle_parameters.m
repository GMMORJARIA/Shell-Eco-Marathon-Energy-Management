
%% =========================================================
% WARWICK ECO RACING
% Vehicle Parameters - Version 1.0
%
% All values are provisional until confirmed.
% Units: SI unless otherwise stated.
%% =========================================================

%% 1. Vehicle Properties

vehicle.mass = 170;         % Total mass incl. driver [kg]
vehicle.g = 9.81;           % Gravity [m/s^2]

% Effective mass factor (rotational inertia)
vehicle.mass_factor = 1.0;
vehicle.mass_eff = vehicle.mass * vehicle.mass_factor;

%% 2. Vehicle Geometry

vehicle.wheelbase = 1.8;    % Wheelbase [m]
vehicle.cg_height = 0.35;   % CG height [m]

% Distance of CG from front axle
vehicle.lf = 0.9;           % [m]

% Distance of CG from rear axle
vehicle.lr = vehicle.wheelbase - vehicle.lf;

%% 3. Aerodynamics

vehicle.rho = 1.225;        % Air density [kg/m^3]
vehicle.Cd = 0.136;         % Drag coefficient [-]
vehicle.A = 0.795;          % Frontal area [m^2]

vehicle.CdA = vehicle.Cd * vehicle.A;

%% 4. Rolling Resistance

vehicle.Crr = 0.004;        % Rolling resistance coefficient [-]

%% 5. Tyre and Wheel Properties

vehicle.wheel_radius = 0.25; % Effective radius [m]
vehicle.mu = 0.8;           % Tyre-road friction coefficient [-]

%% 6. Road Conditions

vehicle.gradient = 0;      % Road slope angle [rad]

%% 7. Braking

brakes.front_bias = 0.60;  % Front brake force fraction [-]

%% 8. Powertrain Configuration

powertrain.driven_axle = 'rear';

%% 9. Initial Conditions

vehicle.v0 = 5;            % Initial speed [m/s]
vehicle.s0 = 0;            % Initial distance [m]

%% 10. Simulation

sim_params.stop_time = 100; % Duration [s]

disp('WER vehicle parameters loaded.')
