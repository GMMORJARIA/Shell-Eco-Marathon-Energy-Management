
%% WER V2 - LONGITUDINAL DYNAMICS VALIDATION
% Warwick Eco Racing | Shell Eco-marathon
% VD01-VD07: Individual and combined manoeuvre tests

clearvars;
clc;

%% 01 - Initialise

repo_root = fileparts(fileparts(mfilename('fullpath')));

addpath(repo_root);
addpath(fullfile(repo_root, '01_Parameters'));
addpath(fullfile(repo_root, '02_Simulink'));
addpath(fullfile(repo_root, '04_Validation'));

initialise_parameters("test");

model = 'WER_Vehicle_Model_V2';
harness = 'Test_V2_Longitudinal_Dynamics';

subsystem = [model '/01_Vehicle_Dynamics/01_Longitudinal_Dynamics'];

stop_time = test_config.longitudinal.stop_time;

%% 02 - Results Folder

results_dir = fullfile(repo_root, '05_Results', ...
    'Vehicle_Dynamics', 'Longitudinal');

if ~isfolder(results_dir)
    mkdir(results_dir);
end

%% 03 - Define Test Cases
% Profile format:
% [Time (s), Traction (N), Braking (N), Gradient (rad)]
%
% Each row applies from its time until the next row.
% Repeated values are held constant between changes.

test_names = {
    'VD01_Standstill'
    'VD02_Acceleration'
    'VD03_Braking'
    'VD04_Gradient'
    'VD05_Accelerate_Brake_Stop'
    'VD06_Accelerate_Uphill_Level'
    'VD07_Accelerate_Coast_Brake'
};

initial_speeds = [0 0 5 0 0 0 0];  % [m/s]

profiles = {

    % VD01 - Standstill
    [0  0  0  0;
     30 0  0  0];

    % VD02 - Acceleration
    [0  20 0  0;
     30 20 0  0];

    % VD03 - Braking
    [0  0  100 0;
     30 0  100 0];

    % VD04 - Uphill
    [0  100 0  0.05;
     30 100 0  0.05];

    % VD05 - Accelerate, Brake, Stop
    [0  100 0   0;
     10 0   100 0;
     20 0   0   0;
     30 0   0   0];

    % VD06 - Accelerate, Uphill, Level
    [0  100 0  0;
     10 100 0  0.05;
     20 100 0  0;
     30 100 0  0];

    % VD07 - Accelerate, Coast, Brake
    [0  100 0   0;
     10 0   0   0;
     20 0   100 0;
     30 0   100 0]
};

%% 04 - Open Test Harness

load_system(model);
sltest.harness.open(subsystem, harness);

%% 05 - Run Tests

for k = 1:numel(test_names)

    fprintf('\nRunning %s...\n', test_names{k});

    p = profiles{k};

    % Generate time-dependent input profiles
    traction_profile = timeseries(p(:,2), p(:,1));
    braking_profile = timeseries(p(:,3), p(:,1));
    gradient_profile = timeseries(p(:,4), p(:,1));

    % Hold each input until the next specified time
    traction_profile = setinterpmethod(traction_profile, 'zoh');
    braking_profile = setinterpmethod(braking_profile, 'zoh');
    gradient_profile = setinterpmethod(gradient_profile, 'zoh');

    % Initial conditions
    sim_init.v0 = initial_speeds(k);
    sim_init.s0 = 0;

    % Export to Simulink
    assignin('base', 'traction_profile', traction_profile);
    assignin('base', 'braking_profile', braking_profile);
    assignin('base', 'gradient_profile', gradient_profile);
    assignin('base', 'sim_init', sim_init);

    % Run simulation
    out = sim(harness, 'StopTime', num2str(stop_time));

    %% 06 - Extract Results

    logs = out.logsout;

    velocity = logs.get('Vehicle_Velocity').Values;
    acceleration = logs.get('Longitudinal_Acceleration').Values;

    t = velocity.Time;
    v = velocity.Data;
    a = acceleration.Data;

