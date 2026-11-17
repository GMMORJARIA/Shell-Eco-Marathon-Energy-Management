%% WARWICK ECO RACING - MASTER MODEL PARAMETERS
%% =========================================================
% WARWICK ECO RACING
% Vehicle Parameters - Version 1.2 (physical parameters only)
%
% All design values are provisional until confirmed.
% Preserve legacy field names for existing Simulink block compatibility.
% Subsystem-by-subsystem reconciliation is still required.
% Units: SI unless otherwise stated.
%% =========================================================

%% 1. Vehicle Properties
% Use provisional total operating mass until component and driver masses
% have been separately verified.
vehicle.mass = 170;         % Total mass incl. driver [kg]
vehicle.g = 9.81;           % Gravity [m/s^2]

% Effective mass factor (rotational inertia)
vehicle.mass_factor = 1.0;
vehicle.mass_eff = vehicle.mass * vehicle.mass_factor;

%% 2. Vehicle Geometry

vehicle.wheelbase = 1.5;    % Wheelbase [m]
vehicle.cg_height = 0.35;   % CG height [m]

% Distance of CG from front axle
vehicle.lf = 0.9;           % [m]

% Distance of CG from rear axle
vehicle.lr = vehicle.wheelbase - vehicle.lf;

%% 3. Aerodynamics

vehicle.rho = 1.225;        % Air density [kg/m^3]
vehicle.Cd = 0.136;         % Drag coefficient [-]
vehicle.A = 0.795;          % Frontal area [m^2]

vehicle.CdA = vehicle.Cd * vehicle.A;

%% 4. Rolling Resistance

vehicle.Crr = 0.004;        % Rolling resistance coefficient [-]

%% 5. Tyre and Wheel Properties

vehicle.wheel_radius = 0.25; % Effective radius [m]
vehicle.mu = 0.8;           % Tyre-road friction coefficient [-]

%% 6. Road Conditions

vehicle.gradient = 0;      % Road slope angle [rad]

%% 7. Braking

brakes.front_bias = 0.60;  % Front brake force fraction [-]

%% 8. Powertrain Configuration

powertrain.driven_axle = 'rear';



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

%% 02 - Powertrain

%% =========================================================
% WARWICK ECO RACING - POWERTRAIN PARAMETERS
% FILE: powertrain_parameters.m
%
% PURPOSE:
% Define preliminary motor, inverter and transmission
% parameters for the vehicle-level powertrain model.
%
% STATUS:
% V1 - Provisional parameters.
% Replace with manufacturer specifications when available.
% ==========================================================

%% 1. MOTOR CONFIGURATION

% Illustrative motor limits - NOT confirmed specifications
powertrain.motor.base_speed_rpm = 2000;  % [rpm]
powertrain.motor.max_speed_rpm = 5000;   % [rpm]

powertrain.motor.max_speed_rad = ...
    powertrain.motor.max_speed_rpm * 2*pi/60;

%% Motor operating limits
powertrain.motor.max_torque = 10;   % Nm - provisional
powertrain.motor.max_power  = 2000; % W  - provisional

%% Motor response
powertrain.motor.torque_time_constant = 0.02; % s - provisional

%% 2. TRANSMISSION

% Provisional fixed reduction ratio
powertrain.transmission.ratio = 8.0 ;

% Temporary constant mechanical efficiency
% To be replaced by a loss-dependent model
powertrain.transmission.efficiency = 0.95;

%% 3. CONTROLLER

% Provisional limits; replace with verified motor/controller data.
powertrain.controller.max_drive_torque = ...
    powertrain.motor.max_torque;  % [Nm], provisional controller limit
% If a lower controller-specific limit is established, decouple this value.

%% 4. REGENERATIVE BRAKING

powertrain.regen.enabled = true;

% Illustrative maximum regenerative torque
powertrain.regen.max_torque = 5;          % [Nm]
powertrain.controller.max_regen_torque = ...
    powertrain.regen.max_torque;  % [Nm], legacy Simulink field

%% 5. MODEL CONFIGURATION

