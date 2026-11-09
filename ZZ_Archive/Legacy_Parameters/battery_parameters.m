
%% WER - Battery Parameters V1
% Shell Eco-marathon | Urban Concept BEV
% Molicel INR-21700-P45B | 16S2P
%
% Reference cell temperature: 23 degC
% Sign convention: battery current positive during discharge
%
% Manufacturer specifications and provisional design limits
% are kept separate.

clear battery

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

battery.initial.SOC = NaN;           % [-]
% Determine from the reduced-charge operating condition.

%% BP06 - Lookup Table Placeholders

battery.lookup.SOC = [];            % [-]
battery.lookup.OCV_cell = [];       % [V]
battery.lookup.R0_cell = [];        % [ohm]

%% BP07 - Parameter Checks

assert(battery.config.N_cells == 32, ...
    'Unexpected cell count.');

assert(battery.pack.V_nom == 57.6, ...
    'Unexpected nominal pack voltage.');

assert(abs(battery.pack.E_nom_Wh - 518.4) < 1e-9, ...
    'Unexpected nominal pack energy.');

assert(battery.limits.V_pack_ceiling < ...
    battery.pack.V_rated_max, ...
    'Reduced-voltage constraint is not active.');

%% BP08 - Display Summary

fprintf('\n====================================\n');
fprintf(' WER Battery Parameters - V1\n');
fprintf('====================================\n');

fprintf('Configuration: %dS%dP\n', ...
    battery.config.Ns, battery.config.Np);

fprintf('Cell count: %d\n', battery.config.N_cells);

fprintf('Nominal voltage: %.2f V\n', ...
    battery.pack.V_nom);

fprintf('Nominal capacity: %.2f Ah\n', ...
    battery.pack.Q_typ_Ah);

fprintf('Nominal energy: %.2f Wh\n', ...
    battery.pack.E_nom_Wh);

fprintf('Reference resistance: %.4f ohm\n', ...
    battery.pack.R0_ref);

fprintf('Continuous current: %.1f A\n', ...
    battery.pack.I_discharge_cont);

fprintf('Reference temperature: %.1f degC\n', ...
    battery.model.T_ref);

fprintf('Operating ceiling: %.1f V\n', ...
    battery.limits.V_pack_ceiling);

fprintf('====================================\n');
fprintf('BP01-BP08: PARAMETER CHECKS PASS\n');
fprintf('Lookup tables and SOC limits: PENDING\n');
