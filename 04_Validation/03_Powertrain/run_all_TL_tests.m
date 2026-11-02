
% RUN_ALL_TL_TESTS
% Automated verification of supervisory torque controller.

clc;

validation_dir = fileparts(mfilename('fullpath'));
addpath(validation_dir);

test_names = { ...
    'TL01 Driving Torque Limit', ...
    'TL02 Regenerative Torque Limit', ...
    'TL03 Torque Command Tracking'};

test_functions = { ...
    @TL01_Drive_Torque_Limit, ...
    @TL02_Regen_Torque_Limit, ...
    @TL03_Torque_Tracking};

results = false(1, numel(test_functions));

for k = 1:numel(test_functions)

    try
        results(k) = test_functions{k}();

    catch ME
        fprintf('\n%s: ERROR\n', test_names{k});
        fprintf('%s\n', ME.message);
        results(k) = false;
    end
end

fprintf('\n====================================\n');
fprintf(' TORQUE CONTROLLER VALIDATION SUMMARY\n');
fprintf('====================================\n');

for k = 1:numel(results)

    if results(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s: %s\n', test_names{k}, status);
end

fprintf('\nTotal passed: %d / %d\n', ...
    sum(results), numel(results));

if all(results)
    fprintf('TORQUE CONTROLLER VERIFIED\n');
else
    fprintf('TORQUE CONTROLLER VALIDATION INCOMPLETE\n');
end
