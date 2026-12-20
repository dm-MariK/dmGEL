function hHelp = helpdlgWithCopyOption(message, title, interpreter)
%hHelp = helpdlgWithCopyOption(message, title, interpreter)
% msgbox wrapper that adds 'Copy help info' uimenu.
% Always creates 'non-modal' msgbox.
% Creates INVISIBLE figure window 'hHelp'.
% Make it visible in your code by:
%   set(hHelp, 'Visible', 'on')

% parse the interpreter
opts.Interpreter = 'none';
opts.WindowStyle = 'non-modal';
if nargin > 2 && any(strcmpi(interpreter, {'latex', 'tex'}))
    opts.Interpreter = interpreter;
end

% prepare msgbox figure
hHelp = msgbox(message, title, opts);
set(hHelp, 'Visible', 'off');
drawnow;
set(hHelp, 'Resize', 'on');

% add Context menu
hMessageBox = findobj(hHelp, 'Tag', 'MessageBox');
hHlpCM  = uicontextmenu(hHelp);
uimenu(hHlpCM, 'Text', 'Copy help info', 'MenuSelectedFcn', @(~,~) copyHelpText(message));
set(hHelp, 'ContextMenu', hHlpCM);
set(hMessageBox, 'ContextMenu', hHlpCM);
end

function copyHelpText(msg)
% Accept char, char matrix, cellstr or string
if ischar(msg)
    msg = cellstr(msg);
end
clipboard('copy', strjoin(cellstr(msg), newline));
end