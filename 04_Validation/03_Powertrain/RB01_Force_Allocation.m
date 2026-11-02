
function passed = RB01_Force_Allocation()
% RB01 - Regenerative/friction braking allocation.
% All forces [N].

    fprintf('\n--- RB01: Braking Force Allocation ---\n');

    demand_values = linspace(0, 250, 51); % [N]

    max_regen_force = 100; % [N], provisional test capability

    actual_regen = zeros(size(demand_values));    % [N]
    actual_friction = zeros(size(demand_values)); % [N]

    expected_regen = zeros(size(demand_values));    % [N]
    expected_friction = zeros(size(demand_values)); % [N]

    for k = 1:numel(demand_values)

        r = run_regen_case( ...
            demand_values(k), max_regen_force);

        actual_regen(k) = r.regen_force;
        actual_friction(k) = r.friction_force;

        demand = max(demand_values(k), 0); % [N]

        expected_regen(k) = min(demand, max_regen_force);
        expected_friction(k) = demand - expected_regen(k);

    end

    regen_error = max(abs( ...
        actual_regen - expected_regen)); % [N]

    friction_error = max(abs( ...
        actual_friction - expected_friction)); % [N]

    tolerance = 1e-6; % [N]

    passed = regen_error < tolerance && ...
             friction_error < tolerance;

    fprintf('Maximum regen force error: %.8f N\n', ...
        regen_error);

    fprintf('Maximum friction force error: %.8f N\n', ...
        friction_error);

    if passed
        fprintf('RB01: PASS\n');
    else
        fprintf('RB01: FAIL\n');
    end

    fig = figure('Name', 'RB01 Force Allocation');

    plot(demand_values, expected_regen, 'b--', ...
        'LineWidth', 1.5);
    hold on;

    plot(demand_values, actual_regen, 'bo', ...
        'MarkerSize', 4);

    plot(demand_values, expected_friction, 'r--', ...
        'LineWidth', 1.5);

    plot(demand_values, actual_friction, 'rs', ...
        'MarkerSize', 4);

    xlabel('Total Braking Force Demand [N]');
    ylabel('Allocated Braking Force [N]');
    title('RB01 - Regenerative and Friction Braking Allocation');

    legend('Regen Analytical', 'Regen Simulink', ...
           'Friction Analytical', 'Friction Simulink', ...
           'Location', 'best');

    grid on;

    save_plot(fig, 'RB01_Force_Allocation');

end
