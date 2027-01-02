
%% WARWICK ECO RACING - TRACK ENVIRONMENT PARAMETERS
% Shell Eco-marathon Urban Concept BEV
%
% TE01 - Circuit Progress
% TE02 - Track Geometry
% TE03 - Competition Constraints
%
% All quantities use SI units unless otherwise stated.
% Dimensionless quantities are denoted [-].

%% ============================================================
%  1. TRACK SELECTION
% =============================================================

% Available track cards:
% Flat_Test
% SEM_Poland_2026
% SEM_Qatar_2026
% SEM_USA_2026
% SEM_Brazil_2026 (geometry unavailable)

track.selected = 'Flat_Test';

% Direction of travel:
%  1 = CSV coordinate order
% -1 = Reverse coordinate order

track.direction = 1;                  % [-]

% Track processing parameters

track.processing.ds = 1.0;            % [m]
track.processing.smoothing_length = 5; % [m]

% Permit a flat elevation assumption for USA if data is unavailable.
% Keep disabled for baseline competition simulations.

track.processing.allow_flat_USA = false;

%% ============================================================
%  2. LOAD TRACK CARD
% =============================================================

parameter_dir = fileparts(mfilename('fullpath'));
repository_dir = fileparts(parameter_dir);

track_data_dir = fullfile(repository_dir,'06_Track_Data');

card_file = fullfile(track_data_dir, ...
    'Track_Cards',[track.selected '.json']);

assert(isfile(card_file), ...
    'TE: Selected track card does not exist.');

assert(ismember(track.direction,[-1 1]), ...
    'TE: Invalid direction of travel.');

track.card = jsondecode(fileread(card_file));

track.name = track.card.name;
track.rule_year = track.card.rule_year;

%% ============================================================
%  3. IMPORT TRACK GEOMETRY
% =============================================================

switch track.selected

    % ---------------------------------------------------------
    % FLAT TEST TRACK
    % ---------------------------------------------------------

    case 'Flat_Test'

        L = track.card.geometry.raw_length_m; % [m]

        N = ceil(L/track.processing.ds);

        x = linspace(0,L,N+1)';        % [m]
        y = zeros(size(x));            % [m]
        z = zeros(size(x));            % [m]

        closed_circuit = false;

        elevation_available = true;

    % ---------------------------------------------------------
    % POLAND - SILESIA RING
    % ---------------------------------------------------------

    case 'SEM_Poland_2026'

        T = readtable(fullfile(track_data_dir, ...
            track.card.geometry.coordinate_file), ...
            'VariableNamingRule','preserve');

        x = T.UTMX;                   % [m]
        y = T.UTMY;                   % [m]
        z = T.('Elevation (m)');       % [m]

        closed_circuit = true;

        elevation_available = true;

    % ---------------------------------------------------------
    % QATAR - LUSAIL INTERNATIONAL CIRCUIT
    % ---------------------------------------------------------

    case 'SEM_Qatar_2026'

        T = readtable(fullfile(track_data_dir, ...
            track.card.geometry.coordinate_file), ...
            'FileType','text', ...
            'Delimiter',sprintf('\t'), ...
            'VariableNamingRule','preserve');

        [x,y] = latlon_to_local( ...
            T.latitude,T.longitude);

        z = T.('altitude (m)');        % [m]

        closed_circuit = true;

        elevation_available = true;

    % ---------------------------------------------------------
    % USA - INDIANAPOLIS MOTOR SPEEDWAY
    % ---------------------------------------------------------

    case 'SEM_USA_2026'

        T = readtable(fullfile(track_data_dir, ...
            track.card.geometry.coordinate_file), ...
            'VariableNamingRule','preserve');

        [x,y] = latlon_to_local( ...
            T.Latitude,T.Longitude);

        % Elevation imported separately in Section 4.

        z = zeros(size(x));            % [m]

        closed_circuit = true;

        elevation_available = false;

    % ---------------------------------------------------------
    % BRAZIL - FUTURE EXTENSION
    % ---------------------------------------------------------

    case 'SEM_Brazil_2026'

        error(['TE: Brazil competition requirements are loaded, ' ...
            'but circuit coordinates are not yet available.']);

    otherwise

        error('TE: Unknown track selection.');

