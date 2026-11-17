
function result = run_wheel_force_case(wheel_torque, wheel_speed, stop_time)
% RUN_WHEEL_FORCE_CASE
% Runs the independent Wheel Force Interface test harness.
%
% Inputs:
%   wheel_torque [Nm]
%   wheel_speed  [rad/s]
%   stop_time    [s]
%
% Outputs:
%   result structure containing logged signals and wheel radius.

    if nargin < 3
        stop_time = 0.1; % [s]
    end

    validation_dir = fileparts(mfilename('fullpath'));
    project_root = fileparts(fileparts(validation_dir));

    % Load existing vehicle parameters
    run(fullfile(project_root, ...
        '01_Parameters', 'vehicle_parameters.m'));

    assert(isfield(vehicle, 'wheel_radius'), ...
        'vehicle.wheel_radius is not defined.');

    assert(vehicle.wheel_radius > 0, ...
        'Effective wheel radius must be positive [m].');

    % Test inputs
    test.wheel_torque = wheel_torque; % [Nm]
    test.wheel_speed  = wheel_speed;  % [rad/s]

    model_name = 'Test_Wheel_Force_Interface';
    model_file = fullfile(validation_dir, ...
        [model_name '.slx']);

    load_system(model_file);

    simIn = Simulink.SimulationInput(model_name);
    simIn = simIn.setVariable('vehicle', vehicle);
    simIn = simIn.setVariable('test', test);

    simIn = simIn.setModelParameter( ...
        'StopTime', num2str(stop_time), ...
        'SignalLogging', 'on', ...
        'SignalLoggingName', 'logsout');

    simOut = sim(simIn);
    logs = simOut.logsout;

    % Retrieve signals
    torque_log = logs.get('Wheel_Torque');
    speed_log  = logs.get('Wheel_Speed');

    force_log = logs.get('Requested_Wheel_Force');
    power_log = logs.get('Wheel_Mechanical_Power');

    traction_log = logs.get('Traction_Force_Request');
    braking_log  = logs.get('Braking_Force_Request');

    assert(~isempty(torque_log), 'Wheel_Torque not logged.');
    assert(~isempty(speed_log), 'Wheel_Speed not logged.');
    assert(~isempty(force_log), ...
        'Requested_Wheel_Force not logged.');
    assert(~isempty(power_log), ...
        'Wheel_Mechanical_Power not logged.');
    assert(~isempty(traction_log), ...
        'Traction_Force_Request not logged.');
    assert(~isempty(braking_log), ...
        'Braking_Force_Request not logged.');

    % Use final logged values because this is a
    % constant-input, algebraic subsystem.
    result.wheel_torque = torque_log.Values.Data(end); % [Nm]
    result.wheel_speed  = speed_log.Values.Data(end);  % [rad/s]

    result.requested_force = force_log.Values.Data(end); % [N]
    result.wheel_power = power_log.Values.Data(end);     % [W]

    result.traction_force = ...
        traction_log.Values.Data(end); % [N]

    result.braking_force = ...
        braking_log.Values.Data(end); % [N]

    result.wheel_radius = vehicle.wheel_radius; % [m]
end
