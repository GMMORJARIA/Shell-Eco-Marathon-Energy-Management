function result = VD04_Tyre_Saturation_Test()
% VD04: verify tyre force never exceeds rear-axle capacity.
% NOTE: memory-based load-transfer feedback is approximate.
test = struct('traction',1500,'braking',0,'gradient',0,'brake_bias',0.60);
[~,s,vehicle] = run_vd_case(test,0,5);
Ft=s.Actual_Traction.Data(:); Fr=s.Rear_Tyre_Capacity.Data(:);
Ff=s.Front_Tyre_Capacity.Data(:);
Fzf=s.Front_Axle_Load.Data(:); Fzr=s.Rear_Axle_Load.Data(:);
Fb=s.Actual_Braking.Data(:);
excess=max(Ft-Fr);
load_err=max(abs(Fzf+Fzr-vehicle.mass*vehicle.g));
capacity_err=max([max(abs(Ff-vehicle.mu*Fzf)),max(abs(Fr-vehicle.mu*Fzr))]);
pass = excess<1e-6 && min(Ft)>=-1e-8 && max(Ft)<1500 && ...
       max(abs(Fb))<1e-8 && load_err<1e-5 && capacity_err<1e-5;
result = struct('Test','VD04 Tyre saturation','Passed',pass, ...
                'MaxError',max(0,excess),'Unit','N');
fprintf('VD04: %s | max grip exceedance %.6g N | max axle-load sum error %.6g N\n', ...
    passfail(pass),max(0,excess),load_err);
figure('Name','VD04 Tyre saturation');
plot(s.Actual_Traction.Time,Ft,'LineWidth',1.5); hold on;
plot(s.Rear_Tyre_Capacity.Time,Fr,'--','LineWidth',1.5);
xlabel('Time [s]'); ylabel('Force [N]');
legend('Actual traction','Rear tyre capacity'); grid on;
end
function str=passfail(tf)
if tf, str='PASS'; else, str='FAIL'; end
end
