function result = CF04_Torque_Conservation()
% CF04: T1 + T2 = requested torque [Nm], for valid configurations.
tol = 1e-6; % [Nm]
torques = [-10 -5 -1 0 1 5 10]; % [Nm]
splits = [0 0.1 0.25 0.5 0.75 0.9 1]; % [-]
errors = zeros(numel(torques),numel(splits),2); % [Nm]
for motor_count = 1:2
    for i = 1:numel(torques)
        for j = 1:numel(splits)
            r = run_configuration_case(torques(i),motor_count,splits(j));
            errors(i,j,motor_count) = abs(r.conservation_error);
        end
    end
end
result = struct('name','CF04 Torque Conservation','passed',all(errors(:)<=tol), ...
    'cases',numel(errors),'max_error',max(errors(:)));
fig = figure('Visible','off');
plot(torques,max(errors(:,:,1),[],2),'o-',torques,max(errors(:,:,2),[],2),'s-','LineWidth',1.4);
grid on; xlabel('Total motor torque request [Nm]');
ylabel('Maximum torque conservation error [Nm]');
legend('Single motor','Dual motor','Location','best');
title('CF04 - Torque Conservation');
save_plot(fig,'CF04_Torque_Conservation'); close(fig);
end
