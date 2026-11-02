
function result = run_motor_case(torque_request, motor_speed, ...
                                 battery_voltage, efficiency_percent, ...
                                 stop_time, calibrate_at_test_point)

% =========================================================
% WER - Mapped Motor Test Runner
%
% Runs Test_Mapped_Motor.slx and extracts logged signals.
%
% Inputs:
%   torque_request          [Nm]
%   motor_speed             [rad/s]
%   battery_voltage         [V]
%   efficiency_percent      [%]
%   stop_time               [s]
%   calibrate_at_test_point [-] logical
%
% =========================================================

%% 1. Default Arguments

if nargin < 5 || isempty(stop_time)
    stop_time = 1;  % [s]
end

if nargin < 6 || isempty(calibrate_at_test_point)
    calibrate_at_test_point = false;
end

%% 2. Locate Project Folders

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

parameters_dir = fullfile(project_root, '01_Parameters');

addpath(parameters_dir);
addpath(validation_dir);

%% 3. Load Powertrain Parameters

run(fullfile(parameters_dir, 'powertrain_parameters.m'));

% Override efficiency for the current verification test
powertrain.motor.efficiency_percent = efficiency_percent;

%% 4. Optional Efficiency Calibration

if calibrate_at_test_point

    assert(isfinite(motor_speed) && abs(motor_speed) > 0, ...
        'Calibration motor speed must be nonzero [rad/s].');

    assert(isfinite(torque_request) && abs(torque_request) > 0, ...
        'Calibration torque must be nonzero [Nm].');

    % Calibrate at the magnitude of the requested
    % motor operating point.
    powertrain.motor.efficiency_speed = abs(motor_speed);
    powertrain.motor.efficiency_torque = abs(torque_request);

end

%% 5. Define Test Inputs

test.battery_voltage = battery_voltage;  % [V]
test.motor_speed = motor_speed;          % [rad/s]
test.torque_request = torque_request;    % [Nm]

%% 6. Prepare Simulation

model = 'Test_Mapped_Motor';

load_system(model);

simIn = Simulink.SimulationInput(model);

simIn = simIn.setVariable('powertrain', powertrain);
simIn = simIn.setVariable('test', test);

simIn = simIn.setModelParameter( ...
    'StopTime', num2str(stop_time), ...
    'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout');

%% 7. Run Simulation

simOut = sim(simIn);

%% 8. Extract Logged Signals

logs = simOut.logsout;

speed_signal = logs.get('Motor_Speed');
torque_signal = logs.get('Actual_Motor_Torque');
current_signal = logs.get('Battery_Current');
power_signal = logs.get('Motor_Drive_DC_Power');

%% 9. Check Signal Logging

assert(~isempty(speed_signal), ...
    'Motor_Speed not logged.');

assert(~isempty(torque_signal), ...
    'Actual_Motor_Torque not logged.');

assert(~isempty(current_signal), ...
    'Battery_Current not logged.');

assert(~isempty(power_signal), ...
    'Motor_Drive_DC_Power not logged.');

%% 10. Store Simulation Results

result.time = torque_signal.Values.Time;

result.motor_torque = torque_signal.Values.Data;
result.motor_speed = speed_signal.Values.Data;

result.battery_current = current_signal.Values.Data;
result.dc_power = power_signal.Values.Data;

%% 11. Store Test Configuration

result.torque_request = torque_request;          % [Nm]
result.speed_request = motor_speed;              % [rad/s]
result.battery_voltage = battery_voltage;        % [V]
result.efficiency_percent = efficiency_percent;  % [%]

result.calibrate_at_test_point = ...
    calibrate_at_test_point;

end
