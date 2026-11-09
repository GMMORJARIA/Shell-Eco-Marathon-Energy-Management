
%% BT02 - Molicel P45B Charge Characteristics
% Warwick Eco Racing | Shell Eco-marathon
%
% Reconstructed reference charging curves:
%   Black - Cell Voltage [V]
%   Blue  - Charge Current [A]
%   Red   - Charged Capacity [%]
%
% Charging rates:
%   1C - Solid
%   2C - Dashed
%   3C - Dotted
%
% IMPORTANT:
% These are approximate image-derived curves, not
% manufacturer-supplied numerical measurements.
%
% The manufacturer reference charges to 4.2 V/cell.
% Competition pack charging limits are handled
% separately in the Simulink BMS model.

clearvars;
close all;
clc;

%% 1 - Battery Reference Parameters

charge.cell_name = 'Molicel INR-21700-P45B';

charge.Q_cell_nominal_Ah = 4.5;
charge.T_ref_C = 23;

charge.C_rate = [1 2 3];

charge.I_CC_A = ...
    charge.C_rate * charge.Q_cell_nominal_Ah;

charge.V_CV_reference_V = 4.2;

%% 2 - Reconstructed Datasheet Points
% Time [h]

t_ref = [ ...
    0 0.05 0.10 0.20 0.25 0.35 0.45 ...
    0.60 0.75 0.85 0.95 1.10 1.30 1.50];

% Cell voltage [V]
% Rows: 1C, 2C, 3C

V_ref = [ ...
    3.25 3.55 3.65 3.72 3.76 3.82 3.87 ...
    3.94 4.00 4.05 4.12 4.19 4.20 4.20;

    3.25 3.72 3.83 3.94 4.02 4.16 4.20 ...
    4.20 4.20 4.20 4.20 4.20 4.20 4.20;

    3.25 3.83 3.94 4.08 4.19 4.20 4.20 ...
    4.20 4.20 4.20 4.20 4.20 4.20 4.20];

% Charging current [A]

I_ref = [ ...
    4.5 4.5 4.5 4.5 4.5 4.5 4.5 ...
    4.5 4.5 4.5 2.5 0.7 0.1 0.0;

    9.0 9.0 9.0 9.0 9.0 9.0 3.0 ...
    0.7 0.1 0.0 0.0 0.0 0.0 0.0;

    13.5 13.5 13.5 13.5 5.0 1.0 0.2 ...
    0.0 0.0 0.0 0.0 0.0 0.0 0.0];

% Charged capacity [%]
% Approximate values read independently from graph.
% This is NOT an absolute SOC lookup.

Q_ref = [ ...
    0 5 10 20 25 35 45 ...
    60 75 85 94 99 100 100;

    0 10 20 40 50 70 85 ...
    96 99 100 100 100 100 100;

    0 15 30 60 75 93 98 ...
    100 100 100 100 100 100 100];

%% 3 - Interpolation

t_h = (0:0.005:1.5)';

charge.time_h = t_h;

for k = 1:3

    p = struct();

    p.C_rate = charge.C_rate(k);

    p.I_CC_A = charge.I_CC_A(k);

    p.time_h = t_h;

    p.voltage_V = interp1( ...
        t_ref, V_ref(k,:), t_h, 'pchip');

    p.current_A = max(0, interp1( ...
        t_ref, I_ref(k,:), t_h, 'linear'));

    p.capacity_pct = min(100, max(0, ...
        interp1(t_ref, Q_ref(k,:), ...
        t_h, 'pchip')));

    charge.profile(k) = p;

end

%% 4 - Combined Datasheet-Style Graph
% Three transparent axes with independent physical
% scales, displayed within one plotting region.

fig = figure( ...
    'Name', 'Molicel P45B Charge Characteristics', ...
    'Color', 'w', ...
    'Position', [100 100 1100 650]);

styles = {'-', '--', ':'};

cV = [0.00 0.00 0.00];
cI = [0.05 0.25 0.85];
cQ = [0.90 0.10 0.10];

plotPos = [0.19 0.15 0.63 0.73];

%% 4A - Voltage Axis [V]

axV = axes('Parent', fig, ...
    'Units', 'normalized', ...
    'Position', plotPos, ...
    'Color', 'none', ...
    'Box', 'off', ...
    'XLim', [0 1.5], ...
    'YLim', [0 5], ...
    'YColor', cV, ...
    'XColor', [0 0 0]);

hold(axV, 'on');
grid(axV, 'on');

hV = gobjects(1,3);

for k = 1:3

    hV(k) = plot(axV, ...
        charge.profile(k).time_h, ...
        charge.profile(k).voltage_V, ...
        'LineStyle', styles{k}, ...
        'Color', cV, ...
        'LineWidth', 1.8);

end

axV.XLim = [0 1.5];
axV.YLim = [0 5];

axV.XTick = 0:0.25:1.5;
axV.YTick = 0:0.5:5;

xlabel(axV, 'Charging Time [h]');
ylabel(axV, 'Cell Voltage [V]');

title(axV, ...
    'Molicel INR-21700-P45B - Charge Characteristics');

%% 4B - Current Axis [A]

