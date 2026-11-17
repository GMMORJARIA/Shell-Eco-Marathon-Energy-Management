
function passed = TL02_Regen_Torque_Limit()
% TL02 - Regenerative torque saturation.
% All torque values [Nm].

    fprintf('\n--- TL02: Regenerative Torque Limit ---\n');

    requests = linspace(-15, 0, 41); % [Nm]

    actual = zeros(size(requests));   % [Nm]
    expected = zeros(size(requests)); % [Nm]

    for k = 1:numel(requests)

        r = run_torque_controller_case(requests(k));

        actual(k) = r.limited_torque;

        expected(k) = max( ...
            requests(k), -r.max_regen_torque);
    end

    error_values = abs(actual - expected); % [Nm]
    max_error = max(error_values); % [Nm]

    tolerance = 1e-6; % [Nm]
    passed = max_error < tolerance;

    fprintf('Maximum regenerative torque error: %.8f Nm\n', ...
        max_error);

    if passed
        fprintf('TL02: PASS\n');
    else
        fprintf('TL02: FAIL\n');
    end

    fig = figure('Name', 'TL02 Regenerative Torque Limit');

    plot(requests, expected, 'k--', ...
        'LineWidth', 1.5);
    hold on;

    plot(requests, actual, 'ro', ...
        'MarkerSize', 4);

    xlabel('Requested Motor Torque [Nm]');
    ylabel('Limited Motor Torque [Nm]');
    title('TL02 - Regenerative Torque Saturation');

    legend('Analytical', 'Simulink', ...
        'Location', 'best');

    grid on;

    save_plot(fig, 'TL02_Regen_Torque_Limit');
end
