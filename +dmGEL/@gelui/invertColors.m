function invertColors(obj)
if dmGEL.Constants.DebugMode
    disp('Image -> Invert Colors');
end

obj.GelDataObj.invertImg;
% adjust img 'layer' selection under View uimenu!
obj.updateViewUImenu;
obj.selectImg2ViewByTag(obj.GrayScaledImageViewItem_Tag);
end
