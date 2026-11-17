
%% WARWICK ECO RACING - POWERTRAIN PARAMETERS
% Shell Eco-marathon Urban Concept BEV
%
% PT01 - Chain and Sprocket Drive
% PT02 - Electric Motor
%
% All quantities use SI units unless otherwise stated.
% Dimensionless parameters are denoted [-].
%
% IMPORTANT:
% Motor performance data are preliminary digitised estimates.
% These are not independently validated manufacturer numerical tables.

%% ============================================================
%  PT01 - CHAIN AND SPROCKET DRIVE
% =============================================================

powertrain.driven_axle = 'rear';

% Transmission parameters
powertrain.transmission.ratio = 8.0;        % [-]
powertrain.transmission.efficiency = 0.95;  % [-]

% Motor configuration
powertrain.configuration.motor_count = 1;  % [-]
powertrain.configuration.dual_motor_split = 0.5; % [-]

%% ============================================================
%  PT02 - ELECTRIC MOTOR SELECTION
% =============================================================

% Motor selection:
% 1 = Plettenberg ORBIT SG1 VAC 6.8
% 2 = Plettenberg ORBIT SG1 VAC 11.8

powertrain.motor.selected_id = 1;          % [-]

%% 1. MANUFACTURER MOTOR DATABASE

motor_candidates = struct([]);

% -------------------------------------------------------------
% Candidate 1 - VAC 6.8
% -------------------------------------------------------------

motor_candidates(1).name = 'Plettenberg ORBIT SG1 VAC 6.8';
motor_candidates(1).type = 'BLDC Outrunner';

motor_candidates(1).rated_power = 1000;       % [W]
motor_candidates(1).peak_power = 1500;        % [W]
motor_candidates(1).max_speed_rpm = 8000;     % [rpm]

motor_candidates(1).peak_start_torque = 7;    % [N*m]
motor_candidates(1).peak_torque_duration = 1; % [s]

motor_candidates(1).kv_dc = 109;              % [rpm/V DC]
motor_candidates(1).voltage_constant = 6.8;   % [V RMS/1000 rpm]

motor_candidates(1).resistance_ll = 0.150;    % [ohm]
motor_candidates(1).inductance_ll = 110e-6;   % [H]

motor_candidates(1).mass = 0.425;             % [kg]
motor_candidates(1).diameter = 0.100;         % [m]
motor_candidates(1).length = 0.026;           % [m]

motor_candidates(1).pole_count = 20;          % [-]
motor_candidates(1).winding = 'Delta';

% -------------------------------------------------------------
% Candidate 2 - VAC 11.8
% -------------------------------------------------------------

motor_candidates(2).name = 'Plettenberg ORBIT SG1 VAC 11.8';
motor_candidates(2).type = 'BLDC Outrunner';

motor_candidates(2).rated_power = 1000;       % [W]
motor_candidates(2).peak_power = 1500;        % [W]
motor_candidates(2).max_speed_rpm = 8000;     % [rpm]

motor_candidates(2).peak_start_torque = 7;    % [N*m]
motor_candidates(2).peak_torque_duration = 1; % [s]

motor_candidates(2).kv_dc = 63;               % [rpm/V DC]
motor_candidates(2).voltage_constant = 11.8;  % [V RMS/1000 rpm]

motor_candidates(2).resistance_ll = 0.450;    % [ohm]
motor_candidates(2).inductance_ll = 330e-6;   % [H]

motor_candidates(2).mass = 0.425;             % [kg]
motor_candidates(2).diameter = 0.100;         % [m]
motor_candidates(2).length = 0.026;           % [m]

motor_candidates(2).pole_count = 20;          % [-]
motor_candidates(2).winding = 'Star';

%% 2. LOAD MANUFACTURER-DERIVED DATA

% Determine path relative to this parameter script.
% Avoids machine-specific absolute paths.

parameter_dir = fileparts(mfilename('fullpath'));
motor_data_root = fullfile(parameter_dir,'Motor_Data');

motor_folders = { ...
    'Plettenberg_VAC6.8', ...
    'Plettenberg_VAC11.8'};

power_files = { ...
    'VAC6_Full_Load_Curve.csv', ...
    'VAC11_Full_Load_Curve.csv'};

efficiency_files = { ...
    'VAC6_Efficiency_Digitised.csv', ...
    'VAC11_Efficiency_Digitised.csv'};

for k = 1:numel(motor_candidates)

    folder = fullfile(motor_data_root,motor_folders{k});

    % Full-load output power data
    P_table = readtable(fullfile(folder,power_files{k}));

    motor_candidates(k).speed_bp_rpm = P_table{:,1}; % [rpm]
    motor_candidates(k).power_limit = P_table{:,2};  % [W]

    % Convert speed to SI units
    motor_candidates(k).speed_bp = ...
        motor_candidates(k).speed_bp_rpm .* 2*pi/60; % [rad/s]

    % Derive torque from output power
    motor_candidates(k).torque_limit = ...
        motor_candidates(k).power_limit ./ ...
        motor_candidates(k).speed_bp;                % [N*m]

    % Efficiency map operating points
    E_table = readtable(fullfile(folder,efficiency_files{k}));

    motor_candidates(k).eff_speed_rpm = E_table{:,1}; % [rpm]
    motor_candidates(k).eff_power = E_table{:,2};     % [W]

    eta_raw = E_table{:,3};

    % Accept efficiency as either fraction [-] or percent [%]
    if max(eta_raw) > 1
        eta_raw = eta_raw ./ 100;
    end

    motor_candidates(k).efficiency = eta_raw;         % [-]

