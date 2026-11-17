
%% BT03B - SOC-Dependent Bidirectional Battery Model
% Warwick Eco Racing | Shell Eco-marathon
%
% Battery: Molicel INR-21700-P45B
% Configuration: 16S2P
%
% Purpose:
% 1. Estimate OCV(SOC) from low-current discharge data
% 2. Calculate terminal voltage and current
% 3. Verify discharge and regenerative charging
% 4. Verify electrical power conservation
% 5. Compare ECM against reconstructed discharge data
%
% Sign convention:
%   P > 0 : Discharge [W]
%   P < 0 : Regenerative charging [W]
%   I > 0 : Discharge [A]
%   I < 0 : Charging [A]
%
% MODEL LIMITATIONS:
% - OCV is estimated, not measured.
% - Resistance is constant at the reference value.
% - Temperature is fixed at 23 degC.
% - Charge-side behaviour is provisional.
% - BMS voltage/current limits are not yet implemented.
% - This is not a full dynamic SOC simulation.

clearvars;
close all;
clc;

%% 1 - Load Existing Battery Lookup Data

scriptFolder = fileparts(mfilename('fullpath'));

projectFolder = fileparts(scriptFolder);

lookupFile = fullfile( ...
    projectFolder, ...
    '01_Parameters', ...
    'Battery_Data', ...
    'P45B_Lookup_Tables.mat');

assert(isfile(lookupFile), ...
    'P45B_Lookup_Tables.mat not found.');

data = load(lookupFile);

assert(isfield(data, 'battery'), ...
    'MAT file must contain battery structure.');

assert(isfield(data.battery, 'lookup'), ...
    'Battery lookup structure missing.');

lookup = data.battery.lookup;

fprintf('\nLoaded battery lookup data successfully.\n');

%% 2 - Battery Parameters

Ns = lookup.Ns;
Np = lookup.Np;

Q_cell_Ah = lookup.Q_cell_nominal_Ah;
Q_pack_Ah = lookup.Q_pack_nominal_Ah;

R_cell_Ohm = lookup.R_cell_ref_Ohm;
R_pack_Ohm = lookup.R_pack_ref_Ohm;

T_ref_C = lookup.T_ref_C;

SOC_bp = lookup.SOC_breakpoints(:);
I_bp_A = lookup.I_breakpoints_A(:);

V_loaded_cell_V = lookup.V_discharge_cell_V;

assert(all(diff(SOC_bp) > 0), ...
    'SOC breakpoints must be ascending.');

assert(all(diff(I_bp_A) > 0), ...
    'Current breakpoints must be ascending.');

assert(isequal(size(V_loaded_cell_V), ...
    [numel(SOC_bp), numel(I_bp_A)]), ...
    'Discharge lookup dimensions are incorrect.');

%% 3 - Estimate OCV(SOC)

% Lowest-current discharge curve
I_reference_A = I_bp_A(1);

V_reference_loaded_V = ...
    V_loaded_cell_V(:,1);

% Approximate removal of ohmic voltage drop
V_OCV_cell_V = ...
    V_reference_loaded_V + ...
    I_reference_A * R_cell_Ohm;

% Pack-level estimated OCV
V_OCV_pack_V = Ns * V_OCV_cell_V;

% Valid lookup SOC range
SOC_min = SOC_bp(1);
SOC_max = SOC_bp(end);

fprintf('Valid SOC range: %.4f to %.4f [-]\n', ...
    SOC_min, SOC_max);

%% 4 - Define Test Conditions

SOC_test = [0.20 0.50 0.80];

P_test_W = [ ...
     100;
     300;
       0;
    -100;
    -300];

nSOC = numel(SOC_test);
nPower = numel(P_test_W);

nCases = nSOC*nPower;

SOC_results = zeros(nCases,1);
P_request_results_W = zeros(nCases,1);

OCV_results_V = zeros(nCases,1);
I_results_A = zeros(nCases,1);
V_terminal_results_V = zeros(nCases,1);

P_actual_results_W = zeros(nCases,1);
P_loss_results_W = zeros(nCases,1);
P_chemical_results_W = zeros(nCases,1);
P_residual_results_W = zeros(nCases,1);

%% 5 - Solve SOC-Dependent Electrical Model

row = 0;

for s = 1:nSOC

    SOC = SOC_test(s);

    assert(SOC >= SOC_min && SOC <= SOC_max, ...
        'Test SOC outside lookup range.');

    V_OCV_cell = interp1( ...
        SOC_bp, V_OCV_cell_V, ...
        SOC, 'pchip');

    V_OCV_pack = Ns*V_OCV_cell;

    for p = 1:nPower

        row = row+1;

        P_request = P_test_W(p);

        discriminant = ...
            V_OCV_pack^2 - ...
            4*R_pack_Ohm*P_request;

        assert(discriminant >= 0, ...
            'Requested discharge power infeasible.');

        % Physical low-current solution
        I_battery = ...
            (2*P_request) / ...
            (V_OCV_pack + sqrt(discriminant));

        V_terminal = ...
            V_OCV_pack - I_battery*R_pack_Ohm;

        P_actual = V_terminal*I_battery;

        P_loss = I_battery^2*R_pack_Ohm;

        P_chemical = V_OCV_pack*I_battery;

        P_residual = ...
            P_chemical-P_actual-P_loss;

        SOC_results(row) = SOC;
        P_request_results_W(row) = P_request;

        OCV_results_V(row) = V_OCV_pack;
        I_results_A(row) = I_battery;
        V_terminal_results_V(row) = V_terminal;

        P_actual_results_W(row) = P_actual;
        P_loss_results_W(row) = P_loss;
        P_chemical_results_W(row) = P_chemical;
        P_residual_results_W(row) = P_residual;

    end
end

