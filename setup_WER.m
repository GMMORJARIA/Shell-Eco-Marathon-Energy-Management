
%% =========================================================
% WARWICK ECO RACING
% PROJECT SETUP
%
% FILE: setup_WER.m
%
% Purpose:
% Configure MATLAB paths for the WER vehicle model,
% parameter files, verification scripts and test harnesses.
%
% Run this script at the start of each MATLAB session.
%% =========================================================

clc;

fprintf('\n====================================\n');
fprintf(' WARWICK ECO RACING - PROJECT SETUP\n');
fprintf('====================================\n');

%% 1. Locate Project Root

% Determine location of this setup script
project_root = fileparts(mfilename('fullpath'));

fprintf('\nProject root:\n%s\n', project_root);

%% 2. Define Project Directories

parameters_dir = fullfile(project_root, '01_Parameters');
simulink_dir   = fullfile(project_root, '02_Simulink');
scripts_dir    = fullfile(project_root, '03_Scripts');
validation_dir = fullfile(project_root, '04_Validation');
results_dir    = fullfile(project_root, '05_Results');

%% 3. Verify Required Directories

required_dirs = { ...
    parameters_dir, ...
    simulink_dir, ...
    scripts_dir, ...
    validation_dir, ...
    results_dir};

for k = 1:numel(required_dirs)

    assert(isfolder(required_dirs{k}), ...
        'Missing project directory: %s', required_dirs{k});

end

%% 4. Configure MATLAB Search Paths

addpath(project_root);

addpath(parameters_dir);
addpath(simulink_dir);
addpath(scripts_dir);

% Include all validation subfolders
addpath(genpath(validation_dir));

fprintf('\nMATLAB search paths configured.\n');

%% 5. Prepare Results Directories

results_folders = { ...
    fullfile(results_dir, 'Powertrain', 'Figures'), ...
    fullfile(results_dir, 'Powertrain', 'Data'), ...
    fullfile(results_dir, 'Vehicle_Dynamics', 'Figures'), ...
    fullfile(results_dir, 'Vehicle_Dynamics', 'Data')};

for k = 1:numel(results_folders)

    if ~isfolder(results_folders{k})
        mkdir(results_folders{k});
    end

end

fprintf('Results directories verified.\n');

%% 6. Verify Essential Project Files

required_files = { ...
    fullfile(parameters_dir, 'vehicle_parameters.m'), ...
    fullfile(parameters_dir, 'powertrain_parameters.m'), ...
    fullfile(simulink_dir, 'WER_Vehicle_Model.slx')};

for k = 1:numel(required_files)

    assert(isfile(required_files{k}), ...
        'Missing project file: %s', required_files{k});

end

fprintf('Essential project files verified.\n');

%% 7. Load Project Parameters

run(fullfile(parameters_dir, 'vehicle_parameters.m'));

run(fullfile(parameters_dir, 'powertrain_parameters.m'));

% Battery parameters will be loaded when developed
battery_file = fullfile(parameters_dir, 'battery_parameters.m');

if isfile(battery_file)

    battery_info = dir(battery_file);

    if battery_info.bytes > 0
        run(battery_file);
        fprintf('Battery parameters loaded.\n');
    else
        fprintf('Battery parameters not yet developed.\n');
    end

end

%% 8. Setup Complete

fprintf('\n====================================\n');
fprintf(' WER PROJECT READY\n');
fprintf('====================================\n');

fprintf('\nAvailable verification launchers:\n');
fprintf('  run_all_VD_tests\n');
fprintf('  run_all_TL_tests\n');
fprintf('  run_all_PT_tests\n');
fprintf('  run_all_TR_tests\n');
fprintf('  run_all_WF_tests\n');
fprintf('  run_all_RB_tests\n');
fprintf('  run_all_CF_tests\n');

fprintf('\nMain Simulink model:\n');
fprintf('  WER_Vehicle_Model.slx\n\n');
