function result = run_IV_case(testID)
%RUN_IV_CASE Integrated-vehicle regression with model outputs and evidence.
% Positive DC power = battery discharge; negative = regeneration.
if evalin('base','exist(''vehicle'',''var'')') ~= 1
    error('Run setup_WER in the MATLAB Command Window first.');
end
[simIn,cfg] = configure_IV_inputs(testID);
load_system('WER_Vehicle_Model');
simOut = sim(simIn);
% Diagnostic: inspect signals from the current simulation
fprintf('\n--- AVAILABLE LOGGED SIGNALS ---\n');

logs = simOut.logsout;
disp(logs.getElementNames);
logs = simOut.logsout;

%% IV04 - Actual Motor Torque Diagnostic

if strcmpi(testID,'IV04')

    motorSignal = logs.get('Actual_Motor_Torque_M1');

    if isempty(motorSignal)
        error('Actual_Motor_Torque_M1 was not logged.');
    end

    motorTorque = motorSignal.Values;

    idx = motorTorque.Time > 10.2 & motorTorque.Time < 19.8;

    fprintf('\n--- IV04 ACTUAL MOTOR TORQUE ---\n');

    fprintf('Maximum actual motor torque: %.9f Nm\n', ...
        max(abs(motorTorque.Data(idx))));

end


% Use velocity timestamps as the common comparison grid.
vSig = logs.get('Velocity').Values;
t = double(vSig.Time(:));
v = double(vSig.Data(:));
read = @(name) localSample(logs.get(name).Values,t);
a = read('Acceleration'); x = read('Distance');
Ftr = read('Actual_Traction'); Fbr = read('Actual_Braking');
FtrReq = read('Traction_Force_Request');
FbrOut = read('Total_Braking_Force_Output');
FbrReq = read('Total_Braking_Force_Request');
Pdc = read('Total_Motor_DC_Power');
Idc = read('Total_Motor_Battery_Current');
Pwheel = read('Wheel_Mechanical_Power');
Ploss = read('Total_Transmission_Loss_Power');
Vdc = read('Battery_Voltage');
Ffront = read('Actual_Front_Braking');
Frear = read('Actual_Rear_Braking');
Cfront = read('Front_Tyre_Capacity');
Crear = read('Rear_Tyre_Capacity');

% Braking component allocation: positive braking force [N].
% Regen from negative wheel torque, converted using wheel radius [m].
% Avoid relying on an undocumented wheel-radius parameter name:
% derive regeneration from wheel power at nonzero speed, Pwheel = -Fregen*v.
Fregen = zeros(size(t)); moving = v > 0.05;
Fregen(moving) = max(0,-Pwheel(moving)./v(moving));
Fregen = min(Fregen,max(FbrOut,0));
Ffriction = max(0,FbrOut-Fregen);

Econs = cumtrapz(t,max(Pdc,0))/3600; % [Wh]
Erec  = -cumtrapz(t,min(Pdc,0))/3600; % [Wh]
Enet  = Econs-Erec;
% Use trapz/integral consistency with tolerances allowing solver sampling.
velErr = max(abs(v-(v(1)+cumtrapz(t,a))));
distErr = max(abs(x-(x(1)+cumtrapz(t,v))));
forceErr = max(abs(Fbr-FbrOut));
tractionErr = max(abs(Ftr-FtrReq));
elecErr = max(abs(Pdc-Vdc.*Idc));
% Pwheel = Ftraction*v - Fregen*v in the chosen sign convention.
wheelErr = max(abs(Pwheel-(FtrReq-Fregen).*v));

settled = t >= min(cfg.duration_s,0.2);
prop = t > 0.2 & t < 9.8;
coast = t > 10.2 & t < 19.8;
brake = t > max(0.2, cfg.duration_s*0.2);
if strcmp(cfg.id,'IV04'), brake = t > 20.2 & t < 29.8; end

labels = {}; passed = [];
    function check(label,condition)
        labels{end+1,1} = label;
        passed(end+1,1) = logical(condition);
    end