powertrain.configuration = struct();

powertrain.configuration.motor_count = 1;       % [-]
powertrain.configuration.dual_motor_split = 0.5; % [-]

%% POWERTRAIN ELECTRICAL SUPPLY
% Nominal battery voltage is assigned from battery.pack.V_nom below.
% Test supply conditions are defined in WER_Test_Parameters.m.



%% Motor Electrical Loss Parameters
% Provisional values for verification


powertrain.motor.iron_losses = 0;          % [W]
powertrain.motor.fixed_losses = 0;         % [W]
%% 03 - Battery pack and BMS parameters
%% BP01 - Manufacturer Cell Specifications

battery.cell.name = 'Molicel INR-21700-P45B';

battery.cell.V_nom = 3.6;            % [V]
battery.cell.V_max = 4.2;            % [V]
battery.cell.V_min = 2.5;            % [V]

battery.cell.Q_typ_Ah = 4.5;         % [Ah]
battery.cell.Q_min_Ah = 4.3;         % [Ah]

battery.cell.R0_ref = 0.015;         % [ohm]
% Reference DC impedance at specified manufacturer conditions.
% Not yet a calibrated ECM resistance.

battery.cell.I_discharge_cont = 45;  % [A]
battery.cell.mass_max = 0.070;       % [kg]

%% BP02 - Pack Configuration

battery.config.Ns = 16;             % [-]
battery.config.Np = 2;              % [-]

battery.config.N_cells = ...
    battery.config.Ns * battery.config.Np;

%% BP03 - Derived Pack Parameters

battery.pack.V_nom = ...
    battery.config.Ns * battery.cell.V_nom;       % [V]

battery.pack.V_rated_max = ...
    battery.config.Ns * battery.cell.V_max;       % [V]

battery.pack.V_rated_min = ...
    battery.config.Ns * battery.cell.V_min;       % [V]

battery.pack.Q_typ_Ah = ...
    battery.config.Np * battery.cell.Q_typ_Ah;    % [Ah]

battery.pack.Q_min_Ah = ...
    battery.config.Np * battery.cell.Q_min_Ah;    % [Ah]

battery.pack.E_nom_Wh = ...
    battery.pack.V_nom * battery.pack.Q_typ_Ah;   % [Wh]

battery.pack.R0_ref = ...
    (battery.config.Ns / battery.config.Np) * ...
    battery.cell.R0_ref;                          % [ohm]

battery.pack.I_discharge_cont = ...
    battery.config.Np * ...
    battery.cell.I_discharge_cont;                % [A]

battery.pack.cell_mass_max = ...
    battery.config.N_cells * ...
    battery.cell.mass_max;                        % [kg]

% Preserve the existing field name used by the integrated powertrain.
powertrain.battery.nominal_voltage = battery.pack.V_nom; % [V]

%% BP04 - Provisional Operating Constraints

% Confirm competition voltage requirements and BMS settings
% before physical implementation.

battery.limits.V_pack_ceiling = 60.0; % [V]
battery.limits.V_pack_min = 40.0;     % [V]

battery.limits.I_discharge_max = ...
    battery.pack.I_discharge_cont;    % [A]

% Unknown - do not assume these are validated limits.
battery.limits.I_charge_max = 5;    % [A]
battery.limits.SOC_min = 0.10;         % [-]
battery.limits.SOC_max = 0.80;         % [-]

%% BP05 - Model Assumptions

battery.model.T_ref = 23;            % [degC]
battery.model.isothermal = true;     % [-]

% Initial SOC is assigned in WER_Test_Parameters.m for validation.

%% BP06 - Lookup Table Placeholders

battery.lookup.SOC = [];            % [-]
battery.lookup.OCV_cell = [];       % [V]
battery.lookup.R0_cell = [];        % [ohm]

%% BP07 - Baseline Regression Checks
% These assertions intentionally describe the original 16S2P baseline.
% Update the test expectations after an approved battery redesign.

assert(battery.config.N_cells == 32, ...
    'Unexpected cell count.');

