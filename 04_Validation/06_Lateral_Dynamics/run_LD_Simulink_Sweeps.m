
%% WER - Lateral Dynamics Simulink Characterisation
% Tests:
% LD01 - Cornering speed limit vs turning radius
% LD02 - Steering angle vs turning radius
% LD03 - Lateral acceleration and tyre force vs vehicle speed
%
% Uses existing Test_Lateral_Dynamics.slx harness.
% Does not modify or save the Simulink model.

%% 1. Initialise parameters

run(fullfile('01_Parameters', 'WER_Parameters.m'));

model = 'Test_Lateral_Dynamics';

if ~bdIsLoaded(model)
    load_system(model);
end

% Short simulation: subsystem is algebraic.
stopTime = '0.1';

% Parameter values from master file
L     = vehicle.wheelbase;         % [m]
m     = vehicle.mass;              % [kg]
g     = vehicle.g;                 % [m/s^2]
mu    = vehicle.lateral.mu_y;      % [-]
ratio = vehicle.steering.ratio;    % [-]

kappaMin = vehicle.lateral.kappa_min; % [1/m]
speedCap = vehicle.lateral.speed_cap; % [m/s]

R_target = vehicle.steering.radius_target; % [m]

% Create results directory
resultsDir = fullfile('05_Results', 'Figures', ...
    'Lateral_Dynamics');

if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end

fprintf('\n========================================\n');
fprintf(' WER - Lateral Dynamics Characterisation\n');
fprintf('========================================\n');

%% 2. LD01 and LD02 - Turning Radius Sweep

radius = linspace(2, 40, 80)'; % [m]
curvature = 1 ./ radius;       % [1/m]

n = numel(radius);

speedLimitSim = zeros(n,1);
steeringSim   = zeros(n,1);
wheelAngleSim = zeros(n,1);

fprintf('\nRunning LD01 / LD02 radius sweep...\n');

for k = 1:n

    LD_test.speed     = 5;             % [m/s]
    LD_test.curvature = curvature(k);  % [1/m]
    LD_test.wheelbase = L;             % [m]
    LD_test.mu_y      = mu;            % [-]

    in = Simulink.SimulationInput(model);

    in = in.setVariable('LD_test', LD_test);
    in = in.setModelParameter('StopTime', stopTime);

    out = sim(in);

    speedLimitSim(k) = ...
        out.LD_Speed_Limit.Data(end);

    steeringSim(k) = ...
        out.LD_Steering_Angle.Data(end);

    wheelAngleSim(k) = ...
        out.LD_Steering_Wheel_Angle.Data(end);

end

% Analytical reference values
speedLimitRef = min( ...
    sqrt(mu * g ./ max(abs(curvature), kappaMin)), ...
    speedCap);

steeringRef = atan(L .* curvature);

wheelAngleRef = ratio .* steeringRef;

% Numerical comparison
errorSpeed = max(abs(speedLimitSim - speedLimitRef));
errorSteering = max(abs(steeringSim - steeringRef));
errorWheel = max(abs(wheelAngleSim - wheelAngleRef));

fprintf('\nLD01 - Maximum speed error: %.3e m/s\n', ...
    errorSpeed);

fprintf('LD02 - Road-wheel angle error: %.3e rad\n', ...
    errorSteering);

fprintf('LD02 - Steering-wheel angle error: %.3e rad\n', ...
    errorWheel);

%% 3. LD01 Plot - Cornering Speed Limit

fig1 = figure('Color','w','Position',[100 100 900 550]);

plot(radius, speedLimitSim, ...
    'b-', 'LineWidth', 2.2);
hold on;

plot(radius, speedLimitRef, ...
    'k--', 'LineWidth', 1.5);

yline(speedCap, 'r:', ...
    'Speed Cap', 'LineWidth', 1.5);

xline(R_target, 'k:', ...
    'Target Radius', 'LineWidth', 1.2);

xlabel('Turning Radius [m]');
ylabel('Maximum Cornering Speed [m/s]');
title('LD01 - Cornering Speed Limit vs Turning Radius');

legend('Simulink Model', ...
       'Analytical Reference', ...
       'Location','southeast');

grid on;
box on;

exportgraphics(fig1, ...
    fullfile(resultsDir, 'LD01_Cornering_Speed.png'), ...
    'Resolution',300);

