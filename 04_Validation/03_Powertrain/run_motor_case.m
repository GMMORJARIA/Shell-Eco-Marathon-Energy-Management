function result = run_motor_case(torque_request, motor_speed, ...
                                  battery_voltage, efficiency_percent, ...
                                  stop_time)

% =========================================================
% WER - Mapped Motor Test Runner
%
% Runs Test_Mapped_Motor.slx and extracts logged signals.
% =========================================================

if nargin < 5
    stop_time = 1;
end

% Locate project folders
validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

parameters_dir = fullfile(project_root, '01_Parameters');

addpath(parameters_dir);
addpath(validation_dir);

% Load powertrain parameters
run(fullfile(parameters_dir, 'powertrain_parameters.m'));

% Override efficiency for this test
powertrain.motor.efficiency_percent = efficiency_percent;

% Define test inputs
test.battery_voltage = battery_voltage;
test.motor_speed = motor_speed;
test.torque_request = torque_request;

% Prepare simulation
model = 'Test_Mapped_Motor';

load_system(model);

simIn = Simulink.SimulationInput(model);

simIn = simIn.setVariable('powertrain', powertrain);
simIn = simIn.setVariable('test', test);

simIn = simIn.setModelParameter( ...
    'StopTime', num2str(stop_time), ...
    'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout');

% Run simulation
simOut = sim(simIn);

% Extract logged signals
logs = simOut.logsout;

speed_signal = logs.get('Motor_Speed');
torque_signal = logs.get('Actual_Motor_Torque');
current_signal = logs.get('Battery_Current');
power_signal = logs.get('Motor_Drive_DC_Power');

% Check logging
assert(~isempty(speed_signal), 'Motor_Speed not logged.');
assert(~isempty(torque_signal), 'Actual_Motor_Torque not logged.');
assert(~isempty(current_signal), 'Battery_Current not logged.');
assert(~isempty(power_signal), 'Motor_Drive_DC_Power not logged.');

% Store results
result.time = torque_signal.Values.Time;
result.motor_torque = torque_signal.Values.Data;

result.motor_speed = speed_signal.Values.Data;
result.battery_current = current_signal.Values.Data;
result.dc_power = power_signal.Values.Data;

result.torque_request = torque_request;
result.speed_request = motor_speed;
result.battery_voltage = battery_voltage;
result.efficiency_percent = efficiency_percent;

end