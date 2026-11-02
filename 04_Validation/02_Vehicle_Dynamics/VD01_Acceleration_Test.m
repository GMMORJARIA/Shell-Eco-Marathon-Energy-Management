function result = VD01_Acceleration_Test()
% VD01: acceleration test, callable by master test runner.
test = struct('traction',100,'braking',0,'gradient',0,'brake_bias',0.60);
[~,s,vehicle] = run_vd_case(test,0,30);
v=s.Velocity.Data(:); a=s.Acceleration.Data(:);
Ft=s.Actual_Traction.Data(:); Fb=s.Actual_Braking.Data(:);
k=0.5*vehicle.rho*vehicle.CdA;
Frr=vehicle.Crr*vehicle.mass*vehicle.g;
force_error=max(abs(a-(Ft-Fb-Frr-k*v.^2)/vehicle.mass_eff));
pass=force_error<0.005 && max(abs(Ft-100))<1e-5 && ...
    max(abs(Fb))<1e-8 && all(diff(v)>=-1e-5);
result=struct('Test','VD01 Acceleration','Passed',pass,'MaxError',force_error,'Unit','m/s^2');
fprintf('VD01: %s | max acceleration force-balance error %.6g m/s^2\n',passfail(pass),force_error);
figure('Name','VD01 Acceleration');
tiledlayout(3,1);
nexttile; plot(s.Acceleration.Time,a); ylabel('a [m/s^2]'); grid on;
nexttile; plot(s.Velocity.Time,v); ylabel('v [m/s]'); grid on;
nexttile; plot(s.Distance.Time,s.Distance.Data); ylabel('s [m]'); xlabel('Time [s]'); grid on;
end
function str=passfail(tf)
if tf, str='PASS'; else, str='FAIL'; end
end
