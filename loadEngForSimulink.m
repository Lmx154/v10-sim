function loadEngForSimulink()
    % Get the directory of this script
    scriptDir = fileparts(mfilename('fullpath'));
    
    % Hardcoded relative path to the .eng file
    relativeFilePath = 'Data/AeroTech_M2500T_smoothed.eng';
    fullPath = fullfile(scriptDir, relativeFilePath);
    
    % Read file and split into lines, removing empty trailing line
    fileContent = fileread(fullPath);
    lines = strsplit(fileContent, '\n', 'CollapseDelimiters', false);
    if ~isempty(lines) && isempty(strtrim(lines{end}))
        lines(end) = []; % Remove trailing empty line
    end
    
    % Filter: non-comment, non-empty, and contains at least one non-whitespace char
    isCommentOrEmpty = cellfun(@(x) startsWith(strtrim(x), ';') || isempty(strtrim(x)), lines);
    dataLines = lines(~isCommentOrEmpty);
    
    if isempty(dataLines)
        error('No valid data found in .eng file.');
    end
    
    % Parse header (first valid line)
    header = strsplit(strtrim(dataLines{1}));
    if length(header) < 7
        error('Invalid header format: expected at least 7 fields, got %d.', length(header));
    end
    propellantMass_kg = str2double(header{5});
    totalMass_kg = str2double(header{6});
    
    % Parse remaining lines as [time, thrust] pairs
    if length(dataLines) < 2
        error('No thrust curve data found after header.');
    end
    
    rawData = dataLines(2:end);
    thrustData = zeros(length(rawData), 2);
    validCount = 0;
    
    for i = 1:length(rawData)
        tokens = strsplit(strtrim(rawData{i}));
        if length(tokens) ~= 2
            continue; % Skip malformed lines
        end
        vals = str2double(tokens);
        if any(isnan(vals)) || ~isfinite(vals(1)) || ~isfinite(vals(2))
            continue; % Skip non-numeric or infinite
        end
        validCount = validCount + 1;
        thrustData(validCount, :) = vals;
    end
    
    if validCount == 0
        error('No valid time-thrust data points found.');
    end
    thrustData = thrustData(1:validCount, :); % Trim excess
    
    % Extract vectors
    thrustTime = thrustData(:, 1);
    thrustVal = thrustData(:, 2);
    
    % Assign to base workspace
    assignin('base', 'thrustTime', thrustTime);
    assignin('base', 'thrustVal', thrustVal);
    assignin('base', 'propellantMass', propellantMass_kg);
    assignin('base', 'initialRocketMass', totalMass_kg);
    
    fprintf('Successfully loaded %d data points from: %s\n', validCount, relativeFilePath);
end