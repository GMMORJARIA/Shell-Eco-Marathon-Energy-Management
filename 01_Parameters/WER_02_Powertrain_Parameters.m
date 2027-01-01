%% WER - 02 Powertrain Parameters
%  Shell Eco-marathon Urban Concept, battery electric
%
%  PT01  Transmission and mechanical coupling
%  PT02  Electric motor      (data lives in Motor_Library, loaded here)
%  PT03  Inverter
%  PT04  Motor controller limits
%  PT05  Regenerative braking
%  PT06  Powertrain losses (derived in Simulink)
%
%  SI units throughout. Dimensionless quantities marked [-].
%
%  Source tag on every value:
%    measured      measured on a rig, by us or by the manufacturer
%    manufacturer  taken directly from a datasheet or catalogue
%    calculated    derived from measured values, derivation shown
%    literature    from a published paper or thesis
%    rule          imposed by the Shell Eco-marathon regulations
%    team          a decision the team has made
%    assumed       an engineering estimate, to be replaced by data
%
%  Runs after WER_01 (vehicle) and before WER_03 (battery), so the vehicle
%  struct is available here and the battery struct is NOT. Anything that
%  needs bus voltage is computed inside Simulink from the live signal.

clear powertrain

%% ========================================================================
%  PT01 - TRANSMISSION AND DRIVETRAIN CONFIGURATION
%  ========================================================================
% Alternative configurations are parameters for the extended model.
% Existing Simulink blocks must be extended before alternatives are run.
%
% Positive drive: w_m = ratio*v/r_w; F_x = T_m*n_m*ratio*eta/r_w.
% Reverse power uses its own efficiency and coupling permissions.

%% Driven axle and wheels

% Driven axle: 'front' or 'rear'
powertrain.driven_axle = 'rear';                     % [-] team

% 1 = Left wheel only
% 2 = Right wheel only
% 3 = Both wheels on the selected axle
powertrain.configuration.driven_wheel_id = 3;       % [-] assumed, confirm

% Motor count is independent of driven-wheel count.
% Current electrical model is single-motor only.
powertrain.configuration.motor_count = 1;           % [-] team
powertrain.configuration.torque_split = 0.5;        % [-] team, reserved for dual motor

%% Transmission selection

% 1 = Chain and sprocket
% 2 = Belt and pulley
% 3 = Planetary gearbox
% 4 = Direct drive
powertrain.transmission.type_id = 1;                % [-] team

% Enter the ratio, stages and efficiencies for the selected hardware.
% Values below describe the baseline two-stage chain, not alternatives.
powertrain.transmission.ratio = 11.6;               % [-] team, provisional
powertrain.transmission.ratio_sweep = 4:0.4:16;      % [-] team
powertrain.transmission.stages = 2;                 % [-] team
powertrain.transmission.efficiency = 0.95;          % [-] assumed
powertrain.transmission.reverse_efficiency = 0.95;  % [-] assumed, unvalidated

%% Mechanical coupling selection

% 1 = Permanently coupled drivetrain
% 2 = Conventional one-way freewheel
% 3 = Selectable clutch
% 4 = Freewheel with selectable lock-up/bypass
powertrain.transmission.coupling_id = 2;            % [-] team

% Residual freewheel drag referred to the wheel (not yet implemented).
powertrain.transmission.freewheel_drag = 0.05;      % [Nm] assumed

%% Configuration checks and derived values

assert(any(strcmp(powertrain.driven_axle, {'front','rear'})), ...
    'PT01: Driven axle must be front or rear.');
assert(ismember(powertrain.configuration.driven_wheel_id,1:3), ...
    'PT01: Invalid driven-wheel selection.');
assert(ismember(powertrain.transmission.type_id,1:4), ...
    'PT01: Invalid transmission selection.');
assert(ismember(powertrain.transmission.coupling_id,1:4), ...
    'PT01: Invalid coupling selection.');
