
function passed = WF02_Wheel_Power()
% WF02 - Wheel mechanical power verification.
% Torque [Nm], speed [rad/s], power [W].

    fprintf('\n--- WF02: Wheel Mechanical Power ---\n');

    torque_values = [-40, -20, 0, 20, 40]; % [Nm]
    speed_values = [0, 10, 20, 30, 40];    % [rad/s]

    [T, W] = meshgrid(torque_values, speed_values);

    actual_power = zeros(size(T));   % [W]
    expected_power = T .* W;         % [W]

    for k = 1:numel(T)
        r = run_wheel_force_case(T(k), W(k));
        actual_power(k) = r.wheel_power;
    end

    errors = abs(actual_power - expected_power); % [W]
    max_error = max(errors(:)); % [W]

    tolerance = 1e-6; % [W]
    passed = max_error < tolerance;

    fprintf('Maximum power error: %.8f W\n', max_error);

    if passed
        fprintf('WF02: PASS\n');
    else
        fprintf('WF02: FAIL\n');
    end

    fig = figure('Name', 'WF02 Wheel Power');

    scatter(expected_power(:), actual_power(:), ...
        40, 'filled');
    hold on;

    limits = [min(expected_power(:)), ...
              max(expected_power(:))];

    plot(limits, limits, 'k--', 'LineWidth', 1.5);

    xlabel('Analytical Wheel Power [W]');
    ylabel('Simulink Wheel Power [W]');
    title('WF02 - Wheel Mechanical Power Verification');
    legend('Simulink', 'Ideal Agreement', ...
        'Location', 'best');
    grid on;
    axis equal;

    save_plot(fig, 'WF02_Wheel_Power');
end
