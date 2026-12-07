function uictrls = makeSettingsUI1(names)
% # <NAME> Settings
%
% * Use default <NAME> function ('radiobutton')<--->  |Help|
%   Set up <OPTS_HEADER>:<--->
%   <LEFT><LEFT_SUFFIX>: |<'edit'>|   <RIGHT><RIGHT_SUFFIX>: |<'edit'>|
%   + Use same <LEFT> and <RIGHT> values ('checkbox')<--->
%   + Use default <OPTS_HEADER>   ('checkbox')<--->
%   
% * Use custom <NAME> function ('radiobutton')<--->   |Help|
%   Specify your function:<--->
%   |<'edit'>|<--->
%   Specify additional arguments to your function:<--->
%   |<'edit'>|<--->(this means resizeble) 
% 
%       |Apply|                 |Cancel| (sticked to bottom, all other sticked to top)
%
%% Parse the input -------------------------------------------------------
if nargin == 0
    names.NAME = '<NAME>';
    names.OPTS_HEADER = '<OPTS_HEADER>';
    names.LEFT = '<LEFT>';
    names.LEFT_SUFFIX = '';
    names.RIGHT = '<RIGHT>';
    names.RIGHT_SUFFIX = '';
end
FigName = sprintf('%s Settings', names.NAME);
UseDfltRB_Str = sprintf('Use default %s function', names.NAME);
SetUp_OPTS_HEADER_Str = sprintf('Set up %s:', names.OPTS_HEADER);
LEFT_Txt_Str = sprintf('%s%s: ', names.LEFT, names.LEFT_SUFFIX);
RIGHT_Txt_Str = sprintf('%s%s: ', names.RIGHT, names.RIGHT_SUFFIX);
UseSameCkb_Str = sprintf(' Use same %s and %s values', names.LEFT, names.RIGHT);
UseDfltCkb_Str = sprintf(' Use default %s', names.OPTS_HEADER);
UseCustomRB_Str = sprintf('Use custom %s function', names.NAME);

%% Set up the ui sizing: -------------------------------------------------
%   *** HORIZONTAL: ***
Uictl_hDist = 10; %30;  % Horizontal border: left of radiobuttons (left-most uicontrols) and min dist from right of the fig
OPTS_HEADER_lShift = 20; % shift for 'Set up <OPTS_HEADER>:' 'text' relative to rb-s.
LEFT_lShift = 5; %10; %0; % horiz shift for <LEFT> 'text' relative to the above 'text'
Use_Chkb_lShift = 20; %30; %0; % horiz shift for 'Use ...' 'checkbox'-es relative to the above 'text'
Btn_width = 70;       % width of |Apply|, |Cancel|, |Help| 'pushbutton'-s, <LEFT> and <RIGHT> 'edit'-s
LEFTRIGHT_Txt_width = 70; % width of <LEFT> and <RIGHT> 'text'-s
LEFT_to_RIGHT_hDist = 15; %30; % horizont dist <LEFT> <--> <RIGHT> and radiobutton <---> |Help|
Txt_Edt_hDist = 2; % horizont dist Txt <--> Edt for both <LEFT> and <RIGHT>
ApplyBtn_left = 100; % left for |Apply| and right for |Cancel| 'pushbutton'-s
% Minimal alowed FIGURE'S WIDTH:
MinFig_width = 410; %540;
% ---------------> CALCULATED: CONSTANT
% Left of 'Set up <OPTS_HEADER>' and other headers 'text': "Use custom..."
% and "Specify additional..."
hdrTxt_l = Uictl_hDist + OPTS_HEADER_lShift;
% x/y-Mult-Txt/Edt left and width:
LEFT_Txt_l = hdrTxt_l + LEFT_lShift; % LEFT 'text' left
LEFT_Edt_l = LEFT_Txt_l + LEFTRIGHT_Txt_width + Txt_Edt_hDist;
RIGHT_Txt_l = LEFT_Edt_l + Btn_width + LEFT_to_RIGHT_hDist;
RIGHT_Edt_l = RIGHT_Txt_l + LEFTRIGHT_Txt_width + Txt_Edt_hDist;
% 'Use ...' 'checkbox'-s left:
Use_Chkb_l = LEFT_Txt_l + Use_Chkb_lShift;
%          ---------------------------------------------
%   *** VERTICAL (from TOP): ***
Uictl_vDist = 10; % vertical distance between uicontrols
Rb_Ckb_height = 20;  % height of checkboxes and radiobuttons
Btn_Edt_height = 30; % height of btns and edts
% vDist between 'Set up <OPTS_HEADER>:' 'text' and <LEFT>/<RIGHT> Edt-s:
LEFTRIGHT_Edt_top_vDist = 2;
% Vertical shift for 'Use ...' 'checkbox'-es; 
% to add to vDist relative to top-laying and to bottom-laying uicontrols: 
CkbUse_vShift = 0;
% Vertical shift to add to vDist between logical parts of the UI:
% before 'Use custom...' 'radiobutton' and befor 'Apply'/'Cancel' buttons: 
Top_Bottom_vShift = 0;
% ---------------> CALCULATED:
% DEFAULT FCN PART:
useDfltRB_t = Uictl_vDist; % top of 'Use default...' 'radiobutton'
OPTS_HEADER_t = useDfltRB_t + Rb_Ckb_height + Uictl_vDist; % top of 'Set up <OPTS_HEADER>:' 'text'
% Top of <LEFT>/<RIGHT>-Txt/Edt
LEFT_Edt_t = OPTS_HEADER_t + Rb_Ckb_height + LEFTRIGHT_Edt_top_vDist;
LEFT_Txt_t = LEFT_Edt_t + Btn_Edt_height - Rb_Ckb_height - 2;
% "Use..." 'checkbox'-s:
useSameCkb_t = LEFT_Edt_t + Btn_Edt_height + Uictl_vDist + CkbUse_vShift; % 'Use same...' ckb top
useDfltCkb_t = useSameCkb_t + Rb_Ckb_height + Uictl_vDist; % 'Use default...' ckb top
% CUSTOM FCN PART:
% top of 'Use custom...' 'radiobutton':
useCustomRB_t = useDfltCkb_t + Rb_Ckb_height + Uictl_vDist + CkbUse_vShift + Top_Bottom_vShift; 
usrFcnTxt_t = useCustomRB_t + Rb_Ckb_height + Uictl_vDist; % top of 'Specify your function:' 'text'
usrFcnEdt_t = usrFcnTxt_t + Rb_Ckb_height + LEFTRIGHT_Edt_top_vDist; % top of the corresponding 'edit'
usrFcnArgsTxt_t = usrFcnEdt_t + Btn_Edt_height + Uictl_vDist; % top of user's fcn args 'text'
usrFcnArgsEdt_t = usrFcnArgsTxt_t + Rb_Ckb_height + LEFTRIGHT_Edt_top_vDist; % top of the corresponding 'edit'
% Apply / Cancel BUTTONS PART 
% top and bottom of 'Apply' and 'Cancel' btns:
btn_t = usrFcnArgsEdt_t + Btn_Edt_height + Uictl_vDist + Top_Bottom_vShift; 
btn_b = Uictl_vDist;
% Minial alowed FIGURE's HEIGHT:
MinFig_height = btn_t + Btn_Edt_height + btn_b;

