%% WARWICK ECO RACING - TEST PARAMETERS
% Version 1.0
% Load after WER_Parameters.m using initialise_parameters("test").
% These are provisional test inputs, NOT approved physical specifications.

%% Initial conditions
vehicle.v0 = 5;                          % [m/s] Initial vehicle speed
vehicle.s0 = 0;                          % [m] Initial distance
battery.initial.SOC = NaN;               % [-] Must be set to a finite value before SOC-dependent simulation

%% Simulation settings
sim_params.stop_time = 100;              % [s] Test duration

%% Powertrain subsystem test conditions
powertrain.test.battery_voltage = 48;    % [V] Independent test supply
powertrain.test.motor_speed = 100;       % [rad/s] Test shaft speed
powertrain.test.motor_torque_request = 1;% [Nm] Requested motor torque
powertrain.test.braking_force_request = 100; % [N] Requested braking force
powertrain.test.max_regen_force = 60;    % [N] Test regeneration force ceiling

%% Motor efficiency test operating point
% Keep legacy field names for current Simulink compatibility.
powertrain.motor.efficiency_percent = 90; % [%] Illustrative test efficiency
powertrain.motor.efficiency_speed = 200;  % [rad/s] Test shaft speed
powertrain.motor.efficiency_torque = 5;   % [Nm] Test torque