% Additional outputs for numerical verification

F_drag = logs.get('Aerodynamic_Drag').Values.Data;
F_roll = logs.get('Rolling_Resistance').Values.Data;
F_grad = logs.get('Gradient_Resistance').Values.Data;

F_front = logs.get('Front_Axle_Load').Values.Data;
F_rear  = logs.get('Rear_Axle_Load').Values.Data;


    %% 07 - Behavioural Validation

    switch k

        case 1  % Standstill
            passed = max(abs(v)) < 1e-6;

        case 2  % Acceleration
            passed = v(end) > v(1);

        case 3  % Braking
            passed = v(end) >= -1e-6 && ...
                     v(end) < v(1) && ...
                     all(diff(v) <= 1e-5);

        case 4  % Uphill
            passed = v(end) > v(1);

        case 5  % Accelerate, Brake, Stop
            passed = max(v(t <= 10)) > 0 && ...
                     all(v >= -1e-6) && ...
                     abs(v(end)) < 1e-3;

        case 6  % Accelerate, Uphill, Level
            % Compare acceleration before, during and after hill
            a_level1 = mean(a(t >= 8 & t < 9));
            a_uphill = mean(a(t >= 12 & t < 13));
            a_level2 = mean(a(t >= 22 & t < 23));

            passed = a_uphill < a_level1 && ...
                     a_level2 > a_uphill;

        case 7  % Accelerate, Coast, Brake
            v_accel = mean(v(t >= 9 & t < 10));
            v_coast = mean(v(t >= 19 & t < 20));

            passed = v_accel > 0 && ...
                     v_coast < v_accel && ...
                     all(v >= -1e-6);

    end

%% Numerical Verification

% Match input forces to the logged simulation time points
F_traction = interp1(p(:,1), p(:,2), t, 'previous', 'extrap');
F_braking  = interp1(p(:,1), p(:,3), t, 'previous', 'extrap');
theta      = interp1(p(:,1), p(:,4), t, 'previous', 'extrap');

% 1 - Longitudinal force balance
a_expected = (F_traction - F_braking - F_drag ...
              - F_roll - F_grad) / vehicle.mass_eff;

% Exclude stationary points where the standstill constraint acts

moving = v > 1e-3;

% Exclude samples around input transitions
for j = 2:size(p,1)
    if any(p(j,2:4) ~= p(j-1,2:4))
        moving(abs(t - p(j,1)) < 0.02) = false;
    end
end

if any(moving)
    force_error = max(abs(a(moving) - a_expected(moving)));
else
    force_error = 0;
end

force_pass = force_error < 0.01;  % [m/s^2]

% 2 - Axle-load conservation
F_normal_expected = vehicle.mass * vehicle.g .* cos(theta);

load_error = max(abs(F_front + F_rear - F_normal_expected));

load_pass = load_error < 0.1;     % [N]

% 3 - Final test result
passed = passed && force_pass && load_pass;

fprintf('  Force balance error: %.6f m/s^2\n', force_error);
fprintf('  Axle-load error:     %.6f N\n', load_error);

    if passed
        fprintf('%s : PASS\n', test_names{k});
    else
        fprintf('%s : FAIL\n', test_names{k});
    end

    %% 08 - Plot and Save PNG

    fig = figure('Visible', 'off');

    plot(t, v, 'LineWidth', 1.5);
    grid on;

    xlabel('Time [s]');
    ylabel('Vehicle Velocity [m/s]');
    title(strrep(test_names{k}, '_', ' '));

    exportgraphics(fig, ...
        fullfile(results_dir, [test_names{k} '.png']), ...
        'Resolution', 300);

    close(fig);

end

%% 09 - Close Harness

sltest.harness.close(subsystem, harness);

fprintf('\nLongitudinal validation completed.\n');
