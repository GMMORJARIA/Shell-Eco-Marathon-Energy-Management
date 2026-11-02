function save_plot(fig, filename)
% =========================================================
% WER - Automatic Validation Plot Saving
%
% Saves figures in PNG and MATLAB FIG formats.
%
% Outputs:
% 05_Results/Powertrain/
% =========================================================

% Locate project root
validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

% Define results directory
results_dir = fullfile(project_root, ...
                       '05_Results', 'Powertrain');

% Create folder if necessary
if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

% Save PNG for reports and presentations
exportgraphics(fig, ...
    fullfile(results_dir, [filename '.png']), ...
    'Resolution', 300);

% Save editable MATLAB figure
savefig(fig, ...
    fullfile(results_dir, [filename '.fig']));

fprintf('Saved plot: %s\n', filename);

end