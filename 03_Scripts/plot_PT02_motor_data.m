
%% WARWICK ECO RACING - PT02 MOTOR DATA VISUALISATION
% Plettenberg ORBIT SG1 VAC 6.8 and VAC 11.8
%
% Purpose:
%   1. Plot manufacturer-derived performance curves.
%   2. Visualise digitised efficiency maps.
%   3. Compare candidate motor datasets before Simulink integration.
%
% IMPORTANT:
%   Full-load power curves are approximate digitised values.
%   Efficiency maps are preliminary reconstructed datasets.
%   VAC 6.8 efficiency data requires independent validation.
%   Generator voltage curves are not DC traction supply limits.
%
% Units:
%   Motor speed             [rpm]
%   Mechanical power        [W]
%   AC output voltage       [V RMS]
%   Motor efficiency        [%]
%   Torque                  [N*m]

clearvars;
clc;
close all;

%% 1. PROJECT DIRECTORIES

script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);

data_root = fullfile(repo_root, ...
    '01_Parameters', 'Motor_Data');

results_dir = fullfile(repo_root, ...
    '05_Results', 'Powertrain', 'Electric_Motor');

if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

%% 2. MOTOR CONFIGURATIONS

motors = struct([]);

motors(1).name = 'Plettenberg ORBIT SG1 VAC 6.8';
motors(1).tag = 'VAC6';
motors(1).folder = 'Plettenberg_VAC6.8';
motors(1).power_file = 'VAC6_Full_Load_Curve.csv';
motors(1).eff_file = 'VAC6_Efficiency_Digitised.csv';
motors(1).voltage_constant = 6.8;  % [V RMS/1000 rpm]

motors(2).name = 'Plettenberg ORBIT SG1 VAC 11.8';
motors(2).tag = 'VAC11';
motors(2).folder = 'Plettenberg_VAC11.8';
motors(2).power_file = 'VAC11_Full_Load_Curve.csv';
motors(2).eff_file = 'VAC11_Efficiency_Digitised.csv';
motors(2).voltage_constant = 11.8; % [V RMS/1000 rpm]

%% 3. MANUFACTURER-STYLE EFFICIENCY COLOUR MAP

% Red = lower efficiency
% Yellow = intermediate efficiency
% Green = higher efficiency

manufacturer_colours = [
    0.60 0.00 0.00
    0.90 0.00 0.00
    1.00 0.35 0.00
    1.00 0.85 0.00
    0.75 1.00 0.00
    0.20 0.85 0.00
    0.00 0.45 0.10
];

colour_positions = linspace(0,1, ...
    size(manufacturer_colours,1));

colour_map = interp1( ...
    colour_positions, ...
    manufacturer_colours, ...
    linspace(0,1,256), ...
    'linear');

%% 4. PROCESS EACH MOTOR

