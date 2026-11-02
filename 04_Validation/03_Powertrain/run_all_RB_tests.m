
% RUN_ALL_RB_TESTS
% Automated verification of regenerative braking allocation.
%
% Tests:
%   RB01 - Force Allocation
%   RB02 - Regenerative Saturation
%   RB03 - Zero and Negative Demand
%   RB04 - Force Conservation

clc;

validation_dir = fileparts(mfilename('fullpath'));
addpath(validation_dir);

test_names = { ...
    'RB01 Force Allocation', ...
    'RB02 Regenerative Saturation', ...
    'RB03 Zero Demand and Invalid Inputs', ...
    'RB04 Braking Force Conservation'};

test_functions = { ...
    @RB01_Force_Allocation, ...
    @RB02_Regen_Saturation, ...
    @RB03_Zero_Demand, ...
    @RB04_Force_Conservation};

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
fprintf(' REGENERATIVE BRAKING VALIDATION\n');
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
    fprintf('REGENERATIVE BRAKING VERIFIED\n');
else
    fprintf('REGENERATIVE BRAKING VALIDATION INCOMPLETE\n');
end
