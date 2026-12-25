function loadSavedData(obj, s)
% Method to load saved class data from struct.
% This is to prevent loadobj() method from being called recursively.
% The object will be constructed on load.
%
% An object is considered minimally internally consistent if 2 conditions
% are met: 
% 1) `FiltFcn` and `BGcalcFcn` are NOT empty;
% 2) If `GrayScaledImg` is not empty, then `OriginalImage` must also be NOT
% empty.
%
%  * "Incorrect" `FilteredImg` and `ImgBackGround` will be discarded at the
%  loading stage, because are loaded after `GrayScaledImg` via a try-catch
%  block. 
%  * Checking `FiltFcn` and `BGcalcFcn` in the loaded `struct`: if the
%  function is missing or "wrong", its arguments are also not loaded from
%  the `struct`; fall back to Default for the function itself and its
%  arguments - Default is taken from `dmGEL.Constants`. 
%  * There must always be `OriginalImage` if `GrayScaledImg` is not empty. 
%  If it is missing, take a copy of `GrayScaledImg`.  
%  * If `OriginalImage` exists and `GrayScaledImg` is empty, then recreate
%  `GrayScaledImg` from the existing `OriginalImage`. 

if dmGEL.Constants.DebugMode
    disp('-------------------------------------------------------');
    disp('gelDATA : loadSavedData() method is called');
    disp('------------------------------------------');
end

if ~isfield(s, 'CLASS') || ~isequal(s.CLASS, dmGEL.gelData.CLASS)
    error('dmGEL.gelData : loadSavedData() : \n%s\n%s', ...
        'Wrong input data.', ...
        'This is NOT saved gelData Object.');
end
if ~isfield(s, 'DATA_VERSION') && ~isnumeric(s.DATA_VERSION) && ... 
        ~isscalar(s.DATA_VERSION) 
    error('dmGEL.gelData : loadSavedData() : \n%s', ...
        'Unrecognized input data: field DATA_VERSION is absent or wrong.');
end

if dmGEL.Constants.DebugMode
    disp('DATA_VERSION is:');
    disp(s.DATA_VERSION);
end

% Verify the DATA_VERSION
if ~any((s.DATA_VERSION == [1, 1.1, 1.2]))
    error('dmGEL.gelData : loadSavedData() : \n%s%s', ...
        'Unrecognized DATA_VERSION: ', num2str(s.DATA_VERSION));
end

% Clear images from the object and reset other data.
obj.clearImages;
obj.CollectDataToFile = false;
obj.FileToCollectDataTo = '';
obj.DispCalcDetails = true;

% Load properties's values for "standard" properties:
if dmGEL.Constants.DebugMode
    disp('Starting to load properties from PROPS2SAVE ...');
end
props2save_v1 = dmGEL.gelData.PROPS2SAVE;
props2save = props2save_v1; % Ver 1, 1.1 and 1.2 share same PROPS2SAVE list
for k = 1:length(props2save)
    if isfield(s, props2save{k})
        try
            obj.(props2save{k}) = s.(props2save{k});
        catch ME
            if dmGEL.Constants.DebugMode
                disp(['Property: ', props2save{k}]);
                disp(ME.message);
            end
        end
    end
end

% Fix possible GrayScaledImg - OriginalImg inconsistency.
if ~isempty(obj.OriginalImg) && ~isempty(obj.GrayScaledImg)
    % Validate OriginalImg format (not its size: GrayScaledImg may be
    % cropped/rotated).
    try
        if dmGEL.Constants.DebugMode
            disp('Both OriginalImg and GrayScaledImg are present.');
            disp('Validate OriginalImg format');
        end
        [~, I] = dmGEL.imArray2Gray8(obj.OriginalImg);
        obj.OriginalImg = I;
    catch ME
        if dmGEL.Constants.DebugMode
            disp('Wrong OriginalImg format:');
            disp(ME.message);
            disp('Copy OriginalImg from GrayScaledImg');
        end
        obj.OriginalImg = obj.GrayScaledImg; % fall back to a copy
    end
