function uictrls = makeSettingsUI1(names)
% # <NAME> Settings
%
% * Use default <NAME> function ('radiobutton')<--->  |Help|
%   Set up <OPTS_HEADER>:<--->
%   <LEFT>: |<'edit'>|   <RIGHT>: |<'edit'>|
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
    names.RIGHT = '<RIGHT>';
end
figName = sprintf('%s Settings', names.NAME);
useDfltRB_Str = sprintf('Use default %s function', names.NAME);
setUp_OPTS_HEADER_Str = sprintf('Set up %s:', names.OPTS_HEADER);
LEFT_Txt_Str = sprintf('%s: ', names.LEFT);
RIGHT_Txt_Str = sprintf('%s: ', names.RIGHT);
useSameCkb_Str = sprintf(' Use same %s and %s values', names.LEFT, names.RIGHT);
useDfltCkb_Str = sprintf(' Use default %s', names.OPTS_HEADER);
useCustomRB_Str = sprintf('Use custom %s function', names.NAME);

%% Set up the ui sizing: -------------------------------------------------
%   *** HORIZONTAL: ***
h_brdr = 10; %30;  % Horizontal border: left of radiobuttons (left-most uicontrols) and min dist from right of the fig
OPTS_HEADER_lshift = 20; % shift for 'Set up <OPTS_HEADER>:' 'text' relative to rb-s.
LEFT_lshift = 5; %10; %0; % horiz shift for <LEFT> 'text' relative to the above 'text'
Use_Chkb_lshift = 20; %30; %0; % horiz shift for 'Use ...' 'checkbox'-es relative to the above 'text'
btn_w = 70;       % width of |Apply|, |Cancel|, |Help| 'pushbutton'-s, <LEFT> and <RIGHT> 'text'-s and their 'edit'-s
LEFT_RIGHT_h_dist = 15; %30; % horizont dist <LEFT> <--> <RIGHT> and radiobutton <---> |Help|
Txt_Edt_h_dist = 2; % horizont dist Txt <--> Edt for both <LEFT> and <RIGHT>
applyBtn_l = 100; % left for |Apply| and right for |Cancel| 'pushbutton'-s
% Minimal alowed FIGURE'S WIDTH:
min_f_w = 410; %540;
% ---------------> CALCULATED: CONSTANT
% Left of 'Set up <OPTS_HEADER>' and other headers 'text': "Use custom..."
% and "Specify additional..."
hdrTxt_l = h_brdr + OPTS_HEADER_lshift;
% x/y-Mult-Txt/Edt left and width:
LEFT_Txt_l = hdrTxt_l + LEFT_lshift; % LEFT 'text' left
LEFT_Edt_l = LEFT_Txt_l + btn_w + Txt_Edt_h_dist;
RIGHT_Txt_l = LEFT_Edt_l + btn_w + LEFT_RIGHT_h_dist;
RIGHT_Edt_l = RIGHT_Txt_l + btn_w + Txt_Edt_h_dist;
% 'Use ...' 'checkbox'-s left:
Use_Chkb_l = LEFT_Txt_l + Use_Chkb_lshift;
%          ---------------------------------------------
%   *** VERTICAL (from TOP): ***
uictl_vDist = 10; % vertical distance between uicontrols
rb_ckb_h = 20;  % height of checkboxes and radiobuttons
btn_edt_h = 30; % height of btns and edts
% vDist between 'Set up <OPTS_HEADER>:' 'text' and <LEFT>/<RIGHT> Edt-s:
LEFT_Edt_top_vDist = 2;
% Vertical shift for 'Use ...' 'checkbox'-es; 
% to add to vDist relative to top-laying and to bottom-laying uicontrols: 
ckbUse_vshift = 0;
% Vertical shift to add to vDist between logical parts of the UI:
% before 'Use custom...' 'radiobutton' and befor 'Apply'/'Cancel' buttons: 
top_bot_vshift = 0;
% ---------------> CALCULATED:
% DEFAULT FCN PART:
useDfltRB_t = uictl_vDist; % top of 'Use default...' 'radiobutton'
OPTS_HEADER_t = useDfltRB_t + rb_ckb_h + uictl_vDist; % top of 'Set up <OPTS_HEADER>:' 'text'
% Top of <LEFT>/<RIGHT>-Txt/Edt
LEFT_Edt_t = OPTS_HEADER_t + rb_ckb_h + LEFT_Edt_top_vDist;
LEFT_Txt_t = LEFT_Edt_t + btn_edt_h - rb_ckb_h - 2;
% "Use..." 'checkbox'-s:
useSameCkb_t = LEFT_Edt_t + btn_edt_h + uictl_vDist + ckbUse_vshift; % 'Use same...' ckb top
useDfltCkb_t = useSameCkb_t + rb_ckb_h + uictl_vDist; % 'Use default...' ckb top
% CUSTOM FCN PART:
% top of 'Use custom...' 'radiobutton':
useCustomRB_t = useDfltCkb_t + rb_ckb_h + uictl_vDist + ckbUse_vshift + top_bot_vshift; 
usrFcnTxt_t = useCustomRB_t + rb_ckb_h + uictl_vDist; % top of 'Specify your function:' 'text'
usrFcnEdt_t = usrFcnTxt_t + rb_ckb_h + LEFT_Edt_top_vDist; % top of the corresponding 'edit'
usrFcnArgsTxt_t = usrFcnEdt_t + btn_edt_h + uictl_vDist; % top of user's fcn args 'text'
usrFcnArgsEdt_t = usrFcnArgsTxt_t + rb_ckb_h + LEFT_Edt_top_vDist; % top of the corresponding 'edit'
% Apply / Cancel BUTTONS PART 
% top and bottom of 'Apply' and 'Cancel' btns:
btn_t = usrFcnArgsEdt_t + btn_edt_h + uictl_vDist + top_bot_vshift; 
btn_b = uictl_vDist;
% Minial alowed FIGURE's HEIGHT:
min_f_h = btn_t + btn_edt_h + btn_b;

