
% =========================================================
% WER - Transmission Validation
% FILE: run_all_TR_tests.m
%
% Runs TR01-TR04 and reports PASS/FAIL.
% =========================================================

clc;

fprintf('====================================\n');
fprintf(' WER TRANSMISSION VALIDATION\n');
fprintf('====================================\n');

%% Add validation folder to MATLAB path

validation_dir = fileparts(mfilename('fullpath'));
addpath(validation_dir);

%% Define tests

test_names = {
    'TR01 Speed Reduction'
    'TR02 Motoring Efficiency'
    'TR03 Regenerative Efficiency'
    'TR04 Power Conservation'
};

test_functions = {
    @TR01_Speed_Reduction
    @TR02_Motoring_Efficiency
    @TR03_Regenerative_Efficiency
    @TR04_Power_Conservation
};

n = numel(test_functions);
results = false(n,1);

%% Execute tests

for k = 1:n

    try

        results(k) = test_functions{k}();

    catch ME

        fprintf('\n%s: ERROR\n', test_names{k});
        fprintf('%s\n', ME.message);

        results(k) = false;

    end

end

%% Validation summary

fprintf('\n====================================\n');
fprintf(' VALIDATION SUMMARY\n');
fprintf('====================================\n');

for k = 1:n

    if results(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s: %s\n', test_names{k}, status);

end

fprintf('\nTotal passed: %d / %d\n', ...
    sum(results), n);

if all(results)

    fprintf('ALL TRANSMISSION TESTS PASSED\n');

else

    fprintf('TRANSMISSION VALIDATION INCOMPLETE\n');

end
