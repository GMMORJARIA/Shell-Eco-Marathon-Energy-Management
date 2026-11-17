
function passed = TR03_Regenerative_Efficiency()

% =========================================================
% WER - Transmission Validation
% TR03 - Regenerative Torque and Efficiency
% =========================================================

fprintf('\n--- TR03: Regenerative Efficiency ---\n');

%% Test conditions

torque_requests = linspace(-1, -10, 20); % [Nm]
motor_speed = 200;                       % [rad/s]

actual_torque = zeros(size(torque_requests));
expected_torque = zeros(size(torque_requests));

actual_losses = zeros(size(torque_requests));
expected_losses = zeros(size(torque_requests));

%% Run regenerative torque sweep

for k = 1:numel(torque_requests)

    result = run_transmission_case( ...
        torque_requests(k), motor_speed, 0.1);

    ratio = result.ratio;
    eta = result.efficiency;

    actual_torque(k) = result.wheel_torque(end);
    actual_losses(k) = result.loss_power(end);

    expected_torque(k) = ...
        torque_requests(k) * ratio / eta;

    expected_losses(k) = ...
        (-torque_requests(k) * motor_speed) ...
        * (1/eta - 1);

end

%% Errors

torque_error = max(abs( ...
    actual_torque - expected_torque));

loss_error = max(abs( ...
    actual_losses - expected_losses));

passed = torque_error < 1e-5 && ...
         loss_error < 1e-4 && ...
         all(actual_losses >= -1e-8);

fprintf('Maximum wheel torque error: %.8f Nm\n', ...
    torque_error);

fprintf('Maximum loss power error: %.8f W\n', ...
    loss_error);

if passed
    fprintf('TR03: PASS\n');
else
    fprintf('TR03: FAIL\n');
end

%% Plot

fig = figure('Name','TR03 Regenerative Efficiency');

tiledlayout(2,1);

nexttile;

plot(torque_requests, actual_torque, ...
    'o-', 'LineWidth', 1.5);

hold on;

plot(torque_requests, expected_torque, ...
    '--', 'LineWidth', 1.5);

ylabel('Wheel Torque [Nm]');

legend('Simulink', 'Analytical', ...
    'Location', 'best');

grid on;

nexttile;

plot(torque_requests, actual_losses, ...
    'o-', 'LineWidth', 1.5);

hold on;

plot(torque_requests, expected_losses, ...
    '--', 'LineWidth', 1.5);

xlabel('Motor Torque [Nm]');
ylabel('Transmission Loss Power [W]');

legend('Simulink', 'Analytical', ...
    'Location', 'best');

grid on;

sgtitle('TR03 - Regenerative Transmission Verification');

save_plot(fig, 'TR03_Regenerative_Efficiency');

end
