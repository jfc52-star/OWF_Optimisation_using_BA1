function shortestDistance = DistToPort(lat, lon)
    % Function to calculate the shortest distance from a given coordinate
    % to the closest port listed in PortLocations.csv.

    % Load port data from CSV
    data = readtable('PortLocations.csv', 'VariableNamingRule', 'preserve');

    % Extract latitudes and longitudes from the table
    latitudes = data.('Latitude');
    longitudes = data.('Longitude');

    % Radius of the Earth in kilometers
    earthRadius = 6371;

    % Initialize the shortest distance with a very large value
    shortestDistance = inf;

    % Loop through each port and calculate the distance to the input coordinate
    for i = 1:length(latitudes)
        portLat = latitudes(i);
        portLon = longitudes(i);

        % Calculate the distance using the Haversine formula
        distance = haversine(lat, lon, portLat, portLon, earthRadius);

        % Update shortest distance if a closer port is found
        if distance < shortestDistance
            shortestDistance = distance;
        end
    end
end

function d = haversine(lat1, lon1, lat2, lon2, R)
    % Haversine formula to calculate the great-circle distance
    % between two points specified by latitude and longitude.

    % Convert degrees to radians
    lat1 = deg2rad(lat1);
    lon1 = deg2rad(lon1);
    lat2 = deg2rad(lat2);
    lon2 = deg2rad(lon2);

    % Differences in coordinates
    dlat = lat2 - lat1;
    dlon = lon2 - lon1;

    % Haversine formula
    a = sin(dlat / 2)^2 + cos(lat1) * cos(lat2) * sin(dlon / 2)^2;
    c = 2 * atan2(sqrt(a), sqrt(1 - a));
    d = R * c;  % Distance in kilometers
end
