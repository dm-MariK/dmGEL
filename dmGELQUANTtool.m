function hGELUI = dmGELQUANTtool
%dmGELQUANTtool
%hGELUI = dmGELQUANTtool
% The wrapper to call dmGEL.gelui without the package notation.
% hGELUI is the output of `hGELUI = dmGEL.gelui`.
% hGELUI is a handle to the dmGEL.gelui object created.

if nargout == 0
    dmGEL.gelui;
    disp('INFO:')
    disp('To access to dmGEL Session internals:')
    disp('  1) Make your Session window active and current.')
    disp('  2) Switch to MATLAB command line workspace (no other windows must be selected to be')
    disp('     active / current as the intermediate during windows'' switch).')
    disp('  3) Run `uiobj = getappdata(gcf, ''GELUI_OBJ'')`.')
    disp('  4) Now `uiobj` is the class instance of (handle to) your current dmGEL Session.')
    disp('  5) `uiobj.GelDataObj` contains all the gel data that is preserved during Session save / load.')
    return
else
    hGELUI = dmGEL.gelui;
end


end
