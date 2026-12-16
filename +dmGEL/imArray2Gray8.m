function [K, Iview] = imArray2Gray8(I, varargin)
%IMARRAY2GRAY8 Convert an image array (e.g. a Workspace variable) to grayscale uint8.
%
%   K = dmGEL.imArray2Gray8(I)
%   [K, Iview] = dmGEL.imArray2Gray8(I, Name, Value, ...)
%
%   I       - numeric or logical image: M-by-N (grayscale), M-by-N-by-3 (RGB)
%             or M-by-N-by-4 (only with 'FourChannel','rgba').
%   K       - M-by-N uint8 grayscale image, intensities scaled (never clipped)
%             to 0..255.
%   Iview   - image suitable for display/storage as OriginalImg: alpha channel
%             removed, non-finite values replaced by 0, floating-point data
%             normalized to [0,1]; integer/logical data keep their class.
%
%   Name-Value options:
%     'FourChannel' - how to treat M-by-N-by-4 input:
%                     'error' (default) : refuse; RGBA and CMYK cannot be told
%                                         apart from the array alone (CMYK is
%                                         supported only via dmGEL.imFile2Gray8
%                                         for TIFF files);
%                     'rgba'            : treat as RGBA and drop the alpha channel.
%     'FloatRange'  - how to interpret single/double data:
%                     'auto' (default)  : [0,1] -> as is; [0,255] -> divided by 255;
%                                         anything else -> min-max rescaled;
%                     'unit'            : data are in [0,1] (out-of-range clipped);
%                     'uint8'           : data are in [0,255] (out-of-range clipped);
%                     'rescale'         : always min-max rescale to [0,1].
%
%   Integer classes are scaled over their full class range (im2uint8 semantics):
%   uint16 v -> round(v/65535*255), int16 -32768..32767 -> 0..255, etc.
%   logical -> 0/255. RGB -> gray with rgb2gray (ITU-R BT.601 weights).
%
%   See also dmGEL.imFile2Gray8, im2uint8, rgb2gray.

    opts = parseOptions(varargin);

    % --- Validate input ----------------------------------------------------
    if ~(isnumeric(I) || islogical(I))
        error('dmGEL:imArray2Gray8:notNumeric', ...
            'Image must be a numeric or logical array, got "%s".', class(I));
    end
    if isempty(I)
        error('dmGEL:imArray2Gray8:empty', 'Image array is empty.');
    end
    if ~isreal(I)
        error('dmGEL:imArray2Gray8:complex', 'Complex-valued images are not supported.');
    end
    if ndims(I) > 3
        error('dmGEL:imArray2Gray8:tooManyDims', ...
            ['Image must be M-by-N or M-by-N-by-C; got a %d-D array. ', ...
             'For multi-frame data select one frame first, e.g. I(:,:,:,1).'], ndims(I));
    end
    if size(I, 1) < 2 || size(I, 2) < 2
        error('dmGEL:imArray2Gray8:notAnImage', ...
            'Image must have at least 2 rows and 2 columns; got %d-by-%d.', ...
            size(I, 1), size(I, 2));
    end
    if issparse(I)
        I = full(I);
    end

    % --- Channels ----------------------------------------------------------
    nCh = size(I, 3);
    switch nCh
        case {1, 3}
            % grayscale or RGB: nothing to do
        case 4
            if strcmp(opts.FourChannel, 'rgba')
                I = I(:, :, 1:3);   % drop alpha
            else
                error('dmGEL:imArray2Gray8:fourChannels', ...
                    ['The array has 4 channels: it may be RGBA or CMYK, which cannot be ', ...
                     'distinguished from the data alone.\n', ...
                     '- RGBA: call with ''FourChannel'',''rgba'' or pass I(:,:,1:3);\n', ...
                     '- CMYK: save it as a CMYK TIFF and import from file, or convert to RGB first.']);
            end
        otherwise
            error('dmGEL:imArray2Gray8:badChannels', ...
                'Unsupported number of channels: %d (expected 1, 3 or 4).', nCh);
    end

    % --- Bring to a class that rgb2gray/im2uint8 handle --------------------
    if islogical(I)
        I = uint8(I) * 255;
    elseif isfloat(I)
        I = normalizeFloat(I, opts.FloatRange);
    elseif isa(I, 'int16')
        I = im2uint16(I);   % -32768..32767 -> 0..65535
    elseif ~(isa(I, 'uint8') || isa(I, 'uint16'))
        % int8, int32, uint32, int64, uint64: full class range -> [0,1]
        lo = double(intmin(class(I)));
        hi = double(intmax(class(I)));
        I = single((double(I) - lo) / (hi - lo));
    end
    Iview = I;

    % --- Color -> gray, then scale to uint8 --------------------------------
    if size(I, 3) == 3
        I = rgb2gray(I);
    end
    K = im2uint8(I);   % uint8 as is; uint16 -> round(v/65535*255); float clipped to [0,1]
end

%% ------------------------------------------------------------------------
function I = normalizeFloat(I, mode)
% Map single/double data to [0,1] according to mode; NaN/Inf -> 0.
    I(~isfinite(I)) = 0;
    mn = min(I(:));
    mx = max(I(:));
    switch mode
        case 'unit'
            % already in [0,1]; im2uint8 clips the rest
        case 'uint8'
            I = I / 255;
        case 'rescale'
            I = rescaleMinMax(I, mn, mx);
        otherwise % 'auto'
            if mn >= 0 && mx <= 1
                % [0,1] -> as is
            elseif mn >= 0 && mx <= 255
                I = I / 255;
            else
                I = rescaleMinMax(I, mn, mx);
            end
    end
    I = min(max(I, 0), 1); % same as I(I<0) = 0; I(I>1) = 1;
end

function I = rescaleMinMax(I, mn, mx)
    if mx > mn
        I = (I - mn) / (mx - mn);
    else
        I = zeros(size(I), 'like', I);   % constant image
    end
end

function opts = parseOptions(args)
    opts.FourChannel = 'error';
    opts.FloatRange  = 'auto';
    if mod(numel(args), 2) ~= 0
        error('dmGEL:imArray2Gray8:badArgs', 'Options must be Name-Value pairs.');
    end
    for k = 1:2:numel(args)
        name = args{k};
        val  = args{k + 1};
        if ~(ischar(name) || isstring(name))
            error('dmGEL:imArray2Gray8:badArgs', 'Option names must be text.');
        end
        if ~(ischar(val) || isstring(val))
            error('dmGEL:imArray2Gray8:badArgs', 'Value of "%s" must be text.', char(name));
        end
        val = lower(char(val));
        switch lower(char(name))
            case 'fourchannel'
                opts.FourChannel = checkValue(val, {'error', 'rgba'}, 'FourChannel');
            case 'floatrange'
                opts.FloatRange = checkValue(val, {'auto', 'unit', 'uint8', 'rescale'}, 'FloatRange');
            otherwise
                error('dmGEL:imArray2Gray8:badArgs', 'Unknown option "%s".', char(name));
        end
    end
end

function val = checkValue(val, allowed, name)
    if ~any(strcmp(val, allowed))
        error('dmGEL:imArray2Gray8:badArgs', '%s must be one of: %s.', ...
            name, strjoin(allowed, ', '));
    end
end
