
function passed = IP01_Propulsion()

% =========================================================
% WER - Integrated Powertrain Verification
% IP01 - Propulsion
%
% Verifies:
% 1. Wheel torque
% 2. Traction force
% 3. Wheel mechanical power
% 4. Transmission losses
% 5. Electrical power balance
% =========================================================

fprintf('\n--- IP01: Integrated Propulsion ---\n');

%% 1. Load parameters

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

run(fullfile(project_root, ...
    '01_Parameters', 'vehicle_parameters.m'));

run(fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m'));

%% 2. Test conditions

test.motor_torque_request = 3;   % [Nm]
test.braking_force_request = 0;  % [N]
test.battery_voltage = 48;       % [V]
test.vehicle_speed = 5;          % [m/s]
test.max_regen_force = 60;       % [N]

motor_count = 1;                 % [-]
stop_time = 1;                   % [s]

%% 3. Run integrated Powertrain

result = run_integrated_powertrain_case( ...
    test, motor_count, stop_time);

%% 4. Extract steady-state results

T_w = result.Total_Wheel_Torque(end);
F_t = result.Traction_Force(end);
F_b = result.Total_Braking_Force(end);

P_w = result.Wheel_Mechanical_Power(end);
P_dc = result.Total_Motor_DC_Power(end);
P_trans_loss = result.Transmission_Loss_Power(end);
I_batt = result.Total_Battery_Current(end);

%% 5. Independent analytical references

T_m = test.motor_torque_request;  % [Nm]
v = test.vehicle_speed;          % [m/s]
V = test.battery_voltage;        % [V]

i_g = powertrain.transmission.ratio;       % [-]
eta_g = powertrain.transmission.efficiency; % [-]
r_w = vehicle.wheel_radius;               % [m]

omega_m_ref = (v / r_w) * i_g;  % [rad/s]

T_w_ref = T_m * i_g * eta_g;    % [Nm]
F_t_ref = T_w_ref / r_w;        % [N]
P_w_ref = F_t_ref * v;          % [W]

P_m_ref = T_m * omega_m_ref;    % [W]
P_trans_ref = P_m_ref - P_w_ref; % [W]

%% 6. Calculate errors

err_torque = abs(T_w - T_w_ref);
err_force = abs(F_t - F_t_ref);
err_power = abs(P_w - P_w_ref);
err_trans = abs(P_trans_loss - P_trans_ref);

err_electrical = abs(P_dc - V * I_batt);

%% 7. Acceptance criteria

tol.torque = 0.01;       % [Nm]
tol.force = 0.1;         % [N]
tol.power = 1.0;         % [W]
tol.transmission = 1.0;  % [W]
tol.electrical = 0.1;    % [W]

passed = ...
    err_torque < tol.torque && ...
    err_force < tol.force && ...
    err_power < tol.power && ...
    err_trans < tol.transmission && ...
    err_electrical < tol.electrical && ...
    F_t > 0 && ...
    abs(F_b) < tol.force && ...
    P_dc > 0 && ...
    I_batt > 0 && ...
    P_trans_loss >= 0;

%% 8. Print results

fprintf('Wheel torque: %.3f Nm (ref %.3f Nm)\n', ...
    T_w, T_w_ref);

fprintf('Traction force: %.3f N (ref %.3f N)\n', ...
    F_t, F_t_ref);

fprintf('Wheel power: %.3f W (ref %.3f W)\n', ...
    P_w, P_w_ref);

fprintf('Transmission losses: %.3f W (ref %.3f W)\n', ...
    P_trans_loss, P_trans_ref);

fprintf('DC power: %.3f W\n', P_dc);
fprintf('Battery current: %.3f A\n', I_batt);
fprintf('Electrical balance error: %.6f W\n', ...
    err_electrical);

if passed
    fprintf('IP01: PASS\n');
else
    fprintf('IP01: FAIL\n');
end

%% 9. Verification Plots

fig = figure('Name', 'IP01 Integrated Propulsion', ...
    'Color', 'w', ...
    'Position', [100 100 1000 650]);

% Analytical and Simulink results
reference = [T_w_ref, F_t_ref, P_w_ref, P_trans_ref];
simulated = [T_w, F_t, P_w, P_trans_loss];

labels = { ...
    'Wheel Torque [Nm]', ...
    'Traction Force [N]', ...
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

    ylim([0, max([reference(k), simulated(k)]) * 1.25]);

    grid on;
    box on;

    % Display numerical values above bars
    values = [reference(k), simulated(k)];

    for j = 1:2
        text(j, values(j) + max(values)*0.04, ...
            sprintf('%.3f', values(j)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 10);
    end

end

title(t, 'IP01 - Integrated Powertrain Propulsion Verification', ...
    'FontWeight', 'bold', ...
    'FontSize', 14);

% Save verification figure
save_plot(fig, 'IP01_Propulsion');

end
