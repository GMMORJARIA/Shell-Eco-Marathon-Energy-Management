function vehicle = vehicle_parameters()

% Vehicle Mass
vehicle.mass = 170; %[kg] Including Driver

% Wheel Geometry
vehicle.wheel_radius = 0.25; % [m]

% Physical Constants
vehicle.g = 9.81; % [m/s^2]

% Initial Conditions
vehicle.initial_velocity = 0; % [m/s]
vehicle.initial_distance = 0; %[m/s^2]

%Effective Mass
vehicle.effective_mass= vehicle.mass; % Initially neglect rotational inertia
end