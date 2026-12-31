function motor = WER_Load_Motor(name)
%WER_LOAD_MOTOR  Load one motor from the motor library.
%
%   motor = WER_Load_Motor('GoldenMotor_BLDC108')
%       Returns a struct of plain numbers ready for Simulink.
%
%   WER_Load_Motor()
%       Lists the motors in the library.
%
%   The JSON files are written for humans: nested, with units and a source
%   tag on every value. Simulink needs plain doubles. This function is the
%   translator between the two.
%
%   To add a motor: copy a folder in Motor_Library, edit motor.json, and
%   add a dyno_test.csv if you have one. No code needs changing.

library = fullfile(fileparts(mfilename('fullpath')), 'Motor_Library');

%% 1 - No name given: list what is available

if nargin < 1 || isempty(name)
    d = dir(library);
    motor = {d([d.isdir] & ~startsWith({d.name}, '.')).name};
    fprintf('Motors in the library:\n');
    fprintf('  %s\n', motor{:});
    return
end

%% 2 - Find the motor

folder = fullfile(library, name);
json_file = fullfile(folder, 'motor.json');

if ~isfile(json_file)
    available = WER_Load_Motor();
    error('WER:MotorNotFound', ...
        'No motor called "%s". Available: %s', name, strjoin(available, ', '));
end

raw = jsondecode(fileread(json_file));

%% 3 - Flatten the value/unit/source entries into plain numbers

motor = struct();
motor.name = raw.name;
motor.id   = raw.id;

groups = {'catalogue', 'constants', 'limits'};

for g = 1:numel(groups)

    if ~isfield(raw, groups{g})
        continue
    end

    group  = raw.(groups{g});
    fields = fieldnames(group);

    for k = 1:numel(fields)
        motor.(fields{k}) = pick(group.(fields{k}));
    end

end

if isfield(raw, 'validity')
    motor.valid_speed_rpm = pick(raw.validity.speed_rpm);
    motor.valid_torque    = pick(raw.validity.torque_Nm);
end

%% 4 - Load the measured data and check the stored constants

motor.dyno = [];

if isfield(raw, 'dyno_file') && ~isempty(raw.dyno_file)

    dyno_file = fullfile(folder, raw.dyno_file);

    if isfile(dyno_file)

        % Columns: voltage [V], current [A], speed [rpm], torque [Nm]
        motor.dyno = readmatrix(dyno_file);

        I = motor.dyno(:,2);
        w = motor.dyno(:,3) * 2*pi/60;
        T = motor.dyno(:,4);
        V = motor.dyno(:,1);

        % U = I*R_eff + Ke*w     and     T = Kt*I - B*w
        p = [I,  w] \ V;        % p(1) = R_eff,  p(2) = Ke
        q = [I, -w] \ T;        % q(1) = Kt,     q(2) = B

        refit  = [q(1),       p(2),       p(1),          q(2)];
        stored = [motor.Kt,   motor.Ke,   motor.R_eff,   motor.B];

        error_pct = 100 * abs(refit - stored) ./ abs(stored);

        % Warn, do not error. You still want the model to run.
        if any(error_pct > 2)
            warning('WER:MotorFit', ...
                ['%s: constants in motor.json differ from a refit of ' ...
                 'its own dyno data by up to %.1f %%.'], name, max(error_pct));
        end

    end

end

%% 5 - Confirmation

fprintf('Motor loaded: %s\n', motor.name);
fprintf('  Kt %.5f Nm/A, Ke %.5f V.s/rad, R_eff %.4f ohm, B %.3e\n', ...
    motor.Kt, motor.Ke, motor.R_eff, motor.B);

if isempty(motor.dyno)
    fprintf('  No measured data. Constants are derived - check motor.json notes.\n');
else
    fprintf('  Verified against %d measured points.\n', size(motor.dyno,1));
end

end

% -------------------------------------------------------------------------
function out = pick(entry)
%PICK  Take the number out of a value/unit/source entry.
%  JSON null arrives as [], and [] spreads through arithmetic silently.
%  NaN does not, so convert it here and find the problem straight away.

out = entry.value;

if isempty(out)
    out = NaN;
end

end
