%% IV02 - Integrated Regenerative Braking
% Run this script directly, or via run_all_IV_tests.
% Retains independent input configuration and numerical verification.
result = run_IV_case('IV02');
if ~result.passed
    warning('IV02 regression failed: %d/%d checks passed.', ...
        result.checksPassed,result.checksTotal);
end