assert(battery.pack.V_nom == 57.6, ...
    'Unexpected nominal pack voltage.');

assert(abs(battery.pack.E_nom_Wh - 518.4) < 1e-9, ...
    'Unexpected nominal pack energy.');

if battery.pack.V_rated_max > battery.limits.V_pack_ceiling
    warning('WER:BatteryVoltageReview', ...
        ['Rated maximum pack voltage (%.1f V) exceeds the provisional ' ...
         'voltage ceiling (%.1f V). Confirm rule compliance and pack design.'], ...
        battery.pack.V_rated_max, battery.limits.V_pack_ceiling);
end


%% 04 - Battery discharge lookup reconstruction
% Helper scopes its temporary vectors, leaving only the battery structure.
battery.lookup = wer_build_discharge_lookup(battery);

%% 05 - Battery charge-characterisation data
% Reference data only; does not configure a validated charging model.
charge = wer_build_charge_profiles(battery);


%% 06 - Battery pack OCV lookup (required by Simulink)
% Derived exactly as in BT03B from the lowest-current (0.9 A/cell)
% reconstructed datasheet discharge curve, with the reference ohmic
% correction added back. This is an ESTIMATED OCV, not measured equilibrium
% OCV. The discharge curves are loaded-voltage approximations.
% Both variables retain the names and column-vector shape used by Simulink.
SOC_bp = battery.lookup.SOC_breakpoints(:);                   % [-]
V_OCV_pack = battery.config.Ns * ( ...                       % [V]
    battery.lookup.V_discharge_cell_V(:,1) + ...
    battery.lookup.I_breakpoints_A(1) * ...
    battery.lookup.R_cell_ref_Ohm);

% Keep reference curve within the battery structure for inspection.
battery.lookup.SOC = SOC_bp;                                  % [-]
battery.lookup.OCV_cell = V_OCV_pack / battery.config.Ns;     % [V]

assert(numel(SOC_bp) == 86 && numel(V_OCV_pack) == 86, ...
    'Expected 86-point battery OCV lookup.');
assert(isequal(size(SOC_bp),size(V_OCV_pack)), ...
    'OCV lookup dimensions do not match.');
assert(all(isfinite(SOC_bp)) && all(isfinite(V_OCV_pack)), ...
    'OCV lookup contains nonfinite values.');
assert(all(diff(SOC_bp) > 0) && all(SOC_bp >= 0 & SOC_bp <= 1), ...
    'Invalid SOC breakpoints.');
assert(all(diff(V_OCV_pack) > 0), ...
    'Pack OCV must increase for this provisional reference curve.');
% Original BT03B reference end-point checks (before 4-decimal display).
assert(abs(V_OCV_pack(1) - 49.3360) < 1e-8 && ...
       abs(V_OCV_pack(end) - 66.9360) < 1e-8, ...
    'OCV reconstruction does not match the original BT03B endpoints.');

%% 07 - Auxiliary loads
%% WER - Auxiliary Load Parameters
% All electrical powers are provisional.

aux = struct();

aux.power.horn_W         = 20;
aux.power.brake_light_W  = 4;
aux.power.indicator_W    = 4;
aux.power.lighting_W     = 8;
aux.power.controls_W     = 5;

% Provisional measurement classifications
aux.measured.horn        = 0;
aux.measured.brake_light = 1;
aux.measured.indicator   = 1;
aux.measured.lighting    = 1;
aux.measured.controls    = 1;

% 0 = undecided, 1 = shared, 2 = separate battery
aux.supply.configuration = 0;

%% 08 - Initialisation checks
assert(exist('vehicle','var') == 1 && exist('powertrain','var') == 1);
assert(exist('battery','var') == 1 && exist('brakes','var') == 1);
assert(exist('aux','var') == 1 && exist('charge','var') == 1);
assert(numel(battery.lookup.SOC_breakpoints) == size(battery.lookup.V_discharge_cell_V,1));
assert(numel(battery.lookup.I_breakpoints_A) == size(battery.lookup.V_discharge_cell_V,2));
fprintf('WER physical parameters initialised: vehicle, brakes, powertrain, battery, charge, aux.\n');
fprintf('Battery discharge lookup: %d SOC points x %d current points.\n',size(battery.lookup.V_discharge_cell_V));
fprintf('Pack OCV lookup: %d points, %.4f to %.4f V.\n', ...
    numel(SOC_bp), min(V_OCV_pack), max(V_OCV_pack));

