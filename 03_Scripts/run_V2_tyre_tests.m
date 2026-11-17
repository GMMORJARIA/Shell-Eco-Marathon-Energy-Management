
%% WER V2 - TYRE CONSTRAINTS VALIDATION
% TC01-TC07: Behavioural and numerical verification
% Results: 05_Results/Vehicle_Dynamics/Tyre_Constraints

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
harness = 'Test_V2_Tyre_Constraints';

subsystem = [model ...
    '/01_Vehicle_Dynamics/03_Tyre_Constraints'];

stop_time = test_config.tyre.stop_time;  % [s]

results_dir = fullfile(repo_root, '05_Results', ...
    'Vehicle_Dynamics', 'Tyre_Constraints');

if ~isfolder(results_dir)
    mkdir(results_dir);
end

%% 03 - Reference Axle Loads

Fzf0 = vehicle.mass * vehicle.g * ...
    vehicle.lr / vehicle.wheelbase;  % [N]

Fzr0 = vehicle.mass * vehicle.g * ...
    vehicle.lf / vehicle.wheelbase;  % [N]

%% 04 - Test Definitions
% Columns:
% [Time (s), Front Load (N), Rear Load (N),
%  Lateral Force (N), Traction (N), Braking (N),
%  Curvature (1/m)]

test_names = {
    'TC01_Straight_Line'
    'TC02_Moderate_Corner'
    'TC03_Braking_And_Cornering'
    'TC04_Excessive_Lateral_Force'
    'TC05_Excessive_Rear_Traction'
    'TC06_Changing_Axle_Loads'
    'TC07_Changing_Curvature'
};

profiles = {
    [0 Fzf0 Fzr0 0 0 0 0;
     30 Fzf0 Fzr0 0 0 0 0];

    [0 Fzf0 Fzr0 500 0 0 0.05;
     30 Fzf0 Fzr0 500 0 0 0.05];

    [0 Fzf0 Fzr0 500 0 300 0.05;
     30 Fzf0 Fzr0 500 0 300 0.05];

    [0 Fzf0 Fzr0 2000 0 0 0.10;
     30 Fzf0 Fzr0 2000 0 0 0.10];

    [0 Fzf0 Fzr0 0 1200 0 0;
     30 Fzf0 Fzr0 0 1200 0 0];

    [0  Fzf0     Fzr0     0 0 0 0;
     10 Fzf0+100 Fzr0-100 0 0 0 0;
     20 Fzf0-100 Fzr0+100 0 0 0 0;
     30 Fzf0-100 Fzr0+100 0 0 0 0];

    [0  Fzf0 Fzr0 0 0 0 0;
     10 Fzf0 Fzr0 0 0 0 0.05;
     20 Fzf0 Fzr0 0 0 0 0.10;
     30 Fzf0 Fzr0 0 0 0 0.10]
};

%% 05 - Open Test Harness

load_system(model);
sltest.harness.open(subsystem, harness);

all_passed = false(numel(test_names), 1);

%% 06 - Run Tests

