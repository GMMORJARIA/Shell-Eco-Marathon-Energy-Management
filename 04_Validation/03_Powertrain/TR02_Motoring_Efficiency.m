
function passed = TR02_Motoring_Efficiency()

% =========================================================
% WER - Transmission Validation
% TR02 - Motoring Torque and Efficiency
% =========================================================

fprintf('\n--- TR02: Motoring Efficiency ---\n');

%% Test conditions

torque_requests = linspace(1, 10, 20); % [Nm]
motor_speed = 200;                     % [rad/s]

actual_torque = zeros(size(torque_requests));
expected_torque = zeros(size(torque_requests));

actual_losses = zeros(size(torque_requests));
expected_losses = zeros(size(torque_requests));

%% Run torque sweep

for k = 1:numel(torque_requests)

    result = run_transmission_case( ...
        torque_requests(k), motor_speed, 0.1);

    ratio = result.ratio;
    eta = result.efficiency;

    actual_torque(k) = result.wheel_torque(end);
    actual_losses(k) = result.loss_power(end);

    expected_torque(k) = ...
        torque_requests(k) * ratio * eta;

    expected_losses(k) = ...
        torque_requests(k) * motor_speed * (1-eta);

end

%% Errors

torque_error = max(abs( ...
    actual_torque - expected_torque));

loss_error = max(abs( ...
    actual_losses - expected_losses));

passed = torque_error < 1e-5 && ...
         loss_error < 1e-4;

fprintf('Maximum wheel torque error: %.8f Nm\n', ...
    torque_error);

fprintf('Maximum loss power error: %.8f W\n', ...
    loss_error);

if passed
    fprintf('TR02: PASS\n');
else
    fprintf('TR02: FAIL\n');
end

%% Plot

fig = figure('Name','TR02 Motoring Efficiency');

tiledlayout(2,1);

nexttile;

plot(torque_requests, actual_torque, ...
    'o-', 'LineWidth', 1.5);

hold on;

plot(torque_requests, expected_torque, ...
    '--', 'LineWidth', 1.5);

ylabel('Wheel Torque [Nm]');

legend('Simulink', 'Analytical', ...
    'Location', 'northwest');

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
    'Location', 'northwest');

grid on;

sgtitle('TR02 - Motoring Torque and Loss Verification');

save_plot(fig, 'TR02_Motoring_Efficiency');

end
