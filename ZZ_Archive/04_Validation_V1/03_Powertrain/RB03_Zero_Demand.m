
function passed = RB03_Zero_Demand()
% RB03 - Zero and invalid negative input handling.
% All forces [N].

    fprintf('\n--- RB03: Zero and Negative Demand ---\n');

    % [Braking Demand (N), Regen Capability (N)]
    cases = [ ...
         0, 100;
       -10, 100;
       -50, 100;
         0,   0;
       100, -20;
       100,   0;
       -20, -10];

    n = size(cases, 1);

    actual_regen = zeros(n, 1);    % [N]
    actual_friction = zeros(n, 1); % [N]

    expected_regen = zeros(n, 1);    % [N]
    expected_friction = zeros(n, 1); % [N]

    for k = 1:n

        demand = max(cases(k, 1), 0); % [N]
        capacity = max(cases(k, 2), 0); % [N]

        expected_regen(k) = min(demand, capacity);
        expected_friction(k) = demand - expected_regen(k);

        r = run_regen_case(cases(k, 1), cases(k, 2));

        actual_regen(k) = r.regen_force;
        actual_friction(k) = r.friction_force;

    end

    regen_error = max(abs( ...
        actual_regen - expected_regen)); % [N]

    friction_error = max(abs( ...
        actual_friction - expected_friction)); % [N]

    tolerance = 1e-6; % [N]

    nonnegative = all(actual_regen >= -tolerance) && ...
                  all(actual_friction >= -tolerance);

    passed = regen_error < tolerance && ...
             friction_error < tolerance && ...
             nonnegative;

    fprintf('Maximum regen error: %.8f N\n', regen_error);
    fprintf('Maximum friction error: %.8f N\n', friction_error);

    if passed
        fprintf('RB03: PASS\n');
    else
        fprintf('RB03: FAIL\n');
    end

    fig = figure('Name', 'RB03 Zero Demand');

    bar(1:n, [actual_regen, actual_friction], 'grouped');

    xlabel('Test Case [-]');
    ylabel('Allocated Braking Force [N]');
    title('RB03 - Zero and Invalid Input Handling');

    legend('Regenerative Braking', 'Friction Braking', ...
        'Location', 'best');

    xticks(1:n);
    grid on;

    save_plot(fig, 'RB03_Zero_Demand');

end
