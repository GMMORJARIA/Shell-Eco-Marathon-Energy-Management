%% WER Lateral Dynamics — analytical characterisation and presentation plots
% Run from project root after placing WER_Parameters.m in 01_Parameters.
% Does not alter WER_Vehicle_Model.slx or create/modify Simulink files.
% Outputs are analytical reference predictions, NOT measured Simulink results.

run(fullfile('01_Parameters','WER_Parameters.m'));

L = vehicle.wheelbase;                  % [m]
mu = vehicle.lateral.mu_y;              % [-]
g = vehicle.g;                         % [m/s^2]
v_cap = vehicle.lateral.speed_cap;      % [m/s]
kappa_min = vehicle.lateral.kappa_min;  % [1/m]
i_s = vehicle.steering.ratio;           % [-]
delta_max = vehicle.steering.max_wheel_angle; % [rad]
R_target = vehicle.steering.radius_target; % [m]

% Reference radius sweep (positive curvature / left turn).
R = linspace(2,40,400)';                % [m]
kappa = 1./R;                         % [1/m]
v_limit = min(sqrt(mu*g./max(abs(kappa),kappa_min)),v_cap); % [m/s]
delta_road = atan(L.*kappa);            % [rad]
delta_steer = i_s.*delta_road;          % [rad]

% Steering-limit calculation matches screenshot: max wheel angle / ratio.
R_min = L/tan(delta_max/i_s);           % [m]
geometry_pass = R_min <= R_target;

% Constant radius acceleration sweep.
R_corner = R_target;                   % [m]
v = linspace(0,10,300)';               % [m/s]
a_lat = v.^2/R_corner;                 % [m/s^2]
a_limit = mu*g;                        % [m/s^2]
v_corner_limit = min(sqrt(mu*g*R_corner),v_cap); % [m/s]

outdir = fullfile('05_Results','Figures','Lateral_Dynamics');
if ~exist(outdir,'dir'); mkdir(outdir); end

f1=figure('Color','w','Name','LD01 Cornering Speed');
plot(R,v_limit,'LineWidth',2); grid on; hold on;
yline(v_cap,'--','Model speed cap','LineWidth',1.2);
xline(R_target,':','6 m target radius','LineWidth',1.2);
xlabel('Turning radius, R [m]'); ylabel('Maximum cornering speed [m/s]');
title('Tyre-Limited Maximum Cornering Speed');
exportgraphics(f1,fullfile(outdir,'LD01_Cornering_Speed.png'),'Resolution',220);

f2=figure('Color','w','Name','LD02 Steering Angle');
plot(R,rad2deg(delta_steer),'LineWidth',2); grid on; hold on;
yline(rad2deg(delta_max),'--','Steering wheel angle limit','LineWidth',1.2);
xline(R_target,':','6 m target radius','LineWidth',1.2);
xlabel('Turning radius, R [m]'); ylabel('Required steering wheel angle [deg]');
title('Required Steering Angle vs Turning Radius');
exportgraphics(f2,fullfile(outdir,'LD02_Steering_Angle.png'),'Resolution',220);

f3=figure('Color','w','Name','LD03 Lateral Acceleration');
plot(v,a_lat,'LineWidth',2); grid on; hold on;
yline(a_limit,'--','Tyre adhesion limit','LineWidth',1.2);
xline(v_corner_limit,':','Cornering speed limit','LineWidth',1.2);
xlabel('Vehicle speed [m/s]'); ylabel('Lateral acceleration [m/s^2]');
title(sprintf('Lateral Acceleration at R = %.1f m',R_corner));
exportgraphics(f3,fullfile(outdir,'LD03_Lateral_Acceleration.png'),'Resolution',220);

fprintf('\n=== WER LATERAL DYNAMICS REFERENCE ===\n');
fprintf('Minimum turning radius: %.3f m\n',R_min);
fprintf('Turning radius target: %.3f m (%s)\n',R_target,string_pass(geometry_pass));
fprintf('Max cornering speed at %.1f m: %.3f m/s (%.2f km/h)\n',R_corner,v_corner_limit,3.6*v_corner_limit);
fprintf('Plots saved to: %s\n',outdir);

function status = string_pass(condition)
if condition; status='PASS'; else; status='FAIL'; end
end
