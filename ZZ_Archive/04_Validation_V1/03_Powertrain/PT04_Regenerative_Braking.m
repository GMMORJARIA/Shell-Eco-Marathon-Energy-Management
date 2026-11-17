
function passed = PT04_Regenerative_Braking()

% =========================================================
% WER - Mapped Motor Validation
% PT04 - Regenerative Braking
%
% Objective:
% Verify regenerative torque, current direction,
% conversion losses and energy balance.
% =========================================================

fprintf('\n--- PT04: Regenerative Braking ---\n');

%% Test conditions

Tcmd = -3;       % Nm
omega = 200;     % rad/s
V = 48;          % V
eta = 90;        % % calibration setting

%% Run simulation

result = run_motor_case(Tcmd, omega, V, eta, 1, true);;

t = result.time(:);
T = result.motor_torque(:);
I = result.battery_current(:);
Pdc = result.dc_power(:);

%% Mechanical power

Pmech = T .* omega;

%% Motor and drive losses

Ploss = Pdc - Pmech;

%% Steady-state values

Tfinal = T(end);
Ifinal = I(end);
Pdc_final = Pdc(end);
Pmech_final = Pmech(end);
Ploss_final = Ploss(end);

%% Independent electrical checks

% Recalculate DC power from voltage and current
Pdc_reference = V .* I;

power_balance_error = max(abs( ...
    Pdc - Pdc_reference));

% Energy over the simulation
Emech = trapz(t, Pmech);
Edc = trapz(t, Pdc);
Eloss = trapz(t, Ploss);

energy_balance_error = abs( ...
    Edc - (Emech + Eloss));

%% Regenerative conversion efficiency

if Pmech_final < 0
    regen_efficiency = ...
        100 * abs(Pdc_final) / abs(Pmech_final);
else
    regen_efficiency = NaN;
end

%% Acceptance criteria

tol.power_balance = 0.1;   % W
tol.energy_balance = 0.1;  % J
tol.torque = 0.01;         % Nm

passed = ...
    abs(Tfinal - Tcmd) < tol.torque && ...
    Ifinal < 0 && ...
    Pdc_final < 0 && ...
    Ploss_final >= -1e-6 && ...
    power_balance_error < tol.power_balance && ...
    energy_balance_error < tol.energy_balance && ...
    regen_efficiency > 0 && ...
    regen_efficiency <= 100;

%% Results

fprintf('Motor torque: %.6f Nm\n', Tfinal);
fprintf('Mechanical power: %.3f W\n', Pmech_final);
fprintf('Battery current: %.3f A\n', Ifinal);
fprintf('DC power: %.3f W\n', Pdc_final);
fprintf('Motor and drive losses: %.3f W\n', Ploss_final);

fprintf('Regenerative efficiency: %.3f %%\n', ...
    regen_efficiency);

fprintf('DC power calculation error: %.6f W\n', ...
    power_balance_error);

fprintf('Integrated energy balance error: %.6f J\n', ...
    energy_balance_error);

fprintf('Mechanical energy: %.3f J\n', Emech);
fprintf('DC energy: %.3f J\n', Edc);
fprintf('Conversion losses: %.3f J\n', Eloss);

if passed
    fprintf('PT04: PASS\n');
else
    fprintf('PT04: FAIL\n');
end

%% Plot

fig = figure('Name','PT04 Regenerative Braking');

plot(t, Pmech, 'LineWidth', 1.8);
hold on;

plot(t, Pdc, '--', 'LineWidth', 1.8);
plot(t, Ploss, ':', 'LineWidth', 1.8);

yline(0, 'k-');

xlabel('Time [s]');
ylabel('Power [W]');

title('PT04 - Regenerative Power and Losses');

legend('Mechanical Power', ...
       'Battery DC Power', ...
       'Motor and Drive Losses', ...
       'Location', 'best');

grid on;

save_plot(fig, 'PT04_Regenerative_Braking');

end
