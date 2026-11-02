
function passed = TL03_Torque_Tracking()
% TL03 - Torque command tracking within limits.
% All torque values [Nm].

    fprintf('\n--- TL03: Torque Command Tracking ---\n');

    % Provisional valid operating range
    requests = linspace(-5, 10, 61); % [Nm]

    actual = zeros(size(requests)); % [Nm]

    for k = 1:numel(requests)

        r = run_torque_controller_case(requests(k));

        % Ensure test requests remain inside limits
        assert(requests(k) >= -r.max_regen_torque && ...
               requests(k) <= r.max_drive_torque, ...
               'TL03 test input exceeds controller limits.');

        actual(k) = r.limited_torque;
    end

    expected = requests; % [Nm]

    error_values = abs(actual - expected); % [Nm]
    max_error = max(error_values); % [Nm]

    tolerance = 1e-6; % [Nm]
    passed = max_error < tolerance;

    fprintf('Maximum tracking error: %.8f Nm\n', ...
        max_error);

    if passed
        fprintf('TL03: PASS\n');
    else
        fprintf('TL03: FAIL\n');
    end

    fig = figure('Name', 'TL03 Torque Tracking');

    plot(requests, expected, 'k--', ...
        'LineWidth', 1.5);
    hold on;

    plot(requests, actual, 'bo', ...
        'MarkerSize', 4);

    xlabel('Requested Motor Torque [Nm]');
    ylabel('Limited Motor Torque [Nm]');
    title('TL03 - Torque Command Tracking');

    legend('Ideal Tracking', 'Simulink', ...
        'Location', 'best');

    grid on;

    save_plot(fig, 'TL03_Torque_Tracking');
end
