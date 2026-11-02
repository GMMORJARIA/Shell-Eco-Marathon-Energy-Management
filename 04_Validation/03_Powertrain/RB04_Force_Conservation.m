
function passed = RB04_Force_Conservation()
% RB04 - Braking force conservation.
% All forces [N].

    fprintf('\n--- RB04: Braking Force Conservation ---\n');

    demand_values = [0, 25, 50, 100, 150, 200, 300]; % [N]
    capacity_values = [0, 25, 50, 100, 150, 250];     % [N]

    [D, C] = meshgrid(demand_values, capacity_values);

    total_allocated = zeros(size(D)); % [N]
    expected_total = max(D, 0);       % [N]

    balance_error = zeros(size(D)); % [N]

    tolerance = 1e-6; % [N]

    valid_allocations = true(size(D));

    for k = 1:numel(D)

        r = run_regen_case(D(k), C(k));

        total_allocated(k) = ...
            r.regen_force + r.friction_force;

        balance_error(k) = abs( ...
            total_allocated(k) - expected_total(k));

        valid_allocations(k) = ...
            r.regen_force >= -tolerance && ...
            r.friction_force >= -tolerance && ...
            r.regen_force <= C(k) + tolerance && ...
            r.regen_force <= D(k) + tolerance;

    end

    max_error = max(balance_error(:)); % [N]

    passed = max_error < tolerance && ...
             all(valid_allocations(:));

    fprintf('Maximum force balance error: %.8f N\n', ...
        max_error);

    if passed
        fprintf('RB04: PASS\n');
    else
        fprintf('RB04: FAIL\n');
    end

    fig = figure('Name', 'RB04 Force Conservation');

    scatter(expected_total(:), total_allocated(:), ...
        40, 'filled');
    hold on;

    limits = [min(expected_total(:)), ...
              max(expected_total(:))];

    plot(limits, limits, 'k--', 'LineWidth', 1.5);

    xlabel('Requested Braking Force [N]');
    ylabel('Total Allocated Braking Force [N]');
    title('RB04 - Braking Force Conservation');

    legend('Simulink', 'Ideal Agreement', ...
        'Location', 'best');

    grid on;
    axis equal;

    save_plot(fig, 'RB04_Force_Conservation');

end
