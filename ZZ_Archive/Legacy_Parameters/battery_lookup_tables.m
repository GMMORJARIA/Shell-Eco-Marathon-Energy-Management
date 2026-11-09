
%% BT01 - Molicel P45B Battery Lookup Tables
% Warwick Eco Racing | Shell Eco-marathon 2027
% Battery Electric Urban Concept
%
% Cell: Molicel INR-21700-P45B
% Configuration: 16S2P
%
% SOURCE:
% Molicel P45B Product Datasheet
% Discharge Rate Characteristics at 23 degC
%
% IMPORTANT:
% Voltage data below are approximate values reconstructed
% visually from the manufacturer's published graph.
% They are not original numerical test measurements.
%
% The lookup represents LOADED discharge voltage.
% It must NOT be interpreted as equilibrium OCV.
%
% Different discharge currents reach the 2.5 V
% cutoff at different discharged capacities.

%% 1 - Battery Configuration

battery.lookup.Ns = 16;
battery.lookup.Np = 2;

battery.lookup.Q_cell_nominal_Ah = 4.5;

battery.lookup.Q_pack_nominal_Ah = ...
    battery.lookup.Np * battery.lookup.Q_cell_nominal_Ah;

battery.lookup.V_cell_nominal_V = 3.6;

battery.lookup.V_pack_nominal_V = ...
    battery.lookup.Ns * battery.lookup.V_cell_nominal_V;

battery.lookup.E_pack_nominal_Wh = ...
    battery.lookup.V_pack_nominal_V * ...
    battery.lookup.Q_pack_nominal_Ah;

battery.lookup.T_ref_C = 23;

%% 2 - Discharge Current Conditions

% Datasheet conditions:
% 0.2C = 0.9 A
% 1.0C = 4.5 A

battery.lookup.current_cell_A = ...
    [0.9 4.5 10 20 30 45];

battery.lookup.current_pack_A = ...
    battery.lookup.Np * battery.lookup.current_cell_A;

%% 3 - Discharged Capacity Breakpoints

% Shared capacity points for the main discharge region.
% Units: mAh per cell.

Q_common_mAh = [ ...
       0;
     100;
     250;
     500;
    1000;
    1500;
    2000;
    2500;
    3000;
    3500;
    3750;
    4000;
    4250];

%% 4 - Approximate Manufacturer Discharge Curves

% Each curve is stored separately because the
% end-of-discharge capacity depends on current.
%
% Column 1: Discharged capacity [mAh]
% Column 2: Loaded cell voltage [V]
%
% Image-derived engineering approximations.

I_A = battery.lookup.current_cell_A;

% 0.2C = 0.9 A
Q1 = [Q_common_mAh; 4500; 4600];
V1 = [ ...
    4.17;
    4.12;
    4.09;
    4.05;
    3.96;
    3.85;
    3.74;
    3.63;
    3.51;
    3.40;
    3.32;
    3.20;
    3.07;
    2.84;
    2.50];

% 1C = 4.5 A
Q2 = [Q_common_mAh; 4500; 4550];
V2 = [ ...
    4.12;
    4.05;
    4.02;
    3.98;
    3.91;
    3.81;
    3.71;
    3.61;
    3.49;
    3.37;
    3.29;
    3.16;
    3.03;
    2.79;
    2.50];

% 10 A
Q3 = [Q_common_mAh; 4500; 4530];
V3 = [ ...
    4.03;
    3.97;
    3.93;
    3.88;
    3.81;
    3.73;
    3.65;
    3.56;
    3.45;
    3.33;
    3.25;
    3.12;
    2.99;
    2.75;
    2.50];

% 20 A
Q4 = [Q_common_mAh; 4450];
V4 = [ ...
    3.94;
    3.85;
    3.81;
    3.78;
    3.71;
    3.63;
    3.55;
    3.46;
    3.37;
    3.26;
    3.18;
    3.05;
    2.90;
    2.50];

% 30 A
Q5 = [Q_common_mAh; 4400];
V5 = [ ...
    3.87;
    3.70;
    3.67;
    3.64;
    3.60;
    3.53;
    3.45;
    3.37;
    3.29;
    3.18;
    3.10;
    2.96;
    2.79;
    2.50];

% 45 A
Q6 = [Q_common_mAh; 4350];
V6 = [ ...
    3.75;
    3.56;
    3.52;
    3.49;
    3.45;
    3.40;
    3.34;
    3.27;
    3.19;
    3.08;
    2.99;
    2.84;
    2.65;
    2.50];

Q_curves = {Q1, Q2, Q3, Q4, Q5, Q6};
V_curves = {V1, V2, V3, V4, V5, V6};

%% 5 - Store Individual Discharge Curves

for k = 1:numel(I_A)

    battery.lookup.discharge(k).current_A = I_A(k);

    battery.lookup.discharge(k).capacity_mAh = ...
        Q_curves{k};

    battery.lookup.discharge(k).voltage_V = ...
        V_curves{k};

    % Nominal SOC reference, common to all curves.
    % End-of-discharge SOC may differ with current.
    battery.lookup.discharge(k).SOC = ...
        1 - Q_curves{k} / ...
        (1000 * battery.lookup.Q_cell_nominal_Ah);

end

%% 6 - Create 2-D Lookup Table

% The 2-D table uses a common capacity range.
% Exclude points beyond the earliest discharge cutoff.
%
% This table supports discharge voltage prediction
% within the measured current and capacity ranges.

battery.lookup.Q_grid_mAh = ...
    (0:50:4250)';

