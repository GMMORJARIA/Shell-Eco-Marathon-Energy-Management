
%% ============================================================
% PT02 - ELECTRIC MOTOR VERIFICATION
% Warwick Eco Racing | Shell Eco-marathon BEV
% =============================================================
%
% Model: Test_PT02_Electric_Motor.slx
%
% Computational verification only.
%
% Motor selection is controlled exclusively by:
% WER_02_Powertrain_Parameters.m
%
% Units:
% Torque                 [N*m]
% Angular speed          [rad/s]
% Rotational speed       [rpm]
% Mechanical power       [W]
% Electrical power       [W]
% Efficiency             [-]
% Operating-limit flag   [-]

clearvars;
clc;
close all;

%% 1. INITIALISE PARAMETERS

initialise_parameters("test");

model_name = 'Test_PT02_Electric_Motor';
load_system(model_name);

motor_id = powertrain.motor.selected_id;
motor_name = string(powertrain.motor.active.name);

fprintf('\n========================================\n');
fprintf('PT02 ELECTRIC MOTOR VERIFICATION\n');
fprintf('========================================\n');
fprintf('Selected motor ID: %d\n',motor_id);
fprintf('Active motor: %s\n',motor_name);

%% RESULTS DIRECTORY - REPOSITORY ROOT

% Find the location of this script
script_path = mfilename('fullpath');

% Parent directory: 03_Scripts
scripts_dir = fileparts(script_path);

% Parent directory: repository root
repo_root = fileparts(scripts_dir);

% Save PT02 results in the existing Powertrain folder
results_dir = fullfile( ...
    repo_root, ...
    '05_Results', ...
    'Powertrain', ...
    'Electric_Motor');

% Create the PT02 subfolder if required
if ~exist(results_dir,'dir')
    mkdir(results_dir);
end


%% 2. DEFINE TEST CASES

% Each test is performed on the currently selected motor.

rpm_to_rad = 2*pi/60; % [(rad/s)/rpm]

test_names = [
    "PTM01_Baseline"
    "PTM02_Zero_Torque"
    "PTM03_Torque_Limit"
    "PTM04_Low_Speed"
    "PTM05_High_Speed"
    "PTM06_Power_Balance"
];

torque_demands = [
    0.5
    0.0
    10.0
    0.5
    0.5
    0.7
]; % [N*m]

speed_rpm = [
    4500
    4500
    5000
    1500
    8500
    6000
]; % [rpm]

speed_rad = speed_rpm*rpm_to_rad; % [rad/s]

n_tests = numel(test_names);

%% 3. VERIFICATION TOLERANCES

tol_torque = 1e-5; % [N*m]
tol_power  = 1e-3; % [W]
tol_eta    = 1e-5; % [-]
tol_sat    = 1e-6; % [N*m]

%% 4. ALLOCATE RESULTS

pass_results = false(n_tests,1);

actual_torque = nan(n_tests,1);
mechanical_power = nan(n_tests,1);
electrical_power = nan(n_tests,1);
efficiency = nan(n_tests,1);
operating_flag = nan(n_tests,1);

torque_errors = nan(n_tests,1);
mechanical_errors = nan(n_tests,1);
efficiency_errors = nan(n_tests,1);
electrical_errors = nan(n_tests,1);

%% 5. RUN VERIFICATION

