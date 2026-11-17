
%% WER V2 - INTEGRATED VEHICLE DYNAMICS VALIDATION
% Warwick Eco Racing - Shell Eco-marathon Urban Concept BEV
%
% IV01-IV06: Integrated subsystem verification
%
% Inputs:
%   Traction_Force_Demand [N]
%   Braking_Force_Demand [N]
%   Road_Gradient [rad]
%   Track_Curvature [1/m]
%
% Outputs:
%   12 integrated vehicle dynamics signals
%
% Results:
%   05_Results/Vehicle_Dynamics/Integrated/
%
% NOTE:
% Tyre constraints monitor feasibility. They do not yet
% limit applied longitudinal traction or braking forces.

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
harness = 'Test_V2_Integrated_Vehicle_Dynamics';

subsystem = [model '/01_Vehicle_Dynamics'];

stop_time = test_config.integrated.stop_time; % [s]

results_dir = fullfile(repo_root, '05_Results', ...
    'Vehicle_Dynamics', 'Integrated');

if ~isfolder(results_dir)
    mkdir(results_dir);
end

%% 03 - Test Definitions
% Columns:
% [Time(s), Traction(N), Braking(N), Gradient(rad),
%  Curvature(1/m)]

test_names = {
    'IV01_Stationary'
    'IV02_Straight_Acceleration'
    'IV03_Acceleration_And_Braking'
    'IV04_Moderate_Cornering'
    'IV05_Uphill_Acceleration'
    'IV06_Excessive_Cornering'
};

profiles = {
    [0 0 0 0 0;
     30 0 0 0 0];

    [0 100 0 0 0;
     30 100 0 0 0];

    [0 120 0 0 0;
     12 0 0 0 0;
     15 0 150 0 0;
     25 0 0 0 0;
     30 0 0 0 0];

    [0 100 0 0 0.05;
     30 100 0 0 0.05];

    [0 150 0 0.05 0;
     30 150 0 0.05 0];

    [0 250 0 0 0.15;
     30 250 0 0 0.15]
};

%% 04 - Open Harness

load_system(model);
sltest.harness.open(subsystem, harness);

all_passed = false(numel(test_names), 1);

%% 05 - Run Tests

