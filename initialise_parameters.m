
function initialise_parameters(mode)
%INITIALISE_PARAMETERS Initialise Warwick Eco Racing vehicle model.
%
% Usage:
%   initialise_parameters("vehicle")
%       Loads physical parameters and default simulation conditions.
%
%   initialise_parameters("test")
%       Loads physical parameters and validation test parameters.
%
%   initialise_parameters
%       Defaults to vehicle mode.
%
% Parameter files:
%   01_Parameters/WER_Parameters.m
%   01_Parameters/WER_Test_Parameters.m
%
% All parameters are exported to the MATLAB base workspace for Simulink.

    %% 01 - Validate Initialisation Mode

    if nargin < 1
        mode = "vehicle";
    end

    if ~(isstring(mode) && isscalar(mode)) && ...
       ~(ischar(mode) && isrow(mode))
        error('WER:InvalidMode', ...
            'Mode must be "vehicle" or "test".');
    end

    mode = lower(string(mode));

    if ~ismember(mode, ["vehicle", "test"])
        error('WER:InvalidMode', ...
            'Mode must be "vehicle" or "test".');
    end

    %% 02 - Locate Parameter Files

    repo_root = fileparts(mfilename('fullpath'));

    parameter_dir = fullfile(repo_root, '01_Parameters');

    master_file = fullfile(parameter_dir, 'WER_Parameters.m');
    test_file   = fullfile(parameter_dir, 'WER_Test_Parameters.m');

    if ~isfile(master_file)
        error('WER:MissingFile', ...
            'Missing master parameter file: %s', master_file);
    end

    if mode == "test" && ~isfile(test_file)
        error('WER:MissingFile', ...
            'Missing test parameter file: %s', test_file);
    end

    %% 03 - Load Physical Vehicle Parameters

    run(master_file);

    %% 04 - Load Test Parameters (Test Mode Only)

    if mode == "test"
        run(test_file);
    end

    %% 05 - Export Main Parameters to Base Workspace

 %% 05 - Export Main Parameters to Base Workspace

    parameter_names = { ...
        'vehicle', ...
        'brakes', ...
        'powertrain', ...
        'battery', ...
        'track', ...
        'aux', ...
        'sim_params', ...
        'sim_init', ...
        'charge', ...
        'SOC_bp', ...
        'V_OCV_pack' ...
    };

    for k = 1:numel(parameter_names)

        name = parameter_names{k};

        if exist(name, 'var') == 1
            assignin('base', name, eval(name));
        else
            evalin('base', ['clear ', name]);
        end

    end

    %% 06 - Export Test Parameters or Clear Stale Values

    test_parameter_names = { ...
        'test_input', ...
        'test_config', ...
        'traction_profile', ...
        'braking_profile', ...
        'gradient_profile', ...
        'profile_time', ...
        'velocity_profile', ...
        'curvature_profile', ...
        'profile_time_lateral', ...
        'front_load_profile', ...
        'rear_load_profile', ...
        'lateral_force_profile', ...
        'traction_force_profile', ...
        'braking_force_profile', ...
        'tyre_curvature_profile', ...
        'profile_time_tyre',...
        'integrated_traction_profile', ...
        'integrated_braking_profile', ...
        'integrated_gradient_profile', ...
        'integrated_curvature_profile', ...
        'profile_time_integrated',...
        'PT01',...
        'PT02'
    };

    if mode == "test"

        for k = 1:numel(test_parameter_names)

            name = test_parameter_names{k};

            if exist(name, 'var') == 1
                assignin('base', name, eval(name));
            else
                evalin('base', ['clear ', name]);
            end

        end

    else

        for k = 1:numel(test_parameter_names)

            name = test_parameter_names{k};

            evalin('base', ['clear ', name]);

        end

    end

    %% 07 - Confirmation

    fprintf('WER parameters loaded (%s mode).\n', char(mode));

end
