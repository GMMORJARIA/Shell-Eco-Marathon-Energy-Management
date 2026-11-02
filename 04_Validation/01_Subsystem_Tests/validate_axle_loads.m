
%% =========================================================
% WARWICK ECO RACING
% Axle Loads - Analytical Reference Values
%
% Run main.m first.
%% =========================================================

clc;

%% Test Accelerations

ax = [-3, -1, 0, 1, 3];

%% Static Axle Loads

Fzf_static = vehicle.mass * vehicle.g * ...
    vehicle.lr / vehicle.wheelbase;

Fzr_static = vehicle.mass * vehicle.g * ...
    vehicle.lf / vehicle.wheelbase;

%% Longitudinal Load Transfer

delta_Fz = vehicle.mass .* ax .* ...
    vehicle.cg_height / vehicle.wheelbase;

%% Dynamic Axle Loads

Fzf = Fzf_static - delta_Fz;
Fzr = Fzr_static + delta_Fz;

%% Conservation Check

Fz_total = Fzf + Fzr;
expected_total = vehicle.mass * vehicle.g;

assert(all(abs(Fz_total - expected_total) < 1e-8), ...
    'Axle load conservation check failed.');

%% Display Results

results = table(ax(:), Fzf(:), Fzr(:), Fz_total(:), ...
    'VariableNames', ...
    {'Acceleration_mps2', 'Front_Load_N', ...
     'Rear_Load_N', 'Total_Load_N'});

disp(results);

%% Plot

figure('Name', 'Axle Load Transfer Verification');

plot(ax, Fzf, '-o', 'LineWidth', 1.5);
hold on;
plot(ax, Fzr, '-s', 'LineWidth', 1.5);

xlabel('Longitudinal Acceleration [m/s^2]');
ylabel('Axle Normal Load [N]');

legend('Front Axle', 'Rear Axle', ...
    'Location', 'best');

title('Longitudinal Axle Load Transfer');
grid on;
