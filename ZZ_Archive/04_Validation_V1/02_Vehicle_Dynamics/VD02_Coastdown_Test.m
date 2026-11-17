function result = VD02_Coastdown_Test()
% VD02: independent numerical coast-down reference on level road.
test = struct('traction',0,'braking',0,'gradient',0,'brake_bias',0.60);
[~,s,vehicle] = run_vd_case(test,7,30);
t = s.Velocity.Time(:); v = s.Velocity.Data(:);
a = s.Acceleration.Data(:);
k = 0.5*vehicle.rho*vehicle.CdA;
Frr = vehicle.Crr*vehicle.mass*vehicle.g;
% Integrate reference ODE independently of Simulink model.
[tr,vr] = ode45(@(~,u) -(k*u.^2+Frr)/vehicle.mass_eff,[t(1) t(end)],7, ...
    odeset('RelTol',1e-10,'AbsTol',1e-12));
vref = interp1(tr,vr,t,'pchip');
err = max(abs(v-vref));
expected_a0 = -(k*7^2+Frr)/vehicle.mass_eff;
pass = err < 0.02 && abs(a(1)-expected_a0)<0.005 && ...
       all(diff(v)<=1e-5) && all(v>=-1e-8);
result = struct('Test','VD02 Coast-down','Passed',pass,'MaxError',err,'Unit','m/s');
fprintf('VD02: %s | max velocity error %.6f m/s | a(0)=%.5f m/s^2\n', ...
    passfail(pass),err,a(1));
figure('Name','VD02 Coast-down');
plot(t,v,'LineWidth',1.5); hold on; plot(t,vref,'--','LineWidth',1.5);
xlabel('Time [s]'); ylabel('Velocity [m/s]'); legend('Simulink','ODE reference'); grid on;
end
function str=passfail(tf)
if tf, str='PASS'; else, str='FAIL'; end
end
