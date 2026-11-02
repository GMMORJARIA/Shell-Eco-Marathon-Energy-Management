function result = CF01_Single_Motor()
% CF01: In single-motor mode, Motor 1 receives all torque [Nm].
tol = 1e-6; % [Nm]
torques = [-10 -5 -1 0 1 5 10]; % [Nm]
splits = [0 0.25 0.5 0.75 1]; % [-]
errors = zeros(numel(torques),numel(splits)); % [Nm]
for i = 1:numel(torques)
    for j = 1:numel(splits)
        r = run_configuration_case(torques(i),1,splits(j));
        errors(i,j) = max(abs([r.motor_1-torques(i),r.motor_2,r.total_torque-torques(i)]));
    end
end
result = struct('name','CF01 Single Motor','passed',all(errors(:)<=tol), ...
    'cases',numel(errors),'max_error',max(errors(:)));
fig = figure('Visible','off');
plot(torques,max(errors,[],2),'o-','LineWidth',1.4); grid on;
xlabel('Total motor torque request [Nm]'); ylabel('Maximum absolute error [Nm]');
title('CF01 - Single-Motor Allocation');
save_plot(fig,'CF01_Single_Motor'); close(fig);
end