end

%% ============================================================
%  4. TRACK DATA PREPARATION
% =============================================================

x = x(:);
y = y(:);
z = z(:);

assert(all(isfinite([x;y;z])), ...
    'TE: Non-finite track coordinates.');

% Set local coordinate origin.

x = x - x(1);
y = y - y(1);

% Remove consecutive duplicate coordinates.

ds_raw = hypot(diff(x),diff(y));

keep = [true; ds_raw > 1e-5];

x = x(keep);
y = y(keep);
z = z(keep);

% Close the circuit at the original lap line.

if closed_circuit

    endpoint_gap = hypot(x(end)-x(1), ...
                         y(end)-y(1));

    assert(endpoint_gap < 5, ...
        'TE: Circuit endpoints do not close within 5 m.');

    if endpoint_gap < 0.1

        x(end) = x(1);
        y(end) = y(1);
        z(end) = z(1);

    else

        x(end+1,1) = x(1);
        y(end+1,1) = y(1);
        z(end+1,1) = z(1);

    end

end

% Cumulative horizontal distance.

s_raw = [0;cumsum(hypot(diff(x),diff(y)))]; % [m]

L = s_raw(end);                           % [m]

assert(all(diff(s_raw) > 0), ...
    'TE: Distance breakpoints must be increasing.');

% Import the separate Indianapolis elevation profile.

if strcmp(track.selected,'SEM_USA_2026')

    elevation_file = fullfile(track_data_dir, ...
        'sem_2023_us.csv');

    if isfile(elevation_file)

        z = load_elevation_profile( ...
        elevation_file,s_raw,L,x,y, ...
        T.Latitude,T.Longitude);

        elevation_available = true;

    elseif track.processing.allow_flat_USA

        warning(['TE: USA elevation data unavailable. ' ...
            'Using a provisional flat elevation assumption.']);

    else

        error(['TE: Missing sem_2023_us.csv. ' ...
            'Supply elevation data or explicitly enable ' ...
            'the flat USA assumption.']);

    end

end

%% ============================================================
%  5. DIRECTION OF TRAVEL
% =============================================================

if track.direction == -1

    x = flipud(x);
    y = flipud(y);
    z = flipud(z);

    x = x - x(1);
    y = y - y(1);

    s_raw = [0;cumsum(hypot(diff(x),diff(y)))];

    L = s_raw(end);

end

%% ============================================================
%  6. UNIFORM DISTANCE BREAKPOINTS
% =============================================================

N = ceil(L/track.processing.ds);

s = linspace(0,L,N+1)';                % [m]

ds = s(2)-s(1);                       % [m]

x = interp1(s_raw,x,s,'linear');
y = interp1(s_raw,y,s,'linear');
z = interp1(s_raw,z,s,'linear');

%% ============================================================
%  7. ROAD GRADIENT AND CURVATURE
% =============================================================

if closed_circuit

    % Remove duplicate endpoint before periodic processing.

    x = x(1:end-1);
    y = y(1:end-1);
    z = z(1:end-1);

    % Smooth coordinate and elevation measurement noise.

    n_smooth = max(1,round( ...
        track.processing.smoothing_length/ds));

    x = periodic_smooth(x,n_smooth);
    y = periodic_smooth(y,n_smooth);
    z = periodic_smooth(z,n_smooth);

    % Central spatial differences with periodic boundaries.

    dx_ds = (circshift(x,-1)-circshift(x,1))/(2*ds);
    dy_ds = (circshift(y,-1)-circshift(y,1))/(2*ds);
    dz_ds = (circshift(z,-1)-circshift(z,1))/(2*ds);

    d2x_ds2 = (circshift(x,-1)-2*x+ ...
        circshift(x,1))/ds^2;

    d2y_ds2 = (circshift(y,-1)-2*y+ ...
        circshift(y,1))/ds^2;

    % Signed road gradient.

    gradient_rad = atan(dz_ds);         % [rad]

    % Signed planar curvature.
    % Positive = left turn.
    % Negative = right turn.

    denominator = (dx_ds.^2+dy_ds.^2).^(3/2);

    assert(all(denominator > 1e-8), ...
        'TE: Degenerate track geometry.');

    curvature = (dx_ds.*d2y_ds2 - ...
                 dy_ds.*d2x_ds2)./denominator; % [1/m]

    % Restore periodic endpoint.

    x(end+1,1) = x(1);
    y(end+1,1) = y(1);
    z(end+1,1) = z(1);

    gradient_rad(end+1,1) = gradient_rad(1);
    curvature(end+1,1) = curvature(1);