assert(powertrain.configuration.motor_count == 1, ...
    'PT01: Dual-motor electrical accounting is not implemented.');
assert(isfinite(powertrain.transmission.ratio) && ...
    powertrain.transmission.ratio > 0, 'PT01: Invalid ratio.');
assert(ismember(powertrain.transmission.stages,0:100), ...
    'PT01: Stages must be a nonnegative integer.');
assert(powertrain.transmission.efficiency > 0 && ...
    powertrain.transmission.efficiency <= 1 && ...
    powertrain.transmission.reverse_efficiency > 0 && ...
    powertrain.transmission.reverse_efficiency <= 1, ...
    'PT01: Efficiencies must be in (0,1].');
if powertrain.transmission.type_id == 4
    assert(powertrain.transmission.ratio == 1 && ...
        powertrain.transmission.stages == 0, ...
        'PT01: Direct drive requires ratio = 1 and stages = 0.');
end

% Retain existing field for compatibility with the current model.
powertrain.transmission.freewheel_fitted = ...
    ismember(powertrain.transmission.coupling_id,[2 4]); % [-]

powertrain.configuration.driven_wheel_count = ...
    1 + (powertrain.configuration.driven_wheel_id == 3); % [-]

% Straight-line approximation for available axle grip.
% Actual single-wheel grip depends on lateral load transfer.
powertrain.configuration.axle_grip_fraction = ...
    powertrain.configuration.driven_wheel_count / 2;    % [-]

%% ========================================================================
%  PT02 - ELECTRIC MOTOR
%  ========================================================================
%
%  All motor data lives in 01_Parameters/Motor_Library. One folder per
%  motor: motor.json for the specifications and constants, plus an
%  optional dyno_test.csv of measured points.
%
%  To change motor, change the string below. Nothing else in this file,
%  and no block in Simulink, needs touching.
%
%  MODEL FORM. DC-equivalent constant current model of a brushless DC
%  machine (Krykowski, as applied to a Shell Eco-marathon vehicle by
%  Monteiro 2021, Section 3.5.4). Given shaft torque T and motor speed w:
%
%      I = (T + B*w) / Kt            bus current          [A]
%      U = I*R_eff + Ke*w            bus voltage          [V]
%      P_elec = U * I                electrical input     [W]
%      eta    = T*w / (U*I)          motor efficiency     [-]
%
%  Four constants generate the efficiency map, the torque-speed envelope
%  and the current draw. Nothing is digitised.
%
%  WHY Ke IS NOT EQUAL TO Kt. For an ideal machine the torque constant and
%  the back-EMF constant are numerically equal in SI. On the Golden Motor
%  the fitted values give Ke/Kt = 0.875. This is not a fitting error: the
%  dynamometer measures DC BUS voltage and current, but six-step
%  commutation means the current producing torque inside the machine
%  exceeds the average bus current. Krykowski calls the ratio k_omega and
%  predicts exactly this inequality (Monteiro Eqs. 3.35 and 3.39). Keeping
%  the two constants separate absorbs the effect without needing phase
%  inductance and pole-pair count.
%
%  CONSEQUENCE, STATE THIS IN THE REPORT: the model reproduces terminal
%  behaviour (current, voltage, efficiency) to about 2%, but the internal
%  split between copper and iron loss is indicative only. For the loss
%  breakdown figure (F07) take iron loss from the no-load measurement and
%  copper loss by difference.

powertrain.motor.model_type = 'DC-equivalent constant current (Krykowski)';

% Options: GoldenMotor_BLDC108, Plettenberg_VAC6p8, Plettenberg_VAC11p8
% Call WER_Load_Motor with no argument to list the library.
powertrain.motor.selected = 'GoldenMotor_BLDC108';    % team

powertrain.motor.active = WER_Load_Motor(powertrain.motor.selected);

m = powertrain.motor.active;

%% ---- Derived motor quantities -------------------------------

