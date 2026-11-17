%% Warwick Eco Racing | Clean circuit viewer for PowerPoint
% Put this script in the same folder as the three supplied CSV files.
% Direction arrows follow CSV row order; official direction is NOT verified.
clear; clc; close all;

trackChoice = 'ALL';  % 'EU', 'US', 'APME', or 'ALL'
exportPNG = true;
outputFolder = 'SEM_Track_Figures';
numberOfArrows = 4;        % [-] small arrowheads on 2D circuit only
verticalExaggeration = 8; % [-] display aspect ratio only; elevation stays [m]
curtainLayers = 12;        % [-]
elevationSmoothMetres = 4; % [m]; set 0 for raw data

if exportPNG && ~exist(outputFolder,'dir'), mkdir(outputFolder); end
if strcmpi(trackChoice,'ALL'), choices={'EU','US','APME'};
else, choices={upper(trackChoice)}; end

for k=1:numel(choices)
    key=choices{k};
    switch key
        case 'EU'
            T=readtable('sem_2025_eu.csv','VariableNamingRule','preserve');
            x=T.UTMX; y=T.UTMY; h=T.('Elevation (m)');
            name='Europe 2025'; hasElevation=true;
        case 'US'
            T=readtable('sem-us-2022-track_coordinates.csv','VariableNamingRule','preserve');
            [x,y]=latlonToLocal(T.Latitude,T.Longitude);
            h=nan(size(x)); name='Americas 2022'; hasElevation=false;
        case 'APME'
            T=readtable('sem_apme_2025-track_coordinates.csv', ...
                'FileType','text','Delimiter','\t','VariableNamingRule','preserve');
            [x,y]=latlonToLocal(T.latitude,T.longitude);
            h=T.('altitude (m)'); name='APME 2025'; hasElevation=true;
        otherwise
            error('trackChoice must be EU, US, APME or ALL.');
    end
    x=x(:); y=y(:); h=h(:);
    good=isfinite(x)&isfinite(y);
    if hasElevation, good=good&isfinite(h); end
    x=x(good); y=y(good); h=h(good);
    x=x-x(1); y=y-y(1);
    ds=hypot(diff(x),diff(y));
    keep=[true;ds>1e-5]; x=x(keep);y=y(keep);h=h(keep);
    s=[0;cumsum(hypot(diff(x),diff(y)))];
    if hasElevation
        if elevationSmoothMetres>0
            n=max(1,round(elevationSmoothMetres/median(diff(s))));
            h=smoothdata(h,'movmedian',n);
        end
        z=h-min(h);
    else
        z=zeros(size(x)); % visualisation only, NOT assumed true elevation
    end

    fig=figure('Color','w','Position',[100 100 1600 900]);
    tl=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
    title(tl,['Shell Eco-marathon | ' name], 'FontSize',20,'FontWeight','bold');

    % Larger 3D panel; no arrows here to keep contours legible.
    ax3d=nexttile(tl,1,[2 1]); hold(ax3d,'on');
    if hasElevation
        depth=max(1,0.6*range(z));
        for j=curtainLayers:-1:1
            plot3(ax3d,x,y,z-depth*j/curtainLayers, ...
                'Color',[0.75 0.75 0.75],'LineWidth',0.55);
        end
        plot3(ax3d,x,y,z,'k','LineWidth',1.7);
        plot3(ax3d,x(1),y(1),z(1),'o','MarkerSize',7, ...
            'MarkerFaceColor',[0.1 0.55 0.25],'MarkerEdgeColor','w');
        daspect(ax3d,[1 1 1/verticalExaggeration]);
        view(ax3d,-42,28);
        zlabel(ax3d,'Relative elevation [m]');
        title(ax3d,sprintf('3D circuit | elevation range %.2f m',range(z)));
    else
        plot3(ax3d,x,y,z,'k','LineWidth',1.7);
        plot3(ax3d,x(1),y(1),0,'o','MarkerFaceColor',[0.1 0.55 0.25]);
        view(ax3d,2); axis(ax3d,'equal');
        title(ax3d,'Circuit geometry | elevation data unavailable');
    end
    xlabel(ax3d,'X [m]'); ylabel(ax3d,'Y [m]');
    grid(ax3d,'on'); ax3d.GridAlpha=0.12; ax3d.FontSize=11;

    % 2D plan: four small cyan TRIANGULAR arrowheads tangent to track.
    axPlan=nexttile(tl,2); hold(axPlan,'on');
    plot(axPlan,x,y,'k-','LineWidth',1.8);
    drawArrowheads(axPlan,x,y,s,numberOfArrows);
    scatter(axPlan,x(1),y(1),60,[0.08 0.55 0.25],'filled', ...
        'MarkerEdgeColor','w');
    text(axPlan,x(1),y(1),'  Start/Finish','FontSize',10, ...
        'FontWeight','bold','Color',[0.08 0.42 0.2]);
    axis(axPlan,'equal'); grid(axPlan,'on'); axPlan.GridAlpha=0.12;
    xlabel(axPlan,'X [m]');ylabel(axPlan,'Y [m]');
    title(axPlan,sprintf('Plan view | coordinate length %.1f m',s(end)));
    axPlan.FontSize=11;
    text(axPlan,0.01,0.02,'Direction inferred from CSV order; not verified', ...
        'Units','normalized','FontSize',9,'Color',[0.4 0.4 0.4]);

    % Distance-elevation chart. Never invent US heights.
    axProfile=nexttile(tl,4);
    if hasElevation
        plot(axProfile,s,z,'k','LineWidth',1.6);
        ylabel(axProfile,'Relative elevation [m]');
        title(axProfile,'Elevation versus distance');
        ylim(axProfile,[min(z)-0.05*max(range(z),1),max(z)+0.08*max(range(z),1)]);
    else
        text(axProfile,0.5,0.5,'No elevation data supplied', ...
            'Units','normalized','HorizontalAlignment','center','FontSize',14);
        title(axProfile,'Elevation profile unavailable');
        ylabel(axProfile,'Elevation [m]');
    end
    xlabel(axProfile,'Distance along CSV coordinates [m]');
    grid(axProfile,'on');axProfile.GridAlpha=0.12;axProfile.FontSize=11;

    if exportPNG
        exportgraphics(fig,fullfile(outputFolder,['SEM_' key '_Overview.png']), ...
            'Resolution',300);
        exportgraphics(axPlan,fullfile(outputFolder,['SEM_' key '_Plan.png']), ...
            'Resolution',300);
        exportgraphics(ax3d,fullfile(outputFolder,['SEM_' key '_3D.png']), ...
            'Resolution',300);
        exportgraphics(axProfile,fullfile(outputFolder,['SEM_' key '_Elevation.png']), ...
            'Resolution',300);
    end
