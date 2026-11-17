%% WER - 06 Auxiliary Parameters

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