for k = 1:numel(test_names)

    fprintf('\nRunning %s...\n', test_names{k});

    p = profiles{k};

    %% 06 - Create Input Profiles

    integrated_traction_profile = timeseries( ...
        p(:,2), p(:,1));

    integrated_braking_profile = timeseries( ...
        p(:,3), p(:,1));

    integrated_gradient_profile = timeseries( ...
        p(:,4), p(:,1));

    integrated_curvature_profile = timeseries( ...
        p(:,5), p(:,1));

    integrated_traction_profile = setinterpmethod( ...
        integrated_traction_profile, 'zoh');

    integrated_braking_profile = setinterpmethod( ...
        integrated_braking_profile, 'zoh');

    integrated_gradient_profile = setinterpmethod( ...
        integrated_gradient_profile, 'zoh');

    integrated_curvature_profile = setinterpmethod( ...
        integrated_curvature_profile, 'zoh');

    assignin('base', 'integrated_traction_profile', ...
        integrated_traction_profile);

    assignin('base', 'integrated_braking_profile', ...
        integrated_braking_profile);

    assignin('base', 'integrated_gradient_profile', ...
        integrated_gradient_profile);

    assignin('base', 'integrated_curvature_profile', ...
        integrated_curvature_profile);

    %% 07 - Run Simulation

    out = sim(harness, 'StopTime', num2str(stop_time));

    logs = out.logsout;

    % Extract the 12 logged signals
    acc_sig = logs.get( ...
        'Longitudinal_Acceleration').Values;

    vel_sig = logs.get( ...
        'Vehicle_Velocity').Values;

    dist_sig = logs.get( ...
        'Distance_Travelled').Values;

    fz_sig = logs.get( ...
        'Front_Axle_Load').Values;

    rz_sig = logs.get( ...
        'Rear_Axle_Load').Values;

    latacc_sig = logs.get( ...
        'Lateral_Acceleration').Values;

    latforce_sig = logs.get( ...
        'Lateral_Force_Demand').Values;

    steer_sig = logs.get( ...
        'Required_Steering_Angle').Values;

    yaw_sig = logs.get( ...
        'Yaw_Rate').Values;

    steerok_sig = logs.get( ...
        'Steering_Geometry_Feasible').Values;

    gripok_sig = logs.get( ...
        'Tyre_Grip_Feasible').Values;

    corner_sig = logs.get( ...
        'Cornering_Speed_Limit').Values;

    %% 08 - Extract and Align Data
    % Use velocity timestamps as the reference timebase.

    t = vel_sig.Time(:);              % [s]
    v = vel_sig.Data(:);              % [m/s]

    a = interp1(acc_sig.Time(:), ...
        acc_sig.Data(:), t, 'linear', 'extrap');

    s = interp1(dist_sig.Time(:), ...
        dist_sig.Data(:), t, 'linear', 'extrap');

    Fzf = interp1(fz_sig.Time(:), ...
        fz_sig.Data(:), t, 'linear', 'extrap');

    Fzr = interp1(rz_sig.Time(:), ...
        rz_sig.Data(:), t, 'linear', 'extrap');

    ay = interp1(latacc_sig.Time(:), ...
        latacc_sig.Data(:), t, 'linear', 'extrap');

    Fy = interp1(latforce_sig.Time(:), ...
        latforce_sig.Data(:), t, 'linear', 'extrap');

    delta = interp1(steer_sig.Time(:), ...
        steer_sig.Data(:), t, 'linear', 'extrap');

    yaw = interp1(yaw_sig.Time(:), ...
        yaw_sig.Data(:), t, 'linear', 'extrap');

    steering_ok = interp1(steerok_sig.Time(:), ...
        double(steerok_sig.Data(:)), ...
        t, 'previous', 'extrap') > 0.5;

    grip_ok = interp1(gripok_sig.Time(:), ...
        double(gripok_sig.Data(:)), ...
        t, 'previous', 'extrap') > 0.5;

    vcorner = interp1(corner_sig.Time(:), ...
        corner_sig.Data(:), t, 'linear', 'extrap');

    a = a(:);
    s = s(:);
    Fzf = Fzf(:);
    Fzr = Fzr(:);
    ay = ay(:);
    Fy = Fy(:);
    delta = delta(:);
    yaw = yaw(:);
    vcorner = vcorner(:);

    %% 09 - Reconstruct Input Signals

    x = interp1(p(:,1), p(:,2:5), ...
        t, 'previous', 'extrap');

    Ft = x(:,1);       % [N]
    Fb = x(:,2);       % [N]
    theta = x(:,3);    % [rad]
    kappa = x(:,4);    % [1/m]

    %% 10 - Independent Lateral Calculations

    ay_expected = v.^2 .* kappa;  % [m/s^2]

    Fy_expected = vehicle.mass .* ay_expected; % [N]

    delta_expected = atan( ...
        vehicle.wheelbase .* kappa); % [rad]

    yaw_expected = v .* kappa; % [rad/s]

    steering_expected = ...
        abs(delta_expected) <= ...
        vehicle.steering.max_wheel_angle;

    vcorner_expected = min( ...
        vehicle.lateral.speed_cap, ...
        sqrt(vehicle.mu * vehicle.g ./ ...
        max(abs(kappa), ...
        vehicle.lateral.kappa_min)));

    %% 11 - Independent Tyre Feasibility

    Gf = vehicle.mu .* max(Fzf, 0); % [N]
    Gr = vehicle.mu .* max(Fzr, 0); % [N]

    Fyf = Fy_expected .* ...
        vehicle.lr / vehicle.wheelbase; % [N]

    Fyr = Fy_expected .* ...
        vehicle.lf / vehicle.wheelbase; % [N]

    Fxf_available = sqrt(max(0, ...
        Gf.^2 - Fyf.^2)); % [N]

    Fxr_available = sqrt(max(0, ...
        Gr.^2 - Fyr.^2)); % [N]

    Fxf_demand = brakes.front_bias .* Fb; % [N]

    Fxr_demand = Ft - ...
        (1-brakes.front_bias) .* Fb; % [N]

    grip_expected = ...
        abs(Fyf) <= Gf & ...
        abs(Fyr) <= Gr & ...
        abs(Fxf_demand) <= Fxf_available & ...
        abs(Fxr_demand) <= Fxr_available;

    %% 12 - Longitudinal Consistency Checks

    % Static weight conservation on level ground.
    % Dynamic load transfer redistributes load between axles.

    total_load_expected = ...
        vehicle.mass * vehicle.g .* cos(theta); % [N]

    axle_load_error = max(abs( ...
        Fzf + Fzr - total_load_expected));

    % Numerical integration consistency
    % Compare distance to integral of velocity.

    s_integrated = s(1) + cumtrapz(t, v);

    distance_error = max(abs( ...
        s - s_integrated)); % [m]

    % Compare velocity to integral of acceleration.

