function summary = run_all_CF_tests()
%RUN_ALL_CF_TESTS Execute all four configuration verification tests.
validation_dir = fileparts(mfilename('fullpath'));
addpath(validation_dir);
results_dir = fullfile(fileparts(fileparts(validation_dir)),'05_Results','Powertrain');
if ~isfolder(results_dir), mkdir(results_dir); end

tests = {@CF01_Single_Motor,@CF02_Dual_Motor,@CF03_Regen_Torque,@CF04_Torque_Conservation};
summary = repmat(struct('name','','passed',false,'cases',0,'max_error',NaN,'message',''),numel(tests),1);
fprintf('\n=== POWERTRAIN CONFIGURATION VERIFICATION ===\n');
for k = 1:numel(tests)
    try
        r = tests{k}();
        summary(k).name = r.name;
        summary(k).passed = r.passed;
        summary(k).cases = r.cases;
        summary(k).max_error = r.max_error;
        if r.passed, status = 'PASS'; else, status = 'FAIL'; end
        fprintf('%s | %-26s | %3d cases | max error %.8g Nm\n', ...
            status,r.name,r.cases,r.max_error);
    catch ME
        summary(k).name = func2str(tests{k});
        summary(k).message = ME.message;
        fprintf('ERROR | %-26s | %s\n',summary(k).name,ME.message);
    end
end
fprintf('SUMMARY: %d/%d tests passed; %d simulation cases attempted.\n', ...
    sum([summary.passed]),numel(summary),sum([summary.cases]));
save(fullfile(results_dir,'CF_Verification_Summary.mat'),'summary');
end