end

%% 3. SELECT ACTIVE MOTOR

selected_id = powertrain.motor.selected_id;

assert( ...
    selected_id >= 1 && ...
    selected_id <= numel(motor_candidates) && ...
    selected_id == floor(selected_id), ...
    'PT02: Invalid motor selection.');

powertrain.motor.active = motor_candidates(selected_id);

%% 4. DERIVED MOTOR PARAMETERS

powertrain.motor.active.max_speed = ...
    powertrain.motor.active.max_speed_rpm * 2*pi/60; % [rad/s]

%% 5. PREPARE SIMULINK LOOKUP TABLES

% 1-D full-load power limit lookup
powertrain.motor.lookup.speed_bp = ...
    powertrain.motor.active.speed_bp;                 % [rad/s]

powertrain.motor.lookup.power_limit = ...
    powertrain.motor.active.power_limit;              % [W]

% Efficiency data currently stored as scattered operating points.
% A regular 2-D grid will be generated after verifying the
% interpolation and valid operating region.

powertrain.motor.lookup.eff_speed_rpm = ...
    powertrain.motor.active.eff_speed_rpm;            % [rpm]

powertrain.motor.lookup.eff_power = ...
    powertrain.motor.active.eff_power;                % [W]

powertrain.motor.lookup.efficiency = ...
    powertrain.motor.active.efficiency;               % [-]

%% 6. DATA STATUS

powertrain.motor.data_status = ...
    'Preliminary digitised manufacturer performance data';

%% PT02 - MOTOR EFFICIENCY LOOKUP GRID
% Preliminary interpolation of digitised efficiency data.
%
% Inputs:
% Motor speed [rpm]
% Mechanical output power [W]
%
% Output:
% Motor efficiency [-]

motor = powertrain.motor.active;

% Regular lookup-table breakpoints
speed_bp_rpm = linspace(2000,8000,61);  % [rpm]
power_bp = linspace(0,1050,106);        % [W]

% Interpolate digitised scattered operating points
F_eta = scatteredInterpolant( ...
    motor.eff_speed_rpm(:), ...
    motor.eff_power(:), ...
    motor.efficiency(:), ...
    'linear', ...
    'none');

% MATLAB ndgrid ordering matches Simulink 2-D lookup:
% Dimension 1 = speed
% Dimension 2 = power
[S_grid,P_grid] = ndgrid(speed_bp_rpm,power_bp);

eta_grid = F_eta(S_grid,P_grid);

% Full-load power envelope [W]
P_limit_grid = interp1( ...
    motor.speed_bp_rpm, ...
    motor.power_limit, ...
    S_grid, ...
    'linear', ...
    NaN);

% Mask operating points beyond the published envelope
eta_grid(P_grid > P_limit_grid) = NaN;

% Do not silently assign an efficiency to undefined points.
powertrain.motor.lookup.eff_speed_bp = speed_bp_rpm; % [rpm]
powertrain.motor.lookup.eff_power_bp = power_bp;     % [W]
powertrain.motor.lookup.eff_table = eta_grid;       % [-]

% Coverage diagnostics
valid_points = isfinite(eta_grid);

fprintf('PT02 efficiency lookup: %d / %d valid grid points.\n', ...
    nnz(valid_points),numel(eta_grid));

%% PT02 - SIMULATION EFFICIENCY LOOKUP

% Preserve original grid, including undefined regions
eta_raw = powertrain.motor.lookup.eff_table; % [-]

% Identify points supported by the digitised data
valid_mask = isfinite(eta_raw);

% Build a nearest-neighbour fallback for undefined grid points.
% This is a numerical fallback, NOT validated motor efficiency.

F_nearest = scatteredInterpolant( ...
    S_grid(valid_mask), ...
    P_grid(valid_mask), ...
    eta_raw(valid_mask), ...
    'nearest', ...
    'nearest');

eta_sim = eta_raw;

eta_sim(~valid_mask) = F_nearest( ...
    S_grid(~valid_mask), ...
    P_grid(~valid_mask));

% Store both the numerical lookup and its support mask
powertrain.motor.lookup.eff_table_sim = eta_sim;       % [-]
powertrain.motor.lookup.eff_valid_mask = ...
    double(valid_mask);                               % [-]

% Verify numerical table
assert(all(isfinite(eta_sim(:))), ...
    'PT02: Simulation efficiency table contains invalid values.');

fprintf('PT02 simulation efficiency table ready.\n');
fprintf('Original valid coverage: %.1f %%\n', ...
    100*nnz(valid_mask)/numel(valid_mask));
%% PT03 - INVERTER PARAMETERS

% Provisional constant efficiency until inverter data is available
powertrain.inverter.efficiency = 0.95; % [-]

% Minimum valid DC bus voltage
powertrain.inverter.min_voltage = 1.0; % [V]