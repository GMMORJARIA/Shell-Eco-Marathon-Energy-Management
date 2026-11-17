
%% WER - BT06C Battery Energy Accounting
% Warwick Eco Racing | Shell Eco-marathon
%
% Test:
%   0-10 s  : +300 W discharge
%   10-20 s : -200 W regeneration
%   Initial SOC = 0.5 [-]
%
% Uses existing simulation results.
% Does NOT clear parameters or rerun the model.

%% 1. Retrieve simulation results

if exist('out','var') && isa(out,'Simulink.SimulationOutput')
    logs = out.logsout;
elseif exist('simOut','var') && isa(simOut,'Simulink.SimulationOutput')
    logs = simOut.logsout;
elseif exist('logsout','var')
    logs = logsout;
else
    error(['No simulation results found. ', ...
           'Run BT06C directly in Simulink first.']);
end

if isempty(logs)
    error('Signal logging is empty. Enable logging for the energy signals.');
end

%% 2. Display available signals

disp('Available logged signals:')
disp(logs.getElementNames)

%% 3. Retrieve energy signals

% Update these names if your logged signals differ.
disSig = logs.get('Discharge_Energy');
regSig = logs.get('Regen_Energy');
netSig = logs.get('Net_Energy');

assert(~isempty(disSig), 'Discharge_Energy signal not found.');
assert(~isempty(regSig), 'Regen_Energy signal not found.');
assert(~isempty(netSig), 'Net_Energy signal not found.');

%% 4. Extract time and energy data

dis = disSig.Values;
reg = regSig.Values;
net = netSig.Values;

tDis = dis.Time;
tReg = reg.Time;
tNet = net.Time;

EDis = squeeze(dis.Data);
EReg = squeeze(reg.Data);
ENet = squeeze(net.Data);

%% 5. Plot energy accounting

fig = figure('Color','w','Position',[100 100 1000 550]);

plot(tDis,EDis,'LineWidth',2.2)
hold on

plot(tReg,EReg,'LineWidth',2.2)
plot(tNet,ENet,'LineWidth',2.2)

xline(10,'--','Regeneration begins', ...
    'LabelVerticalAlignment','bottom');

grid on
box on

xlabel('Simulation Time [s]')
ylabel('Cumulative Battery Energy [Wh]')

title('BT06C - Battery Energy Accounting Verification')

legend('Discharge Energy', ...
       'Regenerative Energy', ...
       'Net Battery Energy', ...
       'Location','northwest')

xlim([0 20])

%% 6. Numerical verification

E_dis_final = EDis(end);
E_reg_final = EReg(end);
E_net_final = ENet(end);

balance_error = E_dis_final - E_reg_final - E_net_final;

fprintf('\n========================================\n');
fprintf(' WER - BT06C Energy Verification\n');
fprintf('========================================\n');
fprintf('Discharge Energy: %.6f Wh\n',E_dis_final);
fprintf('Regen Energy:     %.6f Wh\n',E_reg_final);
fprintf('Net Energy:       %.6f Wh\n',E_net_final);
fprintf('Balance Error:    %.3e Wh\n',balance_error);

%% 7. Save figure

outputFolder = fullfile('05_Results','Figures');

if ~exist(outputFolder,'dir')
    mkdir(outputFolder);
end

exportgraphics(fig, ...
    fullfile(outputFolder,'BT06C_Battery_Energy.png'), ...
    'Resolution',300);

exportgraphics(fig, ...
    fullfile(outputFolder,'BT06C_Battery_Energy.pdf'), ...
    'ContentType','vector');

fprintf('\nFigure exported successfully.\n');
