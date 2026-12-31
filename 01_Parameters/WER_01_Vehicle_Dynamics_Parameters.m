%% WER - 01 Vehicle Dynamics Parameters
% Existing physical definitions preserved unchanged.

%% 1. Vehicle Properties
% Use provisional total operating mass until component and driver masses
% have been separately verified.
vehicle.mass = 195;         % Total mass incl. driver [kg]
vehicle.g = 9.81;           % Gravity [m/s^2]

% Effective mass factor (rotational inertia)
vehicle.mass_factor = 1.0;
vehicle.mass_eff = vehicle.mass * vehicle.mass_factor;

%% Vehicle Geometry

vehicle.wheelbase = 1.700;       % Wheelbase [m]
vehicle.track_front = 1.075;     % Front track width [m]
vehicle.track_rear = 0.800;      % Rear track width [m]

vehicle.cg_height = 0.450;       % CG height [m]

vehicle.lf = 0.850;              % CG to front axle [m]
vehicle.lr = vehicle.wheelbase - vehicle.lf; % CG to rear axle [m]

%% 3. Aerodynamics

vehicle.rho = 1.225;        % Air density [kg/m^3]
vehicle.Cd = 0.136;         % Drag coefficient [-]
vehicle.A = 0.795;          % Frontal area [m^2]

vehicle.CdA = vehicle.Cd * vehicle.A;

%% 4. Rolling Resistance

vehicle.Crr = 0.004;        % Rolling resistance coefficient [-]

%% 5. Tyre and Wheel Properties

vehicle.wheel_radius = 0.2752; % Effective radius [m]
vehicle.mu = 0.8;           % Tyre-road friction coefficient [-]

%% 6. Road Conditions

vehicle.gradient = 0;      % Road slope angle [rad]

%% 7. Braking

brakes.front_bias = 0.60;  % Front brake force fraction [-]

%% LATERAL DYNAMICS - PROVISIONAL PARAMETERS

vehicle.lateral.mu_y = 0.70;        % Lateral friction coefficient [-]
vehicle.lateral.kappa_min = 1e-6;   % Curvature threshold [1/m]
vehicle.lateral.speed_cap = 15.0;   % Provisional speed cap [m/s]

%% STEERING SYSTEM - PROVISIONAL PARAMETERS

vehicle.steering.ratio = 10;        % Steering ratio [-]

vehicle.steering.radius_target = 6.0;  % Target turning radius [m]

% Equivalent road-wheel angle required for target radius
vehicle.steering.target_wheel_angle = ...
    atan(vehicle.wheelbase / vehicle.steering.radius_target); % [rad]

% Provisional maximum equivalent road-wheel steering angle
% Assumes steering mechanism can achieve the target radius
vehicle.steering.max_wheel_angle = ...
    vehicle.steering.target_wheel_angle; % [rad]

% Maximum geometric curvature
vehicle.steering.kappa_max = ...
    tan(vehicle.steering.max_wheel_angle) / vehicle.wheelbase; % [1/m]
