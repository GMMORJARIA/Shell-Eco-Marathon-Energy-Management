%% =========================================================
% WARWICK ECO RACING - WP04
% FILE: main.m
%
% PURPOSE:
% Initialise the vehicle parameters and run the
% Simulink longitudinal vehicle dynamics model.
% =========================================================
clc;
clear;
close all;
%% 1. Configure paths
matlab_dir = fileparts(mfilename('fullpath'));
repo_dir = fileparts(matlab_dir);
addpath(fullfile(matlab_dir, 'parameters'));
addpath(fullfile(repo_dir, 'simulink'));
%% 2. Load vehicle parameters
vehicle = vehicle_parameters();
aero = aerodynamic_parameters();
tyre = tyre_parameters();
%% 3. Set simulation conditions
sim_time = 30;                  % seconds
traction_force = 25;            % N, test input
braking_force = 0;              % N
road_gradient = 0;              % radians
%% 4. Open and run Simulink model
model_name = 'WER_Vehicle_Model';
load_system(model_name);
simIn = Simulink.SimulationInput(model_name);
simIn = simIn.setVariable('vehicle', vehicle);
simIn = simIn.setVariable('aero', aero);
simIn = simIn.setVariable('tyre', tyre);
simIn = simIn.setVariable('traction_force', traction_force);
simIn = simIn.setVariable('braking_force', braking_force);
simIn = simIn.setVariable('road_gradient', road_gradient);
simIn = simIn.setModelParameter('StopTime', num2str(sim_time));
simOut = sim(simIn);
disp('Vehicle simulation completed.');