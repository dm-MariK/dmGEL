% Copyright (c) 2025 Denis I. Markov aka MariK
% < dm DOT marik DOT 230185 AT gmail DOT com >
% < t DOT me / dm_MariK >
% This work is licensed under the Creative Commons Attribution-ShareAlike
% 4.0 International License. 
% ---------------------- UI Layout ----------------------------------------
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
classdef settingsUI1 < matlab.mixin.SetGet
    %% Properties definition 
    properties (Transient)
        %% Sizing 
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
        % --------------------------------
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
        % Minial alowed FIGURE's HEIGHT:
        MinFig_height; % To be calculated by class constructor.
        % ------------------------------------------------------
        %% Uicontrols
        hFig;
        hUseDfltRB;
        hHelpDefaultBtn;
        hSetUp_OPTS_HEADER_Txt;
        hLEFT_Txt;
        hLEFT_Edt; 
        hRIGHT_Txt;
        hRIGHT_Edt;
        hUseSameCkb;
        hUseDfltCkb;
        hUseCustomRB;
        hHelpCustomBtn; 
        hUsrFcnTxt;
        hUsrFcnEdt;
        hUsrFcnArgsTxt;
        hUsrFcnArgsEdt;
        hApplyBtn;
        hCancelBtn;
        % Place-holders for Help figures' windows:
        hHelpDefaultFig;
        hHelpCustomFig;
        % ------------------------------------------------------
        %% Functions and Arguments to be set / updated for dmGEL.gelData
        DefaultFcn;
        DefaultFcnArgs;
        Fcn;
        FcnArgs;
        %% Verifyer DefaultFcnArgs values
        VerifyDefaultFcnArgsFcn = @(x) isscalar(x);
        % ------------------------------------------------------
    end %properties (Transient)
    %% Fcn and FcnArgs set method
    methods
        function set.Fcn(obj, val)
            try
                func2str(val);
                obj.Fcn = val;
            catch
                obj.Fcn = obj.DefaultFcn;
            end
        end
        function set.FcnArgs(obj, val)
            if ~iscell(val)
                obj.FcnArgs = {};
            else
                obj.FcnArgs = val; 
            end
        end
    end %methods
    % ------------------------------------------------------
    %% Indices of <LEFT> and <RIGHT> arguments
    properties (Transient)
        LEFT_ARG_IDX = 1;
    end %properties (Transient)
    properties (Dependent)
        RIGHT_ARG_IDX;
    end %properties (Dependent)
    methods % Get and set methods for RIGHT_ARG_IDX; set method for LEFT_ARG_IDX
        function v = get.RIGHT_ARG_IDX(obj)
            if obj.LEFT_ARG_IDX == 1
                v = 2;
            else
                v = 1;
            end
        end
        function set.RIGHT_ARG_IDX(obj, v)
            if isscalar(v)
                if isequal(v, 1)
                    obj.LEFT_ARG_IDX = 2;
                elseif isequal(v, 2)
                    obj.LEFT_ARG_IDX = 1;
                end
            end
        end
        function set.LEFT_ARG_IDX(obj, v)
            if isscalar(v) && any(v == [1, 2])
                obj.LEFT_ARG_IDX = v;
            end
        end
    end %methods
    % ---------------------------------------------------------------------
    %% validity flags (one per editable field)
    properties (Transient, Access = private)
        IsLeftValid  = true;
        IsRightValid = true;
        IsFcnValid   = true;
        IsArgsValid  = true;
    end %properties (Transient, Access = private)
    % ---------------------------------------------------------------------
    %% *** CALCULATED CONSTANT SIZING:
    properties(Transient, Hidden, SetAccess = private)
        % *** HORIZONTAL: ***
        % Left of 'Set up <OPTS_HEADER>' and other headers 'text': "Use custom..."
        % and "Specify additional...":
        hdrTxt_l;
        % x/y-Mult-Txt/Edt left and width:
        LEFT_Txt_l; % LEFT 'text' left
        LEFT_Edt_l;
        RIGHT_Txt_l;
        RIGHT_Edt_l;
        % 'Use ...' 'checkbox'-s left:
        Use_Chkb_l;
        % -------------------------------
        % *** VERTICAL (from TOP): ***
        % DEFAULT FCN PART:
        useDfltRB_t; % top of 'Use default...' 'radiobutton'
        OPTS_HEADER_t; % top of 'Set up <OPTS_HEADER>:' 'text'
        % Top of <LEFT>/<RIGHT>-Txt/Edt
        LEFT_Edt_t;
        LEFT_Txt_t;
        % "Use..." 'checkbox'-s:
        useSameCkb_t; % 'Use same...' ckb top
        useDfltCkb_t; % 'Use default...' ckb top
        % CUSTOM FCN PART:
        % top of 'Use custom...' 'radiobutton':
        useCustomRB_t; 
        usrFcnTxt_t; % top of 'Specify your function:' 'text'
        usrFcnEdt_t; % top of the corresponding 'edit'
        usrFcnArgsTxt_t; % top of user's fcn args 'text'
        usrFcnArgsEdt_t; % top of the corresponding 'edit'
        % Apply / Cancel BUTTONS PART 
        % top and bottom of 'Apply' and 'Cancel' btns:
        btn_t; 
        btn_b;
    end %properties(Transient, Hidden, SetAccess = private)
    % ---------------------------------------------------------------------
    %% Methods definition
    methods
        %% Class Constructor
        function obj = settingsUI1(names)
            %% Parse the input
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
            % -------------------------------------------------------------
            % Calculate CONSTANT SIZING
            obj.calcConstSizing;
            
            %% Construct the ui
            % Prepare figure's Position
            f_l = 500;
            f_b = 500;
            fPos = [f_l, f_b, obj.MinFig_width, obj.MinFig_height];
            %set(obj.hFig, 'Position', fPos)
            % -------------------------------------------------------------
            % Create the modal dialog window
            obj.hFig = figure('Name', FigName, ... 
                'WindowStyle', 'modal', ...
                'Units', 'pixels', ...
                'Position', fPos, ...
                'DefaultUicontrolUnits', 'pixels', ...
                'IntegerHandle', 'off', ...
                'NumberTitle', 'off', ...
                'Resize', 'on', ...
                'Visible', 'off');
            
            % 'Use default...' radiobutton
            obj.hUseDfltRB = uicontrol('Parent', obj.hFig, ... 
                'Style', 'radiobutton', ...
                'String', UseDfltRB_Str, ...
                'HorizontalAlignment', 'left', ...
                'FontWeight', 'bold', ...
                'Units', 'pixels', ... 
                'Value', true, ...
                'Tag', 'use_default_fcn', ...
                'Callback', @obj.rbCallback);
            
            % Help button for 'Use default...'
            obj.hHelpDefaultBtn = uicontrol('Parent', obj.hFig, ...
                'Style', 'pushbutton', ...
                'Units', 'pixels', ...
                'String', 'Help');
            
            % Set up <OPTS_HEADER>
            obj.hSetUp_OPTS_HEADER_Txt = uicontrol('Parent', obj.hFig, ... 
                'Style', 'text', ...
                'String', SetUp_OPTS_HEADER_Str, ...
                'HorizontalAlignment', 'left', ...
                'Units', 'pixels');
            
            % <LEFT>/<RIGHT>-Txt/Edt
            obj.hLEFT_Txt = uicontrol('Parent', obj.hFig, ... 
                'Style', 'text', ...
                'String', LEFT_Txt_Str, ...
                'HorizontalAlignment', 'right', ...
                'Units', 'pixels');
            obj.hLEFT_Edt = uicontrol('Parent', obj.hFig, ...
                'Style', 'edit', ...
                'Units', 'pixels', ...
                'BackgroundColor', 'w', ...
                'String', '', ... 
                'HorizontalAlignment', 'left', ...
                'Callback', @obj.leftEdtCallback);
            obj.hRIGHT_Txt = uicontrol('Parent', obj.hFig, ... 
                'Style', 'text', ...
                'String', RIGHT_Txt_Str, ...
                'HorizontalAlignment', 'right', ...
                'Units', 'pixels');
            obj.hRIGHT_Edt = uicontrol('Parent', obj.hFig, ...
                'Style', 'edit', ...
                'Units', 'pixels', ...
                'BackgroundColor', 'w', ...
                'String', '', ...
                'HorizontalAlignment', 'left', ...
                'Callback', @obj.rightEdtCallback);
            
            % 'Use same ...' and 'Use default ...' 'checkbox'-es
            obj.hUseSameCkb = uicontrol('Parent', obj.hFig, ...
                'Style', 'checkbox', ...
                'String', UseSameCkb_Str, ...
                'HorizontalAlignment', 'left', ...
                'Units', 'pixels', ...
                'Value', false, ...
                'Callback', @obj.useSameCkbCallback);
            obj.hUseDfltCkb = uicontrol('Parent', obj.hFig, ...
                'Style', 'checkbox', ...
                'String', UseDfltCkb_Str, ...
                'HorizontalAlignment', 'left', ...
                'Units', 'pixels', ...
                'Value', false, ...
                'Callback', @obj.useDfltCkbCallback);
            %  ----------------------------------------
            
            % 'Use custom ...' radiobutton
            obj.hUseCustomRB = uicontrol('Parent', obj.hFig, ... 
                'Style', 'radiobutton', ...
                'String', UseCustomRB_Str, ...
                'HorizontalAlignment', 'left', ...
                'FontWeight', 'bold', ...
                'Units', 'pixels', ...
                'Value', false, ...
                'Tag', 'use_custom_fcn', ...
                'Callback', @obj.rbCallback);
            
            % Help button for 'Use custom ...'
            obj.hHelpCustomBtn = uicontrol('Parent', obj.hFig, ...
                'Style', 'pushbutton', ...
                'Units', 'pixels', ...
                'String', 'Help');
            
            % 'Specify your function:' 'text' and 'edit' 
            obj.hUsrFcnTxt = uicontrol('Parent', obj.hFig, ... 
                'Style', 'text', ...
                'String', 'Specify your function:', ...
                'HorizontalAlignment', 'left', ...
                'Units', 'pixels');
            obj.hUsrFcnEdt = uicontrol('Parent', obj.hFig, ...
                'Style', 'edit', ...
                'Units', 'pixels', ...
                'BackgroundColor', 'w', ...
                'String', '', ...
                'HorizontalAlignment', 'left', ...
                'Callback', @obj.usrFcnEdtCallback);
            
            % 'Specify additional arguments to your function:' 'text' and 'edit'
            obj.hUsrFcnArgsTxt = uicontrol('Parent', obj.hFig, ... 
                'Style', 'text', ...
                'String', 'Specify additional arguments to your function:', ...
                'HorizontalAlignment', 'left', ...
                'Units', 'pixels');
            obj.hUsrFcnArgsEdt = uicontrol('Parent', obj.hFig, ...
                'Style', 'edit', ...
                'Units', 'pixels', ...
                'BackgroundColor', 'w', ...
                'String', '', ...
                'HorizontalAlignment', 'left', ...
                'Callback', @obj.usrFcnArgsEdtCallback);
            %   ----------------------------------------
            
            % Apply and Cancel buttons
            obj.hApplyBtn = uicontrol('Parent', obj.hFig, ...
                'Style', 'pushbutton', ...
                'Units', 'pixels', ...
                'String', 'Apply');
            obj.hCancelBtn = uicontrol('Parent', obj.hFig, ...
                'Style', 'pushbutton', ...
                'Units', 'pixels', ...
                'String', 'Cancel', ...
                'Callback', @obj.cancelBtnPushed);
            %   ----------------------------------------

            % Set up uicontrols' Positions
            obj.layoutUI;
            % Set up figure's 'ResizeFcn' and 'DeleteFcn'
            set(obj.hFig, 'ResizeFcn', @obj.figResizeFcn);
            set(obj.hFig, 'DeleteFcn', @obj.figDeleteFcn);
        end %Class Constructor ------------------------------------------
        %% Calculate CONSTANT SIZING
        function calcConstSizing(obj)
            %   *** HORIZONTAL: ***
            % Left of 'Set up <OPTS_HEADER>' and other headers 'text': 
            % "Use custom..." and "Specify additional..."
            obj.hdrTxt_l = obj.Uictl_hDist + obj.OPTS_HEADER_lShift;
            % x/y-Mult-Txt/Edt left and width:
            obj.LEFT_Txt_l = obj.hdrTxt_l + obj.LEFT_lShift; % LEFT 'text' left
            obj.LEFT_Edt_l = obj.LEFT_Txt_l + obj.LEFTRIGHT_Txt_width + obj.Txt_Edt_hDist;
            obj.RIGHT_Txt_l = obj.LEFT_Edt_l + obj.Btn_width + obj.LEFT_to_RIGHT_hDist;
            obj.RIGHT_Edt_l = obj.RIGHT_Txt_l + obj.LEFTRIGHT_Txt_width + obj.Txt_Edt_hDist;
            % 'Use ...' 'checkbox'-s left:
            obj.Use_Chkb_l = obj.LEFT_Txt_l + obj.Use_Chkb_lShift;
            % ---------------------------------------------------
            % VERTICAL (from TOP): ***
            % DEFAULT FCN PART:
            obj.useDfltRB_t = obj.Uictl_vDist; % top of 'Use default...' 'radiobutton'
            obj.OPTS_HEADER_t = obj.useDfltRB_t + obj.Rb_Ckb_height + obj.Uictl_vDist; % top of 'Set up <OPTS_HEADER>:' 'text'
            % Top of <LEFT>/<RIGHT>-Txt/Edt
            obj.LEFT_Edt_t = obj.OPTS_HEADER_t + obj.Rb_Ckb_height + obj.LEFTRIGHT_Edt_top_vDist;
            obj.LEFT_Txt_t = obj.LEFT_Edt_t + obj.Btn_Edt_height - obj.Rb_Ckb_height - 2;
            % "Use..." 'checkbox'-s:
            obj.useSameCkb_t = obj.LEFT_Edt_t + obj.Btn_Edt_height + obj.Uictl_vDist + obj.CkbUse_vShift; % 'Use same...' ckb top
            obj.useDfltCkb_t = obj.useSameCkb_t + obj.Rb_Ckb_height + obj.Uictl_vDist; % 'Use default...' ckb top
            % CUSTOM FCN PART:
            % top of 'Use custom...' 'radiobutton':
            obj.useCustomRB_t = obj.useDfltCkb_t + obj.Rb_Ckb_height + obj.Uictl_vDist + obj.CkbUse_vShift + obj.Top_Bottom_vShift; 
            obj.usrFcnTxt_t = obj.useCustomRB_t + obj.Rb_Ckb_height + obj.Uictl_vDist; % top of 'Specify your function:' 'text'
            obj.usrFcnEdt_t = obj.usrFcnTxt_t + obj.Rb_Ckb_height + obj.LEFTRIGHT_Edt_top_vDist; % top of the corresponding 'edit'
            obj.usrFcnArgsTxt_t = obj.usrFcnEdt_t + obj.Btn_Edt_height + obj.Uictl_vDist; % top of user's fcn args 'text'
            obj.usrFcnArgsEdt_t = obj.usrFcnArgsTxt_t + obj.Rb_Ckb_height + obj.LEFTRIGHT_Edt_top_vDist; % top of the corresponding 'edit'
            % Apply / Cancel BUTTONS PART 
            % top and bottom of 'Apply' and 'Cancel' btns:
            obj.btn_t = obj.usrFcnArgsEdt_t + obj.Btn_Edt_height + obj.Uictl_vDist + obj.Top_Bottom_vShift; 
            obj.btn_b = obj.Uictl_vDist;
            % Minial alowed FIGURE's HEIGHT:
            obj.MinFig_height = obj.btn_t + obj.Btn_Edt_height + obj.btn_b;
            % -------------------------------------------------------------
        end %Calculate CONSTANT SIZING -----------------------------------
        %% layoutUI function ----------------------------------------------
        function layoutUI(obj)
            % Get current figure's position (format: [l, b, w, h])
            f_pos = get(obj.hFig, 'Position');
            f_w = f_pos(3);
            f_h = f_pos(4);
            if f_w < obj.MinFig_width
                f_w = obj.MinFig_width;
            end
            if f_h < obj.MinFig_height
                f_h = obj.MinFig_height;
            end
        
            %% *** HORIZONTAL SIZING: EXTENSIBLE
            % radiobuttons' width: <--->
            rb_w = f_w - 2*obj.Uictl_hDist - obj.Btn_width - obj.LEFT_to_RIGHT_hDist;
            % |Help| button left: <--->
            helpBtn_l = obj.Uictl_hDist + rb_w + obj.LEFT_to_RIGHT_hDist;
            % Width of headers 'text': 'Set up <OPTS_HEADER>',
            % "Specify your function", "Specify additional...": <--->
            hdrTxt_w = f_w - obj.hdrTxt_l - obj.Uictl_hDist;
            % 'Use ...' 'checkbox'-s width: <--->
            Use_Chkb_w = f_w - obj.Use_Chkb_l - obj.Uictl_hDist;
            % |Cancel| left: <--->
            cancelBtn_l = f_w - obj.ApplyBtn_left - obj.Btn_width;
            %      ---------------------------------------------
            %% *** POSITION VECTORS:
            % 'Use default...' 'radiobutton':
            useDfltRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.Uictl_hDist, obj.useDfltRB_t, rb_w, obj.Rb_Ckb_height], f_h);
            % Help button for Default Fcn:
            helpDefaultBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [helpBtn_l, obj.useDfltRB_t, obj.Btn_width, obj.Btn_Edt_height], f_h);
            % 'Set up <OPTS_HEADER>:' 'text'
            OPTS_HEADER_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.hdrTxt_l, obj.OPTS_HEADER_t, hdrTxt_w, obj.Rb_Ckb_height], f_h);
            % <LEFT>/<RIGHT> Txt/Edt:
            LEFT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.LEFT_Txt_l, obj.LEFT_Txt_t, obj.LEFTRIGHT_Txt_width, obj.Rb_Ckb_height], f_h);
            LEFT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.LEFT_Edt_l, obj.LEFT_Edt_t, obj.Btn_width, obj.Btn_Edt_height], f_h);
            RIGHT_Txt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.RIGHT_Txt_l, obj.LEFT_Txt_t, obj.LEFTRIGHT_Txt_width, obj.Rb_Ckb_height], f_h);
            RIGHT_Edt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.RIGHT_Edt_l, obj.LEFT_Edt_t, obj.Btn_width, obj.Btn_Edt_height], f_h);
            % 'Use same xMult...' ckb:
            useSameCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.Use_Chkb_l, obj.useSameCkb_t, Use_Chkb_w, obj.Rb_Ckb_height], f_h);
            % 'Use default...' ckb:
            useDfltCkb_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.Use_Chkb_l, obj.useDfltCkb_t, Use_Chkb_w, obj.Rb_Ckb_height], f_h);
            %      ----------------------------------------
            % 'Use custom...' 'radiobutton':
            useCustomRB_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.Uictl_hDist, obj.useCustomRB_t, rb_w, obj.Rb_Ckb_height], f_h);
            % Help button for Custom Fcn:
            helpCustomBtn_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [helpBtn_l, obj.useCustomRB_t, obj.Btn_width, obj.Btn_Edt_height], f_h);
            % 'Specify your function:' 'text':
            usrFcnTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.hdrTxt_l, obj.usrFcnTxt_t, hdrTxt_w, obj.Rb_Ckb_height], f_h);
            % 'Specify your function:' 'edit':
            usrFcnEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.hdrTxt_l, obj.usrFcnEdt_t, hdrTxt_w, obj.Btn_Edt_height], f_h);
            % '... additional arguments ...' 'text':
            usrFcnArgsTxt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.hdrTxt_l, obj.usrFcnArgsTxt_t, hdrTxt_w, obj.Rb_Ckb_height], f_h);
            % '... additional arguments ...' 'edit':
            usrFcnArgsEdt_pos = dmGEL.dmAUX.hgposTop2Bottom(...
                [obj.hdrTxt_l, obj.usrFcnArgsEdt_t, hdrTxt_w, obj.Btn_Edt_height], f_h);
            %      ----------------------------------------
            % Apply and Cancel buttons:
            applyBtn_pos = [obj.ApplyBtn_left, obj.btn_b, obj.Btn_width, obj.Btn_Edt_height];
            cancelBtn_pos = [cancelBtn_l, obj.btn_b, obj.Btn_width, obj.Btn_Edt_height];
        
            %% *** UPDATE UICONTROLS' POSITIONS:
            % 'Use default...' radiobutton:
            set(obj.hUseDfltRB, 'Position', useDfltRB_pos);
            % Help button for 'Use default...':
            set(obj.hHelpDefaultBtn, 'Position', helpDefaultBtn_pos);
            % 'Set up <OPTS_HEADER>':
            set(obj.hSetUp_OPTS_HEADER_Txt, 'Position', OPTS_HEADER_pos);
            % <LEFT>/<RIGHT>-Txt/Edt:
            set(obj.hLEFT_Txt, 'Position', LEFT_Txt_pos);
            set(obj.hLEFT_Edt, 'Position', LEFT_Edt_pos);
            set(obj.hRIGHT_Txt, 'Position', RIGHT_Txt_pos);
            set(obj.hRIGHT_Edt, 'Position', RIGHT_Edt_pos);
            % 'Use same ...' and 'Use default ...' 'checkbox'-es:
            set(obj.hUseSameCkb, 'Position', useSameCkb_pos);
            set(obj.hUseDfltCkb, 'Position', useDfltCkb_pos);
            %  ----------------------------------------
            % 'Use custom ...' radiobutton:
            set(obj.hUseCustomRB, 'Position', useCustomRB_pos);
            % Help button for 'Use custom ...':
            set(obj.hHelpCustomBtn, 'Position', helpCustomBtn_pos);
            % 'Specify your function:' 'text' and 'edit':
            set(obj.hUsrFcnTxt, 'Position', usrFcnTxt_pos);
            set(obj.hUsrFcnEdt, 'Position', usrFcnEdt_pos);
            % 'Specify additional arguments ...': 'text' and 'edit':
            set(obj.hUsrFcnArgsTxt, 'Position', usrFcnArgsTxt_pos);
            set(obj.hUsrFcnArgsEdt, 'Position', usrFcnArgsEdt_pos);
            %   ----------------------------------------
            % Apply and Cancel buttons:
            set(obj.hApplyBtn, 'Position', applyBtn_pos);
            set(obj.hCancelBtn, 'Position', cancelBtn_pos);
            %   ----------------------------------------
            % Update figure's position
            f_pos(3) = f_w;
            f_pos(4) = f_h;
            set(obj.hFig, 'Position', f_pos);
        end %layoutUI ----------------------------------------------------
        %% Properties' set methods
        %function set.RIGHT_ARG_IDX(obj, v)
        function set.Uictl_hDist(obj, v)
            if isscalar(v)
                obj.Uictl_hDist = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.OPTS_HEADER_lShift(obj, v)
            if isscalar(v)
                obj.OPTS_HEADER_lShift = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.LEFT_lShift(obj, v)
            if isscalar(v)
                obj.LEFT_lShift = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Use_Chkb_lShift(obj, v)
            if isscalar(v)
                obj.Use_Chkb_lShift = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Btn_width(obj, v)
            if isscalar(v)
                obj.Btn_width = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.LEFTRIGHT_Txt_width(obj, v)
            if isscalar(v)
                obj.LEFTRIGHT_Txt_width = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.LEFT_to_RIGHT_hDist(obj, v)
            if isscalar(v)
                obj.LEFT_to_RIGHT_hDist = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Txt_Edt_hDist(obj, v)
            if isscalar(v)
                obj.Txt_Edt_hDist = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.ApplyBtn_left(obj, v)
            if isscalar(v)
                obj.ApplyBtn_left = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.MinFig_width(obj, v)
            if isscalar(v)
                obj.MinFig_width = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Uictl_vDist(obj, v)
            if isscalar(v)
                obj.Uictl_vDist = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Rb_Ckb_height(obj, v)
            if isscalar(v)
                obj.Rb_Ckb_height = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Btn_Edt_height(obj, v)
            if isscalar(v)
                obj.Btn_Edt_height = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.LEFTRIGHT_Edt_top_vDist(obj, v)
            if isscalar(v)
                obj.LEFTRIGHT_Edt_top_vDist = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.CkbUse_vShift(obj, v)
            if isscalar(v)
                obj.CkbUse_vShift = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        function set.Top_Bottom_vShift(obj, v)
            if isscalar(v)
                obj.Top_Bottom_vShift = v;
                obj.calcConstSizing
                obj.layoutUI;
            end
        end
        % ----------------------------------------------------------------
        %% Delete method
        function delete(obj)
            % Delete the associated Help figures' windows:
            if ~isempty(obj.hHelpDefaultFig)
                delete(obj.hHelpDefaultFig);
            end
            if ~isempty(obj.hHelpCustomFig)
                delete(obj.hHelpCustomFig);
            end
            % Delete the Figure if it is NOT 'BeingDeleted' yet
            if isgraphics(obj.hFig) && ...
                    strcmpi(get(obj.hFig, 'BeingDeleted'), 'off')
            %if strcmpi(get(obj.hFig, 'BeingDeleted'), 'off')
                delete(obj.hFig);
            end
        end % Delete method
        % ----------------------------------------------------------------
        
        %% Callbacks ------------------------------------------------------

        %% The Figure's 'DeleteFcn'
        % function methodName(obj,src,eventData)
        function figDeleteFcn(obj, ~, ~)
            delete(obj);
        end % figDeleteFcn()
        
        %% The Figure's 'ResizeFcn'
        function figResizeFcn(obj, ~, ~)
            obj.layoutUI;
        end % figResizeFcn()

        %% ...
        %% Initialization
        % Not a callback, must be run manually after Fcn, FcnArgs, 
        % DefaultFcn and DefaultFcnArgs are set manually to the 
        % corresponding class properties.
        function initUI(obj)
            % Set up uicontrols according to the obj properties values.
            if isequal(obj.Fcn, obj.DefaultFcn) && iscell(obj.FcnArgs) && ...
                    numel(obj.FcnArgs) == 1 && numel(obj.FcnArgs{1}) == 2
            % obj uses default fcn and default fcn args format
                % Adjust Radiobuttons to reflect this:
                set(obj.hUseCustomRB, 'Value', false);
                set(obj.hUseDfltRB, 'Value', true);
                
                % Adjust other top-sub-figure's uicontrols ...
                if isequal(obj.FcnArgs, obj.DefaultFcnArgs) % obj uses default fcn's Args
                    % Set the corresponding Checkbox to reflect this:
                    set(obj.hUseDfltCkb, 'Value', true);
                    
                    % Disable <LEFT>/<RIGHT>Edits and 'Use same <LEFT> and <RIGHT>' Checkbox:
                    set(obj.hLEFT_Edt, 'Enable', 'off');
                    set(obj.hRIGHT_Edt, 'Enable', 'off');
                    set(obj.hUseSameCkb, 'Enable', 'off'); 
                
                else % fcn's Args are customized
                    % Set the corresponding Checkbox to reflect this:
                    set(obj.hUseDfltCkb, 'Value', false);
                    
                    % Set <LEFT>/<RIGHT>-Edt Strings:
                    %nb_Sz = fcnArgs{1};
                    set(obj.hLEFT_Edt, 'String', ...
                        num2str(obj.FcnArgs{1}(obj.LEFT_ARG_IDX)));
                    set(obj.hRIGHT_Edt, 'String', ...
                        num2str(obj.FcnArgs{1}(obj.RIGHT_ARG_IDX)));
                end
            else % obj uses custom fcn
                % Adjust Radiobuttons to reflect this:
                set(obj.hUseCustomRB, 'Value', true);
                set(obj.hUseDfltRB, 'Value', false);
                
                % Set up Strings of 'Custom fcn' and 'Custom fcn Args' Edits:
                set(obj.hUsrFcnEdt, 'String', func2str(obj.Fcn));
                if isempty(obj.FcnArgs)
                    set(obj.hUsrFcnArgsEdt, 'String', '');
                else
                    fcnArgs_Str = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                    set(obj.hUsrFcnArgsEdt, 'String', fcnArgs_Str);
                end
            end
            
            % Call the updUI() method to finalize the UIcontrols' values:
            obj.updUIvals;
        end %initUI
        % ----------------------------------------------------------------
        %% Apply Button state updater:
        % Enable Apply only when every field of the active mode is valid
        function updApplyBtn(obj)
            if get(obj.hUseDfltRB, 'Value')
                ok = get(obj.hUseDfltCkb, 'Value') || ...
                    (obj.IsLeftValid && obj.IsRightValid);
            else
                ok = obj.IsFcnValid && obj.IsArgsValid;
            end
            if ok, s = 'on'; else, s = 'off'; end
            set(obj.hApplyBtn, 'Enable', s);
        end
        % ----------------------------------------------------------------
        %% Update the UIcontrols' values
        function updUIvals(obj)
            verify = obj.VerifyDefaultFcnArgsFcn;
            if get(obj.hUseDfltRB, 'Value') %== true % 'Use default fcn' is selected
                % Enable uicontrols on the top sub-figure; 
                % set up fcn and fcnArgs values.
                set(obj.hUseDfltCkb, 'Enable', 'on'); % enable 'Use default fcn's Args' checkbox
                obj.Fcn = obj.DefaultFcn;
                % Custom fields are overwritten with valid default values below
                obj.IsFcnValid  = true;
                obj.IsArgsValid = true;
                if get(obj.hUseDfltCkb, 'Value') %== true % 'Use default fcn's Args' is checked
                    % Set up fcnArgs value to its default:
                    obj.FcnArgs = obj.DefaultFcnArgs;
                    obj.IsLeftValid  = true; % LEFT/RIGHT Edits get default values too
                    obj.IsRightValid = true;
                    % Set <LEFT>/<RIGHT>Edits' Strings:
                    set(obj.hLEFT_Edt, 'String', ...
                        num2str(obj.FcnArgs{1}(obj.LEFT_ARG_IDX)));
                    set(obj.hRIGHT_Edt, 'String', ...
                        num2str(obj.FcnArgs{1}(obj.RIGHT_ARG_IDX)));
                    % Fix uicontrols' colors and re-enable Appy btn:
                    set(obj.hLEFT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the LEFT_Edit 
                    set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                    set(obj.hRIGHT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the RIGHT_Edit 
                    set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                    %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                    obj.updApplyBtn;
                else
                    set(obj.hLEFT_Edt, 'Enable', 'on');
                    set(obj.hRIGHT_Edt, 'Enable', 'on');
                    set(obj.hUseSameCkb, 'Enable', 'on');
                    LEFT_val = str2num(get(obj.hLEFT_Edt, 'String'));
                    RIGHT_val = str2num(get(obj.hRIGHT_Edt, 'String'));
                    if verify(LEFT_val) && verify(RIGHT_val)
                        obj.FcnArgs = {[]};
                        obj.FcnArgs{1}(obj.LEFT_ARG_IDX) = LEFT_val;
                        obj.FcnArgs{1}(obj.RIGHT_ARG_IDX) = RIGHT_val;
                    else % non-valide val in hLEFT_Edt and/or in hRIGHT_Edt
                        % fall back to default values
                        obj.FcnArgs = obj.DefaultFcnArgs;
                        set(obj.hLEFT_Edt, 'String', ...
                            num2str(obj.FcnArgs{1}(obj.LEFT_ARG_IDX)));
                        set(obj.hRIGHT_Edt, 'String', ...
                            num2str(obj.FcnArgs{1}(obj.RIGHT_ARG_IDX)));
                    end
                    % fix 0.9.9-19 2026-12-25
                    obj.IsLeftValid  = true;
                    obj.IsRightValid = true;
                    set(obj.hLEFT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the LEFT_Edit 
                    set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                    set(obj.hRIGHT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the RIGHT_Edit 
                    set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                    %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                    obj.updApplyBtn;
                    % -------------
                end
                
                % Set up Strings for the bottom sub-figure uicontrols and
                % disable them; fix their colors.
                set(obj.hUsrFcnEdt, 'String', func2str(obj.Fcn));
                set(obj.hUsrFcnEdt, 'Enable', 'off');
                set(obj.hUsrFcnEdt, 'BackgroundColor', [1 1 1]); % white BG for the usrFcn-Edit
                set(obj.hUsrFcnTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
                % *
                fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                set(obj.hUsrFcnArgsEdt, 'Enable', 'off'); 
                set(obj.hUsrFcnArgsEdt, 'BackgroundColor', [1 1 1]); % white BG for the usrFcnArgs-Edit
                set(obj.hUsrFcnArgsTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
            
            else % 'Use custom fcn' is selected
                % Disable uicontrols on the top sub-figure and enable on the
                % bottom
                set(obj.hLEFT_Edt, 'Enable', 'off');
                set(obj.hRIGHT_Edt, 'Enable', 'off');
                set(obj.hUseSameCkb, 'Enable', 'off');
                set(obj.hUseDfltCkb, 'Enable', 'off');
                set(obj.hUsrFcnEdt, 'Enable', 'on');
                set(obj.hUsrFcnArgsEdt, 'Enable', 'on');
                obj.updApplyBtn; % fix 0.9.9-19 2026-12-25
            end
        end %updUIvals
        % ----------------------------------------------------------------
        
        %% Radiobuttons' callback
        function rbCallback(obj, src, ~)
            if strcmpi(get(src, 'Tag'), 'use_default_fcn')
                otherBR = obj.hUseCustomRB;
            else
                otherBR = obj.hUseDfltRB;
            end
            set(src, 'Value', true);
            set(otherBR, 'Value', false);
            obj.updUIvals;
        end %rbCallback

        %% Callback for 'Use default ...' Checkbox
        function useDfltCkbCallback(obj, src, ~)
            if get(src, 'Value') %== true % the Checkbox is checked
                % Disable x/yEdits and 'Use same x and y' Checkbox
                set(obj.hLEFT_Edt, 'Enable', 'off');
                set(obj.hRIGHT_Edt, 'Enable', 'off');
                set(obj.hUseSameCkb, 'Enable', 'off');
                
                % Set up fcnArgs value to its default
                obj.FcnArgs = obj.DefaultFcnArgs;

                % Set <LEFT>/<RIGHT>Edits' and usrFcnArgsEdt's Strings
                set(obj.hLEFT_Edt, 'String', ...
                    num2str(obj.FcnArgs{1}(obj.LEFT_ARG_IDX)));
                set(obj.hRIGHT_Edt, 'String', ...
                    num2str(obj.FcnArgs{1}(obj.RIGHT_ARG_IDX)));
                fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                % fix 0.9.9-19 2026-12-25
                obj.IsLeftValid  = true;
                obj.IsRightValid = true;
                obj.IsArgsValid  = true;
                
                % Fix uicontrols' colors and re-enable Appy btn
                set(obj.hLEFT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the LEFT_Edit 
                set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                set(obj.hRIGHT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the RIGHT_Edit 
                set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                set(obj.hUsrFcnArgsEdt, 'BackgroundColor', [1 1 1]); % white BG for the usrFcnArgs-Edit 
                set(obj.hUsrFcnArgsTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.updApplyBtn;
            
            else % the Checkbox is UNchecked
                % Enable <LEFT>/<RIGHT>Edits and 'Use same x and y' Checkbox
                set(obj.hLEFT_Edt, 'Enable', 'on');
                set(obj.hRIGHT_Edt, 'Enable', 'on');
                set(obj.hUseSameCkb, 'Enable', 'on');
                obj.updApplyBtn; % fix 0.9.9-19 2026-12-25
            end
        end %useDfltCkbCallback

        %% Callback for <LEFT>Edt
        function leftEdtCallback(obj ,src, ~)
            str = get(src, 'String');
            val = str2num(str);
            verify = obj.VerifyDefaultFcnArgsFcn;
            obj.IsLeftValid = verify(val);
            if obj.IsLeftValid
                set(src, 'String', num2str(val));
                set(src, 'BackgroundColor', [1 1 1]); % white BG for the Edit 
                set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.FcnArgs{1}(obj.LEFT_ARG_IDX) = val;
                if get(obj.hUseSameCkb, 'Value') %==true %'Use same x and y' checked
                    set(obj.hRIGHT_Edt, 'String', num2str(val));
                    obj.FcnArgs{1}(obj.RIGHT_ARG_IDX) = val;
                    obj.IsRightValid = true;
                    obj.IsArgsValid = true;
                    set(obj.hRIGHT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the RIGHT_Edit 
                    set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                end
                fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                obj.updApplyBtn;
                
            else % wrong value is passed
                set(src, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                set(obj.hLEFT_Txt, 'ForegroundColor', [1 0 0]); % red font color for the LEFT_Txt
                %set(obj.hApplyBtn, 'Enable', 'off'); % disable 'Apply' btn
                obj.updApplyBtn;
            end
        end %leftEdtCallback

        %% Callback for <RIGHT>Edt
        function rightEdtCallback(obj, src, ~)
            str = get(src, 'String');
            val = str2num(str);
            verify = obj.VerifyDefaultFcnArgsFcn;
            obj.IsRightValid = verify(val);
            if obj.IsRightValid
                set(src, 'String', num2str(val));
                set(src, 'BackgroundColor', [1 1 1]); % white BG for the Edit 
                set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.FcnArgs{1}(obj.RIGHT_ARG_IDX) = val;
                if get(obj.hUseSameCkb, 'Value') %==true %'Use same x and y' checked
                    set(obj.hLEFT_Edt, 'String', num2str(val));
                    obj.FcnArgs{1}(obj.LEFT_ARG_IDX) = val;
                    obj.IsLeftValid = true;
                    obj.IsArgsValid = true;
                    set(obj.hLEFT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the LEFT_Edit 
                    set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                end
                fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                obj.updApplyBtn;

            else % wrong value is passed
                set(src, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                set(obj.hRIGHT_Txt, 'ForegroundColor', [1 0 0]); % red font color for the RIGHT_Txt
                %set(obj.hApplyBtn, 'Enable', 'off'); % disable 'Apply' btn
                obj.updApplyBtn;
            end
        end %rightEdtCallback

        %% Callback for 'Use same x and y' Checkbox
        function useSameCkbCallback(obj, src, ~)
            if get(src, 'Value') %==true %'Use same x and y' checked
                LEFT_Str = get(obj.hLEFT_Edt, 'String');
                RIGHT_Str = get(obj.hRIGHT_Edt, 'String');
                LEFT_Val = str2num(LEFT_Str);
                RIGHT_Val = str2num(RIGHT_Str);
                verify = obj.VerifyDefaultFcnArgsFcn;
                % If LEFT_Val is correct use it to update RIGHT_Val and make 
                % RIGHT_Val correct. Existing RIGHT_Val is ignored and being 
                % overwritten.
                if verify(LEFT_Val)
                    set(obj.hRIGHT_Edt, 'String', num2str(LEFT_Val));
                    obj.FcnArgs{1}(obj.RIGHT_ARG_IDX) = LEFT_Val;
                    set(obj.hRIGHT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the RIGHT_Edit 
                    set(obj.hRIGHT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the RIGHT_Txt
                    fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                    set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                    %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                    obj.IsLeftValid = true;
                    obj.IsRightValid = true;
                    obj.IsArgsValid = true;
                    obj.updApplyBtn;
                    return;
                elseif verify(RIGHT_Val)
                    % If LEFT_Val is NOT correct, try to use RIGHT_Val. 
                    % If RIGHT_Val is correct use it to update LEFT_Val 
                    % and make LEFT_Val correct.
                    set(obj.hLEFT_Edt, 'String', num2str(RIGHT_Val));
                    obj.FcnArgs{1}(obj.LEFT_ARG_IDX) = RIGHT_Val;
                    set(obj.hLEFT_Edt, 'BackgroundColor', [1 1 1]); % white BG for the LEFT_Edit 
                    set(obj.hLEFT_Txt, 'ForegroundColor', [0 0 0]); % black font color for the LEFT_Txt
                    fcnArgsStr = dmGEL.dmAUX.cellArrayToString(obj.FcnArgs);
                    set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                    %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                    obj.IsLeftValid = true;
                    obj.IsRightValid = true;
                    obj.IsArgsValid = true;
                    obj.updApplyBtn;
                else
                    set(obj.hLEFT_Edt, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                    set(obj.hLEFT_Txt, 'ForegroundColor', [1 0 0]); % red font color for the LEFT_Txt
                    set(obj.hRIGHT_Edt, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                    set(obj.hRIGHT_Txt, 'ForegroundColor', [1 0 0]); % red font color for the RIGHT_Txt
                    %set(obj.hApplyBtn, 'Enable', 'off'); % disable 'Apply' btn
                    obj.updApplyBtn;
                end
            end
        end %useSameCkbCallback

        %% Callback for 'User's fcn' Edit
        function usrFcnEdtCallback(obj, src, ~)
            str = get(src, 'String');
            try
                obj.Fcn = str2func(str);
                set(src, 'String', func2str(obj.Fcn));
                set(src, 'BackgroundColor', [1 1 1]); % white BG for the Edit 
                set(obj.hUsrFcnTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.IsFcnValid = true;
                obj.updApplyBtn;
            catch
                set(src, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                set(obj.hUsrFcnTxt, 'ForegroundColor', [1 0 0]); % red font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'off'); % disable 'Apply' btn
                obj.IsFcnValid = false;
                obj.updApplyBtn;
            end
        end %usrFcnEdtCallback

        %% Callback for 'User's fcn Args' Edit
        function usrFcnArgsEdtCallback(obj, src, ~)
            str = get(src, 'String');
            if isempty(str)
                obj.FcnArgs = {};
                set(src, 'BackgroundColor', [1 1 1]); % white BG for the Edit 
                set(obj.hUsrFcnArgsTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.IsArgsValid = true;
                obj.updApplyBtn;
                return
            end
            % The String is non-empty
            try
                args = eval(str);
                if ~iscell(args)
                    error('dmGEL:settingsUI1:badArgs', 'Args must be a cell array.');
                end
                fcnArgsStr = dmGEL.dmAUX.cellArrayToString(args);
                obj.FcnArgs = args;
                set(obj.hUsrFcnArgsEdt, 'String', fcnArgsStr);
                %
                set(src, 'BackgroundColor', [1 1 1]); % white BG for the Edit 
                set(obj.hUsrFcnArgsTxt, 'ForegroundColor', [0 0 0]); % black font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'on'); % re-enable 'Apply' btn
                obj.IsArgsValid = true;
                obj.updApplyBtn;
            catch
                set(src, 'BackgroundColor', hsv2rgb([0.04, 0.15, 1])); % light red
                set(obj.hUsrFcnArgsTxt, 'ForegroundColor', [1 0 0]); % red font color for its Txt label
                %set(obj.hApplyBtn, 'Enable', 'off'); % disable 'Apply' btn
                obj.IsArgsValid = false;
                obj.updApplyBtn;
            end
        end %usrFcnArgsEdtCallback

        %% 'Cancel' btn callback
        function cancelBtnPushed(obj, ~, ~)
            % Close the modal dialog window
            delete(obj.hFig);
        end
    end %methods
end %classdef