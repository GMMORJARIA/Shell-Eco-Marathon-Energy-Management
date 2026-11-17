
function result = run_transmission_case( ...
    motor_torque, motor_speed, stop_time)

% =========================================================
% WER - Transmission Validation
% FILE: run_transmission_case.m
%
% INPUTS:
% motor_torque [Nm]
% motor_speed  [rad/s]
% stop_time    [s]
%
% OUTPUTS:
% Logged transmission signals and model parameters
% =========================================================

%% Locate project folders

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

parameter_file = fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m');

model_file = fullfile(validation_dir, ...
    'Test_Transmission.slx');

%% Load parameters

run(parameter_file);

% Support either transmission parameter naming convention
if isfield(powertrain.transmission, 'gear_ratio')
    ratio = powertrain.transmission.gear_ratio;
elseif isfield(powertrain.transmission, 'ratio')
    ratio = powertrain.transmission.ratio;
else
    error('Transmission gear ratio is not defined.');
end

efficiency = powertrain.transmission.efficiency;

% Keep both field names consistent for the harness
powertrain.transmission.ratio = ratio;
powertrain.transmission.gear_ratio = ratio;

%% Validate parameters

assert(isfinite(ratio) && ratio > 0, ...
    'Gear ratio [-] must be positive.');

assert(isfinite(efficiency) && ...
    efficiency > 0 && efficiency <= 1, ...
    'Transmission efficiency [-] must be in (0,1].');

%% Define test inputs

test.motor_torque = motor_torque; % [Nm]
test.motor_speed = motor_speed;   % [rad/s]

%% Run Simulink

load_system(model_file);

simIn = Simulink.SimulationInput('Test_Transmission');

simIn = simIn.setVariable('powertrain', powertrain);
simIn = simIn.setVariable('test', test);

simIn = simIn.setModelParameter( ...
    'StopTime', num2str(stop_time), ...
    'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout');

simOut = sim(simIn);

%% Retrieve logged signals

logs = simOut.logsout;

motor_torque_log = logs.get('Motor_Torque');
motor_speed_log = logs.get('Motor_Speed');
wheel_torque_log = logs.get('Wheel_Torque');
wheel_speed_log = logs.get('Wheel_Speed');
loss_power_log = logs.get('Transmission_Loss_Power');

assert(~isempty(motor_torque_log), ...
    'Missing logged signal: Motor_Torque');

assert(~isempty(motor_speed_log), ...
    'Missing logged signal: Motor_Speed');

assert(~isempty(wheel_torque_log), ...
    'Missing logged signal: Wheel_Torque');

assert(~isempty(wheel_speed_log), ...
    'Missing logged signal: Wheel_Speed');

assert(~isempty(loss_power_log), ...
    'Missing logged signal: Transmission_Loss_Power');

%% Store results

result.time = wheel_torque_log.Values.Time(:);

result.motor_torque = ...
    motor_torque_log.Values.Data(:);

result.motor_speed = ...
    motor_speed_log.Values.Data(:);

result.wheel_torque = ...
    wheel_torque_log.Values.Data(:);

result.wheel_speed = ...
    wheel_speed_log.Values.Data(:);

result.loss_power = ...
    loss_power_log.Values.Data(:);

result.ratio = ratio;
result.efficiency = efficiency;

% Derived mechanical powers [W]
result.motor_power = ...
    result.motor_torque .* result.motor_speed;

result.wheel_power = ...
    result.wheel_torque .* result.wheel_speed;

end
