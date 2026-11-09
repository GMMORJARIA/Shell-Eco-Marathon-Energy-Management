function results = run_all_LD_tests()
% RUN_ALL_LD_TESTS  Automated LD01-LD05 Simulink verification.
% Run from anywhere inside the WER repository.
% Requires 04_Validation/Test_Lateral_Dynamics.slx with seven To Workspace
% timeseries named LD_Acceleration, LD_Tyre_Force, LD_Steering_Angle,
% LD_Speed_Limit, LD_Steering_Wheel_Angle, LD_Turning_Radius,
% LD_Geometry_Check. Inputs reference LD_test.* in model.
% IMPORTANT: Checks the implemented IDEALISED bicycle turning radius,
% NOT the physical outer swept radius required by scrutineering.

thisFile = mfilename('fullpath');
repo = fileparts(fileparts(thisFile));
addpath(genpath(repo));
paramFile = fullfile(repo,'01_Parameters','vehicle_parameters.m');
assert(isfile(paramFile),'Missing parameter file: %s',paramFile);
run(paramFile); % loads vehicle struct into this function workspace
assert(exist('vehicle','var')==1,'Parameter file must define vehicle.');
assert(isfield(vehicle,'mass') && isfield(vehicle,'g'), ...
    'vehicle.mass and vehicle.g must be defined.');
assert(isfield(vehicle,'lateral') && isfield(vehicle.lateral,'kappa_min') ...
    && isfield(vehicle.lateral,'speed_cap'), ...
    'Missing vehicle.lateral.kappa_min or speed_cap.');
assert(isfield(vehicle,'steering') && isfield(vehicle.steering,'radius_target'), ...
    'Missing vehicle.steering.radius_target.');
assert(vehicle.mass>0 && vehicle.g>0 && vehicle.lateral.kappa_min>0 ...
    && vehicle.lateral.speed_cap>0,'Physical parameters must be positive.');

model='Test_Lateral_Dynamics';
load_system(model);
% We use sim input variables, avoiding dependency on base-workspace state.
sets = {LD01_Straight_Line(), LD02_Constant_Radius(), ...
        LD03_Speed_Sensitivity(), LD04_Cornering_Limits(), ...
        LD05_Steering_Radius()};
cases = vertcat(sets{:});
N = numel(cases);
records = repmat(struct('Test','','Check','','Expected',NaN, ...
    'Actual',NaN,'AbsoluteError',NaN,'Tolerance',NaN,'Pass',false),0,1);
outputs = {'LD_Acceleration','LD_Tyre_Force','LD_Steering_Angle', ...
    'LD_Speed_Limit','LD_Steering_Wheel_Angle', ...
    'LD_Turning_Radius','LD_Geometry_Check'};
measured = nan(N,7);
for k=1:N
    c=cases(k);
    assert(c.ratio>0 && c.maxWheelAngle>0 && c.wheelbase>0 && c.mu>=0);
    % Copy existing vehicle settings, override steering settings for this case.
    v = vehicle;
    v.steering.ratio = c.ratio;
    v.steering.max_wheel_angle = c.maxWheelAngle;
    LD_test = struct('speed',c.speed,'curvature',c.curvature, ...
        'wheelbase',c.wheelbase,'mu_y',c.mu);
    in = Simulink.SimulationInput(model);
    in = in.setVariable('vehicle',v);
    in = in.setVariable('LD_test',LD_test);
    in = in.setModelParameter('StopTime','1','ReturnWorkspaceOutputs','on');
    try
        simOut = sim(in);
        actual = zeros(1,7);
        for j=1:7
            ts=simOut.get(outputs{j});
            assert(isa(ts,'timeseries'), ...
                'Output %s is not a timeseries. Check To Workspace settings.',outputs{j});
            data=ts.Data;
            actual(j)=double(data(end));
        end
    catch ME
        error('Case %s failed to simulate or read outputs: %s',c.id,ME.message);
    end
    measured(k,:)=actual;
    % Independent analytical predictions (matching the documented blocks).
    ay = c.speed^2*c.curvature;
    fy = v.mass*ay;
    delta = atan(c.wheelbase*c.curvature);
    vlim = min(v.lateral.speed_cap, ...
        sqrt(c.mu*v.g/max(abs(c.curvature),v.lateral.kappa_min)));
    theta = c.ratio*delta;
    dmax = c.maxWheelAngle/c.ratio;
    radius = c.wheelbase/tan(dmax);
    assert(isfinite(radius) && radius>0 && dmax<pi/2, ...
        'Invalid steering geometry in case %s',c.id);
    % Numerical boundary handling: exactly 6m must PASS. The idealised
    % geometry check is interpreted using a small floating-point margin.
    geom = double(radius <= v.steering.radius_target + 1e-10);
    expected=[ay,fy,delta,vlim,theta,radius,geom];
    for j=1:7
        tol = 1e-8 + 1e-7*abs(expected(j));
        if j==7, tol=0; end
        err=abs(actual(j)-expected(j));
        records(end+1,1)=struct('Test',c.id,'Check',outputs{j}, ...
            'Expected',expected(j),'Actual',actual(j), ...
            'AbsoluteError',err,'Tolerance',tol,'Pass',err<=tol); %#ok<AGROW>
    end
end
% Additional cross-case metamorphic checks.
i5=find(strcmp({cases.id},'LD03A_5ms'),1);
i10=find(strcmp({cases.id},'LD03B_10ms'),1);
for j=1:2
    expected=4*measured(i5,j); actual=measured(i10,j);
    tol=1e-8+1e-7*abs(expected);
    records(end+1,1)=struct('Test','LD03_Ratio', ...
        'Check',[outputs{j} '_4x'],'Expected',expected,'Actual',actual, ...
        'AbsoluteError',abs(actual-expected),'Tolerance',tol, ...
        'Pass',abs(actual-expected)<=tol); %#ok<AGROW>
end
results=struct2table(records);
fprintf('\n===== LATERAL DYNAMICS LD01-LD05 =====\n');
for i=1:height(results)
    status='PASS'; if ~results.Pass(i), status='FAIL'; end
    fprintf('%-23s %-29s %s  expected=%12.7g actual=%12.7g\n', ...
        results.Test{i},results.Check{i},status, ...
        results.Expected(i),results.Actual(i));
end
fprintf('\nSUMMARY: %d/%d checks PASS\n',sum(results.Pass),height(results));
resultDir=fullfile(repo,'05_Results','Data');
if ~isfolder(resultDir), mkdir(resultDir); end
writetable(results,fullfile(resultDir,'LD01_LD05_Verification.csv'));
save(fullfile(resultDir,'LD01_LD05_Verification.mat'), ...
    'results','cases','measured');
if ~all(results.Pass)
    warning('LD verification has %d failing checks.',sum(~results.Pass));
end
end
