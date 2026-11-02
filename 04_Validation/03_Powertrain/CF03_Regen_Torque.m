function result = CF03_Regen_Torque()
% CF03: Negative (regenerative) torque allocation, both configurations.
tol = 1e-6; % [Nm]
torques = [-0.5 -1 -2.5 -5 -10]; % [Nm]
splits = [0 0.25 0.5 0.75 1]; % [-]
errors = zeros(numel(torques),numel(splits),2); % [Nm]
for motor_count = 1:2
    for i = 1:numel(torques)
        for j = 1:numel(splits)
            r = run_configuration_case(torques(i),motor_count,splits(j));
            if motor_count == 1
                expected = [torques(i),0]; % [Nm]
            else
                expected = [splits(j)*torques(i),(1-splits(j))*torques(i)]; % [Nm]
            end
            errors(i,j,motor_count) = max(abs([r.motor_1,r.motor_2]-expected));
        end
    end
end
result = struct('name','CF03 Regen Torque','passed',all(errors(:)<=tol), ...
    'cases',numel(errors),'max_error',max(errors(:)));
fig = figure('Visible','off');
plot(torques,max(errors(:,:,1),[],2),'o-',torques,max(errors(:,:,2),[],2),'s-','LineWidth',1.4);
grid on; xlabel('Total regenerative torque request [Nm]');
ylabel('Maximum absolute error [Nm]');
legend('Single motor','Dual motor','Location','best');
title('CF03 - Regenerative Torque Allocation');
save_plot(fig,'CF03_Regen_Torque'); close(fig);
end
