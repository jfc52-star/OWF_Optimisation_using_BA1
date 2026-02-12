function energy = calculateEnergy(latitude, longitude)
    % Constants
    rho = 1.225;  % Air density in kg/m^3
    Cp = 0.4;     % Power coefficient efficienct (10.1016/j.renene.2008.05.040)
    turbineRatedPower = 6e6;  % Rated power of the turbine in Watts (6 MW)
    turbineRadius = 75; % Radius of turbine rotor 
    numTurbines = 83;  % number of turbines in the wind farm to achieve 500 MW

    % Assign NetCDF file
    ERA5Data = 'data_stream-oper_stepType-instant.nc'; % ERA5 NetCDF data file

    % Read ERA5 data
    u100 = ncread(ERA5Data, 'u100');   % u-component of wind (m/s)
    v100 = ncread(ERA5Data, 'v100');   % v-component of wind (m/s)
    latitudes = ncread(ERA5Data, 'latitude');
    longitudes = ncread(ERA5Data, 'longitude');

    % Define the area (50 km square centered at input coordinate)
    latMin = latitude - 50 / 111.32;  % 50 km south
    latMax = latitude + 50 / 111.32;  % 50 km north
    lonMin = longitude - 50 / (111.32 * cosd(latitude));  % 50 km west
    lonMax = longitude + 50 / (111.32 * cosd(latitude));  % 50 km east

    % Find grid points within the 50 km square area
    latIdx = find(latitudes >= latMin & latitudes <= latMax);
    lonIdx = find(longitudes >= lonMin & longitudes <= lonMax);

    % Compute wind speed at each grid point
    [latGrid, lonGrid] = ndgrid(latIdx, lonIdx);
    windSpeeds = sqrt(u100(latGrid, lonGrid).^2 + v100(latGrid, lonGrid).^2);
    
    % Compute the average wind speed over the selected area
    avgWindSpeed = mean(windSpeeds, 'all', 'omitnan');

    % Apply cut-in and cut-out speeds to calculate power,
    if avgWindSpeed < 3 || avgWindSpeed > 25
        power = 0;  % No power below cut-in or above cut-out speeds
    elseif avgWindSpeed >= 3 && avgWindSpeed <= 12
        power = Cp * 0.5 * rho * (pi * turbineRadius^2) * avgWindSpeed^3;
        if power > turbineRatedPower
            power = turbineRatedPower;
        end
    else
        %power = Cp * 0.5 * rho * (pi * turbineRadius^2) * (12^3); 
        power = turbineRatedPower;
    end

    % Calculate total power output for the 50 km area (considering number of turbines)
    totalPower = power * numTurbines;  % Total power for all turbines in the area

    % Calculate total energy over liftetime
    energy = totalPower * 24 * 25 * 365 * 1e-3/ 3600;  % Total energy over lifetime in MWh
end
