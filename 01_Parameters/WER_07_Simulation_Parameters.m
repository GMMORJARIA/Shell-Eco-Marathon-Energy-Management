%% WER - 07 Simulation Initial Conditions
% Physical defaults retained from original master file.
% Test-specific overrides remain in WER_Test_Parameters.m.

% Default values used by the complete vehicle model.

sim_init.v0 = 0;        % Initial vehicle speed [m/s]
sim_init.s0 = 0;        % Initial distance travelled [m]
sim_init.SOC0 = 0.80;   % Initial battery state of charge [-]

% Starting charge comes from the pack's charge cutoff, computed in
% WER_03. WER_03 runs before this file, so the value exists.
sim_init.SOC0 = battery.SOC_full_charge;