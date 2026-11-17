function passed = PT03_Electrical_Losses()

% =========================================================
% PT03 - Electrical Losses and Power Balance
% =========================================================

fprintf('\n--- PT03: Electrical Losses ---\n');

T = 5;
omega = 200;
V = 48;
eta = 90;

result = run_motor_case(T, omega, V, eta, 1, true);

Tactual = result.motor_torque(end);
Pdc = result.dc_power(end);
I = result.battery_current(end);

Pmech = Tactual * omega;

Ploss = Pdc - Pmech;

eta_calculated = 100 * Pmech / Pdc;

% Reference at the calibration operating point
Pmech_ref = T * omega;
Pdc_ref = Pmech_ref / (eta/100);
Ploss_ref = Pdc_ref - Pmech_ref;

power_error = abs(Pdc - Pdc_ref);
loss_error = abs(Ploss - Ploss_ref);

passed = power_error < 5 && loss_error < 5;

fprintf('Mechanical power: %.3f W\n', Pmech);
fprintf('DC power: %.3f W\n', Pdc);
fprintf('Electrical losses: %.3f W\n', Ploss);
fprintf('Efficiency: %.3f %%\n', eta_calculated);
fprintf('Battery current: %.3f A\n', I);

if passed
    fprintf('PT03: PASS\n');
else
    fprintf('PT03: FAIL\n');
end

fig = figure('Name','PT03 Electrical Losses');
bar([Pmech Pdc Ploss]);

set(gca, 'XTickLabel', ...
    {'Mechanical Power','DC Power','Losses'});

ylabel('Power [W]');
title('PT03 - Motor and Drive Power Balance');

grid on;
save_plot(fig, 'PT03_Electrical_Losses');
end