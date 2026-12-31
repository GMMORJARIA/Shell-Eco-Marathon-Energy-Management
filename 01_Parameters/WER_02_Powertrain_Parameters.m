%% WER - 02 Powertrain Parameters
%  Shell Eco-marathon Urban Concept, battery electric
%
%  PT01  Chain, sprocket and freewheel
%  PT02  Electric motor      (data lives in Motor_Library, loaded here)
%  PT03  Inverter and motor controller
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
%  PT01 - CHAIN, SPROCKET AND FREEWHEEL
%  ========================================================================
%
%  Implemented in Simulink as two separate paths, so there is no
%  algebraic loop:
%
%     speed    w_m = ratio * v / r_w
%     torque   F_x = max(0, T_m) * n_m * ratio * eta_ch / r_w
%
%  The speed ratio is exact geometry: a chain is a positive drive and
%  cannot slip. Losses can therefore only appear on the torque side,
%  which is why efficiency multiplies torque and not speed.

powertrain.driven_axle = 'rear';                      % team

% ---- Transmission ratio -------------------------------------
% Motor speed = ratio x wheel speed, torque multiplies by the same factor.
% Working value from the transmission group. This is a gain, not a
% structural choice, so it costs nothing to leave open. Sweep it (F08)
% before anyone cuts a sprocket.
powertrain.transmission.ratio = 11.6;                 % [-]  team, provisional
powertrain.transmission.ratio_sweep = 4:0.4:16;       % [-]  team

% ---- Transmission efficiency --------------------------------
% Two-stage roller chain, correctly tensioned and aligned. Spicer et al.
% (2001) measured up to 98.6% on a single bicycle chain stage, rising with
% sprocket ratio and chain tension. 0.975 per stage gives 0.951 for two.
% Conservative. Measure ours before the report is final.
powertrain.transmission.stages = 2;                   % [-]  team
powertrain.transmission.efficiency = 0.95;            % [-]  assumed

% ---- Freewheel ----------------------------------------------
% ARCHITECTURE, NOT A PARAMETER. Three consequences:
%   1. Tractive force can never be negative. The motor cannot slow the car.
%   2. During a glide the drivetrain is DISCONNECTED and contributes no
%      drag. This is what makes pulse-and-glide viable.
%   3. Regenerative braking is mechanically impossible. Setting
%      inverter.regen_enabled true is not enough; the freewheel would have
%      to be replaced by a clutch.
%
% The size of the prize is in the SELF-CHECK at the end of this file.
powertrain.transmission.freewheel_fitted = true;      % [-]  team

% Residual drag while overrunning, referred to the wheel. A sprag or pawl
% unit still has bearing and seal drag. Set to 0 for an ideal disconnect.
powertrain.transmission.freewheel_drag = 0.05;        % [Nm] assumed

% ---- Motor configuration ------------------------------------
powertrain.configuration.motor_count = 1;             % [-]  team
powertrain.configuration.torque_split = 0.5;          % [-]  team, dual only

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
% free. Add powertrain.transmission.inertia_referred to vehicle.mass_eff.
if isfield(m, 'inertia') && isfinite(m.inertia)
    powertrain.transmission.inertia_motor = m.inertia;        % manufacturer
else
    powertrain.transmission.inertia_motor = 2.0e-4;           % [kg*m^2] assumed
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

%% ========================================================================
%  PT03 - INVERTER AND MOTOR CONTROLLER
%  ========================================================================
% Efficiency is 1.00 DELIBERATELY. The dynamometer measured DC bus voltage
% and current, so the controller's losses are already inside the fitted
% constants. Putting 0.95 here would count them twice. Split it out only
% when separate controller data exists.
powertrain.inverter.efficiency    = 1.00;   % [-]  team, see note above
powertrain.inverter.min_voltage   = 20.0;   % [V]  assumed
powertrain.inverter.standby_power = 5.0;    % [W]  assumed

% Regeneration is DISABLED. A freewheel is fitted, so there is no
% mechanical path for the wheels to drive the motor.
powertrain.inverter.regen_enabled = false;  % [-]  team

%% ========================================================================
%  ASSUMPTIONS REGISTER
%  ========================================================================
% Machine-readable, for the report's assumptions table. Motor entries come
% from the library's own provenance tags, so they are not repeated here.
%        name                              value                                   unit        source
powertrain.meta = {
 'transmission.ratio'          powertrain.transmission.ratio          '-'        'team'
 'transmission.efficiency'     powertrain.transmission.efficiency     '-'        'assumed'
 'transmission.stages'         powertrain.transmission.stages         '-'        'team'
 'transmission.freewheel_drag' powertrain.transmission.freewheel_drag 'Nm'       'assumed'
 'transmission.inertia_motor'  powertrain.transmission.inertia_motor  'kg*m^2'   'assumed'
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
    F_drag = m.B * w_c * N * powertrain.transmission.efficiency / r_w;
    fprintf('\nGlide at 30 km/h: a connected motor would drag %.1f N (%.0f W).\n', ...
        F_drag, F_drag*30/3.6);
    fprintf('The freewheel removes this. It is the case for pulse-and-glide.\n');

end

if isfinite(m.valid_speed_rpm)
    fprintf('\nFit valid over %.0f to %.0f rpm, 0 to %.2f Nm.\n', ...
        m.valid_speed_rpm(1), m.valid_speed_rpm(2), m.valid_torque(2));
    fprintf('Flag any simulation sample outside that box.\n');
end

fprintf('=============================================\n');

clear m