end

function [x,y]=latlonToLocal(lat,lon)
% Local equirectangular projection; sufficiently accurate for short circuits.
    R=6371000; % Earth radius [m]
    lat=double(lat(:)); lon=double(lon(:));
    x=R*cosd(mean(lat,'omitnan')).*deg2rad(lon-lon(1));
    y=R.*deg2rad(lat-lat(1));
end

function drawArrowheads(ax,x,y,s,n)
% Draw only filled triangular arrowheads, no shafts. Sized to circuit span.
    if n<=0 || numel(x)<3, return; end
    span=max([range(x),range(y)]);
    tipLength=0.022*span; % [m] visual symbol length
    halfWidth=0.009*span; % [m] visual symbol half-width
    targets=linspace(0.14,0.86,n)*s(end);
    for d=targets
        [~,idx]=min(abs(s-d));
        i0=max(1,idx-3); i1=min(numel(x),idx+3);
        t=[x(i1)-x(i0),y(i1)-y(i0)];
        t=t/max(norm(t),eps); normal=[-t(2),t(1)];
        tip=[x(idx),y(idx)]+0.5*tipLength*t;
        base=[x(idx),y(idx)]-0.5*tipLength*t;
        p=[tip; base+halfWidth*normal; base-halfWidth*normal];
        patch(ax,p(:,1),p(:,2),[0 0.7 0.85], ...
            'EdgeColor','w','LineWidth',0.6);
    end
end
