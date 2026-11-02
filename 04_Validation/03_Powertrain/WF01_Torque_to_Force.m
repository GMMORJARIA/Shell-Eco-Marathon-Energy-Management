
function passed = WF01_Torque_to_Force()
% WF01 - Torque-to-force conversion
% Torque [Nm], force [N], radius [m].

    fprintf('\n--- WF01: Torque-to-Force Conversion ---\n');

    torque_values = linspace(-50, 50, 41); % [Nm]
    actual_force = zeros(size(torque_values)); % [N]
    expected_force = zeros(size(torque_values)); % [N]

    for k = 1:numel(torque_values)
        r = run_wheel_force_case(torque_values(k), 25);

        actual_force(k) = r.requested_force;
        expected_force(k) = ...
            torque_values(k) / r.wheel_radius;
    end

    errors = abs(actual_force - expected_force); % [N]
    max_error = max(errors); % [N]

    tolerance = 1e-6; % [N]
    passed = max_error < tolerance;

    fprintf('Maximum force error: %.8f N\n', max_error);

    if passed
        fprintf('WF01: PASS\n');
    else
        fprintf('WF01: FAIL\n');
    end

    fig = figure('Name', 'WF01 Torque-to-Force');

    plot(torque_values, expected_force, 'k--', ...
        'LineWidth', 1.5);
    hold on;

    plot(torque_values, actual_force, 'bo', ...
        'MarkerSize', 4);

    xlabel('Wheel Torque [Nm]');
    ylabel('Requested Wheel Force [N]');
    title('WF01 - Torque-to-Force Conversion');
    legend('Analytical', 'Simulink', 'Location', 'best');
    grid on;

    save_plot(fig, 'WF01_Torque_to_Force');
end
