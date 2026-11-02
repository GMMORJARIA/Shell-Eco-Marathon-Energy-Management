
function result = run_integrated_powertrain_case(test, motor_count, stop_time)

% =========================================================
% WER - Integrated Powertrain Verification Runner
%
% Model: Test_Integrated_Powertrain.slx
%
% Inputs:
% test        - Structure containing operating conditions
% motor_count - Number of motors [-] (1 or 2)
% stop_time   - Simulation duration [s]
%
% Outputs:
% result      - Logged Powertrain signals
% =========================================================

%% 1. Default Arguments

if nargin < 3
    stop_time = 1;
end

if nargin < 2
    motor_count = 1;
end

assert(ismember(motor_count, [1 2]), ...
    'Motor count must be 1 or 2.');

%% 2. Locate Project Directories

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

parameters_dir = fullfile(project_root, '01_Parameters');

%% 3. Load Parameters

run(fullfile(parameters_dir, 'vehicle_parameters.m'));
run(fullfile(parameters_dir, 'powertrain_parameters.m'));

powertrain.configuration.motor_count = motor_count;

%% 4. Load Test Harness

model = 'Test_Integrated_Powertrain';

load_system(model);

%% 5. Configure Simulation

simIn = Simulink.SimulationInput(model);

simIn = simIn.setVariable('vehicle', vehicle);
simIn = simIn.setVariable('powertrain', powertrain);
simIn = simIn.setVariable('test', test);

simIn = simIn.setModelParameter( ...
    'StopTime', num2str(stop_time), ...
    'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout');

%% 6. Run Simulation

simOut = sim(simIn);

%% 7. Extract Logged Signals

logs = simOut.logsout;

signal_names = { ...
    'Traction_Force', ...
    'Total_Braking_Force', ...
    'Total_Motor_DC_Power', ...
    'Total_Battery_Current', ...
    'Wheel_Mechanical_Power', ...
    'Transmission_Loss_Power', ...
    'Total_Wheel_Torque'};

result = struct();

for k = 1:numel(signal_names)

    signal = logs.get(signal_names{k});

    assert(~isempty(signal), ...
        'Missing logged signal: %s', signal_names{k});

    result.(signal_names{k}) = signal.Values.Data;

    if k == 1
        result.time = signal.Values.Time;
    end

end

%% 8. Store Test Configuration

result.test = test;
result.motor_count = motor_count;
result.stop_time = stop_time;

end
