
function passed = TR01_Speed_Reduction()

% =========================================================
% WER - Transmission Validation
% TR01 - Speed Reduction
% =========================================================

fprintf('\n--- TR01: Speed Reduction ---\n');

%% Test conditions

motor_speeds = linspace(0, 500, 21); % [rad/s]
motor_torque = 5;                    % [Nm]

actual_speed = zeros(size(motor_speeds));
expected_speed = zeros(size(motor_speeds));

%% Run speed sweep

for k = 1:numel(motor_speeds)

    result = run_transmission_case( ...
        motor_torque, motor_speeds(k), 0.1);

    actual_speed(k) = result.wheel_speed(end);

    expected_speed(k) = ...
        motor_speeds(k) / result.ratio;

end

%% Error calculation

speed_error = abs(actual_speed - expected_speed);

max_error = max(speed_error);

tolerance = 1e-6; % [rad/s]

passed = max_error < tolerance;

fprintf('Maximum wheel speed error: %.8f rad/s\n', ...
    max_error);

if passed
    fprintf('TR01: PASS\n');
else
    fprintf('TR01: FAIL\n');
end

%% Plot

fig = figure('Name','TR01 Speed Reduction');

plot(motor_speeds, actual_speed, ...
    'o-', 'LineWidth', 1.5);

hold on;

plot(motor_speeds, expected_speed, ...
    '--', 'LineWidth', 1.5);

xlabel('Motor Speed [rad/s]');
ylabel('Wheel Speed [rad/s]');

title('TR01 - Transmission Speed Reduction');

legend('Simulink', 'Analytical Reference', ...
    'Location', 'northwest');

grid on;

save_plot(fig, 'TR01_Speed_Reduction');

end
