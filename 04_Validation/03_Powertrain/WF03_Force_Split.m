
function passed = WF03_Force_Split()
% WF03 - Traction and braking force allocation.
% Torque [Nm], force [N], radius [m].

    fprintf('\n--- WF03: Traction/Braking Force Split ---\n');

    torque_values = linspace(-50, 50, 41); % [Nm]

    actual_traction = zeros(size(torque_values)); % [N]
    actual_braking = zeros(size(torque_values));  % [N]

    expected_traction = zeros(size(torque_values)); % [N]
    expected_braking = zeros(size(torque_values));  % [N]

    reconstruction_error = zeros(size(torque_values)); % [N]

    for k = 1:numel(torque_values)

        r = run_wheel_force_case(torque_values(k), 25);

        F = torque_values(k) / r.wheel_radius; % [N]

        expected_traction(k) = max(F, 0);
        expected_braking(k) = max(-F, 0);

        actual_traction(k) = r.traction_force;
        actual_braking(k) = r.braking_force;

        reconstruction_error(k) = abs( ...
            (r.traction_force - r.braking_force) ...
            - r.requested_force);
    end

    traction_error = max(abs( ...
        actual_traction - expected_traction)); % [N]

    braking_error = max(abs( ...
        actual_braking - expected_braking)); % [N]

    max_reconstruction_error = ...
        max(reconstruction_error); % [N]

    tolerance = 1e-6; % [N]

    nonnegative = all(actual_traction >= -tolerance) && ...
                  all(actual_braking >= -tolerance);

    no_overlap = all( ...
        actual_traction .* actual_braking <= tolerance^2);

    passed = traction_error < tolerance && ...
             braking_error < tolerance && ...
             max_reconstruction_error < tolerance && ...
             nonnegative && no_overlap;

    fprintf('Maximum traction error: %.8f N\n', ...
        traction_error);

    fprintf('Maximum braking error: %.8f N\n', ...
        braking_error);

    fprintf('Maximum reconstruction error: %.8f N\n', ...
        max_reconstruction_error);

    if passed
        fprintf('WF03: PASS\n');
    else
        fprintf('WF03: FAIL\n');
    end

    fig = figure('Name', 'WF03 Force Split');

    plot(torque_values, expected_traction, 'b--', ...
        'LineWidth', 1.5);
    hold on;

    plot(torque_values, actual_traction, 'bo', ...
        'MarkerSize', 4);

    plot(torque_values, expected_braking, 'r--', ...
        'LineWidth', 1.5);

    plot(torque_values, actual_braking, 'rs', ...
        'MarkerSize', 4);

    xlabel('Wheel Torque [Nm]');
    ylabel('Force Request [N]');
    title('WF03 - Traction and Braking Force Split');

    legend('Traction Analytical', 'Traction Simulink', ...
           'Braking Analytical', 'Braking Simulink', ...
           'Location', 'best');

    grid on;

    save_plot(fig, 'WF03_Force_Split');
end
