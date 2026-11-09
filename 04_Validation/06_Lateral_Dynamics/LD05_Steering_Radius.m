function cases = LD05_Steering_Radius()
% LD05: Steering-ratio sensitivity and exact 6 m threshold boundary.
% Each row: label, speed [m/s], curvature [1/m], wheelbase [m], mu [-],
%           steering ratio [-], maximum steering-wheel angle [rad].
% Test values are illustrative, not confirmed vehicle design values.
rows = {
    'LD05A_Pass10to1',10,0.02,1.5,0.70,10,pi;
    'LD05B_Fail15to1',10,0.02,1.5,0.70,15,pi;
    'LD05C_At6m',10,0.02,1.5,0.70,pi/atan(1.5/6),pi;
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