check('Finite logged outputs',all(isfinite([v;a;x;Ftr;Fbr;Pdc;Idc;Pwheel])));
check('Non-negative velocity [m/s]',min(v)>-1e-6);
check('Distance increases [m]',x(end)>x(1));
check('Velocity integration [m/s]',velErr<0.02);
check('Distance integration [m]',distErr<0.02);
check('Electrical power balance [W]',elecErr<1e-4);
check('Traction force tracking [N]',tractionErr<1e-3);
check('Braking output tracking [N]',forceErr<1e-3);
check('Transmission losses non-negative [W]',min(Ploss)>-1e-6);
check('Front/rear brake force balance [N]',max(abs(Ffront+Frear-Fbr))<1e-3);
check('Front tyre braking capacity [N]',all(Ffront<=Cfront+1e-3));
check('Rear tyre braking capacity [N]',all(Frear<=Crear+1e-3));
switch cfg.id
    case 'IV01'
        check('Acceleration during propulsion [m/s^2]',mean(a(settled))>0);
        check('Vehicle accelerates [m/s]',v(end)>v(1));
        check('Positive DC power [W]',mean(Pdc(settled))>0);
        check('No commanded braking [N]',max(abs(FbrReq))<1e-6);
        check('Positive energy consumed [Wh]',Econs(end)>0);
    case 'IV02'
        check('Vehicle decelerates [m/s]',v(end)<v(1));
        check('Negative acceleration [m/s^2]',mean(a(settled))<0);
        check('Requested braking tracked [N]',max(abs(FbrReq-Fbr))<1e-3);
        check('Regen active after settling [N]',mean(Fregen(settled))>40);
        check('Friction small after settling [N]',mean(Ffriction(settled))<1);
        check('Negative DC power after settling [W]',mean(Pdc(settled))<0);
        check('Negative battery current after settling [A]',mean(Idc(settled))<0);
        check('Recovered energy [Wh]',Erec(end)>0);
    case 'IV03'
        check('Vehicle decelerates [m/s]',v(end)<v(1));
        check('Regen active after settling [N]',mean(Fregen(settled))>0);
        check('Motor-limited regen [N]',mean(Fregen(settled))<400);
        check('Friction compensates [N]',mean(Ffriction(settled))>100);
        check('Regen/friction allocation [N]',max(abs(Fregen+Ffriction-FbrOut))<1e-3);
        check('Negative DC power [W]',mean(Pdc(settled))<0);
        check('Recovered energy [Wh]',Erec(end)>0);
    case 'IV04'
        check('Driving phase windows present',any(prop)&&any(coast)&&any(brake));
        check('Propulsion acceleration [m/s^2]',mean(a(prop))>0);
        % Evaluate coasting away from both command transitions.
        % A non-zero internal traction request can indicate delayed
        % motor dynamics; do not hide this by increasing the tolerance.
        coastIdx = find(coast);
        coastTrReq = max(abs(FtrReq(coast)));
        coastBrReq = max(abs(FbrReq(coast)));
        coastTrAct = max(abs(Ftr(coast)));
        coastBrAct = max(abs(Fbr(coast)));
        % Inspect raw logged signals without interpolation onto velocity grid.
        rawTrSig = logs.get('Traction_Force_Request').Values;
        rawTrTime = double(rawTrSig.Time(:));
        rawTrData = double(rawTrSig.Data(:));
        rawCoast = rawTrTime > 10.2 & rawTrTime < 19.8;
        fprintf('\n--- IV04 RAW TRACTION DIAGNOSTIC ---\n');
        fprintf('Raw coasting samples: %d\n',nnz(rawCoast));
        if any(rawCoast)
            fprintf('Maximum RAW traction: %.9f N\n', ...
                max(abs(rawTrData(rawCoast))));
        else
            fprintf('No raw traction samples within coasting window.\n');
        end
        fprintf('Maximum RESAMPLED traction: %.9f N\n',coastTrReq);

        % Compare input torque, wheel torque and traction request during coast.
        TmotorCmd = read('Motor_Torque_Request');    % [Nm]
        Twheel = read('Total_Wheel_Torque');        % [Nm]
        fprintf('\n--- IV04 POWERTRAIN TORQUE DIAGNOSTIC ---\n');
        fprintf('Maximum motor torque command: %.9f Nm\n', ...
            max(abs(TmotorCmd(coast))));
        fprintf('Maximum total wheel torque: %.9f Nm\n', ...
            max(abs(Twheel(coast))));
        fprintf('Maximum traction force request: %.9f N\n',coastTrReq);
        fprintf('Maximum actual traction force: %.9f N\n',coastTrAct);

        fprintf('\n--- IV04 COASTING DIAGNOSTIC ---\n');
        fprintf('Coasting window: %.6f to %.6f s\n',t(coastIdx(1)),t(coastIdx(end)));
        fprintf('Maximum traction request: %.6f N\n',coastTrReq);
        fprintf('Maximum braking request: %.6f N\n',coastBrReq);
        fprintf('Maximum actual traction: %.6f N\n',coastTrAct);
        fprintf('Maximum actual braking: %.6f N\n',coastBrAct);
        fprintf('Non-zero requested-force samples (up to first 20):\n');
        badIdx = coastIdx(abs(FtrReq(coastIdx))>1e-6 | abs(FbrReq(coastIdx))>1e-6);
        for j=1:min(numel(badIdx),20)
            ii=badIdx(j);
            fprintf('  t = %.6f s | traction request = %.6f N | braking request = %.6f N\n', ...
                t(ii),FtrReq(ii),FbrReq(ii));
        end
        % Verify the prescribed input profile independently from internal
        % powertrain signals. The zero-order-hold source commands are
        % specified in cfg; no interpolation is intended.
        coastCommandOK = all(cfg.torque_Nm(cfg.time_s>=10 & cfg.time_s<20)==0) && ...
            all(cfg.brake_N(cfg.time_s>=10 & cfg.time_s<20)==0);
        check('Zero source commands during coasting [Nm,N]',coastCommandOK);
        % Keep a separate check of the physical response. If this fails,
        % investigate the logged force trace rather than masking it.
        check('Actual coasting traction/braking [N]', ...
            coastTrAct<1e-2 && coastBrAct<1e-2);
        check('Braking acceleration [m/s^2]',mean(a(brake))<0);
        check('Positive propulsion DC power [W]',mean(Pdc(prop))>0);
        check('Negative braking DC power [W]',mean(Pdc(brake))<0);
        check('Positive energy consumed [Wh]',Econs(end)>0);
        check('Positive energy recovered [Wh]',Erec(end)>0);
        check('Positive net energy [Wh]',Enet(end)>0);