for k = 1:n_tests

    fprintf('\n----------------------------------------\n');
    fprintf('%s\n',test_names(k));
    fprintf('----------------------------------------\n');

    T_demand = torque_demands(k); % [N*m]
    omega = speed_rad(k);        % [rad/s]
    n_rpm = speed_rpm(k);        % [rpm]

    % Update test inputs
    PT02.motor_torque_demand = T_demand;
    PT02.motor_speed = omega;

    % Run harness
    out = sim(model_name,'StopTime','1');

    % Extract outputs
    T_actual = out.PT02_Motor_Torque_Actual.Data(end);
    P_mech = out.PT02_Mechanical_Power.Data(end);
    eta = out.PT02_Motor_Efficiency.Data(end);
    P_elec = out.PT02_Electrical_Power.Data(end);

    flag = double( ...
        out.PT02_Operating_Limit_Flag.Data(end));

    %% 5.1 EXPECTED TORQUE LIMIT

    speed_bp = powertrain.motor.lookup.speed_bp;
    power_bp = powertrain.motor.lookup.power_limit;

    % IMPORTANT:
    % Full-load lookup breakpoints are in rpm.

    n_clipped = min(max(n_rpm,min(speed_bp)), ...
        max(speed_bp)); % [rpm]

    P_limit_expected = interp1( ...
        speed_bp, ...
        power_bp, ...
        n_clipped, ...
        'linear'); % [W]

    % Torque calculation uses rad/s.
    omega_safe = max(omega,1); % [rad/s]

    T_limit_expected = ...
        P_limit_expected/omega_safe; % [N*m]

    T_expected = min( ...
        max(T_demand,0), ...
        T_limit_expected); % [N*m]

    %% 5.2 EXPECTED MECHANICAL POWER

    P_mech_expected = T_expected*omega; % [W]

%% 5.3 EXPECTED EFFICIENCY

eff_speed_bp = ...
    powertrain.motor.lookup.eff_speed_bp;

eff_power_bp = ...
    powertrain.motor.lookup.eff_power_bp;

n_eff = min(max(n_rpm,min(eff_speed_bp)), ...
    max(eff_speed_bp)); % [rpm]

P_eff = min(max(P_mech_expected,min(eff_power_bp)), ...
    max(eff_power_bp)); % [W]

eta_expected = interp2( ...
    eff_power_bp, ...
    eff_speed_bp, ...
    powertrain.motor.lookup.eff_table_sim, ...
    P_eff, ...
    n_eff, ...
    'linear'); % [-]

    %% 5.4 EXPECTED ELECTRICAL POWER

    P_elec_expected = ...
        P_mech_expected/eta_expected; % [W]

    %% 5.5 EXPECTED OPERATING LIMIT

    below_speed = n_rpm < min(eff_speed_bp);
    above_speed = n_rpm > max(eff_speed_bp);

    torque_saturated = ...
        abs(T_demand-T_expected) > tol_sat;

    % Determine the validity-mask cell using
    % lower-breakpoint indexing (Flat interpolation).

    i_speed = find(eff_speed_bp <= n_eff,1,'last');
    i_power = find(eff_power_bp <= P_eff,1,'last');

    i_speed = min(i_speed,numel(eff_speed_bp));
    i_power = min(i_power,numel(eff_power_bp));

    valid_data = logical( ...
        powertrain.motor.lookup.eff_valid_mask( ...
        i_speed,i_power));

    invalid_data = ~valid_data;

    expected_flag = double( ...
        below_speed || ...
        above_speed || ...
        torque_saturated || ...
        invalid_data);

    %% 5.6 CALCULATE ERRORS

    torque_error = abs(T_actual-T_expected);
    mech_error = abs(P_mech-P_mech_expected);
    eta_error = abs(eta-eta_expected);
    elec_error = abs(P_elec-P_elec_expected);

    flag_pass = flag == expected_flag;

    pass_results(k) = ...
        isfinite(T_actual) && ...
        isfinite(P_mech) && ...
        isfinite(eta) && ...
        isfinite(P_elec) && ...
        torque_error <= tol_torque && ...
        mech_error <= tol_power && ...
        eta_error <= tol_eta && ...
        elec_error <= tol_power && ...
        flag_pass;

    %% 5.7 STORE RESULTS

    actual_torque(k) = T_actual;
    mechanical_power(k) = P_mech;
    electrical_power(k) = P_elec;
    efficiency(k) = eta;
    operating_flag(k) = flag;

    torque_errors(k) = torque_error;
    mechanical_errors(k) = mech_error;
    efficiency_errors(k) = eta_error;
    electrical_errors(k) = elec_error;

    %% 5.8 PRINT RESULTS

    fprintf('Speed:              %.2f rpm\n',n_rpm);
    fprintf('Torque demand:      %.4f N*m\n',T_demand);
    fprintf('Actual torque:      %.6f N*m\n',T_actual);
    fprintf('Expected torque:    %.6f N*m\n',T_expected);
    fprintf('Mechanical power:   %.6f W\n',P_mech);
    fprintf('Motor efficiency:   %.4f %%\n',eta*100);
    fprintf('Electrical power:   %.6f W\n',P_elec);

    fprintf('Operating flag:     %d [-]\n',flag);
    fprintf('Expected flag:      %d [-]\n',expected_flag);

    fprintf('Torque error:       %.3e N*m\n',torque_error);
    fprintf('Mechanical error:   %.3e W\n',mech_error);
    fprintf('Efficiency error:   %.3e [-]\n',eta_error);
    fprintf('Electrical error:   %.3e W\n',elec_error);

    if pass_results(k)
        fprintf('RESULT: PASS\n');
    else
        fprintf('RESULT: FAIL\n');
    end

