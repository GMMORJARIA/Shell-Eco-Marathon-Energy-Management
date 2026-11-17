
function passed = IP02_Regenerative_Braking()

% =========================================================
% WER - Integrated Powertrain Verification
% IP02 - Regenerative Braking
%
% Verifies:
% 1. Total braking force
% 2. Negative wheel torque
% 3. Negative wheel mechanical power
% 4. Electrical regeneration and power balance
% 5. Positive transmission losses
% =========================================================

fprintf('\n--- IP02: Integrated Regenerative Braking ---\n');

%% 1. Load parameters

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

run(fullfile(project_root, ...
    '01_Parameters', 'vehicle_parameters.m'));

run(fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m'));

%% 2. Test conditions

test.motor_torque_request = 0;    % [Nm]
test.braking_force_request = 50;  % [N]
test.battery_voltage = 48;        % [V]
test.vehicle_speed = 5;           % [m/s]
test.max_regen_force = 60;        % [N]

motor_count = 1;                  % [-]
stop_time = 1;                    % [s]

%% 3. Run integrated Powertrain

result = run_integrated_powertrain_case( ...
    test, motor_count, stop_time);

%% 4. Extract final results

F_t = result.Traction_Force(end);
F_b = result.Total_Braking_Force(end);

T_w = result.Total_Wheel_Torque(end);
P_w = result.Wheel_Mechanical_Power(end);

P_dc = result.Total_Motor_DC_Power(end);
I_batt = result.Total_Battery_Current(end);

P_trans_loss = result.Transmission_Loss_Power(end);

%% 5. Independent analytical references

F_b_ref = test.braking_force_request;    % [N]
r_w = vehicle.wheel_radius;             % [m]
v = test.vehicle_speed;                 % [m/s]
V = test.battery_voltage;               % [V]

T_w_ref = -F_b_ref * r_w;                % [Nm]
P_w_ref = -F_b_ref * v;                  % [W]

% Transmission regenerative power balance
eta_g = powertrain.transmission.efficiency; % [-]

P_trans_ref = abs(P_w_ref) * (1 - eta_g); % [W]
P_motor_ref = P_w_ref + P_trans_ref;      % [W]

% Motor/drive loss inferred from simulation
P_motor_loss = P_dc - P_motor_ref;       % [W]

%% 6. Calculate errors

err_force = abs(F_b - F_b_ref);
err_torque = abs(T_w - T_w_ref);
err_power = abs(P_w - P_w_ref);
err_trans = abs(P_trans_loss - P_trans_ref);
err_electrical = abs(P_dc - V * I_batt);

%% 7. Acceptance criteria

tol.force = 0.1;          % [N]
tol.torque = 0.01;        % [Nm]
tol.power = 1.0;          % [W]
tol.transmission = 1.0;   % [W]
tol.electrical = 0.1;     % [W]

passed = ...
    err_force < tol.force && ...
    err_torque < tol.torque && ...
    err_power < tol.power && ...
    err_trans < tol.transmission && ...
    err_electrical < tol.electrical && ...
    abs(F_t) < tol.force && ...
    P_dc < 0 && ...
    I_batt < 0 && ...
    P_trans_loss >= 0 && ...
    P_motor_loss >= 0;

%% 8. Print results

fprintf('Braking force: %.3f N (ref %.3f N)\n', ...
    F_b, F_b_ref);

fprintf('Wheel torque: %.3f Nm (ref %.3f Nm)\n', ...
    T_w, T_w_ref);

fprintf('Wheel power: %.3f W (ref %.3f W)\n', ...
    P_w, P_w_ref);

fprintf('Transmission losses: %.3f W (ref %.3f W)\n', ...
    P_trans_loss, P_trans_ref);

fprintf('Motor DC power: %.3f W\n', P_dc);
fprintf('Battery current: %.3f A\n', I_batt);

fprintf('Motor/drive losses: %.3f W\n', ...
    P_motor_loss);

fprintf('Electrical balance error: %.6f W\n', ...
    err_electrical);

if passed
    fprintf('IP02: PASS\n');
else
    fprintf('IP02: FAIL\n');
end

%% 9. Verification figure

fig = figure('Name', 'IP02 Integrated Regenerative Braking', ...
    'Color', 'w', 'Position', [100 100 1000 650]);

reference = [F_b_ref, T_w_ref, P_w_ref, P_trans_ref];
simulated = [F_b, T_w, P_w, P_trans_loss];

labels = { ...
    'Braking Force [N]', ...
    'Wheel Torque [Nm]', ...
    'Wheel Mechanical Power [W]', ...
    'Transmission Loss Power [W]'};

t = tiledlayout(2, 2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

for k = 1:4

    nexttile;

    b = bar([reference(k), simulated(k)]);

    b.FaceColor = 'flat';
    b.CData = [0.20 0.45 0.75;
               0.90 0.45 0.15];

    xticks([1 2]);
    xticklabels({'Analytical', 'Simulink'});

    ylabel(labels{k});
    title(labels{k});

    values = [reference(k), simulated(k)];
    spread = max(abs(values));

    if spread == 0
        spread = 1;
    end

    ylim([min(0, min(values)-0.25*spread), ...
          max(0, max(values)+0.25*spread)]);

    grid on;
    box on;

    for j = 1:2
        offset = sign(values(j)) * spread * 0.06;

        if values(j) == 0
            offset = spread * 0.06;
        end

        text(j, values(j) + offset, ...
            sprintf('%.3f', values(j)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 10);
    end

end

title(t, 'IP02 - Integrated Regenerative Braking Verification', ...
    'FontWeight', 'bold', 'FontSize', 14);

save_plot(fig, 'IP02_Regenerative_Braking');

end
