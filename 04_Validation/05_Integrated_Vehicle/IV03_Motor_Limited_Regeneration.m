%% IV03 - Motor Limited Regeneration
% Run this script directly, or via run_all_IV_tests.
% Retains independent input configuration and numerical verification.
result = run_IV_case('IV03');
if ~result.passed
    warning('IV03 regression failed: %d/%d checks passed.', ...
        result.checksPassed,result.checksTotal);
end
