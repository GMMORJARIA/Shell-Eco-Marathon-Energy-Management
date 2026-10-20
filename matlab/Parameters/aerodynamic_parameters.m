function aero = aerodynamic_parameters()

aero.rho=1.225; % Air density [kg/m^3]
aero.Cd = 0.136; % Drag Coefficient [-]
aero.A = 0.795; % Frontal Area [m^2]

aero.cdA = aero.Cd * aero.A; % Drag Area [m^2]

end
