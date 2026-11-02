function result = CF02_Dual_Motor()
% CF02: Dual-motor positive torque allocation for multiple splits.
tol = 1e-6; % [Nm]
torques = [0 1 2.5 5 10]; % [Nm]
splits = [0 0.25 0.5 0.75 1]; % [-]
errors = zeros(numel(torques),numel(splits)); % [Nm]
for i = 1:numel(torques)
    for j = 1:numel(splits)
        r = run_configuration_case(torques(i),2,splits(j));
        expected_1 = splits(j)*torques(i); % [Nm]
        expected_2 = (1-splits(j))*torques(i); % [Nm]
        errors(i,j) = max(abs([r.motor_1-expected_1,r.motor_2-expected_2]));
    end
end
result = struct('name','CF02 Dual Motor','passed',all(errors(:)<=tol), ...
    'cases',numel(errors),'max_error',max(errors(:)));
fig = figure('Visible','off');
imagesc(splits,torques,errors); axis xy; colorbar;
xlabel('Motor 1 torque allocation fraction [-]');
ylabel('Total motor torque request [Nm]');
title('CF02 - Maximum Torque Allocation Error [Nm]');
save_plot(fig,'CF02_Dual_Motor'); close(fig);
end
