
function passed = TL01_Drive_Torque_Limit()
% TL01 - Positive driving torque saturation.
% All torque values [Nm].

    fprintf('\n--- TL01: Driving Torque Limit ---\n');

    requests = linspace(0, 20, 41); % [Nm]

    actual = zeros(size(requests));   % [Nm]
    expected = zeros(size(requests)); % [Nm]

    for k = 1:numel(requests)

        r = run_torque_controller_case(requests(k));

        actual(k) = r.limited_torque;

        expected(k) = min( ...
            requests(k), r.max_drive_torque);
    end

    error_values = abs(actual - expected); % [Nm]
    max_error = max(error_values); % [Nm]

    tolerance = 1e-6; % [Nm]
    passed = max_error < tolerance;

    fprintf('Maximum driving torque error: %.8f Nm\n', ...
        max_error);

    if passed
        fprintf('TL01: PASS\n');
    else
        fprintf('TL01: FAIL\n');
    end

    fig = figure('Name', 'TL01 Driving Torque Limit');

    plot(requests, expected, 'k--', ...
        'LineWidth', 1.5);
    hold on;

    plot(requests, actual, 'bo', ...
        'MarkerSize', 4);

    xlabel('Requested Motor Torque [Nm]');
    ylabel('Limited Motor Torque [Nm]');
    title('TL01 - Driving Torque Saturation');

    legend('Analytical', 'Simulink', ...
        'Location', 'best');

    grid on;

    save_plot(fig, 'TL01_Drive_Torque_Limit');
end
