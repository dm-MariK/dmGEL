function exportProfiles(obj)

if dmGEL.Constants.DebugMode
    disp(' >>> improfPlotUI : DATA ---> Export Intensity Profiles')
end

filter = {'*.csv', 'Comma Separated Values (*.csv)'; ...
        '*.dat', 'DAT-files (*.dat)'; ...
        '*.txt', 'Text files (*.txt)'; ...
        '*.*','All Files (*.*)'};
defname = 'Intensity_Profiles.csv';

choice = questdlg({'Export Intensity Profiles to:'; ...
    '* an existing file (data will be appended to its end), or'; ...
    '* a new file (an existing file with the same name will be overwritten).'},...
    'Export Profiles', ...
    'Append to existing file...', 'New file...', 'Cancel', 'Append to existing file...');
switch choice
    case 'Append to existing file...'
        [fname, fpath] = uigetfile(filter, ...
            'Select a CSV file to APPEND profiles to', defname);
        appendMode = true;
    case 'New file...'
        [fname, fpath] = uiputfile(filter, ...
            'Select a file to save Intensity Profiles as CSV', defname);
        appendMode = false; % overwrite: matches the "Replace?" confirmation
    otherwise
        return
end
if isequal(fname, 0) % cancelled by user
    return
end
selectedFile = fullfile(fpath, fname);

if appendMode && ~isfile(selectedFile)
    errordlg({'The file does not exist:', selectedFile}, 'File not found', 'modal');
    return
end

%% Prepare the data to export.
% Add X-axes values to profiles.
PVC = 1:size(obj.PflsVertCentral, 1); % Vertical Central
PVC = [PVC(:), obj.PflsVertCentral];

PHC = 1:size(obj.PflsHorizontal, 1); % Horizontal Central
PHC = [PHC(:), obj.PflsHorizontal];

PVL = 1:size(obj.PflsVertLeft, 1); % Vertical Left
PVL = [PVL(:), obj.PflsVertLeft];

PVR = 1:size(obj.PflsVertRight, 1); % Vertical Right
PVR = [PVR(:), obj.PflsVertRight];

% Combine profiles to single cell array.
dataCell = dmGEL.dmAUX.matrices2CSVreadyCell(PVC, PHC, PVL, PVR);

%% Prepend data header
col_hdrs = {'Distance along profile', ...
    'Original Grayscale', ...
    'Filtered', ...
    'BackGrnd', ...
    'BG-crted', ...
    'Selected'};

if dmGEL.Constants.PflsExportTwoLineHdr
    % construct 2-lined header 
    line_1 = [...
        repmat({'Vertical Central'},   [1, 6]), ...
        repmat({'Horizontal Central'}, [1, 6]), ... 
        repmat({'Vertical Left'},      [1, 6]), ... 
        repmat({'Vertical Right'},     [1, 6]) ...
        ];
    line_2 = repmat(col_hdrs, [1, 4]);
    dataCell = [line_1; line_2; dataCell];

else
    % construct single lined header
    pfx = {'VC: ', 'HC: ', 'VL: ', 'VR: '};
    hdr_line = cell(1, 24);
    k_oset = 0;
    for p = 1:4
        for k = 1:6
            hdr_line(k_oset + k) = {[pfx{p}, col_hdrs{k}]};
        end
        k_oset = k_oset + 6;
    end
    dataCell = [hdr_line; dataCell];
end

%% Try to export

try
    % cellArrayToCSV(cellArray, filename, numPrecFmt, isComplexSrings, appendMode)
    dmGEL.dmAUX.cellArrayToCSV(dataCell, selectedFile, ...
        dmGEL.Constants.PflsExportNumPrecisionORformat, false, appendMode);
catch ME
    msg = sprintf('Can not save Intensity Profiles to the file: \n%s\n%s', ...
        selectedFile, ME.message);
        errordlg(msg, 'Can not save Intensity Profiles to the file', 'modal');
end
end
