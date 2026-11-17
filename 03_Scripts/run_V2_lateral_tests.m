
%% WER V2 - LATERAL DYNAMICS VALIDATION
% LD01-LD06: Behavioural and numerical verification
% Results: 05_Results/Vehicle_Dynamics/Lateral

clearvars;
clc;

%% 01 - Initialise Parameters

repo_root = fileparts(fileparts(mfilename('fullpath')));

addpath(repo_root);
addpath(fullfile(repo_root, '01_Parameters'));
addpath(fullfile(repo_root, '02_Simulink'));
addpath(fullfile(repo_root, '04_Validation'));

initialise_parameters("test");

%% 02 - Model and Harness

model = 'WER_Vehicle_Model_V2';
harness = 'Test_V2_Lateral_Dynamics';

subsystem = [model ...
    '/01_Vehicle_Dynamics/02_Lateral_Dynamics'];

stop_time = test_config.lateral.stop_time; % [s]

results_dir = fullfile(repo_root, '05_Results', ...
    'Vehicle_Dynamics', 'Lateral');

if ~isfolder(results_dir)
    mkdir(results_dir);
end

%% 03 - Test Definitions
% Profile columns:
% [Time (s), Velocity (m/s), Curvature (1/m)]

test_names = {
    'LD01_Straight_Line'
    'LD02_Left_Corner'
    'LD03_Right_Corner'
    'LD04_Steering_Limit'
    'LD05_Increasing_Speed'
    'LD06_Changing_Curvature'
};

profiles = {
    [0 8 0; 30 8 0]
    [0 8 0.05; 30 8 0.05]
    [0 8 -0.05; 30 8 -0.05]
    [0 8 0.25; 30 8 0.25]
    [0 4 0.05; 10 8 0.05; 20 12 0.05; 30 12 0.05]
    [0 8 0; 10 8 0.05; 20 8 -0.05; 30 8 -0.05]
};

%% 04 - Open Harness

load_system(model);
sltest.harness.open(subsystem, harness);

all_passed = true(numel(test_names), 1);

%% 05 - Run Tests