%% 4. LD02 Plot - Steering Geometry

fig2 = figure('Color','w','Position',[100 100 900 550]);

plot(radius, rad2deg(steeringSim), ...
    'b-', 'LineWidth', 2.2);
hold on;

plot(radius, rad2deg(wheelAngleSim), ...
    'r-', 'LineWidth', 2.2);

plot(radius, rad2deg(steeringRef), ...
    'k--', 'LineWidth', 1.2);

xlabel('Turning Radius [m]');
ylabel('Required Steering Angle [deg]');
title('LD02 - Steering Requirements vs Turning Radius');

legend('Road-Wheel Angle - Simulink', ...
       'Steering-Wheel Angle - Simulink', ...
       'Road-Wheel Angle - Analytical', ...
       'Location','northeast');

grid on;
box on;

exportgraphics(fig2, ...
    fullfile(resultsDir, 'LD02_Steering_Geometry.png'), ...
    'Resolution',300);

%% 5. LD03 - Vehicle Speed Sweep

speed = linspace(0, 12, 80)'; % [m/s]

R_test = 6;                  % [m]
kappaTest = 1 / R_test;       % [1/m]

nSpeed = numel(speed);

accelSim = zeros(nSpeed,1);
forceSim = zeros(nSpeed,1);

fprintf('\nRunning LD03 speed sweep...\n');

for k = 1:nSpeed

    LD_test.speed     = speed(k);
    LD_test.curvature = kappaTest;
    LD_test.wheelbase = L;
    LD_test.mu_y      = mu;

    in = Simulink.SimulationInput(model);

    in = in.setVariable('LD_test', LD_test);
    in = in.setModelParameter('StopTime', stopTime);

    out = sim(in);

    accelSim(k) = ...
        out.LD_Acceleration.Data(end);

    forceSim(k) = ...
        out.LD_Tyre_Force.Data(end);

end

% Analytical reference
accelRef = speed.^2 .* kappaTest; % [m/s^2]
forceRef = m .* accelRef;         % [N]

errorAccel = max(abs(accelSim - accelRef));
errorForce = max(abs(forceSim - forceRef));

fprintf('\nLD03 - Acceleration error: %.3e m/s^2\n', ...
    errorAccel);

fprintf('LD03 - Tyre force error: %.3e N\n', ...
    errorForce);

%% 6. LD03 Plot - Lateral Acceleration

fig3 = figure('Color','w','Position',[100 100 900 550]);

plot(speed, accelSim, ...
    'b-', 'LineWidth', 2.2);
hold on;

plot(speed, accelRef, ...
    'k--', 'LineWidth', 1.5);

yline(mu*g, 'r:', ...
    'Tyre Adhesion Limit', ...
    'LineWidth', 1.5);

xlabel('Vehicle Speed [m/s]');
ylabel('Lateral Acceleration [m/s^2]');
title('LD03 - Lateral Acceleration vs Vehicle Speed');

legend('Simulink Model', ...
       'Analytical Reference', ...
       'Location','northwest');

grid on;
box on;

exportgraphics(fig3, ...
    fullfile(resultsDir, 'LD03_Lateral_Acceleration.png'), ...
    'Resolution',300);

%% 7. Minimum Turning Radius Check

% Matches the steering geometry implemented in the model.
R_min = L / tan( ...
    vehicle.steering.max_wheel_angle / ratio);

fprintf('\n========================================\n');
fprintf(' Steering Geometry Check\n');
fprintf('========================================\n');

fprintf('Minimum turning radius: %.3f m\n', R_min);
fprintf('Target turning radius:  %.3f m\n', R_target);

if R_min <= R_target
    fprintf('Turning radius requirement: PASS\n');
else
    fprintf('Turning radius requirement: FAIL\n');
end

%% 8. Verification Summary

tol = 1e-8;

passed = all([ ...
    errorSpeed, ...
    errorSteering, ...
    errorWheel, ...
    errorAccel, ...
    errorForce] < tol);

fprintf('\n========================================\n');
fprintf(' Lateral Dynamics Verification Summary\n');
fprintf('========================================\n');

if passed
    fprintf('LD01-LD03: PASS\n');
else
    fprintf('LD01-LD03: FAIL - inspect errors\n');
end

fprintf('Graphs saved to:\n%s\n', resultsDir);
fprintf('========================================\n');
