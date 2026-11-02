
function passed = TR04_Power_Conservation()

% =========================================================
% WER - Transmission Validation
% TR04 - Power Conservation and Mode Switching
% =========================================================

fprintf('\n--- TR04: Power Conservation ---\n');

%% Test cases
% Columns:
% [Motor Torque (Nm), Motor Speed (rad/s)]

cases = [
     5,  200;   % Forward motoring
    -3,  200;   % Forward regeneration
    -5, -200;   % Reverse motoring
     3, -200    % Reverse regeneration
];

n = size(cases,1);

energy_errors = zeros(n,1);
torque_errors = zeros(n,1);
loss_errors = zeros(n,1);
loss_energy = zeros(n,1);
expected_loss_energy = zeros(n,1);
mode_correct = false(n,1);

%% Run cases

for k = 1:n

    Tm = cases(k,1); % [Nm]
    wm = cases(k,2); % [rad/s]

    result = run_transmission_case(Tm, wm, 1);

    ratio = result.ratio;
    eta = result.efficiency;

    % Independent analytical reference
    Pm_ref = Tm * wm; % [W]

    if Pm_ref >= 0

        Tw_ref = Tm * ratio * eta; % [Nm]
        Ploss_ref = Pm_ref * (1-eta); % [W]

    else

        Tw_ref = Tm * ratio / eta; % [Nm]
        Ploss_ref = (-Pm_ref) * (1/eta-1); % [W]

    end

    % Simulated signals
    t = result.time;              % [s]
    Pm = result.motor_power;      % [W]
    Pw = result.wheel_power;      % [W]
    Ploss = result.loss_power;    % [W]

%% Integrated energy [J]
% Constant-input, algebraic transmission test.
% Energy = steady-state power x simulation duration.

duration = 1.0; % [s], matches run_transmission_case(..., 1)

Pm_final = result.motor_power(end); % [W]
Pw_final = result.wheel_power(end);  % [W]
Ploss_final = result.loss_power(end); % [W]

Em = Pm_final * duration;       % [J]
Ew = Pw_final * duration;       % [J]
Eloss = Ploss_final * duration; % [J]
    % Energy balance [J]
    energy_errors(k) = abs(Em - Ew - Eloss);

    % Independent expected output comparisons
    torque_errors(k) = abs( ...
        result.wheel_torque(end) - Tw_ref);

    loss_errors(k) = abs( ...
        result.loss_power(end) - Ploss_ref);

    % Verify the selected operating mode via wheel torque
    mode_correct(k) = ...
        torque_errors(k) < 1e-5;

    loss_energy(k) = Eloss;
expected_loss_energy(k) = ...
    Ploss_ref * duration; % [J]

    fprintf(['Case %d: Tm = %.2f Nm, ', ...
        'wm = %.2f rad/s\n'], k,Tm,wm);

    fprintf('  Energy balance error: %.8f J\n', ...
        energy_errors(k));

    fprintf('  Torque error: %.8f Nm\n', ...
        torque_errors(k));

    fprintf('  Loss power error: %.8f W\n', ...
        loss_errors(k));

end

%% Acceptance criteria

tol.energy = 1e-5; % [J]
tol.torque = 1e-5; % [Nm]
tol.loss = 1e-4;   % [W]

passed = ...
    all(energy_errors < tol.energy) && ...
    all(torque_errors < tol.torque) && ...
    all(loss_errors < tol.loss) && ...
    all(mode_correct) && ...
    all(loss_energy >= -tol.energy);

if passed
    fprintf('TR04: PASS\n');
else
    fprintf('TR04: FAIL\n');
end

%% Plot

fig = figure('Name','TR04 Power Conservation');

bar(1:n, [loss_energy, expected_loss_energy]);

xlabel('Operating Case [-]');
ylabel('Transmission Loss Energy [J]');

title('TR04 - Transmission Energy Conservation');

legend('Simulink', 'Analytical Reference', ...
    'Location', 'best');

xticks(1:n);
xticklabels({'Forward Motoring', ...
    'Forward Regen', ...
    'Reverse Motoring', ...
    'Reverse Regen'});

grid on;

save_plot(fig, 'TR04_Power_Conservation');

end