for k = 1:numel(test_names)

    fprintf('\nRunning %s...\n', test_names{k});

    p = profiles{k};

    % Create zero-order-hold input profiles
    velocity_profile = timeseries(p(:,2), p(:,1));
    curvature_profile = timeseries(p(:,3), p(:,1));

    velocity_profile = setinterpmethod( ...
        velocity_profile, 'zoh');

    curvature_profile = setinterpmethod( ...
        curvature_profile, 'zoh');

    assignin('base', 'velocity_profile', velocity_profile);
    assignin('base', 'curvature_profile', curvature_profile);

    %% 06 - Run Simulation

    out = sim(harness, 'StopTime', num2str(stop_time));

    logs = out.logsout;

    % Extract logged outputs
    ay_signal = logs.get('Lateral_Acceleration').Values;
    Fy_signal = logs.get('Lateral_Force_Demand').Values;
    delta_signal = logs.get('Required_Steering_Angle').Values;
    yaw_signal = logs.get('Yaw_Rate').Values;
    feasible_signal = logs.get('Steering_Geometry_Feasible').Values;

    t = ay_signal.Time;                 % [s]
    ay = ay_signal.Data;                % [m/s^2]
    Fy = Fy_signal.Data;                % [N]
    delta = delta_signal.Data;          % [rad]
    yaw = yaw_signal.Data;              % [rad/s]
    feasible = feasible_signal.Data;    % [-]

    % Ensure column vectors
    t = t(:);
    ay = ay(:);
    Fy = Fy(:);
    delta = delta(:);
    yaw = yaw(:);
    feasible = feasible(:);

    %% 07 - Reconstruct Test Inputs

    v = interp1(p(:,1), p(:,2), t, ...
        'previous', 'extrap');          % [m/s]

    kappa = interp1(p(:,1), p(:,3), t, ...
        'previous', 'extrap');          % [1/m]

    %% 08 - Numerical Verification

    yaw_expected = v .* kappa;          % [rad/s]

    ay_expected = v.^2 .* kappa;        % [m/s^2]

    Fy_expected = vehicle.mass .* ...
        ay_expected;                    % [N]

    delta_expected = atan( ...
        vehicle.wheelbase .* kappa);    % [rad]

    feasible_expected = ...
        abs(delta_expected) <= ...
        vehicle.steering.max_wheel_angle;

    % Exclude input transition samples from comparison
    valid = true(size(t));

    for j = 2:size(p,1)
        if any(p(j,2:3) ~= p(j-1,2:3))
            valid(abs(t - p(j,1)) < 0.02) = false;
        end
    end

    % Maximum absolute numerical errors
    yaw_error = max(abs( ...
        yaw(valid) - yaw_expected(valid)));

    ay_error = max(abs( ...
        ay(valid) - ay_expected(valid)));

    Fy_error = max(abs( ...
        Fy(valid) - Fy_expected(valid)));

    delta_error = max(abs( ...
        delta(valid) - delta_expected(valid)));

    geometry_pass = all( ...
        feasible(valid) == feasible_expected(valid));

    % Numerical acceptance criteria
    numerical_pass = ...
        yaw_error < 1e-5 && ...         % [rad/s]
        ay_error < 1e-5 && ...          % [m/s^2]
        Fy_error < 1e-3 && ...          % [N]
        delta_error < 1e-5 && ...       % [rad]
        geometry_pass;

    %% 09 - Behavioural Verification

    switch k

        case 1  % Straight line
            behavioural_pass = ...
                max(abs(yaw)) < 1e-6 && ...
                max(abs(ay)) < 1e-6 && ...
                all(feasible == 1);

        case 2  % Left-hand corner
            behavioural_pass = ...
                all(yaw > 0) && ...
                all(ay > 0) && ...
                all(delta > 0) && ...
                all(feasible == 1);

        case 3  % Right-hand corner
            behavioural_pass = ...
                all(yaw < 0) && ...
                all(ay < 0) && ...
                all(delta < 0) && ...
                all(feasible == 1);

        case 4  % Steering limit exceeded
            behavioural_pass = ...
                all(feasible == 0);

        case 5  % Increasing speed
            ay_4 = mean(ay(t >= 5 & t < 9));
            ay_8 = mean(ay(t >= 15 & t < 19));
            ay_12 = mean(ay(t >= 25 & t < 29));

            behavioural_pass = ...
                ay_4 > 0 && ...
                ay_8 > ay_4 && ...
                ay_12 > ay_8 && ...
                abs(ay_8 / ay_4 - 4) < 0.01 && ...
                abs(ay_12 / ay_4 - 9) < 0.01;

        case 6  % Changing curvature
            yaw_straight = mean(yaw(t >= 5 & t < 9));
            yaw_left = mean(yaw(t >= 15 & t < 19));
            yaw_right = mean(yaw(t >= 25 & t < 29));

            behavioural_pass = ...
                abs(yaw_straight) < 1e-6 && ...
                yaw_left > 0 && ...
                yaw_right < 0 && ...
                all(feasible == 1);

    end

    %% 10 - Final Test Result

    passed = behavioural_pass && numerical_pass;
    all_passed(k) = passed;

    fprintf('  Yaw-rate error:       %.8f rad/s\n', yaw_error);
    fprintf('  Lateral accel error:  %.8f m/s^2\n', ay_error);
    fprintf('  Lateral force error:  %.8f N\n', Fy_error);
    fprintf('  Steering angle error: %.8f rad\n', delta_error);
    fprintf('  Steering geometry:    %s\n', ...
        string(geometry_pass));

    if passed
        fprintf('%s : PASS\n', test_names{k});
    else
        fprintf('%s : FAIL\n', test_names{k});
    end

    %% 11 - Save Results Plot

    fig = figure('Visible', 'off');

    tiledlayout(2,2);

    nexttile;
    plot(t, yaw, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Yaw Rate [rad/s]');

    nexttile;
    plot(t, ay, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Lateral Acceleration [m/s^2]');

    nexttile;
    plot(t, Fy, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Lateral Force Demand [N]');

    nexttile;
    plot(t, delta, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Required Steering Angle [rad]');

    sgtitle(strrep(test_names{k}, '_', ' '));

    exportgraphics(fig, ...
        fullfile(results_dir, [test_names{k} '.png']), ...
        'Resolution', 300);

    close(fig);

end

%% 12 - Close Harness and Summarise

sltest.harness.close(subsystem, harness);

fprintf('\n====================================\n');
fprintf('LATERAL DYNAMICS VALIDATION SUMMARY\n');
fprintf('====================================\n');

fprintf('Tests passed: %d / %d\n', ...
    sum(all_passed), numel(all_passed));

if all(all_passed)
    fprintf('OVERALL RESULT: PASS\n');
else
    fprintf('OVERALL RESULT: FAIL\n');
end