for k = 1:numel(test_names)

    fprintf('\nRunning %s...\n', test_names{k});

    p = profiles{k};

    %% 07 - Create Input Profiles

    front_load_profile = timeseries(p(:,2), p(:,1));
    rear_load_profile = timeseries(p(:,3), p(:,1));
    lateral_force_profile = timeseries(p(:,4), p(:,1));
    traction_force_profile = timeseries(p(:,5), p(:,1));
    braking_force_profile = timeseries(p(:,6), p(:,1));
    tyre_curvature_profile = timeseries(p(:,7), p(:,1));

    front_load_profile = setinterpmethod( ...
        front_load_profile, 'zoh');

    rear_load_profile = setinterpmethod( ...
        rear_load_profile, 'zoh');

    lateral_force_profile = setinterpmethod( ...
        lateral_force_profile, 'zoh');

    traction_force_profile = setinterpmethod( ...
        traction_force_profile, 'zoh');

    braking_force_profile = setinterpmethod( ...
        braking_force_profile, 'zoh');

    tyre_curvature_profile = setinterpmethod( ...
        tyre_curvature_profile, 'zoh');

    assignin('base', 'front_load_profile', front_load_profile);
    assignin('base', 'rear_load_profile', rear_load_profile);
    assignin('base', 'lateral_force_profile', lateral_force_profile);
    assignin('base', 'traction_force_profile', traction_force_profile);
    assignin('base', 'braking_force_profile', braking_force_profile);
    assignin('base', 'tyre_curvature_profile', tyre_curvature_profile);

    %% 08 - Run Simulation

    out = sim(harness, 'StopTime', num2str(stop_time));

    logs = out.logsout;

    front_lat_signal = logs.get( ...
        'Front_Lateral_Capacity').Values;

    rear_lat_signal = logs.get( ...
        'Rear_Lateral_Capacity').Values;

    speed_signal = logs.get( ...
        'Cornering_Speed_Limit').Values;

    front_long_signal = logs.get( ...
        'Available_Front_Longitudinal_Force').Values;

    rear_long_signal = logs.get( ...
        'Available_Rear_Longitudinal_Force').Values;

    feasible_signal = logs.get( ...
        'Tyre_Grip_Feasible').Values;

    t = front_lat_signal.Time(:);           % [s]
    Fyf_max = front_lat_signal.Data(:);     % [N]
    Fyr_max = rear_lat_signal.Data(:);      % [N]
    vlim = speed_signal.Data(:);            % [m/s]
    Fxf_max = front_long_signal.Data(:);    % [N]
    Fxr_max = rear_long_signal.Data(:);     % [N]
    feasible = logical(feasible_signal.Data(:)); % [-]

    %% 09 - Reconstruct Test Inputs

    x = interp1(p(:,1), p(:,2:7), t, ...
        'previous', 'extrap');

    Fzf = x(:,1);       % Front normal load [N]
    Fzr = x(:,2);       % Rear normal load [N]
    Fy = x(:,3);        % Lateral force demand [N]
    Ft = x(:,4);        % Traction demand [N]
    Fb = x(:,5);        % Braking demand [N]
    kappa = x(:,6);     % Track curvature [1/m]

    %% 10 - Expected Numerical Results

    mu = vehicle.mu;             % [-]
    bias = brakes.front_bias;    % [-]

    % Front and rear lateral force demand [N]
    Fyf_req = Fy .* vehicle.lr / vehicle.wheelbase;
    Fyr_req = Fy .* vehicle.lf / vehicle.wheelbase;

    % Maximum axle grip capacities [N]
    Fyf_expected = mu .* max(Fzf, 0);
    Fyr_expected = mu .* max(Fzr, 0);

    % Remaining longitudinal grip [N]
    Fxf_expected = sqrt(max(0, ...
        Fyf_expected.^2 - Fyf_req.^2));

    Fxr_expected = sqrt(max(0, ...
        Fyr_expected.^2 - Fyr_req.^2));

    % Requested longitudinal forces [N]
    Fxf_req = bias .* Fb;
    Fxr_req = Ft - (1-bias) .* Fb;

    % Combined friction-circle feasibility [-]
    feasible_expected = ...
        abs(Fyf_req) <= Fyf_expected & ...
        abs(Fyr_req) <= Fyr_expected & ...
        abs(Fxf_req) <= Fxf_expected & ...
        abs(Fxr_req) <= Fxr_expected;

    % Cornering speed limit [m/s]
    vlim_expected = min( ...
        vehicle.lateral.speed_cap, ...
        sqrt(mu * vehicle.g ./ ...
        max(abs(kappa), vehicle.lateral.kappa_min)));

    %% 11 - Numerical Error Checks

    % Ignore samples close to input transitions
    valid = true(size(t));

    for j = 2:size(p,1)

        if any(p(j,2:7) ~= p(j-1,2:7))
            valid(abs(t-p(j,1)) < 0.02) = false;
        end

    end

    front_lat_error = max(abs( ...
        Fyf_max(valid) - Fyf_expected(valid)));

    rear_lat_error = max(abs( ...
        Fyr_max(valid) - Fyr_expected(valid)));

    front_long_error = max(abs( ...
        Fxf_max(valid) - Fxf_expected(valid)));

    rear_long_error = max(abs( ...
        Fxr_max(valid) - Fxr_expected(valid)));

    speed_error = max(abs( ...
        vlim(valid) - vlim_expected(valid)));

    feasibility_pass = all( ...
        feasible(valid) == feasible_expected(valid));

    numerical_pass = ...
        front_lat_error < 1e-3 && ...    % [N]
        rear_lat_error < 1e-3 && ...     % [N]
        front_long_error < 1e-3 && ...   % [N]
        rear_long_error < 1e-3 && ...    % [N]
        speed_error < 1e-5 && ...        % [m/s]
        feasibility_pass;

    %% 12 - Behavioural Verification

    switch k

        case 1  % Straight-line driving

            behavioural_pass = ...
                all(feasible) && ...
                max(abs(Fxf_max-Fyf_max)) < 1e-3 && ...
                max(abs(Fxr_max-Fyr_max)) < 1e-3;

        case 2  % Moderate cornering

            behavioural_pass = ...
                all(feasible) && ...
                all(Fxf_max < Fyf_max) && ...
                all(Fxr_max < Fyr_max);

        case 3  % Combined braking and cornering

            behavioural_pass = ...
                all(feasible) && ...
                all(Fxf_max < Fyf_max) && ...
                all(Fxr_max < Fyr_max);

        case 4  % Excessive lateral demand

            behavioural_pass = ...
                all(~feasible) && ...
                all(Fxf_max < 1e-6) && ...
                all(Fxr_max < 1e-6);

        case 5  % Excessive rear traction

            behavioural_pass = ...
                all(~feasible) && ...
                all(Fxr_max > 0);

        case 6  % Changing axle loads

            front_0 = mean(Fyf_max(t >= 5 & t < 9));
            front_1 = mean(Fyf_max(t >= 15 & t < 19));
            front_2 = mean(Fyf_max(t >= 25 & t < 29));

            behavioural_pass = ...
                front_1 > front_0 && ...
                front_2 < front_0 && ...
                all(feasible);

        case 7  % Changing curvature

            v0 = mean(vlim(t >= 5 & t < 9));
            v1 = mean(vlim(t >= 15 & t < 19));
            v2 = mean(vlim(t >= 25 & t < 29));

            behavioural_pass = ...
                v0 > v1 && ...
                v1 > v2 && ...
                all(feasible);

    end

    %% 13 - Final Test Result

    passed = numerical_pass && behavioural_pass;
    all_passed(k) = passed;

    fprintf('  Front lateral error:  %.8f N\n', front_lat_error);
    fprintf('  Rear lateral error:   %.8f N\n', rear_lat_error);
    fprintf('  Front long. error:    %.8f N\n', front_long_error);
    fprintf('  Rear long. error:     %.8f N\n', rear_long_error);
    fprintf('  Corner speed error:   %.8f m/s\n', speed_error);
    fprintf('  Feasibility check:    %s\n', string(feasibility_pass));
    fprintf('  Numerical check:      %s\n', string(numerical_pass));
    fprintf('  Behavioural check:    %s\n', string(behavioural_pass));

    if passed
        fprintf('%s : PASS\n', test_names{k});
    else
        fprintf('%s : FAIL\n', test_names{k});
    end

    %% 14 - Save PNG Results

    fig = figure('Visible', 'off');

    tiledlayout(2,2);

    nexttile;
    plot(t, Fxf_max, 'LineWidth', 1.5);
    hold on;
    plot(t, Fxr_max, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Longitudinal Grip [N]');
    legend('Front', 'Rear', 'Location', 'best');

    nexttile;
    plot(t, Fyf_max, 'LineWidth', 1.5);
    hold on;
    plot(t, Fyr_max, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Lateral Capacity [N]');
    legend('Front', 'Rear', 'Location', 'best');

    nexttile;
    plot(t, vlim, 'LineWidth', 1.5);
    grid on;
    xlabel('Time [s]');
    ylabel('Cornering Speed Limit [m/s]');

    nexttile;
    stairs(t, double(feasible), 'LineWidth', 1.5);
    grid on;
    ylim([-0.1 1.1]);
    xlabel('Time [s]');
    ylabel('Tyre Grip Feasible [-]');

    sgtitle(strrep(test_names{k}, '_', ' '));

    exportgraphics(fig, ...
        fullfile(results_dir, [test_names{k} '.png']), ...
        'Resolution', 300);

    close(fig);

end

%% 15 - Close Harness and Summary

sltest.harness.close(subsystem, harness);

fprintf('\n====================================\n');
fprintf('TYRE CONSTRAINTS VALIDATION SUMMARY\n');
fprintf('====================================\n');

fprintf('Tests passed: %d / %d\n', ...
    sum(all_passed), numel(all_passed));

if all(all_passed)
    fprintf('OVERALL RESULT: PASS\n');
else
    fprintf('OVERALL RESULT: FAIL\n');
end
