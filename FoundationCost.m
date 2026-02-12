function totalCost = FoundationCost(latitude, longitude)
    % This calculates the OPEX+CAPEX based purely on the foundation costs

    % Try using the GeoTIFF file first
    totalCost = calculateFoundationCost(latitude, longitude);

    % If totalCost is NaN, fallback to CSV
    if isnan(totalCost)
        totalCost = calculateFoundationCostFromCSV(latitude, longitude);
    end

end

function totalCost = calculateFoundationCost(lat, lon)
    costGravel = 1.2;
    costMud = 1.3; 
    costSand = 1;

    % Load the GeoTIFF file
    [data, R] = readgeoraster("MergedTIF.tif");

    % Band mapping
    gravelData = double(data(:, :, 1));
    mudData = double(data(:, :, 2));
    sandData = double(data(:, :, 3));

    % Define CRS objects for coordinate transformation
    sourceCRS = geocrs(4326); % WGS84
    targetCRS = projcrs(3035); % ETRS89 Lambert Azimuthal Equal Area

    % Transform input coordinates to EPSG:3035
    [x, y] = projfwd(targetCRS, lat, lon);


    % Calculate fractional pixel indices
    col = (x - R.XWorldLimits(1)) / R.CellExtentInWorldX + 1;
    row = (R.YWorldLimits(2) - y) / R.CellExtentInWorldY + 1;

    % Interpolate values for each band
    gravelValue = interp2(1:size(gravelData, 2), 1:size(gravelData, 1), gravelData, col, row, 'linear');
    mudValue = interp2(1:size(mudData, 2), 1:size(mudData, 1), mudData, col, row, 'linear');
    sandValue = interp2(1:size(sandData, 2), 1:size(sandData, 1), sandData, col, row, 'linear');


    % Calculate substrate percentages
    percentages = [gravelValue, mudValue, sandValue];

    % Calculate total weighted foundation cost
    totalCost = 720000 * (percentages(1) * costGravel + percentages(2) * costMud + percentages(3) * costSand);
end

function totalCost = calculateFoundationCostFromCSV(lat, lon)
    % Define foundation costs per substrate
    costGravel = 1.2;
    costMud = 1.3;
    costSand = 1;

    % Load the CSV file
    csvData = readtable("PolygonAsCSV.csv", 'VariableNamingRule','modify');

    % Extract relevant columns
    pointX = csvData.Point_X;
    pointY = csvData.Point_Y;
    gravel = csvData.Gravel;
    mud = csvData.Mud;
    sand = csvData.Sand;

    % Transform input coordinates from EPSG:4326 to EPSG:2157
    sourceCRS = geocrs(4326);
    targetCRS = projcrs(2157);

    [xProjected, yProjected] = projfwd(targetCRS, lat, lon);

    % Calculate distances to all points
    distances = sqrt((pointX - xProjected).^2 + (pointY - yProjected).^2);

    % Find the nearest point
    [~, nearestIdx] = min(distances);

    % Extract substrate percentages
    percentages = [gravel(nearestIdx), mud(nearestIdx), sand(nearestIdx)];

    % Calculate the total weighted foundation cost
    totalCost = 720000 * (percentages(1) * costGravel + percentages(2) * costMud + percentages(3) * costSand);

end
