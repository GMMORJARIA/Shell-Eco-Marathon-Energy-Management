
function passed = PT01_Torque_Response()

% =========================================================
% WER - Mapped Motor Validation
% PT01 - Torque Response
%
% Objective:
% Verify steady-state torque, electrical power and
% first-order transient response.
% =========================================================

fprintf('\n--- PT01: Motor Torque Response ---\n');

%% Test conditions

Tcmd = 5;        % Nm
omega = 200;     % rad/s
V = 48;          % V
eta = 100;       % %
tau = 0.02;      % s

%% Run simulation

result = run_motor_case(Tcmd, omega, V, eta, 0.2);

t = result.time(:);
Tactual = result.motor_torque(:);

%% Independent analytical reference

% Assumes zero initial torque and a step at t = 0
Tref = Tcmd * (1 - exp(-t/tau));

%% Transient verification

transient_error = Tactual - Tref;

max_transient_error = max(abs(transient_error));
rmse = sqrt(mean(transient_error.^2));

% Estimate 63.2% rise time using interpolation
target_torque = Tcmd * (1-exp(-1));

idx = find(Tactual >= target_torque, 1, 'first');

if isempty(idx) || idx == 1
    rise_time = NaN;
else
    rise_time = interp1( ...
        Tactual(idx-1:idx), ...
        t(idx-1:idx), ...
        target_torque);
end

rise_time_error = abs(rise_time - tau);

%% Steady-state verification

Tfinal = Tactual(end);
Ifinal = result.battery_current(end);
Pfinal = result.dc_power(end);

Pref = Tcmd * omega;
Iref = Pref / V;

torque_error = abs(Tfinal - Tcmd);
current_error = abs(Ifinal - Iref);
power_error = abs(Pfinal - Pref);

%% Acceptance criteria

tol.torque = 0.01;       % Nm
tol.current = 0.1;       % A
tol.power = 5;           % W
tol.transient = 0.05;    % Nm
tol.rmse = 0.02;         % Nm
tol.rise_time = 0.002;   % s

passed = ...
    torque_error < tol.torque && ...
    current_error < tol.current && ...
    power_error < tol.power && ...
    max_transient_error < tol.transient && ...
    rmse < tol.rmse && ...
    isfinite(rise_time_error) && ...
    rise_time_error < tol.rise_time;

%% Results

fprintf('Final torque error: %.6f Nm\n', torque_error);
fprintf('Current error: %.6f A\n', current_error);
fprintf('Power error: %.6f W\n', power_error);

fprintf('Maximum transient error: %.6f Nm\n', ...
    max_transient_error);

fprintf('Transient RMSE: %.6f Nm\n', rmse);

fprintf('Measured 63.2%% rise time: %.6f s\n', rise_time);
fprintf('Expected time constant: %.6f s\n', tau);

if passed
    fprintf('PT01: PASS\n');
else
    fprintf('PT01: FAIL\n');
end

%% Plot

fig = figure('Name','PT01 Torque Response');

plot(t, Tactual, 'LineWidth', 1.8);
hold on;

plot(t, Tref, '--', 'LineWidth', 1.5);

xline(tau, ':', 'Time Constant');

xlabel('Time [s]');
ylabel('Motor Torque [Nm]');

title('PT01 - Motor Torque Response Validation');

legend('Simulink', 'Analytical Reference', ...
    'Location', 'southeast');

grid on;

save_plot(fig, 'PT01_Torque_Response');

end
