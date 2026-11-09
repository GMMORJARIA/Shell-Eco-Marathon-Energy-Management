function cases = LD04_Cornering_Limits()
% LD04: Friction, curvature, straight and speed-cap cases.
% Each row: label, speed [m/s], curvature [1/m], wheelbase [m], mu [-],
%           steering ratio [-], maximum steering-wheel angle [rad].
% Test values are illustrative, not confirmed vehicle design values.
rows = {
    'LD04A_GripLow',10,0.08,1.5,0.40,10,pi;
    'LD04B_GripHigh',10,0.08,1.5,0.80,10,pi;
    'LD04C_Cap',10,0.005,1.5,0.70,10,pi;
    'LD04D_NearZero',10,1e-8,1.5,0.70,10,pi;
};
cases = repmat(struct('id','','speed',0,'curvature',0,'wheelbase',0, ...
    'mu',0,'ratio',0,'maxWheelAngle',0), size(rows,1), 1);
for k = 1:size(rows,1)
    cases(k).id = rows{k,1};
    cases(k).speed = rows{k,2};
    cases(k).curvature = rows{k,3};
    cases(k).wheelbase = rows{k,4};
    cases(k).mu = rows{k,5};
    cases(k).ratio = rows{k,6};
    cases(k).maxWheelAngle = rows{k,7};
end
end
