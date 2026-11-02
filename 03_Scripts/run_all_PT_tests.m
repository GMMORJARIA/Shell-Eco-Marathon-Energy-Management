%% =========================================================
% WER - Powertrain Validation Suite
% FILE: run_all_PT_tests.m
%% =========================================================

clc;
close all;

fprintf('\n====================================\n');
fprintf(' WER MAPPED MOTOR VALIDATION\n');
fprintf('====================================\n');

results = false(1,4);

results(1) = PT01_Torque_Response();
results(2) = PT02_Torque_Speed_Envelope();
results(3) = PT03_Electrical_Losses();
results(4) = PT04_Regenerative_Braking();

fprintf('\n====================================\n');
fprintf(' VALIDATION SUMMARY\n');
fprintf('====================================\n');

names = { ...
    'PT01 Torque Response', ...
    'PT02 Torque-Speed Envelope', ...
    'PT03 Electrical Losses', ...
    'PT04 Regenerative Braking'};

for k = 1:4

    if results(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%s: %s\n', names{k}, status);

end

fprintf('\nTotal passed: %d / 4\n', sum(results));

if all(results)
    fprintf('ALL MAPPED MOTOR TESTS PASSED\n');
else
    fprintf('ONE OR MORE TESTS FAILED\n');
end