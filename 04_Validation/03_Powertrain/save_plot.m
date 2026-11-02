
function save_plot(fig, filename)

% =========================================================
% WER - Automatic Powertrain Validation Plot Saving
%
% Purpose:
% Save Powertrain verification figures automatically.
%
% Outputs:
% 05_Results/Powertrain/Figures/
%
% Formats:
% PNG - High-resolution image for reports (300 DPI)
% FIG - Editable MATLAB figure
% =========================================================

%% 1. Locate Project Root

validation_dir = fileparts(mfilename('fullpath'));

project_root = fileparts(fileparts(validation_dir));

%% 2. Define Results Directory

results_dir = fullfile( ...
    project_root, ...
    '05_Results', ...
    'Powertrain', ...
    'Figures');

%% 3. Create Directory if Necessary

if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

%% 4. Save High-Resolution PNG

exportgraphics( ...
    fig, ...
    fullfile(results_dir, [filename '.png']), ...
    'Resolution', 300);

%% 5. Save Editable MATLAB Figure

savefig( ...
    fig, ...
    fullfile(results_dir, [filename '.fig']));

%% 6. Confirmation

fprintf('Saved plot: %s\n', filename);
fprintf('Location: %s\n', results_dir);

end
