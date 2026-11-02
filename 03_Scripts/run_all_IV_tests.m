function results = run_all_IV_tests()
%RUN_ALL_IV_TESTS Execute all four integrated-vehicle regression tests.
% Continue after a failed test and print an aggregate verification summary.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root,'04_Validation','05_Integrated_Vehicle'));
ids = {'IV01','IV02','IV03','IV04'};
results = struct('id',{},'passed',{},'checksPassed',{},'checksTotal',{},'error',{});
fprintf('\n=========================================\n');
fprintf(' WER INTEGRATED VEHICLE REGRESSION\n');
fprintf('=========================================\n');
for k=1:numel(ids)
    id=ids{k};
    try
        r=run_IV_case(id);
        results(k).id=id;
        results(k).passed=r.passed;
        results(k).checksPassed=r.checksPassed;
        results(k).checksTotal=r.checksTotal;
        results(k).error='';
    catch ME
        results(k).id=id;
        results(k).passed=false;
        results(k).checksPassed=0;
        results(k).checksTotal=0;
        results(k).error=ME.message;
        fprintf(2,'%s ERROR: %s\n',id,ME.message);
    end
end
fprintf('\n--- IV REGRESSION SUMMARY ---\n');
for k=1:numel(results)
    if results(k).passed, s='PASS'; else, s='FAIL'; end
    fprintf('%s: %-5s (%d/%d checks)\n',results(k).id,s, ...
        results(k).checksPassed,results(k).checksTotal);
end
fprintf('Overall: %d/%d test cases passed\n',sum([results.passed]),numel(results));
if ~all([results.passed])
    warning('One or more IV regression tests failed; inspect output above.');
end
end
