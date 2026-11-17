
%% WER TEST PARAMETERS
% Warwick Eco Racing - Vehicle Model V2
% Default values for validation simulations

%% 01 - Simulation Initial Conditions

sim_init.v0 = 0;                 % Initial velocity [m/s]
sim_init.s0 = 0;                 % Initial distance [m]

%% 02 - Default Longitudinal Test Inputs

test_input.traction_N   = 0;     % Traction force [N]
test_input.braking_N    = 0;     % Braking force [N]
test_input.gradient_rad = 0;     % Road gradient [rad]

%% 03 - Simulation Settings

test_config.longitudinal.stop_time = 30;  % Duration [s]

%% 04 - Default Input Profiles
% Two points provide constant values over the simulation.

profile_time = [0; test_config.longitudinal.stop_time];

traction_profile = timeseries( ...
    [test_input.traction_N; test_input.traction_N], profile_time);

braking_profile = timeseries( ...
    [test_input.braking_N; test_input.braking_N], profile_time);

gradient_profile = timeseries( ...
    [test_input.gradient_rad; test_input.gradient_rad], profile_time);

traction_profile = setinterpmethod(traction_profile, 'zoh');
braking_profile = setinterpmethod(braking_profile, 'zoh');
gradient_profile = setinterpmethod(gradient_profile, 'zoh');


%% LATERAL DYNAMICS - DEFAULT TEST INPUTS

test_config.lateral.stop_time = 30;  % [s]

profile_time_lateral = [0; test_config.lateral.stop_time];

velocity_profile = timeseries( ...
    [0; 0], profile_time_lateral);   % [m/s]

curvature_profile = timeseries( ...
    [0; 0], profile_time_lateral);   % [1/m]

velocity_profile = setinterpmethod(velocity_profile, 'zoh');
curvature_profile = setinterpmethod(curvature_profile, 'zoh');

%% TYRE CONSTRAINTS - DEFAULT TEST INPUTS

test_config.tyre.stop_time = 30;   % [s]

profile_time_tyre = [0; test_config.tyre.stop_time];

% Static axle loads on level ground [N]
front_load_default = vehicle.mass * vehicle.g * ...
    vehicle.lr / vehicle.wheelbase;

rear_load_default = vehicle.mass * vehicle.g * ...
    vehicle.lf / vehicle.wheelbase;

% Default input profiles
front_load_profile = timeseries( ...
    [front_load_default; front_load_default], profile_time_tyre);

rear_load_profile = timeseries( ...
    [rear_load_default; rear_load_default], profile_time_tyre);

lateral_force_profile = timeseries( ...
    [0; 0], profile_time_tyre);

traction_force_profile = timeseries( ...
    [0; 0], profile_time_tyre);

braking_force_profile = timeseries( ...
    [0; 0], profile_time_tyre);

tyre_curvature_profile = timeseries( ...
    [0; 0], profile_time_tyre);

% Zero-order-hold interpolation
front_load_profile = setinterpmethod(front_load_profile, 'zoh');
rear_load_profile = setinterpmethod(rear_load_profile, 'zoh');
lateral_force_profile = setinterpmethod(lateral_force_profile, 'zoh');
traction_force_profile = setinterpmethod(traction_force_profile, 'zoh');
braking_force_profile = setinterpmethod(braking_force_profile, 'zoh');
tyre_curvature_profile = setinterpmethod(tyre_curvature_profile, 'zoh');

%% INTEGRATED VEHICLE DYNAMICS - DEFAULT TEST INPUTS

test_config.integrated.stop_time = 30;  % [s]

profile_time_integrated = ...
    [0; test_config.integrated.stop_time];  % [s]

integrated_traction_profile = timeseries( ...
    [0; 0], profile_time_integrated);  % [N]

integrated_braking_profile = timeseries( ...
    [0; 0], profile_time_integrated);  % [N]

integrated_gradient_profile = timeseries( ...
    [0; 0], profile_time_integrated);  % [rad]

integrated_curvature_profile = timeseries( ...
    [0; 0], profile_time_integrated);  % [1/m]

integrated_traction_profile = setinterpmethod( ...
    integrated_traction_profile, 'zoh');

integrated_braking_profile = setinterpmethod( ...
    integrated_braking_profile, 'zoh');

integrated_gradient_profile = setinterpmethod( ...
    integrated_gradient_profile, 'zoh');

integrated_curvature_profile = setinterpmethod( ...
    integrated_curvature_profile, 'zoh');
%% PT01 - CHAIN DRIVE VALIDATION INPUTS

