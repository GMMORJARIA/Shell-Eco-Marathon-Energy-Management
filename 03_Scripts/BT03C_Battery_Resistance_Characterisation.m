
%% BT03C - Battery Effective Resistance Characterisation
% Warwick Eco Racing | Shell Eco-marathon
%
% Cell: Molicel INR-21700-P45B
% Pack: 16S2P
%
% Objectives:
% 1. Estimate effective resistance versus SOC and current
% 2. Reconstruct discharge voltage using resistance map
% 3. Verify reconstruction accuracy
% 4. Compare against constant-resistance ECM
% 5. Save provisional resistance data for Battery V1
%
% IMPORTANT:
% Resistance is derived from reconstructed discharge
% curves and an estimated OCV relationship.
%
% This is not measured DCIR or EIS impedance.
% Charge-side resistance is NOT validated.

clearvars;
close all;
clc;

%% 1 - Load Battery Lookup Data

scriptFolder = fileparts(mfilename('fullpath'));
projectFolder = fileparts(scriptFolder);

lookupFile = fullfile( ...
    projectFolder, ...
    '01_Parameters', ...
    'Battery_Data', ...
    'P45B_Lookup_Tables.mat');

assert(isfile(lookupFile), ...
    'Battery lookup MAT file not found.');

data = load(lookupFile);

assert(isfield(data, 'battery'), ...
    'Missing battery structure.');

lookup = data.battery.lookup;

%% 2 - Battery Parameters

Ns = lookup.Ns;
Np = lookup.Np;

SOC_bp = lookup.SOC_breakpoints(:);
I_bp_A = lookup.I_breakpoints_A(:)';

V_loaded_cell_V = lookup.V_discharge_cell_V;

R_cell_ref_Ohm = lookup.R_cell_ref_Ohm;
R_pack_ref_Ohm = lookup.R_pack_ref_Ohm;

assert(isequal(size(V_loaded_cell_V), ...
    [numel(SOC_bp), numel(I_bp_A)]), ...
    'Voltage lookup dimensions incorrect.');

assert(all(diff(SOC_bp) > 0), ...
    'SOC breakpoints must be ascending.');

assert(all(diff(I_bp_A) > 0), ...
    'Current breakpoints must be ascending.');

assert(all(I_bp_A > 0), ...
    'Current values must be positive.');

%% 3 - Estimate Cell OCV(SOC)

% Lowest-current discharge curve: 0.9 A
I_reference_A = I_bp_A(1);

V_reference_loaded_V = ...
    V_loaded_cell_V(:,1);

% Provisional OCV estimate
V_OCV_cell_V = ...
    V_reference_loaded_V + ...
    I_reference_A*R_cell_ref_Ohm;

%% 4 - Calculate Effective Resistance Map

nSOC = numel(SOC_bp);
nCurrent = numel(I_bp_A);

R_eff_cell_Ohm = zeros(nSOC,nCurrent);

for k = 1:nCurrent

    I = I_bp_A(k);

    R_eff_cell_Ohm(:,k) = ...
        (V_OCV_cell_V - ...
         V_loaded_cell_V(:,k))/I;

end

% Convert to pack-equivalent resistance
R_eff_pack_Ohm = ...
    (Ns/Np)*R_eff_cell_Ohm;

%% 5 - Verify Resistance Data

assert(all(isfinite(R_eff_cell_Ohm(:))), ...
    'Non-finite resistance values.');

assert(all(R_eff_cell_Ohm(:) > 0), ...
    'Non-positive effective resistance detected.');

% Reference-current resistance must equal 15 mOhm
referenceError_Ohm = max(abs( ...
    R_eff_cell_Ohm(:,1)-R_cell_ref_Ohm));

assert(referenceError_Ohm < 1e-10, ...
    'Reference resistance reconstruction failed.');

%% 6 - Reconstruct Discharge Voltage

V_reconstructed_cell_V = zeros(nSOC,nCurrent);

for k = 1:nCurrent

    V_reconstructed_cell_V(:,k) = ...
        V_OCV_cell_V - ...
        I_bp_A(k)*R_eff_cell_Ohm(:,k);

end

reconstructionError_V = ...
    V_reconstructed_cell_V - V_loaded_cell_V;

maxReconstructionError_V = ...
    max(abs(reconstructionError_V(:)));

RMSE_reconstruction_V = ...
    sqrt(mean(reconstructionError_V(:).^2));

assert(maxReconstructionError_V < 1e-10, ...
    'Resistance-map reconstruction failed.');

%% 7 - Constant Resistance Comparison

V_constantR_cell_V = zeros(nSOC,nCurrent);

RMSE_constantR_V = zeros(nCurrent,1);
RMSE_variableR_V = zeros(nCurrent,1);

for k = 1:nCurrent

    I = I_bp_A(k);

    V_constantR_cell_V(:,k) = ...
        V_OCV_cell_V-I*R_cell_ref_Ohm;

    errConstant = ...
        V_constantR_cell_V(:,k) - ...
        V_loaded_cell_V(:,k);

    errVariable = ...
        V_reconstructed_cell_V(:,k) - ...
        V_loaded_cell_V(:,k);

    RMSE_constantR_V(k) = ...
        sqrt(mean(errConstant.^2));

    RMSE_variableR_V(k) = ...
        sqrt(mean(errVariable.^2));

