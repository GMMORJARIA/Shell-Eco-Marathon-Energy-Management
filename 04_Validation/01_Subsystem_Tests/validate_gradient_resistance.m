
%% =========================================================
% WARWICK ECO RACING
% Gradient Resistance - Analytical Verification Values
%
% Run main.m first.
%% =========================================================

clc;

%% Test Parameters

gradient_deg = [-10, -5, 0, 5, 10];

gradient_rad = deg2rad(gradient_deg);

%% Calculate Expected Forces

F_gradient = vehicle.mass * vehicle.g .* ...
    sin(gradient_rad);

%% Display Results

fprintf('\nGRADIENT RESISTANCE REFERENCE VALUES\n');
fprintf('------------------------------------\n');

for i = 1:length(gradient_deg)

    fprintf('Gradient: %+5.1f deg | Force: %+8.3f N\n', ...
        gradient_deg(i), F_gradient(i));

end

%% Plot Results

figure('Name', 'Gradient Resistance Verification')

plot(gradient_deg, F_gradient, '-o', ...
    'LineWidth', 1.5)

xlabel('Road Gradient [deg]')
ylabel('Gradient Resistance [N]');

title('Gradient Resistance vs Road Angle');

grid on;
yline(0, '--');
