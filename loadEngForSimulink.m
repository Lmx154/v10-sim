function loadEngForSimulink()
    % Get the directory of this script
    scriptDir = fileparts(mfilename('fullpath'));
    
    % Hardcoded relative path to the .eng file (relative to script directory)
    relativeFilePath = 'Data/AeroTech_M2500T_smoothed.eng';
    
    % Construct the full path
    fullPath = fullfile(scriptDir, relativeFilePath);
    
    % Read the entire .eng file as text
    fileContent = fileread(fullPath);
    lines = strsplit(fileContent, newline); % Split into lines
    
    dataLines = {}; % Collect non-comment lines
    for i = 1:length(lines)
        line = strtrim(lines{i});
        if ~startsWith(line, ';') && ~isempty(line)
            dataLines{end+1} = line;
        end
    end
    
    if isempty(dataLines)
        error('No valid data found in .eng file.');
    end
    
    % Parse header (first non-comment line)
    header = strsplit(dataLines{1});
    if length(header) < 7
        error('Invalid header format in .eng file.');
    end
    motorName = header{1};
    propellantMass_kg = str2double(header{5});
    totalMass_kg = str2double(header{6});
    
    % Parse time-thrust pairs
    numDataPoints = length(dataLines) - 1;
    thrustData = zeros(numDataPoints, 2);
    for i = 2:length(dataLines)
        vals = str2double(strsplit(dataLines{i}));
        if length(vals) ~= 2
            error('Invalid data line in .eng file at line %d.', i);
        end
        thrustData(i-1, :) = vals; % [time, thrust]
    end
    
    % Extract vectors
    thrustTime = thrustData(:, 1);
    thrustVal = thrustData(:, 2);
    
    % Assign to base workspace for Simulink
    assignin('base', 'thrustTime', thrustTime);
    assignin('base', 'thrustVal', thrustVal);
    assignin('base', 'propellantMass', propellantMass_kg);
    assignin('base', 'initialRocketMass', totalMass_kg);
    
    fprintf('Loaded .eng file from relative path: %s\n', relativeFilePath);
end