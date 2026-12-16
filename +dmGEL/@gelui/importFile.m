function importFile(obj)
if dmGEL.Constants.DebugMode
    disp('File -> Import Image -> From file');
end

doProceed = obj.checkSaveSession;
if ~ doProceed
    return
end

% Define the filter options
filters = {'*.tiff;*.tif;*.jpg;*.jpeg;*.png;*.bmp', 'Image Files (*.tiff, *.tif, *.jpg, *.jpeg, *.png, *.bmp)'; ...
           '*.*', 'All Files (*.*)'};

% Open the file selection dialog
[fileName, filePath] = uigetfile(filters, 'Select an Image File');

% Check if the user made a selection
if isequal(fileName, 0)
    if dmGEL.Constants.DebugMode
        disp('User canceled the file selection.');
    end
    return
else
    selectedFile = fullfile(filePath, fileName);
    try
        [K, I] = dmGEL.imFile2Gray8(selectedFile);
    catch ME
        errordlg(ME.message, 'Import error', 'modal');
        return
    end
    obj.importImg(I, fileName, selectedFile, K);
    %
    if dmGEL.Constants.DebugMode
        disp(['User selected: ', selectedFile]);
    end
end

end
