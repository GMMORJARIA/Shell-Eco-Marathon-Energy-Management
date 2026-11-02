
%% =========================================================
% WARWICK ECO RACING - POWERTRAIN PARAMETERS
% FILE: powertrain_parameters.m
%
% PURPOSE:
% Define preliminary motor, inverter and transmission
% parameters for the vehicle-level powertrain model.
%
% STATUS:
% V1 - Provisional parameters.
% Replace with manufacturer specifications when available.
% ==========================================================

%% 1. MOTOR CONFIGURATION

% Illustrative motor limits - NOT confirmed specifications
powertrain.motor.base_speed_rpm = 2000;  % [rpm]
powertrain.motor.max_speed_rpm = 5000;   % [rpm]

powertrain.motor.max_speed_rad = ...
    powertrain.motor.max_speed_rpm * 2*pi/60;

%% Motor operating limits
powertrain.motor.max_torque = 10;   % Nm - provisional
powertrain.motor.max_power  = 2000; % W  - provisional

%% Motor response
powertrain.motor.torque_time_constant = 0.02; % s - provisional
%% Initial electrical supply
powertrain.test.battery_voltage = 48; % V

%% 2. TRANSMISSION

% Provisional fixed reduction ratio
powertrain.transmission.ratio = 8.0 ;

% Temporary constant mechanical efficiency
% To be replaced by a loss-dependent model
powertrain.transmission.efficiency = 0.95;

%% 3. CONTROLLER

% Provisional limits; replace with verified motor/controller data.
powertrain.controller.max_drive_torque = 10; % [Nm]
powertrain.controller.max_regen_torque = 5;  % [Nm]

%% 4. REGENERATIVE BRAKING

powertrain.regen.enabled = true;

% Illustrative maximum regenerative torque
powertrain.regen.max_torque = 5;          % [Nm]

%% 5. MODEL CONFIGURATION

powertrain.configuration = struct();

powertrain.configuration.motor_count = 1;       % [-]
powertrain.configuration.dual_motor_split = 0.5; % [-]

%% POWERTRAIN ELECTRICAL SUPPLY
% Nominal battery voltage used during powertrain integration
% This will later be replaced by the battery model output.

powertrain.battery.nominal_voltage = 48;  % [V]
%% POWERTRAIN INTEGRATION TEST CONDITIONS
% Temporary motor shaft speed for subsystem integration
% Replaced by vehicle speed feedback during full integration

powertrain.test.motor_speed = 100;  % [rad/s]
powertrain.test.motor_torque_request = 1; %[Nm]

%% REGENERATIVE BRAKING INTEGRATION TEST

% Temporary driver braking-force demand [N]
powertrain.test.braking_force_request = 100;

% Temporary maximum available regenerative force [N]
powertrain.test.max_regen_force = 60;
disp('Powertrain parameters loaded successfully.');
%% Motor Electrical Loss Parameters
% Provisional values for verification

powertrain.motor.efficiency_percent = 90;  % [%]
powertrain.motor.efficiency_speed = 200;   % [rad/s]
powertrain.motor.efficiency_torque = 5;    % [Nm]

powertrain.motor.iron_losses = 0;          % [W]
powertrain.motor.fixed_losses = 0;         % [W]