PT01.motor_torque = 2.0;       % Torque per motor [N*m]
PT01.vehicle_velocity = 5.0;   % Vehicle speed [m/s]


%% PT02 - ELECTRIC MOTOR CANDIDATE DATABASE
% Warwick Eco Racing - Shell Eco-marathon
%
% Manufacturer: Plettenberg
% Motor family: ORBIT SG1
%
% All quantities use SI units unless explicitly stated.
% Values are manufacturer specifications, not experimentally validated.
%
% Motor selection:
%   1 = ORBIT SG1 VAC 6.8
%   2 = ORBIT SG1 VAC 11.8
%
% Additional candidate motors can be appended later.


%% ============================================================
%  PT02 - ELECTRIC MOTOR VERIFICATION PARAMETERS
% =============================================================
%
% Warwick Eco Racing - Shell Eco-marathon BEV
%
% Verification model:
%   Test_PT02_Electric_Motor.slx
%
% Purpose:
%   Verify motor torque limiting, mechanical power,
%   electrical power, efficiency interpolation and
%   operating-limit detection.
%
% IMPORTANT:
%   Motor specifications, motor selection and efficiency
%   lookup tables are defined exclusively in:
%
%   WER_02_Powertrain_Parameters.m
%
%   Do not redefine powertrain.motor or motor_candidates
%   in this test parameter file.
%
% Units:
%   Motor torque demand       [N*m]
%   Motor angular speed       [rad/s]
%   Motor rotational speed    [rpm]
%   Mechanical power          [W]
%   Electrical power          [W]
%   Motor efficiency          [-]
%   Operating-limit flag      [-]

%% PT02 - BASELINE VERIFICATION INPUTS

% Baseline operating point
PT02.motor_torque_demand = 0.5;       % [N*m]
PT02.motor_speed = 4500*2*pi/60;     % [rad/s]

%% PT02 - VERIFICATION TEST CASES
%
% These are reference inputs for the MATLAB test runner.
% Motor selection is controlled separately by the
% physical powertrain parameter file.

% PTM01 - Baseline motor operation
PT02.tests.PTM01.torque = 0.5;       % [N*m]
PT02.tests.PTM01.speed = ...
    4500*2*pi/60;                    % [rad/s]

% PTM02 - Zero torque demand
PT02.tests.PTM02.torque = 0.0;       % [N*m]
PT02.tests.PTM02.speed = ...
    4500*2*pi/60;                    % [rad/s]

% PTM03 - Torque saturation
PT02.tests.PTM03.torque = 10.0;      % [N*m]
PT02.tests.PTM03.speed = ...
    5000*2*pi/60;                    % [rad/s]

% PTM04 - Below published speed range
PT02.tests.PTM04.torque = 0.5;       % [N*m]
PT02.tests.PTM04.speed = ...
    1500*2*pi/60;                    % [rad/s]

% PTM05 - Above published speed range
PT02.tests.PTM05.torque = 0.5;       % [N*m]
PT02.tests.PTM05.speed = ...
    8500*2*pi/60;                    % [rad/s]

% PTM06 - Mechanical/electrical power balance
PT02.tests.PTM06.torque = 0.7;       % [N*m]
PT02.tests.PTM06.speed = ...
    6000*2*pi/60;                    % [rad/s]

%% PT02 - NUMERICAL VERIFICATION TOLERANCES

PT02.tolerance.torque = 1e-5;        % [N*m]
PT02.tolerance.power = 1e-3;         % [W]
PT02.tolerance.efficiency = 1e-5;    % [-]
PT02.tolerance.saturation = 1e-6;    % [N*m]

%% PT02 - TEST CONFIGURATION

PT02.simulation.stop_time = 1.0;     % [s]

% Motor candidates to verify:
% 1 = Plettenberg ORBIT SG1 VAC 6.8
% 2 = Plettenberg ORBIT SG1 VAC 11.8
%
% These IDs are used by the test runner and must not
% overwrite powertrain.motor.selected_id.

PT02.motor_ids = [1 2];             % [-]

%% PT02 - DATA QUALITY INFORMATION

% The motor datasets are preliminary digitised estimates.
% Verification confirms computational consistency, not
% experimental accuracy.
%
% Published full-load curves are generator-derived.
% Motoring torque capability requires confirmation.
%
% Efficiency outside the supported dataset is estimated
% numerically and must be flagged as unsupported.
%
% Inverter and motor-controller losses are excluded.
% Regenerative braking is not included in PT02.