else

    % Synthetic straight and level test track.

    gradient_rad = zeros(size(s));     % [rad]
    curvature = zeros(size(s));        % [1/m]

end

%% ============================================================
%  8. TE01 - CIRCUIT PROGRESS PARAMETERS
% =============================================================

track.closed_circuit = closed_circuit;

track.lap_length = L;                  % [m]

track.required_laps = ...
    track.card.event.required_laps;    % [-]

% Simulation distance based on imported geometry.

track.total_distance = ...
    track.lap_length*track.required_laps; % [m]

% Official regulatory distance retained separately.

track.official_distance = ...
    track.card.event.required_distance_m; % [m]

track.distance_difference = ...
    track.total_distance-track.official_distance; % [m]

%% ============================================================
%  9. TE02 - TRACK GEOMETRY LOOKUP TABLES
% =============================================================

track.geometry.s_bp = s;               % [m]

track.geometry.x = x;                  % [m]
track.geometry.y = y;                  % [m]
track.geometry.elevation = z;          % [m]

track.geometry.gradient = gradient_rad; % [rad]
track.geometry.curvature = curvature;   % [1/m]

track.geometry.elevation_available = ...
    elevation_available;               % [-]

track.geometry.max_gradient = ...
    max(abs(gradient_rad));            % [rad]

track.geometry.max_curvature = ...
    max(abs(curvature));               % [1/m]

track.geometry.elevation_range = ...
    max(z)-min(z);                     % [m]

%% ============================================================
%  10. TE03 - COMPETITION CONSTRAINTS
% =============================================================

track.event = track.card.event;

% Time limit.

track.time_limit = track.event.time_limit_s; % [s]

if isempty(track.time_limit)

    % Flat track: no competition time restriction.

    track.time_limit = inf;

end

track.minimum_average_speed = ...
    track.official_distance/track.time_limit; % [m/s]

% Compulsory stops.

track.stop.per_lap = ...
    track.event.compulsory_stops_per_lap; % [-]

track.stop.total = ...
    track.stop.per_lap*track.required_laps; % [-]

% Maximum distance before the stop line.
% Specified in vehicle lengths by the competition rules.

track.stop.max_distance_car_lengths = ...
    track.event.maximum_stop_distance_car_lengths; % [-]

if isempty(track.stop.max_distance_car_lengths)

    track.stop.max_distance_car_lengths = 0;

end

%% ============================================================
%  11. COMPULSORY STOP SIMULATION ASSUMPTIONS
% =============================================================

% These are provisional simulation parameters.
% No official minimum stopping duration has been specified.

track.stop.dwell_time = 1.0;            % [s]
track.stop.dwell_time_sweep = [0.5 1 2 3 5]; % [s]

track.stop.additional_delay = 0;       % [s]

track.stop.target_velocity = 0;        % [m/s]

% Numerical tolerance for stationary vehicle detection.

track.stop.velocity_tolerance = 0.01;  % [m/s]

% Permit evenly spaced provisional stops until the actual
% stop locations are confirmed at the competition.

track.stop.allow_provisional_locations = true;

%% 12. COMPULSORY STOP LOCATIONS

if track.stop.per_lap == 0

    track.stop.locations = [];        % [m]

    track.stop.locations_confirmed = true;

elseif ~isempty(track.event.stop_positions_m)

    stop_locations = ...
        track.event.stop_positions_m(:); % [m]

    % Locations are defined relative to forward CSV order.

    if track.direction == -1

        stop_locations = mod(L-stop_locations,L);

    end

    track.stop.locations = sort(stop_locations);

    track.stop.locations_confirmed = ...
        strcmpi(track.event.stop_location_status,'confirmed');