end

root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
resultDir = fullfile(root,'05_Results','Integrated_Vehicle');
figDir = fullfile(resultDir,'Figures'); dataDir = fullfile(resultDir,'Data');
if ~exist(figDir,'dir'),mkdir(figDir);end
if ~exist(dataDir,'dir'),mkdir(dataDir);end

f = figure('Visible','off','Color','w','Position',[100 100 1100 850]);
tiledlayout(3,1,'TileSpacing','compact');
nexttile; plot(t,v,'LineWidth',1.5); ylabel('Velocity [m/s]');grid on;
nexttile; plot(t,a,'LineWidth',1.5); ylabel('Acceleration [m/s^2]');grid on;
nexttile; plot(t,x,'LineWidth',1.5); ylabel('Distance [m]');xlabel('Time [s]');grid on;
sgtitle(['WER - ' cfg.id ' Vehicle Motion']);
localSave(f,figDir,[cfg.id '_Vehicle_Motion']);

f = figure('Visible','off','Color','w','Position',[100 100 1100 750]);
tiledlayout(2,1,'TileSpacing','compact');
nexttile; plot(t,FtrReq,'--',t,Ftr,'-', 'LineWidth',1.5);
ylabel('Traction [N]');legend('Requested','Actual');grid on;
nexttile; plot(t,FbrReq,'--',t,Fbr,'-',t,Fregen,t,Ffriction,'LineWidth',1.5);
ylabel('Braking [N]');xlabel('Time [s]');
legend('Requested','Actual','Regenerative (derived)','Friction (derived)');grid on;
sgtitle(['WER - ' cfg.id ' Force Allocation']);
localSave(f,figDir,[cfg.id '_Force_Allocation']);

f = figure('Visible','off','Color','w','Position',[100 100 1100 850]);
tiledlayout(3,1,'TileSpacing','compact');
nexttile; plot(t,Pdc,t,Pwheel,'LineWidth',1.5);
ylabel('Power [W]');legend('DC','Wheel');grid on;
nexttile; plot(t,Idc,'LineWidth',1.5);ylabel('Current [A]');grid on;
nexttile; plot(t,Econs,t,Erec,t,Enet,'LineWidth',1.5);
ylabel('Energy [Wh]');xlabel('Time [s]');
legend('Consumed','Recovered','Net');grid on;
sgtitle(['WER - ' cfg.id ' Electrical Energy']);
localSave(f,figDir,[cfg.id '_Electrical_Energy']);

result.id=cfg.id;result.passed=all(passed);result.checksPassed=sum(passed);
result.checksTotal=numel(passed);result.labels=labels;result.checkResults=passed;
result.initialVelocity_mps=v(1);result.finalVelocity_mps=v(end);
result.distance_m=x(end)-x(1);result.consumed_Wh=Econs(end);
result.recovered_Wh=Erec(end);result.net_Wh=Enet(end);
result.maxVelocityIntegrationError_mps=velErr;
result.maxDistanceIntegrationError_m=distErr;
result.maxElectricalBalanceError_W=elecErr;
result.maxWheelPowerBalanceError_W=wheelErr;
result.time_s=t;
result.cfg=cfg;
save(fullfile(dataDir,[cfg.id '_Regression.mat']),'result');
fprintf('\n--- %s REGRESSION ---\n',cfg.id);
for k=1:numel(labels)
    if passed(k),state='PASS';else,state='FAIL';end
    fprintf('%-49s %s\n',labels{k},state);
end
fprintf('Checks passed: %d / %d\n',sum(passed),numel(passed));
fprintf('%s: %s\n',cfg.id,localStatus(all(passed)));
fprintf('Final speed: %.3f m/s | Distance: %.3f m\n',v(end),result.distance_m);
fprintf('Consumed: %.5f Wh | Recovered: %.5f Wh | Net: %.5f Wh\n', ...
    result.consumed_Wh,result.recovered_Wh,result.net_Wh);
end

function y=localSample(signal,t)
st=double(signal.Time(:)); sd=double(signal.Data(:));
if numel(st)==1
    y=repmat(sd(1),size(t));
else
    [st,ia]=unique(st,'last'); sd=sd(ia);
    y=interp1(st,sd,t,'linear','extrap');
end
end
function localSave(fig,folder,name)
ax=findall(fig,'Type','axes');
for k=1:numel(ax)
    if isprop(ax(k),'Toolbar'),ax(k).Toolbar.Visible='off';end
end
exportgraphics(fig,fullfile(folder,[name '.png']),'Resolution',300);
savefig(fig,fullfile(folder,[name '.fig']));close(fig);
end
function s=localStatus(tf)
if tf,s='PASS';else,s='FAIL';end
end
