
%% WARWICK ECO RACING - PT01 CHAIN DRIVE VALIDATION
% Model: Test_PT01_Chain_Drive.slx
% Tests: PTD01-PTD05
%
% Units: SI unless otherwise stated.
% Scope: Positive driving torque only (no regeneration).

clearvars;
clc;

%% 1. INITIALISATION

initialise_parameters("test");

model_name = 'Test_PT01_Chain_Drive';
load_system(model_name);

% Locate repository root from this script's directory
script_dir = fileparts(mfilename('fullpath'));
repo_root = fileparts(script_dir);

results_dir = fullfile(repo_root, ...
    '05_Results', 'Powertrain', 'Chain_Drive');

if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

% Preserve original parameter values
baseline_powertrain = powertrain;
baseline_PT01 = PT01;

% Numerical tolerances
tol.speed = 1e-8;       % [rad/s]
tol.torque = 1e-8;      % [N*m]
tol.force = 1e-8;       % [N]
tol.power = 1e-8;       % [W]

%% 2. TEST DEFINITIONS

tests = struct( ...
    'name', {}, ...
    'motor_torque', {}, ...
    'vehicle_velocity', {}, ...
    'motor_count', {}, ...
    'ratio', {});

tests(1) = struct( ...
    'name', 'PTD01_Baseline', ...
    'motor_torque', 2.0, ...
    'vehicle_velocity', 5.0, ...
    'motor_count', 1, ...
    'ratio', 8.0);

tests(2) = struct( ...
    'name', 'PTD02_Zero_Torque', ...
    'motor_torque', 0.0, ...
    'vehicle_velocity', 5.0, ...
    'motor_count', 1, ...
    'ratio', 8.0);

tests(3) = struct( ...
    'name', 'PTD03_Dual_Motor', ...
    'motor_torque', 2.0, ...
    'vehicle_velocity', 5.0, ...
    'motor_count', 2, ...
    'ratio', 8.0);

tests(4) = struct( ...
    'name', 'PTD04_Ratio_Sensitivity', ...
    'motor_torque', 2.0, ...
    'vehicle_velocity', 5.0, ...
    'motor_count', 1, ...
    'ratio', 5.0);

tests(5) = struct( ...
    'name', 'PTD05_Power_Balance', ...
    'motor_torque', 3.0, ...
    'vehicle_velocity', 7.0, ...
    'motor_count', 1, ...
    'ratio', 8.0);

%% 3. RUN VALIDATION TESTS

n_tests = numel(tests);
passed = false(n_tests, 1);

results = struct( ...
    'name', {}, ...
    'motor_speed', {}, ...
    'wheel_torque', {}, ...
    'tractive_force', {}, ...
    'motor_power', {}, ...
    'wheel_power', {});

for k = 1:n_tests

    tc = tests(k);

    fprintf('\nRunning %s...\n', tc.name);

    % Configure test conditions
    PT01.motor_torque = tc.motor_torque;
    PT01.vehicle_velocity = tc.vehicle_velocity;

    powertrain.configuration.motor_count = tc.motor_count;
    powertrain.transmission.ratio = tc.ratio;

    % SimulationInput applies test overrides to the simulation
    % without relying on workspace-export behaviour.
    sim_in = Simulink.SimulationInput(model_name);

    sim_in = sim_in.setVariable('PT01', PT01);
    sim_in = sim_in.setVariable('powertrain', powertrain);
    sim_in = sim_in.setVariable('vehicle', vehicle);

    sim_in = sim_in.setModelParameter('StopTime', '1');

    sim_out = sim(sim_in);

    % Extract final steady values
    omega_m = sim_out.PT01_Motor_Speed.Data(end);
    T_wheel = sim_out.PT01_Wheel_Torque.Data(end);
    F_x = sim_out.PT01_Tractive_Force.Data(end);

    %% Analytical reference

    r_w = vehicle.wheel_radius;
    eta = powertrain.transmission.efficiency;
    ratio = tc.ratio;
    N_m = tc.motor_count;
    T_m = tc.motor_torque;
    v = tc.vehicle_velocity;

    omega_expected = v / r_w * ratio;
    torque_expected = N_m * T_m * ratio * eta;
    force_expected = torque_expected / r_w;

    %% Mechanical power balance

    P_motor = N_m * T_m * omega_m;
    P_wheel = F_x * v;

    P_wheel_expected = eta * P_motor;

    %% Errors

    err.speed = abs(omega_m - omega_expected);
    err.torque = abs(T_wheel - torque_expected);
    err.force = abs(F_x - force_expected);
    err.power = abs(P_wheel - P_wheel_expected);

    passed(k) = ...
        err.speed <= tol.speed && ...
        err.torque <= tol.torque && ...
        err.force <= tol.force && ...
        err.power <= tol.power;

    fprintf('  Motor speed:       %.6f rad/s\n', omega_m);
    fprintf('  Wheel torque:      %.6f N*m\n', T_wheel);
    fprintf('  Tractive force:    %.6f N\n', F_x);
    fprintf('  Motor power:       %.6f W\n', P_motor);
    fprintf('  Wheel power:       %.6f W\n', P_wheel);

    fprintf('  Speed error:       %.3e rad/s\n', err.speed);
    fprintf('  Torque error:      %.3e N*m\n', err.torque);
    fprintf('  Force error:       %.3e N\n', err.force);
    fprintf('  Power error:       %.3e W\n', err.power);

    if passed(k)
        fprintf('%s : PASS\n', tc.name);
    else
        fprintf('%s : FAIL\n', tc.name);
    end

    %% Store results

    results(k).name = tc.name;
    results(k).motor_speed = omega_m;
    results(k).wheel_torque = T_wheel;
    results(k).tractive_force = F_x;
    results(k).motor_power = P_motor;
    results(k).wheel_power = P_wheel;

