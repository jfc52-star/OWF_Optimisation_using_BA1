function depth = getAvgDepth(lat, lon)
    % First, attempt to get depth from DepthAsCSV file
    data = readtable('DepthAsCSV.csv');
    
    % Extract Longitude, Latitude, and Depth from the table
    longitude = data.Longitude;
    latitude = data.Latitude;
    depthValues = data.DepthNEW;
    
    % Define the search area (50 km square centered at input coordinate)
    latMin = lat - 50 / 111.32;
    latMax = lat + 50 / 111.32;
    lonMin = lon - 50 / (111.32 * cosd(lat));
    lonMax = lon + 50 / (111.32 * cosd(lat));
    
    % Find all grid points within the 50 km square area
    validIdx = (latitude >= latMin & latitude <= latMax) & (longitude >= lonMin & longitude <= lonMax);
    
    % Extract depths in the 50 km square
    depthsInRegion = depthValues(validIdx);
    
    % Assign a very large depth to -99 entries
    depthsInRegion(depthsInRegion == -99) = 100000;
    
    % Compute the average depth
    if isempty(depthsInRegion)
        depth = 100000; % Return large value if no valid depth found
    else
        depth = mean(depthsInRegion, 'omitnan');
    end
    
    % If depth is 100000, fallback to web scraping
    %if depth == 100000
        %depth = getDepthFromWeb(lat, lon);
    %end
end

function depth = getDepthFromWeb(lat, lon)
    % Convert numeric inputs to cell arrays
    decLat = lat;
    decLon = lon;
    
    % Global Multi-Resolution Topography Data Synthesis
    url = sprintf(['https://www.gmrt.org/services/PointServer/?' ...
        'latitude=%.5f&amp&longitude=%.5f&format=text%2Fplain'], decLat, decLon);
    
    depth = str2double(webread(url));
    
    % If web scraping fails, assign a large depth value
    if isnan(depth)
        depth = 100000;
    end
end