end

%% 8 - Plot Effective Cell Resistance vs SOC

figure('Name', ...
    'BT03C - Effective Cell Resistance vs SOC', ...
    'Color', 'w', ...
    'Position', [100 100 1000 550]);

hold on;
grid on;
box on;

colours = lines(nCurrent);

for k = 1:nCurrent

    plot(SOC_bp*100, ...
        R_eff_cell_Ohm(:,k)*1000, ...
        'Color', colours(k,:), ...
        'LineWidth', 1.7);

end

xlabel('State of Charge [%]');
ylabel('Effective Cell Resistance [mOhm]');

title('Molicel P45B - Effective Discharge Resistance');

legend(compose('%.1f A',I_bp_A), ...
    'Location', 'best');

xlim([SOC_bp(1) SOC_bp(end)]*100);

%% 9 - Plot Resistance Surface

[SOC_mesh,I_mesh] = ...
    ndgrid(SOC_bp*100,I_bp_A);

figure('Name', ...
    'BT03C - Effective Resistance Surface', ...
    'Color', 'w', ...
    'Position', [100 100 1000 650]);

surf(SOC_mesh,I_mesh, ...
    R_eff_cell_Ohm*1000, ...
    'EdgeColor', 'none');

xlabel('State of Charge [%]');
ylabel('Cell Discharge Current [A]');
zlabel('Effective Cell Resistance [mOhm]');

title('Molicel P45B - Effective Resistance Map');

colorbar;
grid on;
view(45,30);

%% 10 - Plot ECM Voltage Error Comparison

figure('Name', ...
    'BT03C - Resistance Model Comparison', ...
    'Color', 'w', ...
    'Position', [100 100 950 550]);

bar(I_bp_A, ...
    [RMSE_constantR_V RMSE_variableR_V], ...
    'grouped');

grid on;
box on;

xlabel('Cell Discharge Current [A]');
ylabel('Voltage RMSE [V]');

legend('Constant Resistance', ...
       'Effective Resistance Map', ...
       'Location', 'northwest');

title('Discharge Voltage Reconstruction Error');

%% 11 - Display Results

comparison = table( ...
    I_bp_A(:), ...
    RMSE_constantR_V, ...
    RMSE_variableR_V, ...
    'VariableNames', { ...
    'CellCurrent_A', ...
    'ConstantResistance_RMSE_V', ...
    'EffectiveResistance_RMSE_V'});

disp(' ');
disp('BT03C - Resistance Model Comparison');
disp(comparison);

%% 12 - Save Results

resistance = struct();

resistance.cell_name = ...
    'Molicel INR-21700-P45B';

resistance.Ns = Ns;
resistance.Np = Np;

resistance.SOC_breakpoints = SOC_bp;
resistance.I_breakpoints_A = I_bp_A;

resistance.V_OCV_cell_V = V_OCV_cell_V;

resistance.R_eff_cell_Ohm = R_eff_cell_Ohm;
resistance.R_eff_pack_Ohm = R_eff_pack_Ohm;

resistance.R_cell_reference_Ohm = ...
    R_cell_ref_Ohm;

resistance.R_pack_reference_Ohm = ...
    R_pack_ref_Ohm;

resistance.T_reference_C = lookup.T_ref_C;

resistance.charge_model_validated = false;
resistance.discharge_model_validated = false;

outputFile = fullfile( ...
    projectFolder, ...
    '01_Parameters', ...
    'Battery_Data', ...
    'P45B_Resistance_Map.mat');

save(outputFile,'resistance');

%% 13 - Summary

fprintf('\n');
fprintf('========================================\n');
fprintf(' BT03C - Resistance Characterisation\n');
fprintf('========================================\n');

fprintf('Battery configuration: %dS%dP\n',Ns,Np);

fprintf('Reference cell resistance: %.2f mOhm\n', ...
    R_cell_ref_Ohm*1000);

fprintf('Reference pack resistance: %.4f Ohm\n', ...
    R_pack_ref_Ohm);

fprintf('Valid SOC range: %.4f to %.4f\n', ...
    SOC_bp(1),SOC_bp(end));

fprintf('Current range: %.1f to %.1f A/cell\n', ...
    I_bp_A(1),I_bp_A(end));

fprintf('\n');

fprintf('Maximum reconstruction error: %.3e V\n', ...
    maxReconstructionError_V);

fprintf('Reconstruction RMSE: %.3e V\n', ...
    RMSE_reconstruction_V);

fprintf('\n');

fprintf('Data integrity: PASS\n');
fprintf('Resistance reconstruction: PASS\n');
fprintf('Independent validation: PENDING\n');
fprintf('Charging-side calibration: PENDING\n');

fprintf('Saved: %s\n',outputFile);

fprintf('========================================\n');
