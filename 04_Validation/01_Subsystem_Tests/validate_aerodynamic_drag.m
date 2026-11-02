
%% =========================================================
% WARWICK ECO RACING
% Aerodynamic Drag Verification
%% =========================================================

% Run main.m first to initialise parameters.

model = 'Test_Aerodynamic_Drag';

load_system(model);

%% Test Cases

test_speeds = [0, 3, 5, 7, 10];

expected_drag = 0.5 * vehicle.rho * ...
    vehicle.CdA .* test_speeds.^2;

fprintf('\nAERODYNAMIC DRAG REFERENCE VALUES\n');
fprintf('---------------------------------\n');

for i = 1:length(test_speeds)

    fprintf('Velocity: %.1f m/s | Drag: %.4f N\n', ...
        test_speeds(i), expected_drag(i));

end