elseif isempty(obj.OriginalImg) && ~isempty(obj.GrayScaledImg)
    if dmGEL.Constants.DebugMode
        disp('OriginalImg is empty, copy it from GrayScaledImg');
    end
    obj.OriginalImg = obj.GrayScaledImg;
elseif isempty(obj.GrayScaledImg) && ~isempty(obj.OriginalImg)
    if dmGEL.Constants.DebugMode
        disp('GrayScaledImg is empty, while OriginalImg is not.');
        disp('Try to reconstruct GrayScaledImg from OriginalImg');
    end
    try
        [K, I] = dmGEL.imArray2Gray8(obj.OriginalImg);
        obj.OriginalImg = I;
        obj.GrayScaledImg = K;
    catch ME
        obj.OriginalImg = [];
        obj.GrayScaledImg = [];
        warnStr = {...
            'Could not process the OriginalImg from file:';
            ME.message;
            '';
            'Try to load an image of the supported forman from some image file';
            'or WorkSpace variable using the File menu items. Also you can simply';
            'Clear this Session completely from the File menu and start from scratch.'
            };
        hDlg = warndlg(warnStr, 'Incorrect OriginalImg format', 'modal');
        uiwait(hDlg)
    end
    obj.FilteredImg = [];
    obj.ImgBackGround = [];
end

% Load functions and their arguments:
%
% * Here come differences between versions 1 and 1.1 *
% The update from v 1 to 1.1 is the update of 'BGcalcFcnArgs'
% for 'dmGEL.bgRectImopen' from '{1.2, 1.2}' to '{[1.2 1.2]}'
% (This update is inherited by v 1.2, so this is the unique feature
% of v 1 only.)
% Thus, apply the fix on structure s:
if isequal(s.DATA_VERSION, 1) && isfield(s, 'BGcalcFcn') && ...
        isfield(s, 'BGcalcFcnArgs') && ...
        strcmp(s.BGcalcFcn, 'dmGEL.bgRectImopen')
    if dmGEL.Constants.DebugMode
        disp('* Fix BGcalcFcnArgs for dmGEL.bgRectImopen *');
    end
    try
        bga = eval(s.BGcalcFcnArgs);
        s.BGcalcFcnArgs = ...
                    dmGEL.dmAUX.cellArrayToString({[bga{1} bga{2}]});
    catch ME
        s.BGcalcFcnArgs = '{[1.2 1.2]}'; % keep the v1 string format for loadFcn()
        if dmGEL.Constants.DebugMode
            disp('Error while fixing BGcalcFcnArgs:');
            disp(ME.message);
            disp('Fall back to recommended defaults.')
        end
    end
    if dmGEL.Constants.DebugMode
        %disp('* Fix BGcalcFcnArgs for dmGEL.bgRectImopen *');
        disp('Now BGcalcFcnArgs is:');
        disp(s.BGcalcFcnArgs);
        disp('* ---------------------------------------- *');
    end
end
%
loadFcn('FiltFcn');
loadFcn('BGcalcFcn');

% Call refreshAll() method of Hgelui to make the gelui obj be
% prepared for roiPolygon objecs construction.
obj.Hgelui.refreshAll;
        
% Reconstruct the array of roiPolygon objects:
if dmGEL.Constants.DebugMode
    disp('Starting to reconstruct the array of roiPolygon objects ...');
end
delete(obj.HroiArr);
obj.HroiArr = dmGEL.roiPolygon.empty;
if isfield(s, 'HroiArr')
    rpoCnt = 1;
    for k = 1:length(s.HroiArr)
        try
            position = s.HroiArr(k).Position;
            color = s.HroiArr(k).Color;
            %obj.HroiArr(k) = ...
            obj.HroiArr(rpoCnt) = ...
                dmGEL.roiPolygon(obj.Hgelui, position, color);
            rpoCnt = rpoCnt + 1;
        catch ME
            if dmGEL.Constants.DebugMode
                disp(['Error while loading roiPolygon No: ', num2str(k)]);
                disp(ME.message);
                disp('Skipping it.');
            end
        end
    end
    obj.fixHroiArr;