%% Velocity Integration Consistency

% Default: continuous acceleration integration
v_integrated = v(1) + cumtrapz(t, a);

velocity_error = max(abs(v - v_integrated)); % [m/s]

% IV03 contains discontinuous force commands.
% Evaluate smooth operating intervals independently.

if k == 3

    intervals = [
        0.1 11.9;
        12.1 14.9;
        15.1 22.0
    ]; % [s]

    segment_errors = zeros(size(intervals,1), 1);

    for j = 1:size(intervals,1)

        idx = t >= intervals(j,1) & ...
              t <= intervals(j,2);

        t_seg = t(idx);
        a_seg = a(idx);
        v_seg = v(idx);

        if numel(t_seg) < 2
            segment_errors(j) = Inf;
            continue;
        end

        v_reconstructed = v_seg(1) + ...
            cumtrapz(t_seg, a_seg);

        segment_errors(j) = max(abs( ...
            v_seg - v_reconstructed));

    end

    velocity_error = max(segment_errors);

end

    %% Velocity Integration Diagnostic

velocity_difference = abs(v - v_integrated); % [m/s]

[max_velocity_error, max_error_index] = ...
    max(velocity_difference);

fprintf('\nVelocity integration diagnostic:\n');

fprintf('Maximum error: %.8f m/s\n', ...
    max_velocity_error);

fprintf('Time of maximum error: %.6f s\n', ...
    t(max_error_index));

fprintf('Logged velocity: %.8f m/s\n', ...
    v(max_error_index));

fprintf('Integrated velocity: %.8f m/s\n', ...
    v_integrated(max_error_index));

%% IV03 - Piecewise Velocity Integration Diagnostic

if k == 3

    intervals = [
        0.1 11.9;
        12.1 14.9;
        15.1 22.0
    ];  % [s]

    fprintf('\nIV03 Piecewise Integration Checks:\n');

    for j = 1:size(intervals,1)

        idx = t >= intervals(j,1) & ...
              t <= intervals(j,2);

        t_seg = t(idx);
        a_seg = a(idx);
        v_seg = v(idx);

        if numel(t_seg) < 2
            fprintf('Interval %d: insufficient samples\n', j);
            continue;
        end

        v_reconstructed = v_seg(1) + ...
            cumtrapz(t_seg, a_seg);

        segment_error = max(abs( ...
            v_seg - v_reconstructed));

        fprintf(['Interval %d (%.1f-%.1f s): ' ...
            'Maximum Error = %.8f m/s\n'], ...
            j, intervals(j,1), ...
            intervals(j,2), segment_error);

    end

end


    %% 13 - Lateral Numerical Errors

    lateral_acc_error = max(abs( ...
        ay - ay_expected));

    lateral_force_error = max(abs( ...
        Fy - Fy_expected));

    steering_error = max(abs( ...
        delta - delta_expected));

    yaw_error = max(abs( ...
        yaw - yaw_expected));

    corner_error = max(abs( ...
        vcorner - vcorner_expected));

    steering_pass = all( ...
        steering_ok == steering_expected);

    grip_pass = all( ...
        grip_ok == grip_expected);

    %% 14 - Numerical Verification

    finite_pass = all(isfinite( ...
        [v; a; s; Fzf; Fzr; ay; Fy; ...
         delta; yaw; vcorner]));

    numerical_pass = ...
        finite_pass && ...
        axle_load_error < 1e-2 && ...       % [N]
        distance_error < 0.25 && ...        % [m]
        velocity_error < 0.05 && ...        % [m/s]
        lateral_acc_error < 1e-5 && ...     % [m/s^2]
        lateral_force_error < 1e-3 && ...   % [N]
        steering_error < 1e-6 && ...        % [rad]
        yaw_error < 1e-5 && ...             % [rad/s]
        corner_error < 1e-5 && ...          % [m/s]
        steering_pass && grip_pass;

    %% 15 - Behavioural Verification

    switch k

        case 1
            % Stationary with no commanded forces
            behavioural_pass = ...
                all(v >= -1e-8) && ...
                all(abs(ay) < 1e-8) && ...
                all(grip_ok);

        case 2
            % Positive traction should increase speed
            behavioural_pass = ...
                v(end) > v(1) && ...
                all(v >= -1e-8);

        case 3
            % Acceleration followed by braking
            v_before_braking = mean( ...
                v(t >= 11 & t < 12));

            v_after_braking = mean( ...
                v(t >= 23 & t < 24));

            behavioural_pass = ...
                v_before_braking > v(1) && ...
                v_after_braking < v_before_braking;

        case 4
            % Non-zero curvature generates lateral demand
            behavioural_pass = ...
                max(abs(ay)) > 0 && ...
                max(abs(yaw)) > 0 && ...
                max(abs(delta)) > 0;

        case 5
            % Uphill acceleration remains non-negative
            behavioural_pass = ...
                all(v >= -1e-8) && ...
                all(isfinite(a));


