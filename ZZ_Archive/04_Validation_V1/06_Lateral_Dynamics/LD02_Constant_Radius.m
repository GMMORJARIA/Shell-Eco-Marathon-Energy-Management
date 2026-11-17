function cases = LD02_Constant_Radius()
% LD02: Analytic constant-radius turns, both curvature signs.
% Each row: label, speed [m/s], curvature [1/m], wheelbase [m], mu [-],
%           steering ratio [-], maximum steering-wheel angle [rad].
% Test values are illustrative, not confirmed vehicle design values.
rows = {
    'LD02A_Left',10,0.02,1.5,0.70,10,pi;
    'LD02B_Right',10,-0.02,1.5,0.70,10,pi;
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
