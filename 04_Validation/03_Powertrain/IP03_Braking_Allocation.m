
function passed = IP03_Braking_Allocation()

% =========================================================
% WER - Integrated Powertrain Verification
% IP03 - Regenerative and Friction Braking Allocation
%
% Verifies:
% 1. Regenerative braking force allocation
% 2. Friction braking force allocation (inferred)
% 3. Total braking force
% 4. Regenerative wheel torque and power
% 5. Electrical power balance
% =========================================================

fprintf('\n--- IP03: Integrated Braking Allocation ---\n');

%% 1. Load parameters

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

run(fullfile(project_root, ...
    '01_Parameters', 'vehicle_parameters.m'));

run(fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m'));

%% 2. Test conditions

test.motor_torque_request = 0;     % [Nm]
test.braking_force_request = 100;  % [N]
test.battery_voltage = 48;         % [V]
test.vehicle_speed = 5;           % [m/s]
test.max_regen_force = 40;         % [N]

motor_count = 1;                  % [-]
stop_time = 1;                    % [s]

%% 3. Run integrated Powertrain

result = run_integrated_powertrain_case( ...
    test, motor_count, stop_time);

%% 4. Extract results

F_total = result.Total_Braking_Force(end);
F_traction = result.Traction_Force(end);

T_w = result.Total_Wheel_Torque(end);
P_w = result.Wheel_Mechanical_Power(end);

P_dc = result.Total_Motor_DC_Power(end);
I_batt = result.Total_Battery_Current(end);
P_trans_loss = result.Transmission_Loss_Power(end);

%% 5. Independent analytical references

F_request = test.braking_force_request;  % [N]
F_regen_max = test.max_regen_force;      % [N]
r_w = vehicle.wheel_radius;             % [m]
v = test.vehicle_speed;                 % [m/s]
V = test.battery_voltage;               % [V]

F_regen_ref = min(F_request, F_regen_max); % [N]
F_friction_ref = F_request - F_regen_ref;  % [N]

T_w_ref = -F_regen_ref * r_w;             % [Nm]
P_w_ref = -F_regen_ref * v;               % [W]

eta_g = powertrain.transmission.efficiency; % [-]
P_trans_ref = abs(P_w_ref) * (1 - eta_g);   % [W]

%% 6. Calculate actual braking allocation

% Infer regenerative force from negative wheel torque
F_regen = max(0, -T_w / r_w);           % [N]

% Infer friction force from total braking force
F_friction = F_total - F_regen;         % [N]

%% 7. Calculate errors

err_total = abs(F_total - F_request);
err_regen = abs(F_regen - F_regen_ref);
err_friction = abs(F_friction - F_friction_ref);

err_torque = abs(T_w - T_w_ref);
err_power = abs(P_w - P_w_ref);
err_trans = abs(P_trans_loss - P_trans_ref);

err_electrical = abs(P_dc - V * I_batt);

%% 8. Acceptance criteria

tol.force = 0.1;          % [N]
tol.torque = 0.01;        % [Nm]
tol.power = 1.0;          % [W]
tol.transmission = 1.0;   % [W]
tol.electrical = 0.1;     % [W]

passed = ...
    err_total < tol.force && ...
    err_regen < tol.force && ...
    err_friction < tol.force && ...
    err_torque < tol.torque && ...
    err_power < tol.power && ...
    err_trans < tol.transmission && ...
    err_electrical < tol.electrical && ...
    abs(F_traction) < tol.force && ...
    F_friction >= 0 && ...
    P_dc < 0 && ...
    I_batt < 0;

%% 9. Print results

fprintf('Total braking: %.3f N (ref %.3f N)\n', ...
    F_total, F_request);

fprintf('Regenerative braking: %.3f N (ref %.3f N)\n', ...
    F_regen, F_regen_ref);

fprintf('Friction braking: %.3f N (ref %.3f N)\n', ...
    F_friction, F_friction_ref);

fprintf('Wheel torque: %.3f Nm (ref %.3f Nm)\n', ...
    T_w, T_w_ref);

fprintf('Wheel power: %.3f W (ref %.3f W)\n', ...
    P_w, P_w_ref);

fprintf('Transmission losses: %.3f W (ref %.3f W)\n', ...
    P_trans_loss, P_trans_ref);

fprintf('DC power: %.3f W\n', P_dc);
fprintf('Battery current: %.3f A\n', I_batt);

fprintf('Electrical balance error: %.6f W\n', ...
    err_electrical);

if passed
    fprintf('IP03: PASS\n');
else
    fprintf('IP03: FAIL\n');
end

%% 10. Verification figure

fig = figure('Name', 'IP03 Integrated Braking Allocation', ...
    'Color', 'w', 'Position', [100 100 1000 650]);

reference = [F_regen_ref, F_friction_ref, ...
             F_request, abs(P_w_ref)];

simulated = [F_regen, F_friction, ...
             F_total, abs(P_w)];

labels = { ...
    'Regenerative Braking Force [N]', ...
    'Friction Braking Force [N]', ...
    'Total Braking Force [N]', ...
    'Recovered Wheel Power Magnitude [W]'};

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
    ymax = max(values);

    if ymax == 0
        ymax = 1;
    end

    ylim([0, ymax * 1.25]);

    grid on;
    box on;

    for j = 1:2
        text(j, values(j) + ymax * 0.04, ...
            sprintf('%.3f', values(j)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 10);
    end

end

title(t, 'IP03 - Integrated Braking Allocation Verification', ...
    'FontWeight', 'bold', 'FontSize', 14);

save_plot(fig, 'IP03_Braking_Allocation');

end
