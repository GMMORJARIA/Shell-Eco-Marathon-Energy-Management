
function [out, sig, vehicle, test] = run_vd_case(test, initial_speed, duration)
% =========================================================
% Warwick Eco Racing - Vehicle Dynamics Validation
% FILE: run_vd_case.m
%
% PURPOSE:
% Shared simulation runner for VD01-VD04 validation.
%
% INPUTS:
%   test          - Structure containing test inputs
%   initial_speed - Initial vehicle speed [m/s]
%   duration      - Simulation duration [s]
%
% OUTPUTS:
%   out     - Simulink simulation output
%   sig     - Structure containing logged signals
%   vehicle - Vehicle parameter structure
%   test    - Test input structure
%
% LOCATION:
%   04_Validation/02_Vehicle_Dynamics/
% =========================================================

%% 1. INITIALISE PROJECT PATHS

% Navigate three levels up to the project root
root = fileparts(fileparts(fileparts(mfilename('fullpath'))));

parameter_folder = fullfile(root, '01_Parameters');
simulink_folder  = fullfile(root, '02_Simulink');
validation_folder = fullfile(root, ...
    '04_Validation', '02_Vehicle_Dynamics');

addpath(parameter_folder, simulink_folder, validation_folder);

%% 2. LOAD VEHICLE PARAMETERS

run(fullfile(parameter_folder, 'vehicle_parameters.m'));

% Override initial conditions for the selected test
vehicle.v0 = initial_speed;
vehicle.s0 = 0;

%% 3. CONFIGURE SIMULINK MODEL

model = 'Test_Complete_Vehicle_Dynamics';

% Load validation harness
load_system(model);

% Create simulation input object
simIn = Simulink.SimulationInput(model);

% Pass parameters into simulation
simIn = simIn.setVariable('vehicle', vehicle);
simIn = simIn.setVariable('brakes', brakes);
simIn = simIn.setVariable('test', test);

% Configure simulation settings
simIn = simIn.setModelParameter( ...
    'StopTime', num2str(duration), ...
    'SignalLogging', 'on');

%% 4. RUN SIMULATION

out = sim(simIn);

%% 5. CHECK SIGNAL LOGGING

if ~isprop(out, 'logsout') || isempty(out.logsout)
    error(['No logsout dataset found. ' ...
           'Enable signal logging in the validation harness.']);
end

%% 6. DEFINE REQUIRED SIGNALS

names = { ...
    'Acceleration', ...
    'Velocity', ...
    'Distance', ...
    'Actual_Traction', ...
    'Actual_Braking', ...
    'Front_Axle_Load', ...
    'Rear_Axle_Load', ...
    'Front_Tyre_Capacity', ...
    'Rear_Tyre_Capacity', ...
    'Actual_Front_Braking', ...
    'Actual_Rear_Braking' ...
};

%% 7. EXTRACT LOGGED SIGNALS

sig = struct();

availableSignals = out.logsout.getElementNames;

for k = 1:numel(names)

    signalName = names{k};

    % Check signal exists
    if ~ismember(signalName, availableSignals)
        error('Missing logged signal: %s', signalName);
    end

    % Extract signal
    item = out.logsout.get(signalName);

    sig.(signalName) = item.Values;

end

end