for m = 1:numel(motors)

    motor = motors(m);

    fprintf('\n========================================\n');
    fprintf('PT02 - %s\n',motor.name);
    fprintf('========================================\n');

    motor_dir = fullfile(data_root,motor.folder);

    %% 4.1 IMPORT DATA

    P_data = readtable(fullfile( ...
        motor_dir,motor.power_file));

    E_data = readtable(fullfile( ...
        motor_dir,motor.eff_file));

    fprintf('Power curve points: %d\n',height(P_data));
    fprintf('Efficiency points:  %d\n',height(E_data));

    %% 4.2 EXTRACT FULL-LOAD POWER CURVE

    % CSV:
    % Column 1 = Motor speed [rpm]
    % Column 2 = Full-load output power [W]

    speed_power = P_data{:,1};
    power_full = P_data{:,2};

    valid = isfinite(speed_power) & ...
            isfinite(power_full);

    speed_power = speed_power(valid);
    power_full = power_full(valid);

    [speed_power,idx] = sort(speed_power);
    power_full = power_full(idx);

    speed_plot = linspace(2000,8000,250);

    P_full_plot = interp1( ...
        speed_power, ...
        power_full, ...
        speed_plot, ...
        'linear');

    %% 4.3 RECONSTRUCT GENERATOR VOLTAGE CURVES

    % No-load voltage derived from manufacturer constant
    V_unloaded = ...
        motor.voltage_constant .* speed_plot ./ 1000;

    % Approximate full-load voltage from datasheet graphs
    speed_voltage_ref = ...
        [2000 3000 4000 5000 6000 7000 8000];

    if strcmp(motor.tag,'VAC6')

        voltage_full_ref = ...
            [12 17 23 29 34 40 46]; % [V RMS]

    else

        voltage_full_ref = ...
            [23 32 43 53 63 73 83]; % [V RMS]

    end

    V_full_plot = interp1( ...
        speed_voltage_ref, ...
        voltage_full_ref, ...
        speed_plot, ...
        'linear');

    %% 4.4 FIGURE - PERFORMANCE CURVES

    fig1 = figure( ...
        'Color','w', ...
        'Position',[100 100 1000 600], ...
        'Name',[motor.tag ' Performance']);

    yyaxis left

    h1 = plot( ...
        speed_plot,P_full_plot, ...
        '-', ...
        'Color',[0.20 0.55 0.25], ...
        'LineWidth',2);

    ylabel('Full-load output power [W]');
    ylim([200 2000]);

    yyaxis right
    hold on;

    h2 = plot( ...
        speed_plot,V_unloaded, ...
        '-', ...
        'Color',[0.15 0.30 0.85], ...
        'LineWidth',2);

    h3 = plot( ...
        speed_plot,V_full_plot, ...
        '-', ...
        'Color',[0.85 0.20 0.20], ...
        'LineWidth',2);

    ylabel('Output voltage [V AC RMS]');

    if strcmp(motor.tag,'VAC6')
        ylim([10 55]);
    else
        ylim([20 110]);
    end

    xlabel('Motor speed [rpm]');

    title([motor.name ' - Performance']);

    legend( ...
        [h1 h2 h3], ...
        {'Output power (full load)', ...
         'Output voltage (unloaded)', ...
         'Output voltage (full load)'}, ...
        'Location','northwest');

    xlim([2000 8000]);

    grid on;
    box on;

    ax = gca;
    ax.YAxis(1).Color = [0 0 0];
    ax.YAxis(2).Color = [0 0 0];

    exportgraphics(fig1, ...
        fullfile(results_dir, ...
        ['PT02_' motor.tag '_Performance_Curves.png']), ...
        'Resolution',300);

    %% 4.5 EXTRACT EFFICIENCY DATA

    % CSV:
    % Column 1 = Motor speed [rpm]
    % Column 2 = Mechanical output power [W]
    % Column 3 = Efficiency [-] or [%]

    speed_eff = E_data{:,1};
    power_eff = E_data{:,2};
    efficiency = E_data{:,3};

    valid = ...
        isfinite(speed_eff) & ...
        isfinite(power_eff) & ...
        isfinite(efficiency);

    speed_eff = speed_eff(valid);
    power_eff = power_eff(valid);
    efficiency = efficiency(valid);

    % Convert dimensionless fraction to percentage
    if max(efficiency) <= 1
        efficiency = efficiency * 100;
    end

    fprintf('Efficiency minimum: %.2f %%\n', ...
        min(efficiency));

    fprintf('Efficiency maximum: %.2f %%\n', ...
        max(efficiency));

    %% 4.6 INTERPOLATE EFFICIENCY MAP

    F_eta = scatteredInterpolant( ...
        speed_eff, ...
        power_eff, ...
        efficiency, ...
        'linear', ...
        'none');

    speed_grid = linspace(2000,8000,250);
    power_grid = linspace(0,1050,250);

    [S,P] = meshgrid(speed_grid,power_grid);

    eta_grid = F_eta(S,P);

    % Manufacturer-derived full-load envelope
    P_limit = interp1( ...
        speed_power, ...
        power_full, ...
        S, ...
        'linear');

    % Exclude points outside power envelope
    eta_grid(P > P_limit) = NaN;

    % Exclude invalid efficiency values
    eta_grid(eta_grid < 70 | eta_grid > 100) = NaN;

    %% 4.7 FIGURE - SHADED EFFICIENCY MAP

    fig2 = figure( ...
        'Color','w', ...
        'Position',[100 100 1000 600], ...
        'Name',[motor.tag ' Efficiency']);

    contourf( ...
        S,P,eta_grid, ...
        70:1:100, ...
        'LineStyle','none');

    colormap(fig2,colour_map);
    clim([70 100]);

    cb = colorbar;
    cb.Label.String = 'Motor efficiency [%]';

    hold on;

    plot( ...
        speed_plot,P_full_plot, ...
        'k-', ...
        'LineWidth',1.5);

    xlabel('Motor speed [rpm]');
    ylabel('Mechanical output power [W]');

    title([motor.name ' - Efficiency Map']);

    xlim([2000 8000]);
    ylim([0 1050]);

    grid on;
    box on;

    legend( ...
        'Interpolated efficiency', ...
        'Full-load power envelope', ...
        'Location','northwest');

    exportgraphics(fig2, ...
        fullfile(results_dir, ...
        ['PT02_' motor.tag '_Efficiency_Map.png']), ...
        'Resolution',300);

    %% 4.8 DATA QUALITY SUMMARY

    valid_grid = isfinite(eta_grid);

    omega = speed_power .* 2*pi/60; % [rad/s]
    torque = power_full ./ omega;    % [N*m]

    fprintf('Valid efficiency grid: %.2f %%\n', ...
        100*nnz(valid_grid)/numel(eta_grid));

    fprintf('Full-load torque range: %.3f - %.3f N*m\n', ...
        min(torque),max(torque));

    fprintf('Figures exported for %s\n',motor.tag);

end

%% 5. COMPLETION

fprintf('\n========================================\n');
fprintf('PT02 MOTOR DATA VISUALISATION COMPLETE\n');
fprintf('========================================\n');

fprintf('Motors processed: %d\n',numel(motors));
fprintf('PNG figures exported: %d\n',2*numel(motors));

fprintf('\nResults directory:\n%s\n',results_dir);
