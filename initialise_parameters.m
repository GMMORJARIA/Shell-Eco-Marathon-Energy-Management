function initialise_parameters(mode)
%INITIALISE_PARAMETERS Load WER vehicle parameters, optionally test inputs.
%   initialise_parameters("vehicle")  Physical/derived parameters only.
%   initialise_parameters("test")     Physical plus test parameters.
%   initialise_parameters             Defaults to "vehicle".
%
% Script-based parameter files are executed in this function's workspace.
% Known parameter structures are then assigned to MATLAB's base workspace
% for compatibility with existing Simulink models.
%
% Note: Test-specific runners should call this BEFORE applying overrides.

    if nargin < 1
        mode = "vehicle";
    end
    if ~(isstring(mode) && isscalar(mode)) && ...
       ~(ischar(mode) && isrow(mode))
        error('WER:InvalidMode', 'Mode must be "vehicle" or "test".');
    end
    mode = lower(string(mode));
    if ~ismember(mode, ["vehicle", "test"])
        error('WER:InvalidMode', 'Mode must be "vehicle" or "test".');
    end

    repo_root = fileparts(mfilename('fullpath'));
    parameter_dir = fullfile(repo_root, '01_Parameters');
    master_file = fullfile(parameter_dir, 'WER_Parameters.m');
    test_file = fullfile(parameter_dir, 'WER_Test_Parameters.m');

    if ~isfile(master_file)
        error('WER:MissingFile', 'Missing master file: %s', master_file);
    end
    if mode == "test" && ~isfile(test_file)
        error('WER:MissingFile', 'Missing test file: %s', test_file);
    end

    % Run scripts in an isolated workspace; do not inherit stale values.
    run(master_file);
    if mode == "test"
        run(test_file);
    end

    % Replace known structures in base workspace with the freshly loaded
    % values; clear test-only structures in vehicle mode.
    parameter_names = {'vehicle','brakes','powertrain','battery','aux', ...
                       'sim_params','charge','SOC_bp','V_OCV_pack'};
    for k = 1:numel(parameter_names)
        name = parameter_names{k};
        if exist(name, 'var') == 1
            assignin('base', name, eval(name));
        else
            evalin('base', ['clear ', name]);
        end
    end
    fprintf('WER parameters loaded (%s mode).\n', char(mode));
end
