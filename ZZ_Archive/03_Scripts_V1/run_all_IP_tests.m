
%% =========================================================
% WARWICK ECO RACING
% Integrated Powertrain - Verification Launcher
%
% Runs:
% IP01 - Propulsion
% IP02 - Regenerative Braking
% IP03 - Braking Allocation
% IP04 - Motor Configuration
% IP05 - Motor-Limited Regeneration
% ==========================================================

clc;

fprintf('\n====================================\n');
fprintf(' WER - INTEGRATED POWERTRAIN TESTS\n');
fprintf('====================================\n');

%% Initialise project

setup_WER;

%% Define verification tests

test_names = { ...
    'IP01 - Propulsion', ...
    'IP02 - Regenerative Braking', ...
    'IP03 - Braking Allocation', ...
    'IP04 - Motor Configuration', ...
    'IP05 - Motor-Limited Regeneration'};

test_functions = { ...
    @IP01_Propulsion, ...
    @IP02_Regenerative_Braking, ...
    @IP03_Braking_Allocation, ...
    @IP04_Motor_Configuration, ...
    @IP05_Motor_Limited_Regen};

%% Execute tests

n_tests = numel(test_functions);

results = false(n_tests, 1);
errors = cell(n_tests, 1);

for k = 1:n_tests

    fprintf('\n====================================\n');
    fprintf(' Running %s\n', test_names{k});
    fprintf('====================================\n');

    try
        results(k) = test_functions{k}();

    catch ME
        results(k) = false;
        errors{k} = ME.message;

        fprintf('ERROR: %s\n', ME.message);
    end

end

%% Verification summary

fprintf('\n====================================\n');
fprintf(' INTEGRATED POWERTRAIN SUMMARY\n');
fprintf('====================================\n');

for k = 1:n_tests

    if results(k)
        status = 'PASS';
    else
        status = 'FAIL';
    end

    fprintf('%-38s %s\n', test_names{k}, status);

    if ~isempty(errors{k})
        fprintf('  Error: %s\n', errors{k});
    end

end

fprintf('\n------------------------------------\n');
fprintf(' Total: %d/%d PASS\n', sum(results), n_tests);
fprintf('------------------------------------\n');

if all(results)
    fprintf(' INTEGRATED POWERTRAIN: ALL TESTS PASS\n');
else
    fprintf(' INTEGRATED POWERTRAIN: VERIFICATION INCOMPLETE\n');
end

fprintf('====================================\n');
