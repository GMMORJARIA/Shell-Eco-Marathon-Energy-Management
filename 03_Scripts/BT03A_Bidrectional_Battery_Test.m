
%% BT03A - Bidirectional Battery Electrical Model
% Warwick Eco Racing | Shell Eco-marathon
%
% Purpose:
% Verify battery electrical behaviour during:
%   1. Traction discharge
%   2. Coasting
%   3. Regenerative charging
%
% Battery: Molicel INR-21700-P45B
% Configuration: 16S2P
%
% Sign convention:
%   P > 0 : Battery discharge [W]
%   P = 0 : Coasting [W]
%   P < 0 : Regenerative charging [W]
%
% Positive current = discharge
% Negative current = charging
%
% This is an electrical-equation verification test.
% SOC-dependent OCV and BMS limits are added later.

clearvars;
close all;
clc;

%% 1 - Battery Parameters

Ns = 16;                       % Series cells [-]
Np = 2;                        % Parallel cells [-]

V_ocv_cell_V = 3.60;           % Illustrative cell OCV [V]
R_cell_Ohm = 0.015;            % Reference DC resistance [Ohm]

Q_cell_Ah = 4.5;               % Cell capacity [Ah]

V_ocv_pack_V = Ns * V_ocv_cell_V;
R_pack_Ohm = (Ns/Np) * R_cell_Ohm;
Q_pack_Ah = Np * Q_cell_Ah;

%% 2 - Battery Power Requests

P_request_W = [ ...
     100; ...    % Light traction
     300; ...    % Higher traction
       0; ...    % Coasting
    -100; ...    % Light regenerative braking
    -300];       % Higher regenerative braking

caseNames = { ...
    'Traction 100 W';
    'Traction 300 W';
    'Coasting';
    'Regen 100 W';
    'Regen 300 W'};

%% 3 - Initialise Results

nCases = numel(P_request_W);

I_battery_A = zeros(nCases,1);
V_terminal_V = zeros(nCases,1);

P_actual_W = zeros(nCases,1);
P_loss_W = zeros(nCases,1);
P_chemical_W = zeros(nCases,1);

%% 4 - Solve Battery Electrical Equations

% Equivalent-circuit model:
%
% V_terminal = V_OCV - I*R
%
% P_terminal = V_terminal*I
%
% Combining:
%
% R*I^2 - V_OCV*I + P_terminal = 0
%
% Physical solution:
%
% I = 2*P / (V_OCV + sqrt(V_OCV^2 - 4*R*P))

for k = 1:nCases

    P = P_request_W(k);

    discriminant = ...
        V_ocv_pack_V^2 - 4*R_pack_Ohm*P;

    assert(discriminant >= 0, ...
        'Requested battery power is infeasible.');

    I = (2*P) / ...
        (V_ocv_pack_V + sqrt(discriminant));

    Vt = V_ocv_pack_V - I*R_pack_Ohm;

    I_battery_A(k) = I;
    V_terminal_V(k) = Vt;

    P_actual_W(k) = Vt*I;
    P_loss_W(k) = I^2*R_pack_Ohm;
    P_chemical_W(k) = V_ocv_pack_V*I;

end

%% 5 - Electrical Power Balance Verification

% Conservation of energy:
%
% P_chemical = P_terminal + P_resistive_loss
%
% This identity applies during discharge and charging.
% During charging, P_chemical is negative.

powerResidual_W = ...
    P_chemical_W - P_actual_W - P_loss_W;

maxResidual_W = max(abs(powerResidual_W));

assert(maxResidual_W < 1e-8, ...
    'Battery electrical power balance FAILED.');

%% 6 - Operating Mode Verification

% Discharge current must be positive
assert(all(I_battery_A(P_request_W > 0) > 0), ...
    'Discharge current sign FAILED.');

% Regenerative current must be negative
assert(all(I_battery_A(P_request_W < 0) < 0), ...
    'Regenerative current sign FAILED.');

% Coasting current must be zero
assert(all(abs(I_battery_A(P_request_W == 0)) < 1e-10), ...
    'Coasting current FAILED.');

% Discharge terminal voltage must be below OCV
assert(all(V_terminal_V(P_request_W > 0) < ...
           V_ocv_pack_V), ...
    'Discharge voltage response FAILED.');

% Regenerative terminal voltage must exceed OCV
assert(all(V_terminal_V(P_request_W < 0) > ...
           V_ocv_pack_V), ...
    'Regenerative voltage response FAILED.');

%% 7 - Display Results

results = table( ...
    caseNames, ...
    P_request_W, ...
    I_battery_A, ...
    V_terminal_V, ...
    P_loss_W, ...
    powerResidual_W, ...
    'VariableNames', { ...
    'Case', ...
    'RequestedPower_W', ...
    'BatteryCurrent_A', ...
    'TerminalVoltage_V', ...
    'ResistiveLoss_W', ...
    'PowerResidual_W'});

disp(results);

%% 8 - Summary

fprintf('\n');
fprintf('========================================\n');
fprintf(' BT03A - Bidirectional Battery Test\n');
fprintf('========================================\n');

fprintf('Battery configuration: %dS%dP\n', Ns, Np);
fprintf('Pack OCV: %.3f V\n', V_ocv_pack_V);
fprintf('Pack resistance: %.4f Ohm\n', R_pack_Ohm);
fprintf('Pack capacity: %.2f Ah\n', Q_pack_Ah);

fprintf('\n');

fprintf('Maximum power residual: %.3e W\n', ...
    maxResidual_W);

fprintf('\n');

fprintf('Electrical power balance: PASS\n');
fprintf('Discharge behaviour: PASS\n');
fprintf('Coasting behaviour: PASS\n');
fprintf('Regenerative behaviour: PASS\n');

fprintf('========================================\n');