m.Kv_rpmV = 60 / (2*pi*m.Ke);                 % [rpm/V]   calculated
m.k_omega = m.Ke / m.Kt;                      % [-]       calculated
m.w_nl    = m.V_nom / m.Ke;                   % [rad/s]   calculated
m.T_stall = m.Kt * m.V_nom / m.R_eff;         % [Nm]      calculated

% Rotational inertia referred to the wheel. Only matters during
% acceleration. It scales with ratio^2, which is why a high ratio is not
% free. Stored for a future extension; not applied to the verified VD model.
if isfield(m, 'inertia') && isfinite(m.inertia)
    powertrain.transmission.inertia_motor = m.inertia;        % [kg*m^2] manufacturer
    inertia_source = 'manufacturer';
else
    powertrain.transmission.inertia_motor = 2.0e-4;           % [kg*m^2] assumed
    inertia_source = 'assumed';
end

powertrain.transmission.inertia_referred = ...
    powertrain.configuration.motor_count * ...
    powertrain.transmission.inertia_motor * ...
    powertrain.transmission.ratio^2;          % [kg*m^2]  calculated

powertrain.motor.active = m;

%% ---- Operating limits used by the controller ----------------
% The torque-speed envelope is COMPUTED, not tabulated. The controller
% takes the smallest of three limits:
%
%   voltage      T = Kt*(V_dc - Ke*w)/R_eff - B*w
%   current      T = Kt*I_max - B*w
%   mechanical   T = T_peak
%
% This is what stops the model demanding infinite torque at standstill,
% and it falls out of the physics rather than from a lookup table. The
% voltage limit uses the LIVE bus voltage, so top speed falls as the pack
% discharges. That is a real effect and the model will show it. It is
% computed in Simulink, not here, because the battery struct does not
% exist yet when this file runs.

powertrain.motor.limits.T_peak     = m.T_peak;        % [Nm]
powertrain.motor.limits.T_cont     = m.T_rated;       % [Nm]  NaN if unpublished
powertrain.motor.limits.I_max      = m.I_max_peak;    % [A]
powertrain.motor.limits.P_mech_max = m.P_peak;        % [W]

% PT04 extension: additional operating constraints.
% Peak and continuous values are kept separate. Existing peak settings
% are retained for baseline regression, not treated as continuous ratings.
powertrain.motor.limits.I_cont = m.I_max_cont;        % [A]
powertrain.motor.limits.P_cont = m.P_rated;           % [W]
powertrain.motor.limits.w_max = m.speed_max_rpm*2*pi/60; % [rad/s] provisional
% Catalogue speed maximum is not necessarily a verified safe overspeed limit.

%% ========================================================================
%  PT03 - INVERTER
%  ========================================================================
% Efficiency is 1.00 DELIBERATELY. The dynamometer measured DC bus voltage
% and current, so the controller's losses are already inside the fitted
% constants. Putting 0.95 here would count them twice. Split it out only
% when separate controller data exists.
powertrain.inverter.efficiency    = 1.00;   % [-]  team, see note above
powertrain.inverter.min_voltage   = 20.0;   % [V]  assumed
powertrain.inverter.standby_power = 5.0;    % [W]  assumed

%% ========================================================================
%  PT05 - REGENERATIVE BRAKING
%  ========================================================================
% Baseline vehicle cannot regenerate through a conventional freewheel.
% The values below prepare the future alternative configurations; they
% do not enable reverse current in the existing Simulink model.
powertrain.regen.enabled = false;                   % [-] team
powertrain.regen.efficiency = 0.80;                 % [-] assumed, feasibility only
powertrain.regen.max_torque = 0;                    % [Nm] uncharacterised
powertrain.regen.max_power = 0;                     % [W] uncharacterised
powertrain.regen.min_speed = 1.0;                   % [m/s] assumed

assert(powertrain.regen.efficiency > 0 && ...
    powertrain.regen.efficiency <= 1, ...
    'PT05: Invalid regeneration efficiency.');
