function [simIn, cfg] = configure_IV_inputs(testID)
%CONFIGURE_IV_INPUTS Reproducible integrated-vehicle simulation inputs.
% Requires setup_WER to have defined structures vehicle and powertrain.
model = 'WER_Vehicle_Model';
if evalin('base','exist(''vehicle'',''var'')') ~= 1
    error('Run setup_WER before configure_IV_inputs.');
end
vehicle_case = evalin('base','vehicle');

cfg.id = upper(char(testID));
cfg.voltage_V = 48;
cfg.maxRegen_N = 60;
cfg.grade_rad = 0;
cfg.frontBias = 0.60;
cfg.motorCount = 1;
switch cfg.id
    case 'IV01'
        cfg.time_s = [0;10]; cfg.torque_Nm = [3;3];
        cfg.brake_N = [0;0]; cfg.v0_mps = 0; cfg.duration_s = 10;
    case 'IV02'
        cfg.time_s = [0;5]; cfg.torque_Nm = [0;0];
        cfg.brake_N = [50;50]; cfg.v0_mps = 5; cfg.duration_s = 5;
    case 'IV03'
        cfg.time_s = [0;1]; cfg.torque_Nm = [0;0];
        cfg.brake_N = [500;500]; cfg.v0_mps = 5; cfg.duration_s = 1;
    case 'IV04'
        cfg.time_s = [0;10-1e-6;10;20-1e-6;20;30];
        cfg.torque_Nm = [3;3;0;0;0;0];
        cfg.brake_N = [0;0;0;0;50;50];
        cfg.v0_mps = 0; cfg.duration_s = 30;
    otherwise
        error('Unknown test ID: %s',cfg.id);
end
vehicle_case.v0 = cfg.v0_mps;
simIn = Simulink.SimulationInput(model);
simIn = simIn.setVariable('vehicle',vehicle_case);
simIn = simIn.setVariable('torque_ts',timeseries(cfg.torque_Nm,cfg.time_s));
simIn = simIn.setVariable('braking_ts',timeseries(cfg.brake_N,cfg.time_s));
% These four source blocks remain Constants; override values per case.
% Block names below are taken from the top-level model screenshot.
blockNames = {'Battery_Voltage','Maximum_Regen_Force', ...
              'Road_Gradient','Front_Brake_Bias'};
blockValues = {cfg.voltage_V,cfg.maxRegen_N,cfg.grade_rad,cfg.frontBias};
for k = 1:numel(blockNames)
    path = [model '/' blockNames{k}];
    if getSimulinkBlockHandle(path) ~= -1
        simIn = simIn.setBlockParameter(path,'Value',num2str(blockValues{k},17));
    else
        warning('Could not locate %s; confirm the source value manually.',path);
    end
end
% Single motor: use the existing powertrain parameter structure.
if evalin('base','exist(''powertrain'',''var'')') == 1
    pt = evalin('base','powertrain');
    if isfield(pt,'configuration') && isfield(pt.configuration,'motor_count')
        pt.configuration.motor_count = cfg.motorCount;
        simIn = simIn.setVariable('powertrain',pt);
    end
end
simIn = simIn.setModelParameter('StopTime',num2str(cfg.duration_s), ...
    'SignalLogging','on','SignalLoggingName','logsout');
end
