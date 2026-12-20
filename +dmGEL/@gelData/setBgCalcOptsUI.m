function setBgCalcOptsUI(obj)
names.NAME = 'BackGround Calculator';
names.OPTS_HEADER = 'multipliers';
names.LEFT = 'xMult'; %x
names.LEFT_SUFFIX = ' (for width)';
names.RIGHT = 'yMult'; %y
names.RIGHT_SUFFIX = ' (for height)';
% Construct and adjust the UI:
setUIobj = dmGEL.settingsUI1(names);
setUIobj.DefaultFcn = dmGEL.Constants.DefaultBGcalcFcn; % Must be set BEFORE setUIobj.Fcn !
setUIobj.DefaultFcnArgs = dmGEL.Constants.DefaultBGcalcFcnArgs; % {[xMult, yMult]}
setUIobj.Fcn = obj.BGcalcFcn;
setUIobj.FcnArgs = obj.BGcalcFcnArgs;
setUIobj.VerifyDefaultFcnArgsFcn = @(x) verifyDefaultFcnArgs(x);
setUIobj.LEFT_ARG_IDX = 1; %{[xMult, yMult]}
setUIobj.LEFTRIGHT_Txt_width = 80; % Default is 70; Enlarged here for suffixes.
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
        obj.BGcalcFcn = setUIobj.Fcn;
        obj.BGcalcFcnArgs = setUIobj.FcnArgs;
        % Close the modal dialog window
        delete(setUIobj.hFig);
    end
% -------------------------------------------------------------------------
% Help String for default fcn
defautFcnlHelpString  = {...
    'The default background calculator function (dmGEL.bgRectImopen) is ';
    'based on a morphological image opening algorithm. For this to work, ';
    'a rectangular region of the gel image is required. This region must ';
    'simultaneously be "xMult" times wider than the widest band on the ';
    'gel AND "yMult" times taller than the highest band. ';
    'Typically, the largest band is both the widest and the tallest, so ';
    'select it to calculate and subtract the image background. ';
    'If the widest band and the tallest band are different bands, select ';
    'any region on the image that has the same width as the widest band ';
    'and the same height as the tallest band, then use this selection for ';
    'background calculation.';
    '';
    '* You can adjust the values of "xMult" and "yMult" here. Commonly, ';
    'the best results are achieved when both are set to 1.2, which is ';
    'therefore the default preset. In some cases, other values may be ';
    'more reliable. Typically — though not always — both "xMult" and ';
    '"yMult" should be between 1 and 2.'
    };

% Help String for custom fcn
customFcnlHelpString = {...
    '\bf * Specify your own custom function to calculate background. *\rm'; 
    'The function must be specified either as an unquoted string (character ';
    'vector) representing the function''s name, or as an anonymous function ';
    '(starting with the "@" symbol). The input to this field will then be ';
    'processed by the "str2func" MATLAB function to construct an executable ';
    'function handle. The function must return only the calculated image ';
    'background.';
    'The first input argument of the function (Arg1) must be the image ';
    'whose background is to be calculated. The second input argument (Arg2) ';
    'must be a selected region represented by the pixel coordinates of ';
    'a polygon''s vertices.';
    '';
    '\bf * Additional arguments for the custom function * \rm';
    'Specify any additional arguments for your function as a cell array '; 
    'in the same order as they appear in the function call, as follows: ';
    '\{Arg3, Arg4, Arg5\}, etc. Each ArgN can be of any valid data type. ';
    'The input to this field will then be processed by the "eval" MATLAB ';
    'function, and the result is expected to be a single valid cell array. ';
    'Here is an example of the correct format: ';
    '\{''StrParam'', ''StrVal'', 7, [1, 2; 3, 4]\}';
    'Enter the cell array in the exact same way as in the MATLAB Workspace ';
    '— that is, without leading or trailing quotation marks. ';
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
function tf = verifyDefaultFcnArgs(x)
tf = isscalar(x) && isnumeric(x) && isreal(x);
if ~tf, return; end
tf = isfinite(x) && x > 0;
end