battery.lookup.SOC_grid = ...
    1 - battery.lookup.Q_grid_mAh / ...
    (1000 * battery.lookup.Q_cell_nominal_Ah);

battery.lookup.V_grid_cell_V = nan( ...
    numel(battery.lookup.Q_grid_mAh), ...
    numel(I_A));

for k = 1:numel(I_A)

    battery.lookup.V_grid_cell_V(:, k) = interp1( ...
        Q_curves{k}, ...
        V_curves{k}, ...
        battery.lookup.Q_grid_mAh, ...
        'pchip');

end

% Convert to ascending SOC for Simulink
battery.lookup.SOC_breakpoints = ...
    flipud(battery.lookup.SOC_grid);

battery.lookup.V_discharge_cell_V = ...
    flipud(battery.lookup.V_grid_cell_V);

battery.lookup.I_breakpoints_A = I_A;

%% 7 - Provisional ECM Parameters

% Manufacturer reference DC impedance.
% Not an experimentally validated R(SOC) map.

battery.lookup.R_cell_ref_Ohm = 0.015;

battery.lookup.R_pack_ref_Ohm = ...
    battery.lookup.Ns / battery.lookup.Np * ...
    battery.lookup.R_cell_ref_Ohm;

%% 8 - Regulatory Parameters

% Article 57: maximum 60 V by design.
% This is a regulatory limit, NOT a charge target.

battery.lookup.V_regulatory_max_V = 60.0;

% To be agreed with electronics team.
battery.lookup.V_charge_target_V = NaN;

% Charging and regenerative behaviour require
% additional validation.

battery.lookup.charge_model_validated = false;

%% 9 - Data Integrity Checks

nCurves = numel(I_A);

for k = 1:nCurves

    Q = Q_curves{k};
    V = V_curves{k};

    assert(numel(Q) == numel(V), ...
        'Capacity and voltage lengths differ.');

    assert(all(diff(Q) > 0), ...
        'Capacity must increase.');

    assert(all(isfinite(V)), ...
        'Invalid voltage data.');

    assert(all(V >= 2.5 & V <= 4.2), ...
        'Voltage outside expected range.');

    assert(abs(V(end) - 2.5) < 1e-9, ...
        'Curve must terminate at 2.5 V.');

end

assert(all(diff( ...
    battery.lookup.SOC_breakpoints) > 0), ...
    'SOC breakpoints must increase.');

assert(isequal( ...
    size(battery.lookup.V_discharge_cell_V), ...
    [numel(battery.lookup.SOC_breakpoints), nCurves]), ...
    'Incorrect 2-D lookup dimensions.');

assert(all(isfinite( ...
    battery.lookup.V_discharge_cell_V(:))), ...
    'Invalid 2-D lookup values.');

%% 10 - Plot Manufacturer-Style Curves

figure('Name', ...
    'BT01 - Molicel P45B Discharge Characteristics', ...
    'Color', 'w');

hold on
grid on
box on

curveColours = lines(nCurves);

for k = 1:nCurves

    plot( ...
        Q_curves{k}, ...
        V_curves{k}, ...
        '-', ...
        'LineWidth', 1.6, ...
        'Color', curveColours(k, :), ...
        'DisplayName', sprintf('%.1f A', I_A(k)));

end

xlabel('Discharged Capacity [mAh]');
ylabel('Loaded Cell Voltage [V]');

title('Molicel P45B - Discharge Rate Characteristics');

xlim([0 5000]);
ylim([2.5 4.5]);

xticks(0:1000:5000);
yticks(2.5:0.5:4.5);

legend('Location', 'northeast');

%% 11 - Plot 2-D Lookup Table

figure('Name', ...
    'BT01 - Battery 2-D Lookup Table', ...
    'Color', 'w');

surf( ...
    battery.lookup.I_breakpoints_A, ...
    battery.lookup.SOC_breakpoints, ...
    battery.lookup.V_discharge_cell_V);

xlabel('Cell Discharge Current [A]');
ylabel('State of Charge [-]');
zlabel('Loaded Cell Voltage [V]');

title('Molicel P45B - Discharge Voltage Lookup');

shading interp
grid on
colorbar

%% 12 - Save Results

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
    outputFolder, 'P45B_Lookup_Tables.mat');

save(outputFile, 'battery');

%% 13 - Summary

fprintf('\n========================================\n');
fprintf(' BT01 - Battery Lookup Tables\n');
fprintf('========================================\n');

fprintf('Cell: Molicel P45B\n');

fprintf('Configuration: %dS%dP\n', ...
    battery.lookup.Ns, battery.lookup.Np);

fprintf('Nominal pack voltage: %.2f V\n', ...
    battery.lookup.V_pack_nominal_V);

fprintf('Nominal pack capacity: %.2f Ah\n', ...
    battery.lookup.Q_pack_nominal_Ah);

fprintf('Nominal pack energy: %.2f Wh\n', ...
    battery.lookup.E_pack_nominal_Wh);

fprintf('Discharge curves: %d\n', nCurves);

fprintf('Lookup table dimensions: %d x %d\n', ...
    size(battery.lookup.V_discharge_cell_V));

fprintf('Reference pack resistance: %.3f Ohm\n', ...
    battery.lookup.R_pack_ref_Ohm);

fprintf('Data integrity checks: PASS\n');
fprintf('Image reconstruction: APPROXIMATE\n');

fprintf('Saved to:\n%s\n', outputFile);

fprintf('========================================\n');
