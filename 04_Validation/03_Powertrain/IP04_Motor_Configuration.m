
function passed = IP04_Motor_Configuration()

% =========================================================
% WARWICK ECO RACING
% IP04 - Integrated Motor Configuration Verification
%
% Tests:
% 1. Single-motor configuration
% 2. Dual-motor configuration
% 3. Total wheel torque conservation
% 4. Traction force and wheel power
% 5. Electrical power balance
% 6. Transmission losses
%
% Note:
% Individual motor torque distribution is verified
% separately by the CF subsystem tests.
% =========================================================

fprintf('\n--- IP04: Integrated Motor Configuration ---\n');

%% 1. Load parameters

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

run(fullfile(project_root, ...
    '01_Parameters', 'vehicle_parameters.m'));

run(fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m'));

%% 2. Define test conditions

test.motor_torque_request = 3;   % [Nm]
test.braking_force_request = 0;  % [N]
test.battery_voltage = 48;       % [V]
test.vehicle_speed = 5;          % [m/s]
test.max_regen_force = 60;       % [N]

stop_time = 1;                   % [s]

%% 3. Run both configurations

result_1 = run_integrated_powertrain_case( ...
    test, 1, stop_time);

result_2 = run_integrated_powertrain_case( ...
    test, 2, stop_time);

%% 4. Extract final simulation outputs

T_w = [result_1.Total_Wheel_Torque(end), ...
       result_2.Total_Wheel_Torque(end)];

F_t = [result_1.Traction_Force(end), ...
       result_2.Traction_Force(end)];

F_b = [result_1.Total_Braking_Force(end), ...
       result_2.Total_Braking_Force(end)];

P_w = [result_1.Wheel_Mechanical_Power(end), ...
       result_2.Wheel_Mechanical_Power(end)];

P_dc = [result_1.Total_Motor_DC_Power(end), ...
        result_2.Total_Motor_DC_Power(end)];

I_batt = [result_1.Total_Battery_Current(end), ...
          result_2.Total_Battery_Current(end)];

P_trans = [result_1.Transmission_Loss_Power(end), ...
           result_2.Transmission_Loss_Power(end)];

%% 5. Independent analytical references

T_request = test.motor_torque_request;   % [Nm]
v = test.vehicle_speed;                  % [m/s]
V = test.battery_voltage;                % [V]

i_g = powertrain.transmission.ratio;       % [-]
eta_g = powertrain.transmission.efficiency; % [-]
r_w = vehicle.wheel_radius;                % [m]

omega_m_ref = (v / r_w) * i_g;            % [rad/s]

% Both configurations must preserve total torque
T_w_ref = T_request * i_g * eta_g;        % [Nm]

F_t_ref = T_w_ref / r_w;                  % [N]
P_w_ref = F_t_ref * v;                    % [W]

P_motor_ref = T_request * omega_m_ref;   % [W]
P_trans_ref = P_motor_ref - P_w_ref;      % [W]

% Expected values for both configurations
T_w_expected = [T_w_ref, T_w_ref];
F_t_expected = [F_t_ref, F_t_ref];
P_w_expected = [P_w_ref, P_w_ref];
P_trans_expected = [P_trans_ref, P_trans_ref];

%% 6. Calculate verification errors

err_torque = abs(T_w - T_w_expected);
err_force = abs(F_t - F_t_expected);
err_power = abs(P_w - P_w_expected);
err_trans = abs(P_trans - P_trans_expected);

err_electrical = abs(P_dc - V .* I_batt);

% Difference between configurations
delta_torque = abs(T_w(2) - T_w(1));  % [Nm]
delta_force = abs(F_t(2) - F_t(1));   % [N]

%% 7. Acceptance criteria

tol.torque = 0.01;       % [Nm]
tol.force = 0.1;         % [N]
tol.power = 1.0;         % [W]
tol.transmission = 1.0;  % [W]
tol.electrical = 0.1;    % [W]

% Inferred motor/drive losses for each configuration
P_motor_loss = P_dc - P_motor_ref;  % [W]

passed = ...
    all(err_torque < tol.torque) && ...
    all(err_force < tol.force) && ...
    all(err_power < tol.power) && ...
    all(err_trans < tol.transmission) && ...
    all(err_electrical < tol.electrical) && ...
    delta_torque < tol.torque && ...
    delta_force < tol.force && ...
    all(abs(F_b) < tol.force) && ...
    all(P_dc > 0) && ...
    all(I_batt > 0) && ...
    all(P_motor_loss >= 0) && ...
    all(P_trans >= 0);

%% 8. Print results

fprintf('\n%-28s %12s %12s\n', ...
    'Quantity', 'Single', 'Dual');

fprintf('%s\n', repmat('-', 1, 56));

fprintf('%-28s %12.3f %12.3f\n', ...
    'Wheel torque [Nm]', T_w);

fprintf('%-28s %12.3f %12.3f\n', ...
    'Traction force [N]', F_t);

fprintf('%-28s %12.3f %12.3f\n', ...
    'Wheel power [W]', P_w);

fprintf('%-28s %12.3f %12.3f\n', ...
    'Transmission losses [W]', P_trans);

fprintf('%-28s %12.3f %12.3f\n', ...
    'DC power [W]', P_dc);

fprintf('%-28s %12.3f %12.3f\n', ...
    'Battery current [A]', I_batt);

fprintf('%-28s %12.3f %12.3f\n', ...
    'Motor/drive losses [W]', P_motor_loss);

fprintf('\nAnalytical wheel torque: %.3f Nm\n', T_w_ref);
fprintf('Analytical traction force: %.3f N\n', F_t_ref);

fprintf('Maximum electrical balance error: %.6f W\n', ...
    max(err_electrical));

fprintf('DC power difference (single - dual): %.3f W\n', ...
    P_dc(1) - P_dc(2));

if passed
    fprintf('IP04: PASS\n');
else
    fprintf('IP04: FAIL\n');
end

%% 9. Verification figure

fig = figure('Name', 'IP04 Motor Configuration', ...
    'Color', 'w', ...
    'Position', [100 100 1000 650]);

t = tiledlayout(2, 2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

% Plot 1 - Wheel torque
nexttile;

bar([T_w_expected(:), T_w(:)]);

xticks([1 2]);
xticklabels({'Single Motor', 'Dual Motor'});
ylabel('Wheel Torque [Nm]');
title('Wheel Torque Verification');
legend('Analytical', 'Simulink', 'Location', 'best');
grid on;

% Plot 2 - Traction force
nexttile;

bar([F_t_expected(:), F_t(:)]);

xticks([1 2]);
xticklabels({'Single Motor', 'Dual Motor'});
ylabel('Traction Force [N]');
title('Traction Force Verification');
legend('Analytical', 'Simulink', 'Location', 'best');
grid on;

% Plot 3 - Wheel mechanical power
nexttile;

bar([P_w_expected(:), P_w(:)]);

xticks([1 2]);
xticklabels({'Single Motor', 'Dual Motor'});
ylabel('Wheel Mechanical Power [W]');
title('Wheel Power Verification');
legend('Analytical', 'Simulink', 'Location', 'best');
grid on;

% Plot 4 - DC electrical power
nexttile;

b = bar(P_dc);

b.FaceColor = 'flat';
b.CData = [0.20 0.45 0.75;
           0.90 0.45 0.15];

xticks([1 2]);
xticklabels({'Single Motor', 'Dual Motor'});
ylabel('Motor DC Power [W]');
title('Electrical Power Comparison');

ylim([0, max(P_dc) * 1.25]);

for k = 1:2
    text(k, P_dc(k) + max(P_dc)*0.04, ...
        sprintf('%.1f W', P_dc(k)), ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 10);
end

grid on;

title(t, 'IP04 - Integrated Motor Configuration Verification', ...
    'FontWeight', 'bold', ...
    'FontSize', 14);

save_plot(fig, 'IP04_Motor_Configuration');

end
