function LCOE = calculateLCOE(latitude, longitude)

    PWT = 6;  % Rated power of the turbine in Watts (MW)
    PWF = 500; % Wind farm capacity (MW)
    D = DistToPort(latitude, longitude);
    WD = getAvgDepth(latitude, longitude);


    % Discounted CAPEX (dCAPEX) Not including Foundation Costs from doi.org/10.1080/15567249.2018.1461150
    dCAPEX = -1.485e11 * PWT^0.001 + 2.353e6 * WD + 2.530e6 * D + 2.451e6 * PWF + 1.487e11;
    
    % Discounted OPEX (dOPEX) from doi.org/10.1080/15567249.2018.1461150
    dOPEX = -6.349e8 * PWT^0.187 + 2.595e-19 * exp(0.830 * D) + 8.413e5 * PWF + 9.506e8;    
    
    % LCOE Calculation incl. foundation and seabed cost
    LCOE = (dCAPEX + dOPEX  + FoundationCost(latitude, longitude)) / calculateEnergy(latitude, longitude);
end
%+ (8.171 * getAvgDepth(latitude, longitude)+389.3)*0.84e3