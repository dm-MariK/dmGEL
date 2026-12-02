function doProceed = checkSaveSession(obj)
doProceed = false;
if obj.GelDataObj.IsSaved
    doProceed = true;
    return
else
    % Create the modal dialog with 'Yes', 'No', and 'Cancel' choices
    prompt = {...
        'The Session contains unsaved data.', ...
        'Would you like to save this session before continue?', ...
        '(Press "Cancel" if you do not want to proceed.)'}; % 'Do you want to proceed?'
    header = 'Save Session and proceed?';
    choice = questdlg(prompt, header, ...
        'Save', 'Do Not Save', 'Cancel', 'Cancel');
    
    % Handle the user's choice
    switch choice
        case 'Save'
            if dmGEL.Constants.DebugMode
                disp('User selected "Save"');
            end
            doProceed = obj.saveSession;
        case 'Do Not Save'
            if dmGEL.Constants.DebugMode
                disp('User selected "Do Not Save"');
            end
            doProceed = true;
            if dmGEL.Constants.DebugMode
                disp(' ++ gelui : checkSaveSession : doProceed:');
                disp(doProceed)
            end
        case 'Cancel'
            if dmGEL.Constants.DebugMode
                disp('User selected "Cancel"');
            end
            doProceed = false;
    end
end
end