end


%% 4. GENERATE ENGINEERING VALIDATION FIGURES
% PT01 - Chain and Sprocket Drive
% All figures exported as PNG at 300 dpi.
% Analytical predictions are compared with Simulink results.

%% 4.1 GEAR RATIO SENSITIVITY

ratio_sweep = 3:0.5:10;             % Reduction ratio [-]
n_ratio = numel(ratio_sweep);

T_ref = 2.0;                       % Motor torque per motor [N*m]
v_ref = 5.0;                       % Vehicle speed [m/s]
N_ref = 1;                         % Number of motors [-]

r_w = vehicle.wheel_radius;        % Wheel radius [m]
eta = baseline_powertrain.transmission.efficiency; % [-]

omega_analytical = zeros(1,n_ratio);
omega_simulink = zeros(1,n_ratio);

force_analytical = zeros(1,n_ratio);
force_simulink = zeros(1,n_ratio);

for j = 1:n_ratio

    ratio = ratio_sweep(j);

    % Analytical predictions
    omega_analytical(j) = v_ref * ratio / r_w;

    force_analytical(j) = ...
        N_ref * T_ref * ratio * eta / r_w;

    % Simulink configuration
    PT01.motor_torque = T_ref;
    PT01.vehicle_velocity = v_ref;

    powertrain.configuration.motor_count = N_ref;
    powertrain.transmission.ratio = ratio;

    sim_in = Simulink.SimulationInput(model_name);

    sim_in = sim_in.setVariable('PT01', PT01);
    sim_in = sim_in.setVariable('powertrain', powertrain);
    sim_in = sim_in.setVariable('vehicle', vehicle);

    sim_in = sim_in.setModelParameter('StopTime','1');

    sim_out = sim(sim_in);

    omega_simulink(j) = ...
        sim_out.PT01_Motor_Speed.Data(end);

    force_simulink(j) = ...
        sim_out.PT01_Tractive_Force.Data(end);

end

% Plot motor speed
fig1 = figure('Color','w','Position',[100 100 900 550]);

plot(ratio_sweep,omega_analytical,'-', ...
    'LineWidth',1.8);
hold on;

plot(ratio_sweep,omega_simulink,'o', ...
    'MarkerSize',5,'LineWidth',1.1);

xlabel('Sprocket reduction ratio [-]');
ylabel('Motor angular speed [rad/s]');
title('PT01 - Motor Speed: Analytical vs Simulink');

legend('Analytical','Simulink','Location','northwest');
grid on;
box on;

exportgraphics(fig1, ...
    fullfile(results_dir,'PT01_Gear_Ratio_Motor_Speed.png'), ...
    'Resolution',300);

close(fig1);

% Plot tractive force
fig2 = figure('Color','w','Position',[100 100 900 550]);

plot(ratio_sweep,force_analytical,'-', ...
    'LineWidth',1.8);
hold on;

plot(ratio_sweep,force_simulink,'o', ...
    'MarkerSize',5,'LineWidth',1.1);

xlabel('Sprocket reduction ratio [-]');
ylabel('Tractive force [N]');
title('PT01 - Tractive Force: Analytical vs Simulink');

legend('Analytical','Simulink','Location','northwest');
grid on;
box on;

exportgraphics(fig2, ...
    fullfile(results_dir,'PT01_Gear_Ratio_Tractive_Force.png'), ...
    'Resolution',300);

close(fig2);

%% 4.2 SINGLE VS DUAL MOTOR VERIFICATION

motor_counts = [1 2];             % [-]

torque_analytical = zeros(1,2);
torque_simulink = zeros(1,2);

ratio_ref = baseline_powertrain.transmission.ratio;

