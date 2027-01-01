%% WER TEST PARAMETERS
% Warwick Eco Racing - Shell Eco-marathon
% Subsystem verification inputs and numerical tolerances
%
% Read by the verification Live Scripts in 03_Scripts. No Simulink
% block references anything in this file: the model must run without
% test parameters loaded.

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

%% 08 - Powertrain Test Settings
%
% The powertrain is algebraic: no integrators, no states. Every test
% is a single operating point read at the end of a short run, so the
% step size carries no physical meaning here.
%
% Motor specifications, motor selection and the model constants are
% defined exclusively in WER_02_Powertrain_Parameters.m and the motor
% library. Do not redefine powertrain.motor here.

test_config.PT.stop_time = 1;        % [s]
test_config.PT.step_size = 0.1;      % [s]

%% 09 - Transmission Sweeps

% Torque demand swept through zero to exercise the freewheel
test_config.PT.torque = -2:0.25:6;         % [N*m]

% Road speed held constant through the transmission sweep
test_config.PT.sweep_velocity = 30/3.6;    % [m/s]

%% 10 - Motor Comparison Settings
%
% The motor test points are the manufacturer dynamometer data held in
% the motor library, not defined here. Only the comparison window is
% a test choice.
%
% Below 1 N*m the 0.06 N*m discrepancy between the two sheets of the
% supplier report dominates the relative error, and the vehicle never
% operates there under load anyway.

test_config.PT.motor_compare_min_torque = 1.0;   % [N*m]

% Bus voltage held high during the motor comparison so the controller
% never clips. This isolates the motor model from the controller.
test_config.PT.motor_compare_voltage = 60;       % [V]

%% 11 - Inverter Sweeps

% Bus voltage swept below the usable range to exercise the
% minimum-voltage guard
test_config.PT.voltage = 0:2:60;     % [V]

%% 12 - Controller Envelope Sweeps

% Motor speed swept past the no-load point to trace the envelope
test_config.PT.speed = 0:10:500;     % [rad/s]

% A demand far above anything available, so the delivered torque
% traces the envelope itself
test_config.PT.envelope_demand = 20; % [N*m]

%% 13 - Integrated Cruise Condition
%
% The vehicle's own steady-state operating point, used by the energy
% balance and freewheel gate tests.

test_config.PT.cruise_torque = 0.457;     % [N*m]
test_config.PT.cruise_velocity = 30/3.6;  % [m/s]
test_config.PT.bus_voltage = 50.4;        % [V]

%% 14 - Powertrain Numerical Tolerances

test_config.PT.tol.force = 1e-9;       % [N]
test_config.PT.tol.torque = 1e-9;      % [N*m]
test_config.PT.tol.power = 1e-9;       % [W]
test_config.PT.tol.efficiency = 1e-9;  % [-]

%% 15 - Powertrain Measurement Acceptance Thresholds
%
% Agreement with manufacturer dynamometer data is an acceptance
% threshold agreed in advance, not a numerical tolerance. The model is
% compared against measurement, so it cannot be expected to agree to
% machine precision.
%
% Source: Golden Motor GM-BLDC108-1500W-Test-Report.xls, Sheet1.

test_config.PT.accept.current = 2.0;      % [%]
test_config.PT.accept.voltage = 2.0;      % [%]
test_config.PT.accept.efficiency = 3.0;   % [percentage points]
%% ========================================================
%  PASTE INTO WER_Test_Parameters.m, AFTER SECTION 15
%  ========================================================

%% 16 - Battery Test Settings

test_config.BT.stop_time = 100;         % [s] standard run length
test_config.BT.step_size = 0.1;         % [s] solver step
test_config.BT.charge_stop_time = 1;    % [s] charging check

%% 17 - Battery Current Sweeps

test_config.BT.current = 0:2:20;        % [A] discharge sweep
test_config.BT.cruise_current = 5.056;  % [A] steady 30 km/h draw
test_config.BT.charge_current = -50;    % [A] rule check

%% 18 - Battery Range Test

% Chosen so the run ends above the lowest tabulated state of charge.
% Going below it would put the lookup on its clipped end value, which
% is held rather than interpolated and would flatten the voltage plot.
test_config.BT.range_stop_time = 2800;  % [s]

%% 19 - Battery Tolerances

% Coulomb counting, loss and energy are exact to solver precision.
% Voltage is looser because the algebraic-loop Memory block delays
% the bus by one step, so the comparison is made one sample back and
% carries the residual of that alignment.
test_config.BT.tol.SOC = 1e-6;
test_config.BT.tol.voltage = 1e-4;
test_config.BT.tol.power = 1e-6;
test_config.BT.tol.energy = 1e-4;
%% 20 - Extended Powertrain Verification

% Extended motor speed sweep
test_config.PT.speed = 0:10:600;       % [rad/s]

% Test transmission ratios and efficiencies
test_config.PT.ratio_test = [8 11.6 14];    % [-]
test_config.PT.efficiency_test = ...
    [0.85 0.90 0.95];                      % [-]

% Coupling configuration sweep
test_config.PT.coupling_id = 1:4;           % [-]
test_config.PT.coupling_command = [0 1];    % [-]

% Battery discharge power sensitivity
test_config.PT.discharge_power = ...
    [0 100 250 500 1000 2000 4000];         % [W]

% Battery current sensitivity
test_config.PT.discharge_current = ...
    [0 5 10 20 40 60 90];                  % [A]

%% 21 - Regenerative Braking Verification

% Hypothetical test configuration only
test_config.PT.regen_torque = 2;           % [Nm]
test_config.PT.regen_power = 1000;         % [W]
test_config.PT.regen_efficiency = 0.80;    % [-]

test_config.PT.regen_force = 0:50:500;     % [N]

test_config.PT.charge_power = ...
    [0 100 250 500];                       % [W]

test_config.PT.charge_current = 10;        % [A]

test_config.PT.available_grip = 300;      % [N]

%% 22 - BMS Verification Settings

% Test SOC below, within and above operating boundaries
test_config.BT.SOC_test = [ ...
    battery.bms.min_SOC-0.01, ...
    battery.bms.min_SOC, ...
    (battery.bms.min_SOC+battery.bms.max_SOC)/2, ...
    battery.bms.max_SOC, ...
    battery.bms.max_SOC+0.01];

% Hypothetical charge acceptance for verification
test_config.BT.BMS_charge_current = 10;    % [A]

% Battery operating current sweep
test_config.BT.BMS_current = ...
    [-20 -10 -1 0 10 45 90 110];           % [A]

%% 23 - Extended Verification Tolerances

test_config.PT.tol.loss = 1e-6;            % [W]
test_config.PT.tol.current = 1e-6;         % [A]

test_config.BT.tol.current = 1e-6;         % [A]
test_config.BT.tol.BMS_power = 1e-5;       % [W]