
% RUN_ALL_WF_TESTS
% Automated Wheel Force Interface validation.

clc;

validation_dir = fileparts(mfilename('fullpath'));
addpath(validation_dir);

test_names = { ...
    'WF01 Torque-to-Force Conversion', ...
    'WF02 Wheel Mechanical Power', ...
    'WF03 Traction/Braking Force Split'};

test_functions = { ...
    @WF01_Torque_to_Force, ...
    @WF02_Wheel_Power, ...
    @WF03_Force_Split};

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
fprintf(' WHEEL FORCE VALIDATION SUMMARY\n');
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
    fprintf('WHEEL FORCE INTERFACE VERIFIED\n');
else
    fprintf('WHEEL FORCE VALIDATION INCOMPLETE\n');
end
