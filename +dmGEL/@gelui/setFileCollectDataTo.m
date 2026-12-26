function setFileCollectDataTo(obj, src, ~)
% Callback for hFileCollectDataTo uimenu item
% * If the uimenu Item is Checket - uncheck it and set 'CollectDataToFile'
%   property to false.
% * If the uimenu Item is unChecket - call questdlg to select whether to
%   select a new file, overwrite existing or append data to existing file.
% * Depending on the choice, call uiputfile() or uigetfile() to select 
%   a file to collect data to.
%   * If user press Cancel: 1) uncheck the menu Item; 
%                           2) set 'CollectDataToFile' property to false.
%   * If user selects a file: 1) check the menu Item;
%         2) set 'CollectDataToFile' property to true.
%         3) set 'FileToCollectDataTo' property using uiputfile()'s
%            uigetfile()'s output. 

if dmGEL.Constants.DebugMode
    disp('File -> Collect data to file ...');
end

if strcmpi(get(src, 'Checked'), 'on')
    set(src, 'Checked', 'off');
    obj.GelDataObj.CollectDataToFile = false;
    return
end

filter = {'*.dat', 'DAT-files (*.dat)'; ...
    '*.csv', 'Comma Separated Values (*.csv)'; ...
    '*.txt', 'Text files (*.txt)'; ...
    '*.*', 'All Files (*.*)'};
startPath = obj.GelDataObj.FileToCollectDataTo;

choice = questdlg({'Collect acquired data to:'; ...
    '* an existing file (data will be appended to its end), or'; ...
    '* a new file (an existing file with the same name will be overwritten).'}, ...
    'Collect data to file', ...
    'Existing file...', 'New file...', 'Cancel', 'Existing file...');

switch choice
    case 'Existing file...'
        % uigetfile never asks "Replace?" and accepts existing files only
        [fname, fpath] = uigetfile(filter, ...
            'Select an existing file to APPEND data to', startPath);
    case 'New file...'
        % uiputfile asks "Replace?" itself if the file already exists
        [fname, fpath] = uiputfile(filter, ...
            'Create a new file to collect data to', startPath);
    otherwise % 'Cancel' or the dialog was closed
        fname = 0;
end

if isequal(fname, 0)
    set(src, 'Checked', 'off');
    obj.GelDataObj.CollectDataToFile = false;
    return
end
selectedFile = fullfile(fpath, fname);

if strcmp(choice, 'Existing file...')
    % Safety net for platforms whose dialog accepts any typed name
    if ~isfile(selectedFile)
        errordlg({'The file does not exist:', selectedFile}, ...
            'File not found', 'modal');
        set(src, 'Checked', 'off');
        obj.GelDataObj.CollectDataToFile = false;
        return
    end
else
    % The user has confirmed "Replace?": make it true by truncating the file
    fid = fopen(selectedFile, 'w');
    if fid == -1
        errordlg({'Unable to create the file:', selectedFile}, ...
            'File access error', 'modal');
        set(src, 'Checked', 'off');
        obj.GelDataObj.CollectDataToFile = false;
        return
    end
    fclose(fid);
end

set(src, 'Checked', 'on');
obj.GelDataObj.CollectDataToFile = true;
obj.GelDataObj.FileToCollectDataTo = selectedFile;
end
