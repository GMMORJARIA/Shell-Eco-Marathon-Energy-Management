function r = run_configuration_case(total_torque, motor_count, torque_split)
%RUN_CONFIGURATION_CASE Run one independent torque-allocation verification case.
% Inputs: total_torque [Nm], motor_count [-], torque_split [-].
% Outputs: r.motor_1, r.motor_2, r.total_torque [Nm].

arguments
    total_torque (1,1) double {mustBeFinite}
    motor_count (1,1) double {mustBeMember(motor_count,[1,2])}
    torque_split (1,1) double {mustBeGreaterThanOrEqual(torque_split,0),mustBeLessThanOrEqual(torque_split,1)}
end

validation_dir = fileparts(mfilename('fullpath'));
model_name = 'Test_Powertrain_Configuration';
model_file = fullfile(validation_dir,[model_name '.slx']);
assert(isfile(model_file), 'Cannot find harness: %s',model_file);
load_system(model_file);

test.total_torque = total_torque;  % [Nm]
test.motor_count  = motor_count;   % [-]

% Parameter overrides are applied only to this simulation, without
% modifying the base workspace or the original parameter file.
configuration = struct();
configuration.motor_count = motor_count;
configuration.dual_motor_split = torque_split;
configuration.motor_2_split = 1 - torque_split;
powertrain = struct();
powertrain.configuration = configuration;

simIn = Simulink.SimulationInput(model_name);
simIn = simIn.setVariable('test',test);
% The harness uses only powertrain.configuration.*; if it references other
% powertrain parameters, load the full parameter file before running tests
% and replace this minimal struct with a copy of that complete struct.
simIn = simIn.setVariable('powertrain',powertrain);
simIn = simIn.setModelParameter('StopTime','0.1', ...
    'SignalLogging','on','SignalLoggingName','logsout');
simOut = sim(simIn);
logs = simOut.logsout;

r.total_torque = get_last(logs,'Total_Motor_Torque_Request'); % [Nm]
r.motor_count  = get_last(logs,'Motor_Count');                % [-]
r.motor_1      = get_last(logs,'Motor_1_Torque_Request');    % [Nm]
r.motor_2      = get_last(logs,'Motor_2_Torque_Request');    % [Nm]
r.split        = torque_split;                              % [-]
r.conservation_error = r.motor_1 + r.motor_2 - r.total_torque; % [Nm]
end

function value = get_last(logs, signal_name)
entry = logs.get(signal_name);
assert(~isempty(entry), 'Logged signal "%s" not found. Check signal logging and names.',signal_name);
data = entry.Values.Data;
value = double(data(end));
end
