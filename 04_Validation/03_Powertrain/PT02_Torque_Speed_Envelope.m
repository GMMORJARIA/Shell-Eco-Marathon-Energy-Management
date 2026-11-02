function passed = PT02_Torque_Speed_Envelope()

% =========================================================
% PT02 - Torque-Speed Envelope
% =========================================================

fprintf('\n--- PT02: Torque-Speed Envelope ---\n');

Tmax = 10;
Pmax = 2000;
V = 48;

rpm = linspace(100, 5000, 30);
omega = rpm * 2*pi/60;

Tsim = zeros(size(omega));
Tref = zeros(size(omega));

for k = 1:length(omega)

    % Request torque above motor limit
    result = run_motor_case(20, omega(k), V, 100, 0.3);

    Tsim(k) = result.motor_torque(end);

    Tref(k) = min(Tmax, Pmax/omega(k));

end

error = abs(Tsim - Tref);

max_error = max(error);

passed = max_error < 0.1;

fprintf('Maximum torque error: %.6f Nm\n', max_error);

if passed
    fprintf('PT02: PASS\n');
else
    fprintf('PT02: FAIL\n');
end

fig = figure('Name','PT02 Torque Speed Envelope');
plot(rpm, Tsim, 'o-', 'LineWidth', 1.6);
hold on;

plot(rpm, Tref, '--', 'LineWidth', 1.6);

xlabel('Motor Speed [rpm]');
ylabel('Maximum Motor Torque [Nm]');
title('PT02 - Torque-Speed Envelope Validation');

legend('Simulink', 'Analytical Reference', ...
       'Location', 'best');

grid on;
save_plot(fig, 'PT02_Torque_Speed_Envelope');
end