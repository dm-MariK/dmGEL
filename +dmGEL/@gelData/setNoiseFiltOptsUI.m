function setNoiseFiltOptsUI(obj)
names.NAME = 'Noise Filter';
names.OPTS_HEADER = 'pixel''s neighborhood size';
names.LEFT = 'Width'; %x
names.LEFT_SUFFIX = '';
names.RIGHT = 'Height'; %y
names.RIGHT_SUFFIX = '';
% Construct and adjust the UI:
setUIobj = dmGEL.settingsUI1(names);
setUIobj.DefaultFcn = dmGEL.Constants.DefaultFiltFcn; % Must be set BEFORE setUIobj.Fcn !
setUIobj.DefaultFcnArgs = dmGEL.Constants.DefaultFiltFcnArgs;
setUIobj.Fcn = obj.FiltFcn;
setUIobj.FcnArgs = obj.FiltFcnArgs;
setUIobj.VerifyDefaultFcnArgsFcn = @(x) verifyDefaultFcnArgs(x);
setUIobj.LEFT_ARG_IDX = 2; %{[y, x]}
setUIobj.initUI;
% Set buttons' callbacks:
set(setUIobj.hApplyBtn, 'Callback', @applyBtnPushed);
set(setUIobj.hHelpDefaultBtn, 'Callback', @helpDefaultBtnPushed);
set(setUIobj.hHelpCustomBtn, 'Callback', @helpCustomBtnPushed);

% Update this modal UI position using main UI position:
try
    hMainUI = obj.Hgelui.hFig;
    set(hMainUI, 'Units', 'pixels');
    mainUI_pos = get(hMainUI, 'Position');
    set(setUIobj.hFig, 'Units', 'pixels');
    thisUI_pos = get(setUIobj.hFig, 'Position'); %[l, b, w, h]
    thisUI_pos = dmGEL.dmAUX.bestModalFigPos(thisUI_pos(3), thisUI_pos(4), mainUI_pos);
    set(setUIobj.hFig, 'Position', thisUI_pos);
catch
    % Do nothing; just keep original modal UI position.
end

% Make the UI visible:
set(setUIobj.hFig, 'Visible', 'on');

% Apply button Callback
    function applyBtnPushed(~, ~)
        % for debug propose ...
        if dmGEL.Constants.DebugMode
            disp(' -------------------------------------------------------- ')
            fprintf(' *** %s ***\n', names.NAME)
            disp('Default Fcn and Args:')
            disp(setUIobj.DefaultFcn);
            disp(setUIobj.DefaultFcnArgs);
            disp('* -------------------- *')
            disp('Fcn and Args to be set:')
            disp(setUIobj.Fcn);
            disp(setUIobj.FcnArgs);
            disp(' -------------------------------------------------------- ')
        end
        % Set the obj's properties
        obj.FiltFcn = setUIobj.Fcn;
        obj.FiltFcnArgs = setUIobj.FcnArgs;
        % Close the modal dialog window
        delete(setUIobj.hFig);
    end
% -------------------------------------------------------------------------
% Help String for default fcn
defautFcnlHelpString  = {...
    'The default noise filtering function is "J = medfilt2(I, [Y X])" from'; ... 
    'the MATLAB Image Processing Toolbox. It performs two-dimensional median'; ...
    'filtering on the input image "I". Each pixel in the output image "J"'; ...
    'contains the median value of the Y-by-X neighborhood around the'; ... 
    'corresponding pixel in "I".'; ...
    ''; ...
    '* You can adjust the neighborhood Width ("X") and Height ("Y") here.'    
    };

% Help String for custom fcn
customFcnlHelpString = {...
    '\bf * Specify your own custom function that performs noise filtering. * ';
    '\rmThe function must be specified either as an unquoted string (character '
    'vector) representing the function''s name, or as an anonymous function ';
    '(starting with the "@" symbol). The input to this field will then be ';
    'processed by the "str2func" MATLAB function to construct an executable ';
    'function handle. The function must return only the filtered image. ';
    'The first input argument of the function (Arg1) must be the image to be ';
    'filtered.';
    '';
    '\bf * Additional arguments for the custom function * \rm';
    'Specify any additional arguments for your function as a cell array '; 
    'in the same order as they appear in the function call, as follows: ';
    '\{Arg2, Arg3, Arg4\}, etc. Each ArgN can be of any valid data type. ';
    'The input to this field will then be processed by the "eval" MATLAB ';
    'function, and the result is expected to be a single valid cell array.';
    'Here is an example of the correct format:';
    '\{''StrParam'', ''StrVal'', 7, [1, 2; 3, 4]\}';
    'Enter the cell array in the exact same way as in the MATLAB Workspace ';
    '— that is, without leading or trailing quotation marks.';
    'If no additional arguments are required, simply leave this field empty.'
    };

% Callback for default fcn Help button
    function helpDefaultBtnPushed(~, ~)
        delete(setUIobj.hHelpDefaultFig);
        setUIobj.hHelpDefaultFig = ... 
            dmGEL.dmAUX.helpdlgWithCopyOption(defautFcnlHelpString, ...
            sprintf('Default %s Help', names.NAME));
        set(setUIobj.hHelpDefaultFig, 'WindowStyle', 'normal');
        set(setUIobj.hHelpDefaultFig, 'Visible', 'on');
    end
% Callback for custom fcn Help button
    function helpCustomBtnPushed(~, ~)
        delete(setUIobj.hHelpCustomFig);
        setUIobj.hHelpCustomFig = ...
            dmGEL.dmAUX.helpdlgWithCopyOption(customFcnlHelpString, ...
            sprintf('Custom %s Help', names.NAME), 'tex');
        set(setUIobj.hHelpCustomFig, 'WindowStyle', 'normal');
        set(setUIobj.hHelpCustomFig, 'Visible', 'on');
    end
end
% -------------------------------------------------------------------------
%% Function to verify DefaultFcnArgs
% Allowed values are:
% * scalars
% * finite
% * positive
% * integer
function tf = verifyDefaultFcnArgs(x)
tf = isscalar(x) && isnumeric(x) && isreal(x);
if ~tf, return; end
tf = isfinite(x) && x > 0 && x == round(x);
end