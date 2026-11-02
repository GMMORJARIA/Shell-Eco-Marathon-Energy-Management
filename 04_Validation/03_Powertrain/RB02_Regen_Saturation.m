
function passed = RB02_Regen_Saturation()
% RB02 - Regenerative braking capability saturation.
% All forces [N].

    fprintf('\n--- RB02: Regenerative Saturation ---\n');

    braking_demand = 200; % [N]

    capacity_values = linspace(0, 250, 51); % [N]

    actual_regen = zeros(size(capacity_values));   % [N]
    actual_friction = zeros(size(capacity_values)); % [N]

    expected_regen = zeros(size(capacity_values));   % [N]
    expected_friction = zeros(size(capacity_values)); % [N]

    for k = 1:numel(capacity_values)

        r = run_regen_case( ...
            braking_demand, capacity_values(k));

        actual_regen(k) = r.regen_force;
        actual_friction(k) = r.friction_force;

        expected_regen(k) = min( ...
            braking_demand, capacity_values(k));

        expected_friction(k) = ...
            braking_demand - expected_regen(k);

    end

    regen_error = max(abs( ...
        actual_regen - expected_regen)); % [N]

    friction_error = max(abs( ...
        actual_friction - expected_friction)); % [N]

    tolerance = 1e-6; % [N]

    capacity_respected = all( ...
        actual_regen <= capacity_values + tolerance);

    passed = regen_error < tolerance && ...
             friction_error < tolerance && ...
             capacity_respected;

    fprintf('Maximum regen force error: %.8f N\n', ...
        regen_error);

    fprintf('Maximum friction force error: %.8f N\n', ...
        friction_error);

    if passed
        fprintf('RB02: PASS\n');
    else
        fprintf('RB02: FAIL\n');
    end

    fig = figure('Name', 'RB02 Regen Saturation');

    plot(capacity_values, expected_regen, 'k--', ...
        'LineWidth', 1.5);
    hold on;

    plot(capacity_values, actual_regen, 'bo', ...
        'MarkerSize', 4);

    plot(capacity_values, capacity_values, 'r:', ...
        'LineWidth', 1.2);

    xlabel('Maximum Regenerative Capability [N]');
    ylabel('Regenerative Braking Request [N]');
    title('RB02 - Regenerative Braking Saturation');

    legend('Analytical', 'Simulink', ...
           'Capability Limit', 'Location', 'best');

    grid on;

    save_plot(fig, 'RB02_Regen_Saturation');

end