axI = axes('Parent', fig, ...
    'Units', 'normalized', ...
    'Position', plotPos, ...
    'Color', 'none', ...
    'Box', 'off', ...
    'XAxisLocation', 'bottom', ...
    'YAxisLocation', 'left', ...
    'XColor', 'none', ...
    'YColor', cI, ...
    'XLim', [0 1.5], ...
    'YLim', [0 15]);

hold(axI, 'on');

hI = gobjects(1,3);

for k = 1:3

    hI(k) = plot(axI, ...
        charge.profile(k).time_h, ...
        charge.profile(k).current_A, ...
        'LineStyle', styles{k}, ...
        'Color', cI, ...
        'LineWidth', 1.8);

end

axI.XLim = [0 1.5];
axI.YLim = [0 15];

axI.YTick = 0:3:15;
axI.YTickLabel = [];

axI.XTick = [];
axI.XTickLabel = [];

%% 4C - Capacity Axis [%]

axQ = axes('Parent', fig, ...
    'Units', 'normalized', ...
    'Position', plotPos, ...
    'Color', 'none', ...
    'Box', 'off', ...
    'XAxisLocation', 'bottom', ...
    'YAxisLocation', 'right', ...
    'XColor', 'none', ...
    'YColor', cQ, ...
    'XLim', [0 1.5], ...
    'YLim', [0 120]);

hold(axQ, 'on');

hQ = gobjects(1,3);

for k = 1:3

    hQ(k) = plot(axQ, ...
        charge.profile(k).time_h, ...
        charge.profile(k).capacity_pct, ...
        'LineStyle', styles{k}, ...
        'Color', cQ, ...
        'LineWidth', 1.8);

end

axQ.XLim = [0 1.5];
axQ.YLim = [0 120];

axQ.YTick = 0:20:120;
axQ.XTick = [];
axQ.XTickLabel = [];

ylabel(axQ, 'Charged Capacity [%]');

%% 4D - Additional Current Scale
% Display a separate blue current scale to the
% left of the voltage scale.

I_ticks = 0:3:15;

for j = 1:numel(I_ticks)

    yNorm = plotPos(2) + ...
        plotPos(4) * I_ticks(j)/15;

    annotation(fig, 'textbox', ...
        [0.075 yNorm-0.013 0.045 0.026], ...
        'String', num2str(I_ticks(j)), ...
        'EdgeColor', 'none', ...
        'Color', cI, ...
        'HorizontalAlignment', 'right', ...
        'VerticalAlignment', 'middle', ...
        'FontSize', 10);

end

annotation(fig, 'textbox', ...
    [0.015 0.35 0.05 0.28], ...
    'String', 'Charge Current [A]', ...
    'EdgeColor', 'none', ...
    'Color', cI, ...
    'Rotation', 90, ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle', ...
    'FontSize', 11);

%% 4E - Legend
% Use a separate legend axes so all three curve
% families remain visible.

axLegend = axes('Parent', fig, ...
    'Position', [0.86 0.39 0.10 0.20], ...
    'Visible', 'off');

hold(axLegend, 'on');

legendHandles = gobjects(1,3);

for k = 1:3
    legendHandles(k) = plot(axLegend, ...
        NaN, NaN, ...
        'LineStyle', styles{k}, ...
        'Color', [0.25 0.25 0.25], ...
        'LineWidth', 2);
end

legend(axLegend, legendHandles, ...
    {'1C', '2C', '3C'}, ...
    'Location', 'northwest', ...
    'Box', 'off');

%% 5 - Data Integrity Checks

fprintf('\n=======================================\n');
fprintf(' BT02 - Charge Characteristics\n');
fprintf('=======================================\n');

allPassed = true;

for k = 1:3

    p = charge.profile(k);

    validVoltage = all(isfinite(p.voltage_V));

    validCurrent = all( ...
        isfinite(p.current_A) & p.current_A >= 0);

    validCapacity = all( ...
        isfinite(p.capacity_pct) & ...
        p.capacity_pct >= 0 & ...
        p.capacity_pct <= 100);

    monotonicCapacity = all( ...
        diff(p.capacity_pct) >= -1e-8);

    passed = validVoltage && validCurrent && ...
        validCapacity && monotonicCapacity;

    allPassed = allPassed && passed;

    if passed
        result = 'PASS';
    else
        result = 'FAIL';
    end

    fprintf('%dC profile integrity: %s\n', ...
        charge.C_rate(k), result);

end

assert(allPassed, ...
    'BT02 data integrity check failed.');

%% 6 - Save Lookup Data

scriptFolder = fileparts(mfilename('fullpath'));

if isempty(scriptFolder)
    scriptFolder = pwd;
end

outputFolder = fullfile( ...
    scriptFolder, 'Battery_Data');

if ~isfolder(outputFolder)
    mkdir(outputFolder);
end

outputFile = fullfile( ...
    outputFolder, ...
    'P45B_Charge_Characteristics.mat');

save(outputFile, 'charge');

fprintf('Data integrity: PASS\n');
fprintf('Physical validation: PENDING\n');
fprintf('Source: Approximate datasheet reconstruction\n');
fprintf('Saved: %s\n', outputFile);
fprintf('=======================================\n');
