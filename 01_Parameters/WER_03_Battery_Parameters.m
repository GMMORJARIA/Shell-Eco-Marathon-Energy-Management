%% WER - 03 Battery Parameters
%  Molicel INR-21700-P45B, 16S2P
%  Source tags: manufacturer, calculated, rule, team, assumed.

%% BP01 - Manufacturer cell specifications

battery.cell.name = 'Molicel INR-21700-P45B';

battery.cell.V_nom = 3.6;            % [V]    manufacturer
battery.cell.V_max = 4.2;            % [V]    manufacturer
battery.cell.V_min = 2.5;            % [V]    manufacturer

battery.cell.Q_typ_Ah = 4.5;         % [Ah]   manufacturer
battery.cell.Q_min_Ah = 4.3;         % [Ah]   manufacturer

% Reference DC impedance at datasheet conditions.
% Not a calibrated equivalent-circuit resistance.
battery.cell.R0_ref = 0.015;         % [ohm]  manufacturer

battery.cell.I_discharge_cont = 45;  % [A]    manufacturer
battery.cell.mass_max = 0.070;       % [kg]   manufacturer

%% BP02 - Pack configuration

battery.config.Ns = 16;              % [-]    team
battery.config.Np = 2;               % [-]    team

battery.config.N_cells = ...
    battery.config.Ns * battery.config.Np;

%% BP03 - Derived pack parameters

battery.pack.V_nom = ...
    battery.config.Ns * battery.cell.V_nom;        % [V]

battery.pack.V_rated_max = ...
    battery.config.Ns * battery.cell.V_max;        % [V]

battery.pack.V_rated_min = ...
    battery.config.Ns * battery.cell.V_min;        % [V]

battery.pack.Q_typ_Ah = ...
    battery.config.Np * battery.cell.Q_typ_Ah;     % [Ah]

battery.pack.E_nom_Wh = ...
    battery.pack.V_nom * battery.pack.Q_typ_Ah;    % [Wh]

% Series cells add resistance, parallel cells divide it
battery.pack.R0_ref = ...
    (battery.config.Ns / battery.config.Np) * ...
    battery.cell.R0_ref;                           % [ohm]

battery.pack.I_discharge_cont = ...
    battery.config.Np * ...
    battery.cell.I_discharge_cont;                 % [A]

battery.pack.cell_mass_max = ...
    battery.config.N_cells * ...
    battery.cell.mass_max;                         % [kg]

% Field name used by the integrated powertrain
powertrain.battery.nominal_voltage = battery.pack.V_nom;  % [V]

%% BP04 - Operating limits

% Shell Eco-marathon Article 57a: maximum voltage on board at any
% point must not exceed 60 V by design. This is a regulatory limit,
% not a charge target.
battery.limits.V_pack_ceiling = 60.0;   % [V]  rule

battery.limits.V_pack_min = 40.0;       % [V]  assumed
battery.limits.SOC_min = 0.10;          % [-]  team

battery.limits.I_discharge_max = ...
    battery.pack.I_discharge_cont;      % [A]

%% BP05 - Model assumptions

battery.model.T_ref = 23;            % [degC]  manufacturer
battery.model.isothermal = true;     % [-]     assumed

%% BP06 - Open-circuit voltage curve
%
%  SOURCE AND METHOD, state this in the report.
%
%  The 0.2C (0.9 A per cell) discharge curve from the P45B datasheet,
%  read off the published graph. The lowest available current is used
%  because its ohmic drop is smallest. That drop is then added back:
%
%      OCV_cell = V_loaded(0.9 A) + 0.9 * R0
%
%  so 13.5 mV per cell, 0.216 V on the pack.
%
%  This is an ESTIMATED open-circuit voltage, not measured
%  equilibrium OCV. Polarisation and diffusion remain inside it, so
%  it reads slightly low at high state of charge and slightly high at
%  low state of charge. Resistance is a single constant with no state
%  of charge or temperature dependence.

% Discharged capacity [mAh] and loaded cell voltage [V] at 0.9 A
battery.curve.Q_mAh = [ ...
       0; 100; 250; 500; 1000; 1500; 2000; 2500; ...
    3000; 3500; 3750; 4000; 4250; 4500; 4600];

battery.curve.V_cell = [ ...
    4.17; 4.12; 4.09; 4.05; 3.96; 3.85; 3.74; 3.63; ...
    3.51; 3.40; 3.32; 3.20; 3.07; 2.84; 2.50];

battery.curve.I_cell = 0.9;          % [A]  manufacturer

% Interpolate onto a regular capacity grid
Q_grid = (0:50:4250)';                                     % [mAh]

V_grid = interp1(battery.curve.Q_mAh, ...
    battery.curve.V_cell,Q_grid,'pchip');                  % [V]

% Convert discharged capacity to state of charge
SOC_grid = 1 - Q_grid/(1000*battery.cell.Q_typ_Ah);        % [-]

% Simulink lookup blocks need ascending breakpoints
SOC_bp = flipud(SOC_grid);                                 % [-]

V_OCV_pack = battery.config.Ns * ...                       % [V]
    (flipud(V_grid) + ...
     battery.curve.I_cell * battery.cell.R0_ref);

