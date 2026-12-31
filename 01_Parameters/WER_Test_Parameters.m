%% WER TEST PARAMETERS
% Warwick Eco Racing - Shell Eco-marathon
% Subsystem verification inputs and numerical tolerances

%% 01 - Initial Conditions

sim_init.v0 = 0;             % Initial velocity [m/s]
sim_init.s0 = 0;             % Initial distance [m]

%% 02 - Vehicle Dynamics Test Settings

test_config.VD.stop_time = 30;       % [s]
test_config.VD.step_size = 0.01;     % [s]

%% 03 - Longitudinal Dynamics Sweeps

% Applied traction force
test_config.VD.traction = 0:50:250;  % [N]

% Initial velocity for coast-down
test_config.VD.coast_speed = [10 20 30 40]/3.6; % [m/s]

% Applied braking force
test_config.VD.braking = 0:100:500;  % [N]
test_config.VD.brake_speed = 30/3.6; % [m/s]

% Road gradient
test_config.VD.gradient = atan((-10:2:10)/100); % [rad]
test_config.VD.gradient_traction = 250;        % [N]

%% 04 - Lateral Dynamics Sweeps

test_config.VD.corner_speed = [10 20 30 40]/3.6; % [m/s]

test_config.VD.radius = [4 6 10 15 19.618 25 50 100]; % [m]

test_config.VD.curvature = ...
    [-0.25:0.01:0.25]; % [1/m]

%% 05 - Tyre Constraints Sweeps

test_config.VD.grip_traction = 0:50:1200; % [N]

test_config.VD.grip_speed = 30/3.6;      % [m/s]

test_config.VD.grip_curvature = ...
    [0 0.05 0.10 0.15 0.20];            % [1/m]

%% 06 - Integrated Driving Manoeuvre

% Columns:
% Time [s], Traction [N], Braking [N],
% Gradient [rad], Curvature [1/m]

test_config.VD.manoeuvre = [
     0   150    0   0   0;
    10     0    0   0   0.05;
    15     0  250   0   0;
    25     0    0   0   0;
    30     0    0   0   0
];

%% 07 - Numerical Verification Tolerances

test_config.VD.tol.force = 1e-2;         % [N]
test_config.VD.tol.acceleration = 1e-5;  % [m/s^2]
test_config.VD.tol.velocity = 0.05;      % [m/s]
test_config.VD.tol.distance = 0.05;      % [m]
test_config.VD.tol.angle = 1e-6;         % [rad]
test_config.VD.tol.yaw_rate = 1e-5;      % [rad/s]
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
