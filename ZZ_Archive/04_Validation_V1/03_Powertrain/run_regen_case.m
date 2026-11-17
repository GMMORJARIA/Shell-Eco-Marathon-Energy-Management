
function result = run_regen_case(braking_demand, max_regen_force, stop_time)
% RUN_REGEN_CASE
% Independent test runner for the regenerative braking allocator.
%
% INPUTS:
%   braking_demand  [N]
%   max_regen_force [N]
%   stop_time       [s]
%
% OUTPUTS:
%   result.braking_demand  [N]
%   result.max_regen_force [N]
%   result.regen_force     [N]
%   result.friction_force  [N]
%
% Model:
%   Test_Regenerative_Braking.slx

    if nargin < 3
        stop_time = 0.1; % [s]
    end

    validation_dir = fileparts(mfilename('fullpath'));

    model_name = 'Test_Regenerative_Braking';
    model_file = fullfile(validation_dir, [model_name '.slx']);

    assert(isfile(model_file), ...
        'Test_Regenerative_Braking.slx was not found.');

    % Set independent test inputs
    test.braking_demand = braking_demand;   % [N]
    test.max_regen_force = max_regen_force; % [N]

    % Load test harness
    load_system(model_file);

    % Configure simulation
    simIn = Simulink.SimulationInput(model_name);

    simIn = simIn.setVariable('test', test);

    simIn = simIn.setModelParameter( ...
        'StopTime', num2str(stop_time), ...
        'SignalLogging', 'on', ...
        'SignalLoggingName', 'logsout');

    % Execute simulation
    simOut = sim(simIn);

    logs = simOut.logsout;

    % Retrieve logged signals
    demand_log = logs.get('Total_Braking_Force_Request');
    capacity_log = logs.get('Maximum_Regen_Force');

    regen_log = logs.get('Regen_Braking_Force_Request');
    friction_log = logs.get('Friction_Braking_Force_Request');

    % Check signal availability
    assert(~isempty(demand_log), ...
        'Total_Braking_Force_Request is not logged.');

    assert(~isempty(capacity_log), ...
        'Maximum_Regen_Force is not logged.');

    assert(~isempty(regen_log), ...
        'Regen_Braking_Force_Request is not logged.');

    assert(~isempty(friction_log), ...
        'Friction_Braking_Force_Request is not logged.');

    % Constant-input, algebraic model:
    % retrieve final logged values.
    result.braking_demand = ...
        demand_log.Values.Data(end); % [N]

    result.max_regen_force = ...
        capacity_log.Values.Data(end); % [N]

    result.regen_force = ...
        regen_log.Values.Data(end); % [N]

    result.friction_force = ...
        friction_log.Values.Data(end); % [N]

end