else
    if dmGEL.Constants.DebugMode
        disp('No roiPolygon objects found. Nothing to reconstruct.');
    end
end

% Just loaded session is always considered to be saved.
obj.IsSaved = true;

% Final debug message
if dmGEL.Constants.DebugMode
    disp('All data is loaded. gelData object is:');
    disp(obj)
    disp('-------------------------------------------------------');
end

    %% function to process FiltFcn and BGcalcFcn
    function loadFcn(fcnName)
        fcnArgsName = [fcnName, 'Args'];
        if dmGEL.Constants.DebugMode
            disp(['Loading ', fcnName, ' and ', fcnArgsName, ' ...']);
        end
        if isfield(s, fcnName)
            try
                obj.(fcnName) = str2func(s.(fcnName));
                % Load functions's args:
                % * Here come differences between versions 1/1.1 and 1.2 *
                % Ver. 1 and 1.1 store FcnArgs as str and requires `eval` usage,
                % while ver. 1.2 stores them 'as is', as cell arrays.
                %if isequal(s.DATA_VERSION, 1.2)
                if s.DATA_VERSION >= 1.2
                    args = s.(fcnArgsName);
                elseif any((s.DATA_VERSION == [1, 1.1]))
                    try
                        args = eval(s.(fcnArgsName));
                    catch
                        args = []; % to force fix-up by fixArgs()
                    end
                end
                args = fixArgs(args, fcnName, fcnArgsName);
                obj.(fcnArgsName) = args;
                if dmGEL.Constants.DebugMode
                    disp('Loaded: ');
                    disp(obj.(fcnName));
                    disp(obj.(fcnArgsName));
                end
            catch localME
                obj.(fcnName) = dmGEL.Constants.(['Default', fcnName]);
                obj.(fcnArgsName) = dmGEL.Constants.(['Default', fcnArgsName]);
                if dmGEL.Constants.DebugMode
                    disp('Error while loading:');
                    disp(localME.message);
                    disp([fcnName, ' and ', fcnArgsName, ' are set to their defaults:']);
                    disp(obj.(fcnName));
                    disp(obj.(fcnArgsName));
                end
            end
        else
            obj.(fcnName) = dmGEL.Constants.(['Default', fcnName]);
            obj.(fcnArgsName) = dmGEL.Constants.(['Default', fcnArgsName]);
            if dmGEL.Constants.DebugMode
                disp([fcnName, ' is not found.']);
                disp([fcnName, ' and ', fcnArgsName, ' are set to their defaults:']);
                disp(obj.(fcnName));
                disp(obj.(fcnArgsName));
            end
        end
    end

    %% function to fix args for FiltFcn and BGcalcFcn
    function args = fixArgs(args, fcnName, fcnArgsName)
        if ~iscell(args)
            % At this stage, either obj.(fcnName) is already correct
            % or code has already fall in try block earlier and never reach
            % this verification.
            if isequal(obj.(fcnName), dmGEL.Constants.(['Default', fcnName]))
                args = dmGEL.Constants.(['Default', fcnArgsName]);
                warn_str = {...
                    [fcnArgsName, ' is not a cell array.']; 
                    ['It is reset to Default', fcnArgsName, '.'];
                    'You can fix it manually later in the Settings menu.'
                    };
                hDlg = warndlg(warn_str, ['Wrong ', fcnArgsName, ' format'], ...
                    'modal');
                uiwait(hDlg)
            else
                args = {};
                warn_str = {...
                    [fcnArgsName, ' is not a cell array.']; 
                    'It is reset to {} (empty cell array).';
                    'You should fix it manually in the Settings menu for your function.' ...
                    };
                hDlg = warndlg(warn_str, ['Wrong ', fcnArgsName, ' format'], ...
                    'modal');
                uiwait(hDlg)
            end
        end
    end

end