end

%% 6. SUMMARY

fprintf('\n========================================\n');
fprintf('PT02 VERIFICATION SUMMARY\n');
fprintf('========================================\n');

for k = 1:n_tests

    if pass_results(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s : %s\n',test_names(k),status);

end

fprintf('\nTests passed: %d / %d\n', ...
    nnz(pass_results),n_tests);

if all(pass_results)
    fprintf('OVERALL RESULT: PASS\n');
else
    fprintf('OVERALL RESULT: FAIL\n');
end

%% 7. SAVE RESULTS

results_table = table( ...
    test_names, ...
    repmat(motor_name,n_tests,1), ...
    speed_rpm, ...
    torque_demands, ...
    actual_torque, ...
    mechanical_power, ...
    efficiency, ...
    electrical_power, ...
    operating_flag, ...
    torque_errors, ...
    mechanical_errors, ...
    efficiency_errors, ...
    electrical_errors, ...
    pass_results, ...
    'VariableNames', { ...
    'Test', ...
    'Motor', ...
    'Speed_rpm', ...
    'Torque_Demand_Nm', ...
    'Actual_Torque_Nm', ...
    'Mechanical_Power_W', ...
    'Efficiency', ...
    'Electrical_Power_W', ...
    'Operating_Limit_Flag', ...
    'Torque_Error_Nm', ...
    'Mechanical_Error_W', ...
    'Efficiency_Error', ...
    'Electrical_Error_W', ...
    'Pass'});

filename = sprintf( ...
    'PT02_Verification_Motor_%d.csv',motor_id);

output_file = fullfile(results_dir,filename);

writetable(results_table,output_file);

fprintf('\nResults saved to:\n%s\n',output_file);

%% ============================================================
% 8. PT02 VERIFICATION FIGURES
% =============================================================
%
% Figures are generated for the currently selected motor.
%
% Data sources:
%   - Manufacturer-derived lookup tables
%   - Simulink verification results
%
% IMPORTANT:
%   Generator-derived characteristics are preliminary
%   references, not experimentally validated motor data.

figures_dir = fullfile(results_dir,'Figures');

if ~exist(figures_dir,'dir')
    mkdir(figures_dir);
end

motor_tag = sprintf('Motor_%d',motor_id);

%% F01 - FULL-LOAD POWER AND TORQUE ENVELOPES

speed_bp = powertrain.motor.lookup.speed_bp; % [rpm]
power_bp = powertrain.motor.lookup.power_limit; % [W]

omega_bp = speed_bp*2*pi/60; % [rad/s]
torque_bp = power_bp./omega_bp; % [N*m]

fig = figure('Color','w','Position',[100 100 900 550]);

yyaxis left
plot(speed_bp,power_bp,'LineWidth',2);
ylabel('Full-load reference power [W]');

yyaxis right
plot(speed_bp,torque_bp,'LineWidth',2);
ylabel('Calculated torque limit [N*m]');

xlabel('Motor speed [rpm]');
title(sprintf('PT02 - %s: Reference Operating Envelope', ...
    motor_name));

grid on
box on

exportgraphics(fig,fullfile(figures_dir, ...
    sprintf('PT02_F01_Envelope_%s.png',motor_tag)), ...
    'Resolution',300);


%% F02 - EFFICIENCY MAP WITH UNSUPPORTED REGIONS MASKED

speed_grid = powertrain.motor.lookup.eff_speed_bp; % [rpm]
power_grid = powertrain.motor.lookup.eff_power_bp; % [W]

eta_map = powertrain.motor.lookup.eff_table_sim; % [-]
valid_mask = logical( ...
    powertrain.motor.lookup.eff_valid_mask);

% Mask unsupported regions before plotting.
eta_display = eta_map;
eta_display(~valid_mask) = NaN;

fig = figure('Color','w','Position',[100 100 900 550]);

contourf(speed_grid,power_grid, ...
    100*eta_display',20,'LineColor','none');

cb = colorbar;
cb.Label.String = 'Motor efficiency [%]';

xlabel('Motor speed [rpm]');
ylabel('Mechanical power [W]');

title(sprintf('PT02 - %s: Efficiency Reference Map', ...
    motor_name));

grid on
box on

exportgraphics(fig,fullfile(figures_dir, ...
    sprintf('PT02_F02_Efficiency_%s.png',motor_tag)), ...
    'Resolution',300);


%% F03 - VERIFICATION TORQUE RESULTS

fig = figure('Color','w','Position',[100 100 900 550]);

plot(speed_rpm,torque_demands,'o', ...
    'MarkerSize',8,'LineWidth',1.5);
hold on

plot(speed_rpm,actual_torque,'x', ...
    'MarkerSize',10,'LineWidth',2);

xlabel('Motor speed [rpm]');
ylabel('Motor torque [N*m]');

title(sprintf('PT02 - %s: Torque Verification', ...
    motor_name));

legend('Demanded torque','Actual torque', ...
    'Location','best');

grid on
box on

exportgraphics(fig,fullfile(figures_dir, ...
    sprintf('PT02_F03_Torque_%s.png',motor_tag)), ...
    'Resolution',300);

%% F04 - MECHANICAL AND ELECTRICAL POWER

fig = figure('Color','w','Position',[100 100 900 550]);

plot(speed_rpm,mechanical_power,'o', ...
    'MarkerSize',8,'LineWidth',1.5);
hold on

plot(speed_rpm,electrical_power,'s', ...
    'MarkerSize',8,'LineWidth',1.5);

xlabel('Motor speed [rpm]');
ylabel('Power [W]');

title(sprintf('PT02 - %s: Power Verification', ...
    motor_name));

legend('Mechanical power','Electrical power', ...
    'Location','best');

grid on
box on

exportgraphics(fig,fullfile(figures_dir, ...
    sprintf('PT02_F04_Power_%s.png',motor_tag)), ...
    'Resolution',300);

%% F05 - NUMERICAL VERIFICATION ERRORS

fig = figure('Color','w','Position',[100 100 900 550]);

error_matrix = [
    torque_errors./tol_torque, ...
    mechanical_errors./tol_power, ...
    efficiency_errors./tol_eta, ...
    electrical_errors./tol_power
];

bar(error_matrix);

yline(1,'--','Verification tolerance', ...
    'LineWidth',1.5);

xlabel('Verification test');
ylabel('Error / tolerance [-]');

xticks(1:n_tests);
xticklabels(test_names);
xtickangle(30);

legend( ...
    'Torque', ...
    'Mechanical power', ...
    'Efficiency', ...
    'Electrical power', ...
    'Location','best');

title(sprintf('PT02 - %s: Normalised Verification Errors', ...
    motor_name));

grid on
box on

exportgraphics(fig,fullfile(figures_dir, ...
    sprintf('PT02_F05_Errors_%s.png',motor_tag)), ...
    'Resolution',300);

savefig(fig,fullfile(figures_dir, ...
    sprintf('PT02_F05_Errors_%s.fig',motor_tag)));

fprintf('\n========================================\n');
fprintf('PT02 FIGURES GENERATED\n');
fprintf('========================================\n');
fprintf('Motor: %s\n',motor_name);
fprintf('Figures saved to:\n%s\n',figures_dir);
