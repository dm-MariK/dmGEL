function loadSavedData(obj, s)
% Method to load saved class data from struct.
% This is to prevent loadobj() method from being called recursively.
% The object will be constructed on load.

if isfield(s, 'CLASS') && isequal(s.CLASS, dmGEL.gelData.CLASS)
    % ... logics to verify the DATA_VERSION
    if any((s.DATA_VERSION == [1, 1.1]))
        % Load properties's values for "standard" properties:
        props2save_v1 = dmGEL.gelData.PROPS2SAVE;
        props2save = props2save_v1; % Ver 1 and 1.1 share same PROPS2SAVE list
        for k = 1:length(props2save)
            if isfield(s, props2save{k})
                obj.(props2save{k}) = s.(props2save{k});
            end
        end
        % Load functions:
        obj.FiltFcn = str2func(s.FiltFcn);
        obj.BGcalcFcn = str2func(s.BGcalcFcn);
        % Load functions's args:
        %
        % * Here come differences between versions 1 and 1.1 *
        % First, ver. 1 stores FcnArgs as str and requires `eval` usage,
        % while ver. 1.1 stores them 'as is', as cell arrays.
        %
        if isequal(s.DATA_VERSION, 1.1)
            obj.FiltFcnArgs = s.FiltFcnArgs;
            obj.BGcalcFcnArgs = s.BGcalcFcnArgs;
        elseif isequal(s.DATA_VERSION, 1)
            obj.FiltFcnArgs = eval(s.FiltFcnArgs);
            % The second update from v 1 to 1.1 is the update of 'BGcalcFcnArgs'
            % for 'dmGEL.bgRectImopen' from '{1.2, 1.2}' to '{[1.2 1.2]}'
            bga = eval(s.BGcalcFcnArgs);
            if strcmp(s.BGcalcFcn, 'dmGEL.bgRectImopen')
                obj.BGcalcFcnArgs = {[bga{1} bga{2}]};
            else
                obj.BGcalcFcnArgs = bga;
            end
        end
        % Call refreshAll() method of Hgelui to make the gelui obj be
        % prepared for roiPolygon objecs construction.
        obj.Hgelui.refreshAll;
        
        % Reconstruct the array of roiPolygon objecs:
        delete(obj.HroiArr);
        obj.HroiArr = dmGEL.roiPolygon.empty;
        if isfield(s, 'HroiArr')
            for k = 1:length(s.HroiArr)
                position = s.HroiArr(k).Position;
                color = s.HroiArr(k).Color;
                obj.HroiArr(k) = dmGEL.roiPolygon(obj.Hgelui, position, color);
            end
        end
    else
        error('dmGEL.gelData : loadSavedData() : \n%s%s', ...
            'Unrecognized DATA_VERSION: ', num2str(s.DATA_VERSION));
    end

    % Just loaded session is always considered to be saved.
    obj.IsSaved = true;

else
    error('dmGEL.gelData : loadSavedData() : \n%s', ...
        'This is NOT saved gelData Object.');
end
end