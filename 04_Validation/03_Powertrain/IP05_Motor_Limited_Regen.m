
function passed = IP05_Motor_Limited_Regen()

% =========================================================
% WARWICK ECO RACING
% IP05 - Motor-Limited Regenerative Braking Verification
%
% Verifies:
% 1. Regenerative braking is limited by motor capability
% 2. Actual regenerative wheel torque and power
% 3. Friction braking compensates for motor saturation
% 4. Total braking force tracks driver request
% 5. Electrical power balance
% 6. Non-negative transmission and motor losses
%
% Note:
% Friction force is inferred from total braking and
% actual wheel torque. Physical brake and tyre capacity
% are outside the scope of this test.
% =========================================================

fprintf('\n--- IP05: Motor-Limited Regenerative Braking ---\n');

%% 1. Load parameters

validation_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(validation_dir));

run(fullfile(project_root, ...
    '01_Parameters', 'vehicle_parameters.m'));

run(fullfile(project_root, ...
    '01_Parameters', 'powertrain_parameters.m'));

%% 2. Define test conditions

test.motor_torque_request = 0;     % [Nm]
test.braking_force_request = 500;  % [N]
test.battery_voltage = 48;         % [V]
test.vehicle_speed = 5;            % [m/s]
test.max_regen_force = 500;        % [N]

motor_count = 1;                   % [-]
stop_time = 1;                     % [s]

%% 3. Run integrated Powertrain

result = run_integrated_powertrain_case( ...
    test, motor_count, stop_time);

%% 4. Extract simulation outputs

F_total = result.Total_Braking_Force(end);       % [N]
F_traction = result.Traction_Force(end);         % [N]

T_w = result.Total_Wheel_Torque(end);            % [Nm]
P_w = result.Wheel_Mechanical_Power(end);        % [W]

P_dc = result.Total_Motor_DC_Power(end);         % [W]
I_batt = result.Total_Battery_Current(end);      % [A]

P_trans = result.Transmission_Loss_Power(end);   % [W]

%% 5. Independent analytical references

F_request = test.braking_force_request;          % [N]
F_regen_limit = test.max_regen_force;            % [N]

r_w = vehicle.wheel_radius;                      % [m]
v = test.vehicle_speed;                          % [m/s]
V = test.battery_voltage;                        % [V]

i_g = powertrain.transmission.ratio;             % [-]
eta_g = powertrain.transmission.efficiency;      % [-]

% Motor torque limits should be checked against
% the active mapped-motor configuration separately.

%% 6. Calculate actual braking allocation

% Wheel torque is negative during regeneration.
F_regen = max(0, -T_w / r_w);                     % [N]

% Friction braking is inferred from total output.
F_friction = F_total - F_regen;                  % [N]

% Regenerative mechanical power reference
P_w_ref = -F_regen * v;                          % [W]

% Transmission power balance reference
P_trans_ref = abs(P_w_ref) * (1 - eta_g);         % [W]

% Motor shaft power during regeneration
P_motor_ref = P_w_ref + P_trans_ref;             % [W]

% Motor/drive losses
P_motor_loss = P_dc - P_motor_ref;               % [W]

%% 7. Calculate errors

err_total = abs(F_total - F_request);            % [N]
err_wheel_power = abs(P_w - P_w_ref);            % [W]
err_trans = abs(P_trans - P_trans_ref);          % [W]
err_electrical = abs(P_dc - V * I_batt);         % [W]

% Check that motor saturation has occurred.
motor_limited = ...
    F_regen < min(F_request, F_regen_limit) - 1; % [-]

%% 8. Acceptance criteria

tol.force = 0.1;          % [N]
tol.power = 1.0;          % [W]
tol.transmission = 1.0;   % [W]
tol.electrical = 0.1;     % [W]

passed = ...
    motor_limited && ...
    err_total < tol.force && ...
    err_wheel_power < tol.power && ...
    err_trans < tol.transmission && ...
    err_electrical < tol.electrical && ...
    abs(F_traction) < tol.force && ...
    F_regen > 0 && ...
    F_friction > 0 && ...
    F_friction <= F_request && ...
    P_w < 0 && ...
    P_dc < 0 && ...
    I_batt < 0 && ...
    P_trans >= 0 && ...
    P_motor_loss >= -tol.power;

%% 9. Print verification results

fprintf('\nRequested braking: %.3f N\n', F_request);

fprintf('Actual regenerative braking: %.3f N\n', ...
    F_regen);

fprintf('Inferred friction braking: %.3f N\n', ...
    F_friction);

fprintf('Total braking delivered: %.3f N\n', ...
    F_total);

fprintf('Wheel torque: %.3f Nm\n', T_w);
fprintf('Wheel power: %.3f W\n', P_w);

fprintf('Motor DC power: %.3f W\n', P_dc);
fprintf('Battery current: %.3f A\n', I_batt);

fprintf('Transmission losses: %.3f W\n', P_trans);
fprintf('Motor/drive losses: %.3f W\n', P_motor_loss);

fprintf('Braking force tracking error: %.6f N\n', ...
    err_total);

fprintf('Electrical balance error: %.6f W\n', ...
    err_electrical);

fprintf('Motor saturation detected: %d\n', motor_limited);

if passed
    fprintf('IP05: PASS\n');
else
    fprintf('IP05: FAIL\n');
end

%% 10. Verification figure

fig = figure('Name', 'IP05 Motor-Limited Regeneration', ...
    'Color', 'w', ...
    'Position', [100 100 1000 650]);

t = tiledlayout(2, 2, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

% Plot 1 - Braking force allocation
nexttile;

b = bar([F_regen, F_friction, F_total]);

b.FaceColor = 'flat';
b.CData = [0.20 0.45 0.75;
           0.90 0.45 0.15;
           0.25 0.65 0.45];

xticks(1:3);
xticklabels({'Regenerative', 'Friction', 'Total'});

ylabel('Braking Force [N]');
title('Braking Force Allocation');

ylim([0, max(F_request, F_total)*1.25]);
grid on;

% Plot 2 - Requested vs delivered braking
nexttile;

b = bar([F_request, F_total]);

b.FaceColor = 'flat';
b.CData = [0.20 0.45 0.75;
           0.90 0.45 0.15];

xticks([1 2]);
xticklabels({'Requested', 'Delivered'});

ylabel('Braking Force [N]');
title('Total Braking Verification');

ylim([0, max(F_request, F_total)*1.25]);
grid on;

% Plot 3 - Regenerative wheel power
nexttile;

bar([P_w_ref, P_w]);

xticks([1 2]);
xticklabels({'Analytical', 'Simulink'});

ylabel('Wheel Mechanical Power [W]');
title('Regenerative Wheel Power');

grid on;

% Plot 4 - Power losses
nexttile;

b = bar([P_trans, P_motor_loss]);

b.FaceColor = 'flat';
b.CData = [0.20 0.45 0.75;
           0.90 0.45 0.15];

xticks([1 2]);
xticklabels({'Transmission', 'Motor/Drive'});

ylabel('Power Loss [W]');
title('Regenerative Power Losses');

grid on;

title(t, ...
    'IP05 - Motor-Limited Regenerative Braking Verification', ...
    'FontWeight', 'bold', ...
    'FontSize', 14);

save_plot(fig, 'IP05_Motor_Limited_Regen');

end
