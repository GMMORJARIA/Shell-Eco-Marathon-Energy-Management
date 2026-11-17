function result = VD03_Braking_Test()
% VD03: Braking validation with zero-speed stopping condition.

test = struct('traction',0,'braking',100, ...
              'gradient',0,'brake_bias',0.60);

[~,s,vehicle] = run_vd_case(test,10,30);

t  = s.Velocity.Time(:);
v  = s.Velocity.Data(:);
a  = s.Acceleration.Data(:);
Fb = s.Actual_Braking.Data(:);

% Vehicle resistance parameters
k = 0.5*vehicle.rho*vehicle.CdA;
Frr = vehicle.Crr*vehicle.mass*vehicle.g;

% Independent ODE reference
odefun = @(~,u) -(100 + Frr + k*u.^2)/vehicle.mass_eff;

% Stop ODE integration when velocity reaches zero
opts = odeset('RelTol',1e-10, ...
              'AbsTol',1e-12, ...
              'Events',@stopEvent);

[tr,vr] = ode45(odefun,[t(1) t(end)],10,opts);

% Reference velocity: zero after stopping
vref = zeros(size(t));
moving = t <= tr(end);
vref(moving) = interp1(tr,vr,t(moving),'pchip');
vref = max(vref,0);

% Validation checks
err = max(abs(v-vref));

force_error = max(abs(a - ...
    (0-Fb-Frr-k*v.^2)/vehicle.mass_eff));

pass = err < 0.03 && ...
       force_error < 0.005 && ...
       max(abs(Fb-100)) < 1e-5 && ...
       all(diff(v)<=1e-5) && ...
       all(v>=-1e-8);

result = struct('Test','VD03 Braking', ...
                'Passed',pass, ...
                'MaxError',err, ...
                'Unit','m/s');

fprintf(['VD03: %s | max velocity error %.6f m/s | ' ...
         'max force-balance error %.6f m/s^2\n'], ...
         passfail(pass),err,force_error);

figure('Name','VD03 Braking');
plot(t,v,'LineWidth',1.5);
hold on;
plot(t,vref,'--','LineWidth',1.5);
xlabel('Time [s]');
ylabel('Velocity [m/s]');
legend('Simulink','ODE reference');
grid on;

end

function [value,isterminal,direction] = stopEvent(~,v)
value = v;
isterminal = 1;
direction = -1;
end

function str = passfail(tf)
if tf
    str = 'PASS';
else
    str = 'FAIL';
end
end