for j = 1:2

    N = motor_counts(j);

    torque_analytical(j) = ...
        N * T_ref * ratio_ref * eta;

    PT01.motor_torque = T_ref;
    PT01.vehicle_velocity = v_ref;

    powertrain.configuration.motor_count = N;
    powertrain.transmission.ratio = ratio_ref;

    sim_in = Simulink.SimulationInput(model_name);

    sim_in = sim_in.setVariable('PT01', PT01);
    sim_in = sim_in.setVariable('powertrain', powertrain);
    sim_in = sim_in.setVariable('vehicle', vehicle);

    sim_in = sim_in.setModelParameter('StopTime','1');

    sim_out = sim(sim_in);

    torque_simulink(j) = ...
        sim_out.PT01_Wheel_Torque.Data(end);

end

fig3 = figure('Color','w','Position',[100 100 850 550]);

bar(motor_counts,torque_simulink,0.45);
hold on;

plot(motor_counts,torque_analytical,'ko', ...
    'MarkerSize',9,'LineWidth',1.5);

xlabel('Number of motors [-]');
ylabel('Combined wheel torque [N*m]');
title('PT01 - Motor Count Scaling Verification');

xticks([1 2]);
xlim([0.5 2.5]);

legend('Simulink','Analytical', ...
    'Location','northwest');

grid on;
box on;

exportgraphics(fig3, ...
    fullfile(results_dir,'PT01_Motor_Count_Verification.png'), ...
    'Resolution',300);

close(fig3);

%% 4.3 MECHANICAL POWER BALANCE

% Use PTD05 operating condition
P_motor = results(5).motor_power;   % [W]
P_wheel = results(5).wheel_power;   % [W]
P_loss = P_motor - P_wheel;         % [W]

power_values = [P_motor P_wheel P_loss];

fig4 = figure('Color','w','Position',[100 100 850 550]);

bar(power_values,0.55);

xticks(1:3);
xticklabels({'Motor input','Wheel output','Chain loss'});

ylabel('Mechanical power [W]');
title('PT01 - Chain Drive Mechanical Power Balance');

grid on;
box on;

% Annotate values
for j = 1:numel(power_values)

    text(j,power_values(j), ...
        sprintf('%.1f W',power_values(j)), ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom');

end

ylim([0 1.15*max(power_values)]);

exportgraphics(fig4, ...
    fullfile(results_dir,'PT01_Mechanical_Power_Balance.png'), ...
    'Resolution',300);

close(fig4);

%% 4.4 FIGURE VERIFICATION

% Confirm that Simulink agrees with the analytical ratio sweep
ratio_speed_error = max(abs( ...
    omega_simulink - omega_analytical));

ratio_force_error = max(abs( ...
    force_simulink - force_analytical));

motor_scaling_error = max(abs( ...
    torque_simulink - torque_analytical));

fprintf('\nPT01 Additional Figure Verification:\n');
fprintf('  Ratio sweep speed error: %.3e rad/s\n', ...
    ratio_speed_error);
fprintf('  Ratio sweep force error: %.3e N\n', ...
    ratio_force_error);
fprintf('  Motor scaling error:     %.3e N*m\n', ...
    motor_scaling_error);

assert(ratio_speed_error <= tol.speed, ...
    'PT01 ratio sweep motor speed verification failed.');

assert(ratio_force_error <= tol.force, ...
    'PT01 ratio sweep tractive force verification failed.');

assert(motor_scaling_error <= tol.torque, ...
    'PT01 motor count scaling verification failed.');

fprintf('  Additional verification: PASS\n');
fprintf('  Four PNG figures exported at 300 dpi.\n');


%% 5. SAVE RESULTS

results_table = table( ...
    test_names(:), ...
    motor_speeds(:), ...
    wheel_torques(:), ...
    tractive_forces(:), ...
    passed, ...
    'VariableNames', { ...
    'Test', ...
    'MotorSpeed_rad_s', ...
    'WheelTorque_Nm', ...
    'TractiveForce_N', ...
    'Pass'});

writetable(results_table, ...
    fullfile(results_dir, 'PT01_Validation_Results.csv'));

save(fullfile(results_dir, 'PT01_Validation_Results.mat'), ...
    'results', 'passed', 'tests', 'tol');

%% 6. RESTORE BASELINE PARAMETERS

powertrain = baseline_powertrain;
PT01 = baseline_PT01;

assignin('base', 'powertrain', powertrain);
assignin('base', 'PT01', PT01);

%% 7. SUMMARY

fprintf('\n========================================\n');
fprintf('PT01 CHAIN DRIVE VALIDATION SUMMARY\n');
fprintf('========================================\n');

for k = 1:n_tests
    if passed(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s : %s\n', tests(k).name, status);
end

fprintf('\nTests passed: %d / %d\n', sum(passed), n_tests);

if all(passed)
    fprintf('OVERALL RESULT: PASS\n');
else
    fprintf('OVERALL RESULT: FAIL\n');
end

fprintf('Results saved to:\n%s\n', results_dir);
