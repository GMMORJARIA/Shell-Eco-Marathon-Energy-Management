
%% =========================================================
% WARWICK ECO RACING
% Main Simulation Controller
%% =========================================================

clc;
clear;
close all;

%% 1. Project Paths

project_root = fileparts(mfilename('fullpath'));

addpath(fullfile(project_root, '01_Parameters'));
addpath(fullfile(project_root, '02_Simulink'));
addpath(fullfile(project_root, '03_Scripts'));
addpath(fullfile(project_root, '04_Validation'));

%% 2. Load Parameters

vehicle_parameters;

%% 3. Display Baseline Configuration

fprintf('\nWARWICK ECO RACING\n');
fprintf('-----------------------------\n');

fprintf('Vehicle mass: %.1f kg\n', vehicle.mass);
fprintf('Wheelbase: %.2f m\n', vehicle.wheelbase);
fprintf('Drag area: %.4f m^2\n', vehicle.CdA);
fprintf('Rolling resistance: %.4f\n', vehicle.Crr);

fprintf('\nInitialisation complete.\n');
