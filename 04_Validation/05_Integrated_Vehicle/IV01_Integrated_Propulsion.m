%% IV01 - Integrated Propulsion
% Run this script directly, or via run_all_IV_tests.
% Retains independent input configuration and numerical verification.
result = run_IV_case('IV01');
if ~result.passed
    warning('IV01 regression failed: %d/%d checks passed.', ...
        result.checksPassed,result.checksTotal);
end