assert(all(isfinite([powertrain.regen.max_torque, ...
    powertrain.regen.max_power, powertrain.regen.min_speed])) && ...
    all([powertrain.regen.max_torque, powertrain.regen.max_power, ...
    powertrain.regen.min_speed] >= 0), 'PT05: Invalid generating limits.');
assert(~powertrain.regen.enabled || ...
    powertrain.transmission.coupling_id ~= 2, ...
    'PT05: Regeneration requires a bidirectional coupling.');
if powertrain.regen.enabled && ...
        (powertrain.regen.max_torque == 0 || powertrain.regen.max_power == 0)
    warning('PT05: Regeneration selected but generating limits are zero.');
end

% Compatibility alias: one master regeneration setting.
powertrain.inverter.regen_enabled = powertrain.regen.enabled; % [-]

% Battery charge acceptance will be supplied by the BMS at runtime.
% No battery struct is available when this script runs.

%% ========================================================================
%  ASSUMPTIONS REGISTER
%  ========================================================================
% Machine-readable, for the report's assumptions table. Motor entries come
% from the library's own provenance tags, so they are not repeated here.
%        name                              value                                   unit        source
powertrain.meta = {
 'driven_axle' powertrain.driven_axle '[-]' 'team'
 'configuration.driven_wheel_id' powertrain.configuration.driven_wheel_id '[-]' 'assumed'
 'transmission.type_id' powertrain.transmission.type_id '[-]' 'team'
 'transmission.coupling_id' powertrain.transmission.coupling_id '[-]' 'team'
 'transmission.reverse_efficiency' powertrain.transmission.reverse_efficiency '[-]' 'assumed'
 'regen.enabled' powertrain.regen.enabled '[-]' 'team'
 'regen.efficiency' powertrain.regen.efficiency '[-]' 'assumed'
 'regen.max_torque' powertrain.regen.max_torque 'Nm' 'uncharacterised'
 'regen.max_power' powertrain.regen.max_power 'W' 'uncharacterised'
 'regen.min_speed' powertrain.regen.min_speed 'm/s' 'assumed'
 'transmission.ratio'          powertrain.transmission.ratio          '-'        'team'
 'transmission.efficiency'     powertrain.transmission.efficiency     '-'        'assumed'
 'transmission.stages'         powertrain.transmission.stages         '-'        'team'
 'transmission.freewheel_drag' powertrain.transmission.freewheel_drag 'Nm'       'assumed'
 'transmission.inertia_motor'  powertrain.transmission.inertia_motor  'kg*m^2'   inertia_source
 'configuration.motor_count'   powertrain.configuration.motor_count   '-'        'team'
 'inverter.efficiency'         powertrain.inverter.efficiency         '-'        'team'
 'inverter.min_voltage'        powertrain.inverter.min_voltage        'V'        'assumed'
 'inverter.standby_power'      powertrain.inverter.standby_power      'W'        'assumed'
};

%% ========================================================================
%  SELF-CHECK
%  ========================================================================
% Cheap, so it runs every time. Paste the output into the report.

fprintf('\n=============== PT SELF-CHECK ===============\n');
fprintf('Motor      : %s\n', m.name);
fprintf('Constants  : Kt %.5f Nm/A, Ke %.5f V.s/rad, R %.4f ohm, B %.3e\n', ...
    m.Kt, m.Ke, m.R_eff, m.B);
fprintf('             Kv %.1f rpm/V, commutation factor Ke/Kt %.3f\n', ...
    m.Kv_rpmV, m.k_omega);
fprintf('No-load    : %.0f rpm at %.0f V\n', m.w_nl*60/(2*pi), m.V_nom);
fprintf('Driveline  : ratio %.2f, %d stage(s), eta %.3f, %d motor(s), freewheel %d\n', ...
    powertrain.transmission.ratio, powertrain.transmission.stages, ...
    powertrain.transmission.efficiency, ...
    powertrain.configuration.motor_count, ...
    powertrain.transmission.freewheel_fitted);