%% Construct the ui ------------------------------------------------------
% Prepare figure's Position
f_l = 500;
f_b = 500;
fPos = [f_l, f_b, MinFig_width, MinFig_height];

% Create the modal dialog window
hFig = figure('Name', FigName, ... 
    'WindowStyle', 'modal', ...
    'Units', 'pixels',...
    'Position', fPos, ...
    'DefaultUicontrolUnits', 'pixels', ...
    'IntegerHandle', 'off', ...
    'NumberTitle', 'off', ...
    'Resize', 'on', ...
    'Visible', 'off');

% 'Use default...' radiobutton
hUseDfltRB = uicontrol('Parent', hFig, ... 
    'Style', 'radiobutton', ...
    'String', UseDfltRB_Str, ...
    'HorizontalAlignment', 'left', ...
    'FontWeight', 'bold', ...
    'Units', 'pixels', ... 
    'Value', true, ...
    'Tag', 'use_default_fcn');

% Help button for 'Use default...'
hHelpDefaultBtn = uicontrol('Parent', hFig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Help');

% Set up <OPTS_HEADER>
hSetUp_OPTS_HEADER_Txt = uicontrol('Parent', hFig, ... 
    'Style', 'text', ...
    'String', SetUp_OPTS_HEADER_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');

% <LEFT>/<RIGHT>-Txt/Edt
hLEFT_Txt = uicontrol('Parent', hFig, ... 
    'Style', 'text', ...
    'String', LEFT_Txt_Str, ...
    'HorizontalAlignment', 'right', ...
    'Units', 'pixels');
hLEFT_Edt = uicontrol('Parent', hFig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... % set to its default from the class obj <------------ !!!
    'HorizontalAlignment', 'left');
hRIGHT_Txt = uicontrol('Parent', hFig, ... 
    'Style', 'text', ...
    'String', RIGHT_Txt_Str, ...
    'HorizontalAlignment', 'right', ...
    'Units', 'pixels');
hRIGHT_Edt = uicontrol('Parent', hFig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... % set to its default from the class obj <------------ !!!
    'HorizontalAlignment', 'left');

% 'Use same ...' and 'Use default ...' 'checkbox'-es
hUseSameCkb = uicontrol('Parent', hFig, ...
    'Style', 'checkbox', ...
    'String', UseSameCkb_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels', ...
    'Value', false);
hUseDfltCkb = uicontrol('Parent', hFig, ...
    'Style', 'checkbox', ...
    'String', UseDfltCkb_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels', ...
    'Value', false);
%             ----------------------------------------

% 'Use custom ...' radiobutton
hUseCustomRB = uicontrol('Parent', hFig, ... 
    'Style', 'radiobutton', ...
    'String', UseCustomRB_Str, ...
    'HorizontalAlignment', 'left', ...
    'FontWeight', 'bold', ...
    'Units', 'pixels', ...
    'Value', false, ...
    'Tag', 'use_custom_fcn');

% Help button for 'Use custom ...'
hHelpCustomBtn = uicontrol('Parent', hFig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Help');

% 'Specify your function:' 'text' and 'edit' 
hUsrFcnTxt = uicontrol('Parent', hFig, ... 
    'Style', 'text', ...
    'String', 'Specify your function:', ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');
hUsrFcnEdt = uicontrol('Parent', hFig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ...
    'BackgroundColor', 'w', ... 
    'String', '', ... 
    'HorizontalAlignment', 'left');

% 'Specify additional arguments to your function:' 'text' and 'edit'
hUsrFcnArgsTxt = uicontrol('Parent', hFig, ... 
    'Style', 'text', ...
    'String', 'Specify additional arguments to your function:', ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');
hUsrFcnArgsEdt = uicontrol('Parent', hFig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... 
    'HorizontalAlignment', 'left');
%             ----------------------------------------

% Apply and Cancel buttons
hApplyBtn = uicontrol('Parent', hFig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Apply');
hCancelBtn = uicontrol('Parent', hFig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Cancel');

% Set up uicontrols' Positions
layoutUI;
% Set up figure's 'ResizeFcn'
set(hFig, 'ResizeFcn', @(~, ~) layoutUI);

%% Prepare output --------------------------------------------------------
if nargout > 0
    uictrls.fig = hFig;
    uictrls.useDfltRB = hUseDfltRB;
    uictrls.helpDefaultBtn = hHelpDefaultBtn;
    uictrls.setUp_OPTS_HEADER_Txt = hSetUp_OPTS_HEADER_Txt;
    uictrls.LEFT_Txt = hLEFT_Txt;
    uictrls.LEFT_Edt = hLEFT_Edt; 
    uictrls.RIGHT_Txt = hRIGHT_Txt;
    uictrls.RIGHT_Edt = hRIGHT_Edt;
    uictrls.useSameCkb = hUseSameCkb;
    uictrls.useDfltCkb = hUseDfltCkb;
    uictrls.useCustomRB = hUseCustomRB;
    uictrls.helpCustomBtn = hHelpCustomBtn; 
    uictrls.usrFcnTxt = hUsrFcnTxt;
    uictrls.usrFcnEdt = hUsrFcnEdt;
    uictrls.usrFcnArgsTxt = hUsrFcnArgsTxt;
    uictrls.usrFcnArgsEdt = hUsrFcnArgsEdt;
    uictrls.applyBtn = hApplyBtn;
    uictrls.cancelBtn = hCancelBtn;
else
    set(hFig, 'Visible', 'on');
end

%% layoutUI function -----------------------------------------------------
    function layoutUI
        %fPos = [f_l, f_b, min_f_w, min_f_h];
        f_pos = get(hFig, 'Position');
        f_w = f_pos(3);
        f_h = f_pos(4);
        if f_w < MinFig_width
            f_w = MinFig_width;
        end
        if f_h < MinFig_height
            f_h = MinFig_height;
        end

        %% *** HORIZONTAL SIZING: EXTENSIBLE
        % radiobuttons' width: <--->
        rb_w = f_w - 2*Uictl_hDist - Btn_width - LEFT_to_RIGHT_hDist;
        % |Help| button left: <--->
        helpBtn_l = Uictl_hDist + rb_w + LEFT_to_RIGHT_hDist; 
        % Width of headers 'text': 'Set up <OPTS_HEADER>', 
        % "Specify your function", "Specify additional...": <--->
        hdrTxt_w = f_w - hdrTxt_l - Uictl_hDist; 
        % 'Use ...' 'checkbox'-s width: <--->
        Use_Chkb_w = f_w - Use_Chkb_l - Uictl_hDist;
        % |Cancel| left: <--->
        cancelBtn_l = f_w - ApplyBtn_left - Btn_width;        
        %      ---------------------------------------------
        %% *** POSITION VECTORS:
        % 'Use default...' 'radiobutton':
        useDfltRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Uictl_hDist, useDfltRB_t, rb_w, Rb_Ckb_height], f_h);
        % Help button for Default Fcn:
        helpDefaultBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [helpBtn_l, useDfltRB_t, Btn_width, Btn_Edt_height], f_h);
        % 'Set up <OPTS_HEADER>:' 'text'
        OPTS_HEADER_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, OPTS_HEADER_t, hdrTxt_w, Rb_Ckb_height], f_h); 
        % <LEFT>/<RIGHT> Txt/Edt:
        LEFT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [LEFT_Txt_l, LEFT_Txt_t, Btn_width, Rb_Ckb_height], f_h);
        LEFT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [LEFT_Edt_l, LEFT_Edt_t, Btn_width, Btn_Edt_height], f_h);
        RIGHT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [RIGHT_Txt_l, LEFT_Txt_t, Btn_width, Rb_Ckb_height], f_h);
        RIGHT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [RIGHT_Edt_l, LEFT_Edt_t, Btn_width, Btn_Edt_height], f_h);
        % 'Use same xMult...' ckb:
        useSameCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Use_Chkb_l, useSameCkb_t, Use_Chkb_w, Rb_Ckb_height], f_h); 
        % 'Use default...' ckb:
        useDfltCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Use_Chkb_l, useDfltCkb_t, Use_Chkb_w, Rb_Ckb_height], f_h);
        %      ----------------------------------------
        % 'Use custom...' 'radiobutton':
        useCustomRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Uictl_hDist, useCustomRB_t, rb_w, Rb_Ckb_height], f_h);
        % Help button for Custom Fcn:
        helpCustomBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [helpBtn_l, useCustomRB_t, Btn_width, Btn_Edt_height], f_h);
        % 'Specify your function:' 'text':
        usrFcnTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnTxt_t, hdrTxt_w, Rb_Ckb_height], f_h);
        % 'Specify your function:' 'edit':
        usrFcnEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnEdt_t, hdrTxt_w, Btn_Edt_height], f_h);
        % '... additional arguments ...' 'text':
        usrFcnArgsTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnArgsTxt_t, hdrTxt_w, Rb_Ckb_height], f_h);
        % '... additional arguments ...' 'edit':
        usrFcnArgsEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnArgsEdt_t, hdrTxt_w, Btn_Edt_height], f_h);
        %      ----------------------------------------
        % Apply and Cancel buttons:
        applyBtn_pos = [ApplyBtn_left, btn_b, Btn_width, Btn_Edt_height];
        cancelBtn_pos = [cancelBtn_l, btn_b, Btn_width, Btn_Edt_height];
        
        %% *** UPDATE UICONTROLS' POSITIONS:
        % 'Use default...' radiobutton:
        set(hUseDfltRB, 'Position', useDfltRB_pos); 
        % Help button for 'Use default...':
        set(hHelpDefaultBtn, 'Position', helpDefaultBtn_pos);
        % 'Set up <OPTS_HEADER>':
        set(hSetUp_OPTS_HEADER_Txt, 'Position', OPTS_HEADER_pos);
        % <LEFT>/<RIGHT>-Txt/Edt:
        set(hLEFT_Txt, 'Position', LEFT_Txt_pos);
        set(hLEFT_Edt, 'Position', LEFT_Edt_pos); 
        set(hRIGHT_Txt, 'Position', RIGHT_Txt_pos);
        set(hRIGHT_Edt, 'Position', RIGHT_Edt_pos);
        % 'Use same ...' and 'Use default ...' 'checkbox'-es:
        set(hUseSameCkb, 'Position', useSameCkb_pos);
        set(hUseDfltCkb, 'Position', useDfltCkb_pos);
        %  ----------------------------------------
        % 'Use custom ...' radiobutton:
        set(hUseCustomRB, 'Position', useCustomRB_pos);
        % Help button for 'Use custom ...':
        set(hHelpCustomBtn, 'Position', helpCustomBtn_pos);
        % 'Specify your function:' 'text' and 'edit': 
        set(hUsrFcnTxt, 'Position', usrFcnTxt_pos);
        set(hUsrFcnEdt, 'Position', usrFcnEdt_pos);
        % 'Specify additional arguments ...': 'text' and 'edit':
        set(hUsrFcnArgsTxt, 'Position', usrFcnArgsTxt_pos);
        set(hUsrFcnArgsEdt, 'Position', usrFcnArgsEdt_pos);
       %   ----------------------------------------
       % Apply and Cancel buttons:
       set(hApplyBtn, 'Position', applyBtn_pos);
       set(hCancelBtn, 'Position', cancelBtn_pos);
    end
end