elseif track.stop.allow_provisional_locations

    % Evenly spaced provisional locations positioned away
    % from the start/finish line.

    track.stop.locations = ...
        ((1:track.stop.per_lap)'-0.5) ...
        *L/track.stop.per_lap;          % [m]

    track.stop.locations_confirmed = false;

    warning(['TE: Provisional compulsory stop locations. ' ...
        'Not verified competition locations.']);

else

    error('TE: Compulsory stop locations are unconfirmed.');

end

% Check number and position of compulsory stops.

assert(numel(track.stop.locations) == track.stop.per_lap, ...
    'TE: Incorrect number of stop locations.');

assert(all(track.stop.locations >= 0 & ...
    track.stop.locations < L), ...
    'TE: Stop location outside circuit bounds.');

% Generate full-event stop distances.

track.stop.event_locations = [];

for k = 0:track.required_laps-1

    track.stop.event_locations = ...
        [track.stop.event_locations; ...
        track.stop.locations(:)+k*L];

end

%% ============================================================
%  13. PARAMETER VERIFICATION
% =============================================================

assert(track.lap_length > 0, ...
    'TE: Invalid lap length.');

assert(all(diff(track.geometry.s_bp) > 0), ...
    'TE: Invalid lookup breakpoints.');

assert(all(isfinite(track.geometry.gradient)), ...
    'TE: Invalid road gradient.');

assert(all(isfinite(track.geometry.curvature)), ...
    'TE: Invalid track curvature.');

assert(numel(track.geometry.s_bp) == ...
       numel(track.geometry.gradient), ...
    'TE: Gradient lookup dimension mismatch.');

assert(numel(track.geometry.s_bp) == ...
       numel(track.geometry.curvature), ...
    'TE: Curvature lookup dimension mismatch.');

assert(numel(track.stop.event_locations) == ...
       track.stop.total, ...
    'TE: Total compulsory stop count mismatch.');

%% ============================================================
%  14. TRACK SELF-CHECK
% =============================================================

fprintf('\n=============== TRACK SELF-CHECK ===============\n');

fprintf('Track                 : %s\n',track.name);

fprintf('Direction             : %d\n',track.direction);

fprintf('Lap length            : %.2f m\n', ...
    track.lap_length);

fprintf('Required laps         : %d\n', ...
    track.required_laps);

fprintf('Simulation distance   : %.3f km\n', ...
    track.total_distance/1000);

fprintf('Official/card distance: %.3f km\n', ...
    track.official_distance/1000);

fprintf('Distance difference   : %.2f m\n', ...
    track.distance_difference);

fprintf('Time limit            : %.1f s\n', ...
    track.time_limit);

fprintf('Minimum average speed : %.2f km/h\n', ...
    track.minimum_average_speed*3.6);

fprintf('Compulsory stops/lap  : %d\n', ...
    track.stop.per_lap);

fprintf('Total stops           : %d\n', ...
    track.stop.total);

fprintf('Stop locations verified: %d\n', ...
    track.stop.locations_confirmed);

fprintf('Stop dwell assumption : %.2f s\n', ...
    track.stop.dwell_time);

fprintf('Elevation available   : %d\n', ...
    track.geometry.elevation_available);

fprintf('Elevation range       : %.2f m\n', ...
    track.geometry.elevation_range);

fprintf('Maximum road gradient : %.2f deg\n', ...
    rad2deg(track.geometry.max_gradient));

fprintf('Maximum curvature     : %.4f 1/m\n', ...
    track.geometry.max_curvature);

fprintf('Lookup breakpoints    : %d\n', ...
    numel(track.geometry.s_bp));

fprintf('================================================\n');

%% ============================================================
%  LOCAL FUNCTIONS
% =============================================================

function [x,y] = latlon_to_local(lat,lon)

    % Local equirectangular coordinate projection.

    R = 6371000;                       % [m]

    lat = double(lat(:));              % [deg]
    lon = double(lon(:));              % [deg]

    x = R*cosd(mean(lat)).* ...
        deg2rad(lon-lon(1));            % [m]

    y = R.*deg2rad(lat-lat(1));         % [m]

end

function output = periodic_smooth(input,n)

    % Moving-average smoothing with periodic boundaries.

    if n <= 1

        output = input;
        return

    end

    n = min(n,2*floor((numel(input)-1)/2)+1);

    % Use an odd smoothing window.

    if mod(n,2) == 0

        n = n-1;

    end

    h = floor(n/2);

    extended = [input(end-h+1:end); ...
                input; ...
                input(1:h)];

    filtered = movmean(extended,n);

    output = filtered(h+1:h+numel(input));

end


function z = load_elevation_profile(filename,s,L,x,y,lat_ref,lon_ref)

    % Import GPS-based elevation dataset.

    E = readtable(filename, ...
        'VariableNamingRule','preserve');

    lat = E.Latitude;                   % [deg]
    lon = E.Longitude;                  % [deg]
    h = E.('Metres above sea level');    % [m]

    % Remove invalid measurements.

    valid = isfinite(lat) & ...
            isfinite(lon) & ...
            isfinite(h);

    lat = lat(valid);
    lon = lon(valid);
    h = h(valid);

    assert(numel(h) >= 2, ...
        'TE: Insufficient USA elevation measurements.');

    %% Convert to common local coordinate system

    R = 6371000;                       % [m]

    xe = R*cosd(mean(lat_ref)).* ...
        deg2rad(lon-lon_ref(1));        % [m]

    ye = R.*deg2rad(lat-lat_ref(1));    % [m]

    %% Define circuit segments

    dx = diff(x);
    dy = diff(y);

    segment_length_sq = dx.^2+dy.^2;

    s_elevation = zeros(size(h));
    match_error = zeros(size(h));

    %% Project elevation measurements onto circuit

    for i = 1:numel(h)

        % Projection onto each circuit segment.

        u = ((xe(i)-x(1:end-1)).*dx + ...
             (ye(i)-y(1:end-1)).*dy) ...
             ./segment_length_sq;

        u = min(max(u,0),1);

        x_projected = x(1:end-1)+u.*dx;
        y_projected = y(1:end-1)+u.*dy;

        distance = hypot( ...
            xe(i)-x_projected, ...
            ye(i)-y_projected);

        % Find nearest circuit segment.

        [match_error(i),idx] = min(distance);

        s_elevation(i) = s(idx) + ...
            u(idx)*(s(idx+1)-s(idx));

    end

    %% Check spatial alignment

    max_match_error = 15;              % [m] provisional

    keep = match_error <= max_match_error;

    assert(nnz(keep) >= 2, ...
        'TE: USA elevation data does not align with circuit.');

    if any(~keep)

        warning('TE: %d elevation points rejected.',nnz(~keep));

    end

    s_elevation = mod(s_elevation(keep),L);
    h = h(keep);

    %% Sort measurements and remove duplicate stations

    [s_elevation,idx] = sort(s_elevation);
    h = h(idx);

    [s_elevation,~,group] = unique(s_elevation);

    h = accumarray(group,h,[],@mean);

    assert(numel(s_elevation) >= 2, ...
        'TE: Insufficient unique elevation locations.');

    %% Check distance coverage

    gaps = diff([s_elevation; s_elevation(1)+L]);

    max_gap = max(gaps);               % [m]

    assert(max_gap <= 100, ...
        'TE: USA elevation profile contains excessive gaps.');

    %% Periodic interpolation across lap boundary

    s_extended = [ ...
        s_elevation(end)-L; ...
        s_elevation; ...
        s_elevation(1)+L];

    h_extended = [ ...
        h(end); ...
        h; ...
        h(1)];

    z = interp1(s_extended,h_extended,s,'linear');

    z(end) = z(1);

    %% Import diagnostics

    fprintf('\nUSA elevation profile loaded.\n');

    fprintf('Matched measurements: %d / %d\n', ...
        nnz(keep),numel(keep));

    fprintf('Mean matching error: %.3f m\n', ...
        mean(match_error(keep)));

    fprintf('Maximum matching error: %.3f m\n', ...
        max(match_error(keep)));

    fprintf('Maximum data spacing: %.2f m\n',max_gap);

    fprintf('Elevation range: %.3f m\n',max(z)-min(z));

end