%% LOCAL FUNCTIONS - No temporary variables exported to base workspace
function lookup = wer_build_discharge_lookup(battery)
    %% 1 - Battery Configuration
    
    battery.lookup.Ns = battery.config.Ns;
    battery.lookup.Np = battery.config.Np;
    
    battery.lookup.Q_cell_nominal_Ah = battery.cell.Q_typ_Ah;
    
    battery.lookup.Q_pack_nominal_Ah = ...
        battery.lookup.Np * battery.lookup.Q_cell_nominal_Ah;
    
    battery.lookup.V_cell_nominal_V = battery.cell.V_nom;
    
    battery.lookup.V_pack_nominal_V = ...
        battery.lookup.Ns * battery.lookup.V_cell_nominal_V;
    
    battery.lookup.E_pack_nominal_Wh = ...
        battery.lookup.V_pack_nominal_V * ...
        battery.lookup.Q_pack_nominal_Ah;
    
    battery.lookup.T_ref_C = battery.model.T_ref;
    
    %% 2 - Discharge Current Conditions
    
    % Datasheet conditions:
    % 0.2C = 0.9 A
    % 1.0C = 4.5 A
    
    battery.lookup.current_cell_A = ...
        [0.9 4.5 10 20 30 45];
    
    battery.lookup.current_pack_A = ...
        battery.lookup.Np * battery.lookup.current_cell_A;
    
    %% 3 - Discharged Capacity Breakpoints
    
    % Shared capacity points for the main discharge region.
    % Units: mAh per cell.
    
    Q_common_mAh = [ ...
           0;
         100;
         250;
         500;
        1000;
        1500;
        2000;
        2500;
        3000;
        3500;
        3750;
        4000;
        4250];
    
    %% 4 - Approximate Manufacturer Discharge Curves
    
    % Each curve is stored separately because the
    % end-of-discharge capacity depends on current.
    %
    % Column 1: Discharged capacity [mAh]
    % Column 2: Loaded cell voltage [V]
    %
    % Image-derived engineering approximations.
    % These curve points are specific to the P45B reference dataset;
    % they must be reviewed if the cell model/capacity changes.
    
    I_A = battery.lookup.current_cell_A;
    
    % 0.2C = 0.9 A
    Q1 = [Q_common_mAh; 4500; 4600];
    V1 = [ ...
        4.17;
        4.12;
        4.09;
        4.05;
        3.96;
        3.85;
        3.74;
        3.63;
        3.51;
        3.40;
        3.32;
        3.20;
        3.07;
        2.84;
        2.50];
    
    % 1C = 4.5 A
    Q2 = [Q_common_mAh; 4500; 4550];
    V2 = [ ...
        4.12;
        4.05;
        4.02;
        3.98;
        3.91;
        3.81;
        3.71;
        3.61;
        3.49;
        3.37;
        3.29;
        3.16;
        3.03;
        2.79;
        2.50];
    
    % 10 A
    Q3 = [Q_common_mAh; 4500; 4530];
    V3 = [ ...
        4.03;
        3.97;
        3.93;
        3.88;
        3.81;
        3.73;
        3.65;
        3.56;
        3.45;
        3.33;
        3.25;
        3.12;
        2.99;
        2.75;
        2.50];
    
    % 20 A
    Q4 = [Q_common_mAh; 4450];
    V4 = [ ...
        3.94;
        3.85;
        3.81;
        3.78;
        3.71;
        3.63;
        3.55;
        3.46;
        3.37;
        3.26;
        3.18;
        3.05;
        2.90;
        2.50];
    
    % 30 A
    Q5 = [Q_common_mAh; 4400];
    V5 = [ ...
        3.87;
        3.70;
        3.67;
        3.64;
        3.60;
        3.53;
        3.45;
        3.37;
        3.29;
        3.18;
        3.10;
        2.96;
        2.79;
        2.50];
    
    % 45 A
    Q6 = [Q_common_mAh; 4350];
    V6 = [ ...
        3.75;
        3.56;
        3.52;
        3.49;
        3.45;
        3.40;
        3.34;
        3.27;
        3.19;
        3.08;
        2.99;
        2.84;
        2.65;
        2.50];
    
    Q_curves = {Q1, Q2, Q3, Q4, Q5, Q6};
    V_curves = {V1, V2, V3, V4, V5, V6};
    
    %% 5 - Store Individual Discharge Curves
    
    for k = 1:numel(I_A)
    
        battery.lookup.discharge(k).current_A = I_A(k);
    
        battery.lookup.discharge(k).capacity_mAh = ...
            Q_curves{k};
    
        battery.lookup.discharge(k).voltage_V = ...
            V_curves{k};
    
        % Nominal SOC reference, common to all curves.
        % End-of-discharge SOC may differ with current.
        battery.lookup.discharge(k).SOC = ...
            1 - Q_curves{k} / ...
            (1000 * battery.lookup.Q_cell_nominal_Ah);
    
    end
    
    %% 6 - Create 2-D Lookup Table
    
    % The 2-D table uses a common capacity range.
    % Exclude points beyond the earliest discharge cutoff.
    %
    % This table supports discharge voltage prediction
    % within the measured current and capacity ranges.
    
    battery.lookup.Q_grid_mAh = ...
        (0:50:4250)';
    
    battery.lookup.SOC_grid = ...
        1 - battery.lookup.Q_grid_mAh / ...
        (1000 * battery.lookup.Q_cell_nominal_Ah);
    
    battery.lookup.V_grid_cell_V = nan( ...
        numel(battery.lookup.Q_grid_mAh), ...
        numel(I_A));
    
    for k = 1:numel(I_A)
    
        battery.lookup.V_grid_cell_V(:, k) = interp1( ...
            Q_curves{k}, ...
            V_curves{k}, ...
            battery.lookup.Q_grid_mAh, ...
            'pchip');
    
    end
    
    % Convert to ascending SOC for Simulink
    battery.lookup.SOC_breakpoints = ...
        flipud(battery.lookup.SOC_grid);
    
    battery.lookup.V_discharge_cell_V = ...
        flipud(battery.lookup.V_grid_cell_V);
    
    battery.lookup.I_breakpoints_A = I_A;
    
    %% 7 - Provisional ECM Parameters
    
    % Manufacturer reference DC impedance.
    % Not an experimentally validated R(SOC) map.
    
    battery.lookup.R_cell_ref_Ohm = battery.cell.R0_ref;
    
    battery.lookup.R_pack_ref_Ohm = ...
        battery.lookup.Ns / battery.lookup.Np * ...
        battery.lookup.R_cell_ref_Ohm;
    
    %% 8 - Regulatory Parameters
    
    % Article 57: maximum 60 V by design.
    % This is a regulatory limit, NOT a charge target.
    
    battery.lookup.V_regulatory_max_V = battery.limits.V_pack_ceiling;
    
    % To be agreed with electronics team.
    battery.lookup.V_charge_target_V = NaN;
    
    % Charging and regenerative behaviour require
    % additional validation.
    
    battery.lookup.charge_model_validated = false;
    
    %% 9 - Data Integrity Checks
    
    nCurves = numel(I_A);
    
    for k = 1:nCurves
    
        Q = Q_curves{k};
        V = V_curves{k};
    
        assert(numel(Q) == numel(V), ...
            'Capacity and voltage lengths differ.');
    
        assert(all(diff(Q) > 0), ...
            'Capacity must increase.');
    
        assert(all(isfinite(V)), ...
            'Invalid voltage data.');
    
        assert(all(V >= 2.5 & V <= 4.2), ...
            'Voltage outside expected range.');
    
        assert(abs(V(end) - 2.5) < 1e-9, ...
            'Curve must terminate at 2.5 V.');
    
    end
    
    assert(all(diff( ...
        battery.lookup.SOC_breakpoints) > 0), ...
        'SOC breakpoints must increase.');
    
    assert(isequal( ...
        size(battery.lookup.V_discharge_cell_V), ...
        [numel(battery.lookup.SOC_breakpoints), nCurves]), ...
        'Incorrect 2-D lookup dimensions.');
    
    assert(all(isfinite( ...
        battery.lookup.V_discharge_cell_V(:))), ...
        'Invalid 2-D lookup values.');
    
    lookup = battery.lookup;