% Keep a copy inside the structure for inspection
battery.lookup.SOC = SOC_bp;                               % [-]
battery.lookup.OCV_cell = V_OCV_pack/battery.config.Ns;    % [V]

% The grid stops at 4250 mAh, so the lowest tabulated state of charge
% is about 0.056. Below that the lookup extrapolates. SOC_min of 0.10
% keeps the vehicle clear of it.
battery.lookup.SOC_min_tabulated = SOC_bp(1);              % [-]

%% BP07 - Charge cutoff and initial state
%
%  We do not charge to the cell maximum. Sixteen cells at 4.2 V would
%  be 67.2 V, above the 60 V ceiling. Capping the charge keeps the
%  pack legal at the cost of usable energy.
%
%  CAVEAT: a 16S pack is physically capable of 67.2 V. Relying on the
%  charger and BMS to stop short is defensible as "by design" only if
%  both are documented as evidence. A 14S pack removes the argument.
%  The trade is a study for the model, not a decision made here.

battery.limits.V_cell_charge_max = 3.70;   % [V]  team

battery.pack.V_charge_max = ...
    battery.config.Ns * ...
    battery.limits.V_cell_charge_max;      % [V]  calculated

% Fills the placeholder the electronics team was asked to agree
battery.lookup.V_charge_target_V = battery.pack.V_charge_max;

assert(battery.pack.V_charge_max <= battery.limits.V_pack_ceiling, ...
    'WER:ChargeCutoffIllegal', ...
    ['Charge cutoff gives %.1f V, above the %.1f V ceiling. ' ...
     'Reduce V_cell_charge_max or reduce Ns.'], ...
    battery.pack.V_charge_max, battery.limits.V_pack_ceiling);

% State of charge the pack reaches at that cutoff
battery.SOC_full_charge = ...
    interp1(V_OCV_pack,SOC_bp, ...
    battery.pack.V_charge_max,'linear');   % [-]  calculated

assert(isfinite(battery.SOC_full_charge), ...
    'WER:ChargeCutoffOutOfRange', ...
    'Charge cutoff of %.1f V is outside the OCV curve (%.1f to %.1f V).', ...
    battery.pack.V_charge_max,V_OCV_pack(1),V_OCV_pack(end));

% Initial bus voltage, used to break the algebraic loop in Simulink
battery.pack.V_init = battery.pack.V_charge_max;           % [V]

% Usable energy between the charge cutoff and the state of charge floor
usable = SOC_bp >= battery.limits.SOC_min & ...
         SOC_bp <= battery.SOC_full_charge;

battery.pack.E_usable_Wh = battery.pack.Q_typ_Ah * ...
    trapz(SOC_bp(usable),V_OCV_pack(usable));              % [Wh]

%% BP08 - Checks

assert(battery.config.N_cells == 32, ...
    'Unexpected cell count.');

assert(numel(SOC_bp) == numel(V_OCV_pack), ...
    'OCV lookup dimensions do not match.');

assert(all(diff(SOC_bp) > 0), ...
    'SOC breakpoints must increase.');

assert(all(diff(V_OCV_pack) > 0), ...
    'Pack OCV must increase with state of charge.');

assert(all(isfinite(SOC_bp)) && all(isfinite(V_OCV_pack)), ...
    'OCV lookup contains nonfinite values.');

% Endpoints of the reconstructed curve, retained from the original file
assert(abs(V_OCV_pack(1) - 49.3360) < 1e-8 && ...
       abs(V_OCV_pack(end) - 66.9360) < 1e-8, ...
    'OCV reconstruction does not match the original endpoints.');

if battery.pack.V_rated_max > battery.limits.V_pack_ceiling
    fprintf(['Battery: pack is capable of %.1f V, above the %.1f V ' ...
        'ceiling. Charge cutoff holds it to %.1f V.\n'], ...
        battery.pack.V_rated_max, battery.limits.V_pack_ceiling, ...
        battery.pack.V_charge_max);
end

fprintf('Battery: %dS%dP, cutoff %.2f V/cell (%.1f V pack)\n', ...
    battery.config.Ns,battery.config.Np, ...
    battery.limits.V_cell_charge_max,battery.pack.V_charge_max);

fprintf('         SOC at cutoff %.3f, usable %.0f Wh of %.0f Wh nominal\n', ...
    battery.SOC_full_charge,battery.pack.E_usable_Wh, ...
    battery.pack.E_nom_Wh);

clear Q_grid V_grid SOC_grid usable
%% BP09 - Battery Management System

% Allowable state of charge range
battery.bms.min_SOC = battery.limits.SOC_min;    % [-]
battery.bms.max_SOC = battery.SOC_full_charge;   % [-]

% Allowable operating voltage range
battery.bms.min_voltage = ...
    battery.limits.V_pack_min;                  % [V]

battery.bms.max_voltage = ...
    min(battery.pack.V_charge_max, ...
        battery.limits.V_pack_ceiling);         % [V]

% Provisional discharge current limit
battery.bms.max_discharge_current = ...
    battery.limits.I_discharge_max;             % [A]

% Charging disabled for baseline driving simulation
battery.bms.max_charge_current = 0;             % [A]