%% Construct the ui ------------------------------------------------------
% Prepare figure's Position
f_l = 500;
f_b = 500;
fPos = [f_l, f_b, min_f_w, min_f_h];

% Create the modal dialog window
fig = figure('Name', figName, ... 
    'WindowStyle', 'modal', ...
    'Units', 'pixels',...
    'Position', fPos, ...
    'DefaultUicontrolUnits', 'pixels', ...
    'IntegerHandle', 'off', ...
    'NumberTitle', 'off', ...
    'Resize', 'on', ...
    'Visible', 'off');

% 'Use default...' radiobutton
useDfltRB = uicontrol('Parent', fig, ... 
    'Style', 'radiobutton', ...
    'String', useDfltRB_Str, ...
    'HorizontalAlignment', 'left', ...
    'FontWeight', 'bold', ...
    'Units', 'pixels', ... 
    'Value', true, ...
    'Tag', 'use_default_fcn');

% Help button for 'Use default...'
helpDefaultBtn = uicontrol('Parent', fig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Help');

% Set up <OPTS_HEADER>
setUp_OPTS_HEADER_Txt = uicontrol('Parent', fig, ... 
    'Style', 'text', ...
    'String', setUp_OPTS_HEADER_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');

% <LEFT>/<RIGHT>-Txt/Edt
LEFT_Txt = uicontrol('Parent', fig, ... 
    'Style', 'text', ...
    'String', LEFT_Txt_Str, ...
    'HorizontalAlignment', 'right', ...
    'Units', 'pixels');
LEFT_Edt = uicontrol('Parent', fig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... % set to its default from the class obj <------------ !!!
    'HorizontalAlignment', 'left');
RIGHT_Txt = uicontrol('Parent', fig, ... 
    'Style', 'text', ...
    'String', RIGHT_Txt_Str, ...
    'HorizontalAlignment', 'right', ...
    'Units', 'pixels');
RIGHT_Edt = uicontrol('Parent', fig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... % set to its default from the class obj <------------ !!!
    'HorizontalAlignment', 'left');

% 'Use same ...' and 'Use default ...' 'checkbox'-es
useSameCkb = uicontrol('Parent', fig, ...
    'Style', 'checkbox', ...
    'String', useSameCkb_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels', ...
    'Value', false);
useDfltCkb = uicontrol('Parent', fig, ...
    'Style', 'checkbox', ...
    'String', useDfltCkb_Str, ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels', ...
    'Value', false);
%             ----------------------------------------

% 'Use custom ...' radiobutton
useCustomRB = uicontrol('Parent', fig, ... 
    'Style', 'radiobutton', ...
    'String', useCustomRB_Str, ...
    'HorizontalAlignment', 'left', ...
    'FontWeight', 'bold', ...
    'Units', 'pixels', ...
    'Value', false, ...
    'Tag', 'use_custom_fcn');

% Help button for 'Use custom ...'
helpCustomBtn = uicontrol('Parent', fig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Help');

% 'Specify your function:' 'text' and 'edit' 
usrFcnTxt = uicontrol('Parent', fig, ... 
    'Style', 'text', ...
    'String', 'Specify your function:', ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');
usrFcnEdt = uicontrol('Parent', fig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ...
    'BackgroundColor', 'w', ... 
    'String', '', ... 
    'HorizontalAlignment', 'left');

% 'Specify additional arguments to your function:' 'text' and 'edit'
usrFcnArgsTxt = uicontrol('Parent', fig, ... 
    'Style', 'text', ...
    'String', 'Specify additional arguments to your function:', ...
    'HorizontalAlignment', 'left', ...
    'Units', 'pixels');
usrFcnArgsEdt = uicontrol('Parent', fig, ...
    'Style', 'edit', ...
    'Units', 'pixels', ... 
    'BackgroundColor', 'w', ... 
    'String', '', ... 
    'HorizontalAlignment', 'left');
%             ----------------------------------------

% Apply and Cancel buttons
applyBtn = uicontrol('Parent', fig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Apply');
cancelBtn = uicontrol('Parent', fig, ...
    'Style', 'pushbutton', ...
    'Units', 'pixels', ...
    'String', 'Cancel');

% Set up uicontrols' Positions
layoutUI;
% Set up figure's 'ResizeFcn'
set(fig, 'ResizeFcn', @(~, ~) layoutUI);

%% Prepare output --------------------------------------------------------
if nargout > 0
    uictrls.fig = fig;
    uictrls.useDfltRB = useDfltRB;
    uictrls.helpDefaultBtn = helpDefaultBtn;
    uictrls.setUp_OPTS_HEADER_Txt = setUp_OPTS_HEADER_Txt;
    uictrls.LEFT_Txt = LEFT_Txt;
    uictrls.LEFT_Edt = LEFT_Edt; 
    uictrls.RIGHT_Txt = RIGHT_Txt;
    uictrls.RIGHT_Edt = RIGHT_Edt;
    uictrls.useSameCkb = useSameCkb;
    uictrls.useDfltCkb = useDfltCkb;
    uictrls.useCustomRB = useCustomRB;
    uictrls.helpCustomBtn = helpCustomBtn; 
    uictrls.usrFcnTxt = usrFcnTxt;
    uictrls.usrFcnEdt = usrFcnEdt;
    uictrls.usrFcnArgsTxt = usrFcnArgsTxt;
    uictrls.usrFcnArgsEdt = usrFcnArgsEdt;
    uictrls.applyBtn = applyBtn;
    uictrls.cancelBtn = cancelBtn;
else
    set(fig, 'Visible', 'on');
end

%% layoutUI function -----------------------------------------------------
    function layoutUI
        %fPos = [f_l, f_b, min_f_w, min_f_h];
        f_pos = get(fig, 'Position');
        f_w = f_pos(3);
        f_h = f_pos(4);
        if f_w < min_f_w
            f_w = min_f_w;
        end
        if f_h < min_f_h
            f_h = min_f_h;
        end

        %% *** HORIZONTAL SIZING: EXTENSIBLE
        % radiobuttons' width: <--->
        rb_w = f_w - 2*h_brdr - btn_w - LEFT_RIGHT_h_dist;
        % |Help| button left: <--->
        helpBtn_l = h_brdr + rb_w + LEFT_RIGHT_h_dist; 
        % Width of headers 'text': 'Set up <OPTS_HEADER>', 
        % "Specify your function", "Specify additional...": <--->
        hdrTxt_w = f_w - hdrTxt_l - h_brdr; 
        % 'Use ...' 'checkbox'-s width: <--->
        Use_Chkb_w = f_w - Use_Chkb_l - h_brdr;
        % |Cancel| left: <--->
        cancelBtn_l = f_w - applyBtn_l - btn_w;        
        %      ---------------------------------------------
        %% *** POSITION VECTORS:
        % 'Use default...' 'radiobutton':
        useDfltRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [h_brdr, useDfltRB_t, rb_w, rb_ckb_h], f_h);
        % Help button for Default Fcn:
        helpDefaultBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [helpBtn_l, useDfltRB_t, btn_w, btn_edt_h], f_h);
        % 'Set up <OPTS_HEADER>:' 'text'
        OPTS_HEADER_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, OPTS_HEADER_t, hdrTxt_w, rb_ckb_h], f_h); 
        % <LEFT>/<RIGHT> Txt/Edt:
        LEFT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [LEFT_Txt_l, LEFT_Txt_t, btn_w, rb_ckb_h], f_h);
        LEFT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [LEFT_Edt_l, LEFT_Edt_t, btn_w, btn_edt_h], f_h);
        RIGHT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [RIGHT_Txt_l, LEFT_Txt_t, btn_w, rb_ckb_h], f_h);
        RIGHT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [RIGHT_Edt_l, LEFT_Edt_t, btn_w, btn_edt_h], f_h);
        % 'Use same xMult...' ckb:
        useSameCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Use_Chkb_l, useSameCkb_t, Use_Chkb_w, rb_ckb_h], f_h); 
        % 'Use default...' ckb:
        useDfltCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [Use_Chkb_l, useDfltCkb_t, Use_Chkb_w, rb_ckb_h], f_h);
        %      ----------------------------------------
        % 'Use custom...' 'radiobutton':
        useCustomRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [h_brdr, useCustomRB_t, rb_w, rb_ckb_h], f_h);
        % Help button for Custom Fcn:
        helpCustomBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [helpBtn_l, useCustomRB_t, btn_w, btn_edt_h], f_h);
        % 'Specify your function:' 'text':
        usrFcnTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnTxt_t, hdrTxt_w, rb_ckb_h], f_h);
        % 'Specify your function:' 'edit':
        usrFcnEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnEdt_t, hdrTxt_w, btn_edt_h], f_h);
        % '... additional arguments ...' 'text':
        usrFcnArgsTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnArgsTxt_t, hdrTxt_w, rb_ckb_h], f_h);
        % '... additional arguments ...' 'edit':
        usrFcnArgsEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
            [hdrTxt_l, usrFcnArgsEdt_t, hdrTxt_w, btn_edt_h], f_h);
        %      ----------------------------------------
        % Apply and Cancel buttons:
        applyBtn_pos = [applyBtn_l, btn_b, btn_w, btn_edt_h];
        cancelBtn_pos = [cancelBtn_l, btn_b, btn_w, btn_edt_h];
        
        %% *** UPDATE UICONTROLS' POSITIONS:
        % 'Use default...' radiobutton:
        set(useDfltRB, 'Position', useDfltRB_pos); 
        % Help button for 'Use default...':
        set(helpDefaultBtn, 'Position', helpDefaultBtn_pos);
        % 'Set up <OPTS_HEADER>':
        set(setUp_OPTS_HEADER_Txt, 'Position', OPTS_HEADER_pos);
        % <LEFT>/<RIGHT>-Txt/Edt:
        set(LEFT_Txt, 'Position', LEFT_Txt_pos);
        set(LEFT_Edt, 'Position', LEFT_Edt_pos); 
        set(RIGHT_Txt, 'Position', RIGHT_Txt_pos);
        set(RIGHT_Edt, 'Position', RIGHT_Edt_pos);
        % 'Use same ...' and 'Use default ...' 'checkbox'-es:
        set(useSameCkb, 'Position', useSameCkb_pos);
        set(useDfltCkb, 'Position', useDfltCkb_pos);
        %  ----------------------------------------
        % 'Use custom ...' radiobutton:
        set(useCustomRB, 'Position', useCustomRB_pos);
        % Help button for 'Use custom ...':
        set(helpCustomBtn, 'Position', helpCustomBtn_pos);
        % 'Specify your function:' 'text' and 'edit': 
        set(usrFcnTxt, 'Position', usrFcnTxt_pos);
        set(usrFcnEdt, 'Position', usrFcnEdt_pos);
        % 'Specify additional arguments ...': 'text' and 'edit':
        set(usrFcnArgsTxt, 'Position', usrFcnArgsTxt_pos);
        set(usrFcnArgsEdt, 'Position', usrFcnArgsEdt_pos);
       %   ----------------------------------------
       % Apply and Cancel buttons:
       set(applyBtn, 'Position', applyBtn_pos);
       set(cancelBtn, 'Position', cancelBtn_pos);
    end
end