%% 6 - Electrical Verification

maxPowerResidual_W = ...
    max(abs(P_residual_results_W));

maxRequestError_W = ...
    max(abs(P_actual_results_W - ...
            P_request_results_W));

assert(maxPowerResidual_W < 1e-8, ...
    'Electrical power conservation FAILED.');

assert(maxRequestError_W < 1e-8, ...
    'Requested terminal power verification FAILED.');

assert(all(I_results_A( ...
    P_request_results_W > 0) > 0), ...
    'Discharge current sign FAILED.');

assert(all(I_results_A( ...
    P_request_results_W < 0) < 0), ...
    'Regenerative current sign FAILED.');

assert(all(V_terminal_results_V( ...
    P_request_results_W > 0) < ...
    OCV_results_V(P_request_results_W > 0)), ...
    'Discharge voltage response FAILED.');

assert(all(V_terminal_results_V( ...
    P_request_results_W < 0) > ...
    OCV_results_V(P_request_results_W < 0)), ...
    'Regenerative voltage response FAILED.');

%% 7 - Compare ECM Against Discharge Lookup

% For each manufacturer reference current:
%
% V_ECM = V_OCV(SOC) - I*R
%
% Compare against reconstructed loaded-voltage curves.

nCurrent = numel(I_bp_A);

V_ECM_cell_V = zeros( ...
    numel(SOC_bp), nCurrent);

RMSE_V = zeros(nCurrent,1);
maxError_V = zeros(nCurrent,1);

for k = 1:nCurrent

    I = I_bp_A(k);

    V_ECM_cell_V(:,k) = ...
        V_OCV_cell_V - I*R_cell_Ohm;

    error_V = ...
        V_ECM_cell_V(:,k) - ...
        V_loaded_cell_V(:,k);

    RMSE_V(k) = sqrt(mean(error_V.^2));

    maxError_V(k) = max(abs(error_V));

end

comparison = table( ...
    I_bp_A, ...
    RMSE_V, ...
    maxError_V, ...
    'VariableNames', { ...
    'CellCurrent_A', ...
    'RMSE_V', ...
    'MaximumError_V'});

%% 8 - Display Electrical Test Results

results = table( ...
    SOC_results, ...
    P_request_results_W, ...
    OCV_results_V, ...
    I_results_A, ...
    V_terminal_results_V, ...
    P_loss_results_W, ...
    P_residual_results_W, ...
    'VariableNames', { ...
    'SOC', ...
    'RequestedPower_W', ...
    'PackOCV_V', ...
    'BatteryCurrent_A', ...
    'TerminalVoltage_V', ...
    'ResistiveLoss_W', ...
    'PowerResidual_W'});

disp(' ');
disp('BT03B - Electrical Test Results');
disp(results);

disp(' ');
disp('BT03B - Discharge Lookup Comparison');
disp(comparison);

%% 9 - Plot Estimated OCV Against SOC

figure('Name', ...
    'BT03B - Estimated OCV vs SOC', ...
    'Color', 'w');

plot(SOC_bp*100, ...
    V_OCV_cell_V, ...
    'k-', 'LineWidth', 2);

grid on;
box on;

xlabel('State of Charge [%]');
ylabel('Estimated Cell OCV [V]');

title('Molicel P45B - Estimated OCV vs SOC');

xlim([SOC_min SOC_max]*100);

%% 10 - Plot ECM vs Reconstructed Discharge Data

figure('Name', ...
    'BT03B - ECM Discharge Comparison', ...
    'Color', 'w');

tiledlayout(2,1);

nexttile;
hold on;
grid on;
box on;

colours = lines(nCurrent);

for k = 1:nCurrent

    plot(SOC_bp*100, ...
        V_loaded_cell_V(:,k), ...
        '-', ...
        'Color', colours(k,:), ...
        'LineWidth', 1.5);

    plot(SOC_bp*100, ...
        V_ECM_cell_V(:,k), ...
        '--', ...
        'Color', colours(k,:), ...
        'LineWidth', 1.3);

end

xlabel('SOC [%]');
ylabel('Cell Voltage [V]');

title('Reconstructed Data (Solid) vs ECM (Dashed)');

nexttile;

bar(I_bp_A, RMSE_V);

grid on;
box on;

xlabel('Cell Discharge Current [A]');
ylabel('Voltage RMSE [V]');

title('ECM Error Relative to Reconstructed Curves');

%% 11 - Summary

fprintf('\n');
fprintf('========================================\n');
fprintf(' BT03B - SOC-Dependent Battery Test\n');
fprintf('========================================\n');

fprintf('Battery configuration: %dS%dP\n', ...
    Ns, Np);

fprintf('Reference temperature: %.1f C\n', ...
    T_ref_C);

fprintf('Pack capacity: %.2f Ah\n', ...
    Q_pack_Ah);

fprintf('Pack resistance: %.4f Ohm\n', ...
    R_pack_Ohm);

fprintf('Valid SOC range: %.4f to %.4f\n', ...
    SOC_min, SOC_max);

fprintf('\n');

fprintf('Maximum power residual: %.3e W\n', ...
    maxPowerResidual_W);

fprintf('Maximum requested power error: %.3e W\n', ...
    maxRequestError_W);

fprintf('Electrical power balance: PASS\n');
fprintf('Requested power consistency: PASS\n');
fprintf('Discharge behaviour: PASS\n');
fprintf('Regenerative behaviour: PASS\n');

fprintf('\n');

fprintf('Maximum discharge-curve RMSE: %.4f V\n', ...
    max(RMSE_V));

fprintf('Discharge model calibration: PROVISIONAL\n');
fprintf('Charge-side validation: PENDING\n');
fprintf('BMS limits: NOT YET IMPLEMENTED\n');

fprintf('========================================\n');