case 6
    % Excessive cornering must be identified
    % as infeasible by tyre grip and/or steering.

    lateral_demand_present = max(abs(Fy)) > 0;

    excessive_cornering_detected = ...
        any(~grip_ok | ~steering_ok);

    behavioural_pass = ...
        lateral_demand_present && ...
        excessive_cornering_detected;


    end

    %% 16 - Final Test Result

    passed = numerical_pass && behavioural_pass;

    all_passed(k) = passed;

    fprintf('  Axle load error:       %.8f N\n', ...
        axle_load_error);

    fprintf('  Velocity error:        %.8f m/s\n', ...
        velocity_error);

    fprintf('  Distance error:        %.8f m\n', ...
        distance_error);

    fprintf('  Lateral accel. error:  %.8f m/s^2\n', ...
        lateral_acc_error);

    fprintf('  Lateral force error:   %.8f N\n', ...
        lateral_force_error);

    fprintf('  Steering error:        %.8f rad\n', ...
        steering_error);

    fprintf('  Yaw rate error:        %.8f rad/s\n', ...
        yaw_error);

    fprintf('  Corner speed error:    %.8f m/s\n', ...
        corner_error);

    fprintf('  Steering check:        %s\n', ...
        string(steering_pass));

    fprintf('  Tyre grip check:       %s\n', ...
        string(grip_pass));

    fprintf('  Numerical check:       %s\n', ...
        string(numerical_pass));

    fprintf('  Behavioural check:     %s\n', ...
        string(behavioural_pass));

    if passed
        fprintf('%s : PASS\n', test_names{k});
    else
        fprintf('%s : FAIL\n', test_names{k});
    end

    %% 17 - Save Results Plot

    fig = figure('Visible', 'off', ...
        'Position', [100 100 1200 850]);

    tiledlayout(3,2);

    nexttile;
    plot(t, v, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Vehicle Velocity [m/s]');

    nexttile;
    plot(t, a, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Longitudinal Acceleration [m/s^2]');

    nexttile;
    plot(t, Fzf, 'LineWidth', 1.5);
    hold on;
    plot(t, Fzr, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Axle Load [N]');
    legend('Front', 'Rear', 'Location', 'best');

    nexttile;
    plot(t, ay, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Lateral Acceleration [m/s^2]');

    nexttile;
    plot(t, vcorner, 'LineWidth', 1.5);
    hold on;
    plot(t, v, '--', 'LineWidth', 1.2);
    grid on;
    xlabel('Time [s]');
    ylabel('Speed [m/s]');
    legend('Cornering Limit', 'Vehicle Speed', ...
        'Location', 'best');

    nexttile;
    stairs(t, double(grip_ok), 'LineWidth', 1.5);
    hold on;
    stairs(t, double(steering_ok), ...
        '--', 'LineWidth', 1.2);
    grid on;
    ylim([-0.1 1.1]);
    xlabel('Time [s]');
    ylabel('Feasibility [-]');
    legend('Tyre Grip', 'Steering', ...
        'Location', 'best');

    sgtitle(strrep(test_names{k}, '_', ' '));

    exportgraphics(fig, ...
        fullfile(results_dir, ...
        [test_names{k} '.png']), ...
        'Resolution', 300);

    close(fig);

end

%% 18 - Close Harness

sltest.harness.close(subsystem, harness);

%% 19 - Validation Summary

fprintf('\n========================================\n');
fprintf('INTEGRATED VEHICLE DYNAMICS V2 SUMMARY\n');
fprintf('========================================\n');

for k = 1:numel(test_names)

    if all_passed(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s : %s\n', test_names{k}, status);

end

fprintf('\nTests passed: %d / %d\n', ...
    sum(all_passed), numel(all_passed));

if all(all_passed)
    fprintf('OVERALL RESULT: PASS\n');
else
    fprintf('OVERALL RESULT: FAIL\n');
end
