%% WARWICK ECO RACING - MASTER PHYSICAL PARAMETER LOADER
% Loads the seven subsystem parameter scripts in the same workspace.
% Keep WER_Test_Parameters.m unchanged; initialise_parameters.m still
% calls this file, then applies test-mode overrides.
%
% Dependency order: vehicle -> powertrain -> battery -> auxiliaries.
% Battery defines powertrain.battery.nominal_voltage and battery lookup data.

wer_parameter_dir = fileparts(mfilename('fullpath'));
run(fullfile(wer_parameter_dir, 'WER_01_Vehicle_Dynamics_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_02_Powertrain_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_03_Battery_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_04_Energy_Management_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_05_Track_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_06_Auxiliary_Parameters.m'));
run(fullfile(wer_parameter_dir, 'WER_07_Simulation_Parameters.m'));

%% Initialisation checks - retained from original master
%% 08 - Initialisation checks
assert(exist('vehicle','var') == 1 && exist('powertrain','var') == 1);
assert(exist('battery','var') == 1 && exist('brakes','var') == 1);
assert(exist('aux','var') == 1 && exist('charge','var') == 1);
assert(numel(battery.lookup.SOC_breakpoints) == size(battery.lookup.V_discharge_cell_V,1));
assert(numel(battery.lookup.I_breakpoints_A) == size(battery.lookup.V_discharge_cell_V,2));
fprintf('WER physical parameters initialised: vehicle, brakes, powertrain, battery, charge, aux.\n');
fprintf('Battery discharge lookup: %d SOC points x %d current points.\n',size(battery.lookup.V_discharge_cell_V));
fprintf('Pack OCV lookup: %d points, %.4f to %.4f V.\n', ...
    numel(SOC_bp), min(V_OCV_pack), max(V_OCV_pack));