end

function charge = wer_build_charge_profiles(battery)
    %% 1 - Battery Reference Parameters
    
    charge.cell_name = battery.cell.name;
    
    charge.Q_cell_nominal_Ah = battery.cell.Q_typ_Ah;
    charge.T_ref_C = battery.model.T_ref;
    
    charge.C_rate = [1 2 3];
    
    charge.I_CC_A = ...
        charge.C_rate * charge.Q_cell_nominal_Ah;
    
    charge.V_CV_reference_V = battery.cell.V_max;
    
    %% 2 - Reconstructed Datasheet Points
    % Time [h]
    
    t_ref = [ ...
        0 0.05 0.10 0.20 0.25 0.35 0.45 ...
        0.60 0.75 0.85 0.95 1.10 1.30 1.50];
    
    % Cell voltage [V]
    % Rows: 1C, 2C, 3C
    
    V_ref = [ ...
        3.25 3.55 3.65 3.72 3.76 3.82 3.87 ...
        3.94 4.00 4.05 4.12 4.19 4.20 4.20;
    
        3.25 3.72 3.83 3.94 4.02 4.16 4.20 ...
        4.20 4.20 4.20 4.20 4.20 4.20 4.20;
    
        3.25 3.83 3.94 4.08 4.19 4.20 4.20 ...
        4.20 4.20 4.20 4.20 4.20 4.20 4.20];
    
    % Charging current [A]
    
    I_ref = [ ...
        4.5 4.5 4.5 4.5 4.5 4.5 4.5 ...
        4.5 4.5 4.5 2.5 0.7 0.1 0.0;
    
        9.0 9.0 9.0 9.0 9.0 9.0 3.0 ...
        0.7 0.1 0.0 0.0 0.0 0.0 0.0;
    
        13.5 13.5 13.5 13.5 5.0 1.0 0.2 ...
        0.0 0.0 0.0 0.0 0.0 0.0 0.0];
    
    % Charged capacity [%]
    % Approximate values read independently from graph.
    % This is NOT an absolute SOC lookup.
    
    Q_ref = [ ...
        0 5 10 20 25 35 45 ...
        60 75 85 94 99 100 100;
    
        0 10 20 40 50 70 85 ...
        96 99 100 100 100 100 100;
    
        0 15 30 60 75 93 98 ...
        100 100 100 100 100 100 100];
    
    %% 3 - Interpolation
    
    t_h = (0:0.005:1.5)';
    
    charge.time_h = t_h;
    
    for k = 1:3
    
        p = struct();
    
        p.C_rate = charge.C_rate(k);
    
        p.I_CC_A = charge.I_CC_A(k);
    
        p.time_h = t_h;
    
        p.voltage_V = interp1( ...
            t_ref, V_ref(k,:), t_h, 'pchip');
    
        p.current_A = max(0, interp1( ...
            t_ref, I_ref(k,:), t_h, 'linear'));
    
        p.capacity_pct = min(100, max(0, ...
            interp1(t_ref, Q_ref(k,:), ...
            t_h, 'pchip')));
    
        charge.profile(k) = p;
    
    end
    
end
%% Simulation Initial Conditions
% Default values used by the complete vehicle model.

sim_init.v0 = 0;        % Initial vehicle speed [m/s]
sim_init.s0 = 0;        % Initial distance travelled [m]
sim_init.SOC0 = 0.80;   % Initial battery state of charge [-]