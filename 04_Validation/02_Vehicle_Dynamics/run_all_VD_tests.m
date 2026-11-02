function results = run_all_VD_tests()
% Run all four vehicle-dynamics validation tests.
% Each test loads its own parameters and creates a plot.
tests = {@VD01_Acceleration_Test,@VD02_Coastdown_Test, ...
         @VD03_Braking_Test,@VD04_Tyre_Saturation_Test};
results = repmat(struct('Test','','Passed',false,'MaxError',NaN,'Unit',''),numel(tests),1);
for i=1:numel(tests)
    try
        results(i)=tests{i}();
    catch ME
        results(i).Test=func2str(tests{i});
        fprintf(2,'%s: ERROR: %s\n',results(i).Test,ME.message);
    end
end
fprintf('\n===== VEHICLE DYNAMICS VALIDATION SUMMARY =====\n');
disp(struct2table(results));
fprintf('Passed: %d / %d\n',sum([results.Passed]),numel(results));
end
