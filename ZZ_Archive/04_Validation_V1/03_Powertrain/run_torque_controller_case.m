
function result = run_torque_controller_case(torque_request, stop_time)
% RUN_TORQUE_CONTROLLER_CASE
% Independent verification runner for the supervisory
% torque request controller.
%
% Inputs:
%   torque_request [Nm]
%   stop_time      [s]
%
% Outputs:
%   result.requested_torque [Nm]
%   result.limited_torque   [Nm]
%   result.max_drive_torque [Nm]
%   result.max_regen_torque [Nm]

    if nargin < 2
        stop_time = 0.1; % [s]
    end

    validation_dir = fileparts(mfilename('fullpath'));
    project_root = fileparts(fileparts(validation_dir));

    % Load existing powertrain parameters
    run(fullfile(project_root, ...
        '01_Parameters', 'powertrain_parameters.m'));

    % Check controller parameters
    assert(isfield(powertrain, 'controller'), ...
        'powertrain.controller is not defined.');

    assert(isfield(powertrain.controller, 'max_drive_torque'), ...
        'Maximum drive torque is not defined.');

    assert(isfield(powertrain.controller, 'max_regen_torque'), ...
        'Maximum regenerative torque is not defined.');

    assert(powertrain.controller.max_drive_torque > 0, ...
        'Maximum drive torque must be positive [Nm].');

    assert(powertrain.controller.max_regen_torque >= 0, ...
        'Maximum regenerative torque magnitude must be non-negative [Nm].');

    % Test input
    test.torque_request = torque_request; % [Nm]

    model_name = 'Test_Torque_Controller';
    model_file = fullfile(validation_dir, [model_name '.slx']);

    load_system(model_file);

    % Configure independent simulation
    simIn = Simulink.SimulationInput(model_name);

    simIn = simIn.setVariable('powertrain', powertrain);
    simIn = simIn.setVariable('test', test);

    simIn = simIn.setModelParameter( ...
        'StopTime', num2str(stop_time), ...
        'SignalLogging', 'on', ...
        'SignalLoggingName', 'logsout');

    simOut = sim(simIn);
    logs = simOut.logsout;

    % Retrieve logged signals
    request_log = logs.get('Motor_Torque_Request');
    limited_log = logs.get('Limited_Motor_Torque_Request');

    assert(~isempty(request_log), ...
        'Motor_Torque_Request is not logged.');

    assert(~isempty(limited_log), ...
        'Limited_Motor_Torque_Request is not logged.');

    % Constant-input algebraic controller:
    % use final logged values.
    result.requested_torque = ...
        request_log.Values.Data(end); % [Nm]

    result.limited_torque = ...
        limited_log.Values.Data(end); % [Nm]

    result.max_drive_torque = ...
        powertrain.controller.max_drive_torque; % [Nm]

    result.max_regen_torque = ...
        powertrain.controller.max_regen_torque; % [Nm]
end