fprintf('Layout: %s axle, %d driven wheel(s), coupling ID %d, transmission ID %d\n', ...
    powertrain.driven_axle, powertrain.configuration.driven_wheel_count, ...
    powertrain.transmission.coupling_id,powertrain.transmission.type_id);
fprintf('Regeneration enabled: %d\n',powertrain.regen.enabled);

% ---- Predict the measured points, if the library has any ----
if ~isempty(m.dyno)

    V = m.dyno(:,1); I = m.dyno(:,2); T = m.dyno(:,4);
    w = m.dyno(:,3) * 2*pi/60;

    eta_meas = (T.*w) ./ (V.*I);
    I_mod    = (T + m.B.*w) ./ m.Kt;
    U_mod    = I_mod.*m.R_eff + m.Ke.*w;
    eta_mod  = (T.*w) ./ (U_mod.*I_mod);

    use = T >= 1.0;                     % the band the car will actually use

    fprintf('\nVerification against %d measured points (T >= 1 Nm):\n', nnz(use));
    fprintf('  current     RMS error  %.2f %%\n', ...
        100*sqrt(mean(((I_mod(use)-I(use))./I(use)).^2)));
    fprintf('  voltage     RMS error  %.2f %%\n', ...
        100*sqrt(mean(((U_mod(use)-V(use))./V(use)).^2)));
    fprintf('  efficiency  RMS error  %.2f points\n', ...
        sqrt(mean((100*(eta_mod(use)-eta_meas(use))).^2)));

    [pk, ip] = max(eta_meas);
    fprintf('  measured peak efficiency %.1f %% at %.0f rpm, %.2f Nm\n', ...
        100*pk, m.dyno(ip,3), T(ip));
    fprintf('  measured no-load input   %.0f W at %.0f rpm\n', ...
        V(1)*I(1), m.dyno(1,3));
end

% ---- Where this car actually sits on the map ----------------
if exist('vehicle', 'var') == 1

    r_w = vehicle.wheel_radius;
    N   = powertrain.transmission.ratio;

    fprintf('\nOperating point at ratio %.2f, r_w %.4f m:\n', N, r_w);
    fprintf('   km/h    rpm   road load   T_motor   %% of T_peak\n');

    for kmh = [25 30 40]
        v  = kmh/3.6;
        wm = v/r_w * N;
        F  = 0.5*vehicle.rho*vehicle.CdA*v^2 + vehicle.Crr*vehicle.mass*vehicle.g;
        Tm = F*r_w / (N * powertrain.transmission.efficiency);
        fprintf('    %3d   %5.0f    %6.2f N    %6.3f      %5.1f %%\n', ...
            kmh, wm*60/(2*pi), F, Tm, 100*Tm/m.T_peak);
    end

    % What the freewheel is worth, at 30 km/h
    w_c    = (30/3.6)/r_w * N;
    F_drag = m.B * w_c * N / (powertrain.transmission.reverse_efficiency*r_w);
    fprintf('\nGlide at 30 km/h: a connected motor would drag %.1f N (%.0f W).\n', ...
        F_drag, F_drag*30/3.6);
    fprintf('Ideal decoupling avoids connected motor drag; estimate only.\n');

end

if isfield(m,'valid_speed_rpm') && numel(m.valid_speed_rpm) == 2 && ...
        all(isfinite(m.valid_speed_rpm)) && isfield(m,'valid_torque') && ...
        numel(m.valid_torque) == 2 && all(isfinite(m.valid_torque))
    fprintf('\nFit valid over %.0f to %.0f rpm, 0 to %.2f Nm.\n', ...
        m.valid_speed_rpm(1), m.valid_speed_rpm(2), m.valid_torque(2));
    fprintf('Flag any simulation sample outside that box.\n');
end

fprintf('=============================================\n');

clear m inertia_source
