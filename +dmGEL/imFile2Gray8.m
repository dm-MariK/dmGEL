function [K, Iview, info] = imFile2Gray8(fileName, varargin)
%IMFILE2GRAY8 Read an image file and convert it to grayscale uint8.
%
%   K = dmGEL.imFile2Gray8(fileName)
%   [K, Iview, info] = dmGEL.imFile2Gray8(fileName, Name, Value, ...)
%
%   fileName - path to an image file readable by imread.
%   K        - M-by-N uint8 grayscale image, intensities scaled (never clipped)
%              to 0..255.
%   Iview    - color/gray image suitable for display/storage as OriginalImg
%              (palette applied, alpha dropped, CMYK converted to sRGB).
%   info     - imfinfo struct of the frame that was read.
%   Name-Value options are passed to dmGEL.imArray2Gray8 ('FloatRange').
%
%   Handled cases:
%     * Indexed images (palette PNG/GIF/BMP/TIFF): the colormap is applied (ind2rgb).
%     * Multi-frame GIF/TIFF: the first frame is used.
%     * Alpha channel (PNG, RGBA/gray+alpha TIFF, JPEG 2000 ...): dropped.
%     * CMYK TIFF (PhotometricInterpretation 'Separated'): converted to sRGB
%       with applycform(I, makecform('cmyk2srgb')).
%     * CMYK JPEG: rejected with a clear error (Adobe CMYK JPEGs are often
%       stored inverted, so a reliable conversion is not possible here).
%     * Integer data with fewer significant bits than the container
%       (e.g. 12-bit JPEG/TIFF read as uint16) are scaled by 2^BitsPerSample-1.
%
%   See also dmGEL.imArray2Gray8, imread, imfinfo.

    % --- Validate file name ------------------------------------------------
    if ~((ischar(fileName) && isrow(fileName)) || (isstring(fileName) && isscalar(fileName)))
        error('dmGEL:imFile2Gray8:badFileName', 'File name must be a character vector or string scalar.');
    end
    fileName = char(fileName);
    if exist(fileName, 'file') ~= 2
        error('dmGEL:imFile2Gray8:fileNotFound', 'File not found: %s', fileName);
    end

    % --- File info ---------------------------------------------------------
    try
        infoAll = imfinfo(fileName);
    catch ME
        error('dmGEL:imFile2Gray8:unknownFormat', ...
            'Cannot recognize "%s" as an image file:\n%s', fileName, ME.message);
    end
    info = infoAll(1);
    fmt  = lower(char(info.Format));
    isTiff = any(strcmp(fmt, {'tif', 'tiff'}));
    isJpeg = any(strcmp(fmt, {'jpg', 'jpeg'}));
    photo  = '';
    if isfield(info, 'PhotometricInterpretation')
        photo = char(info.PhotometricInterpretation);
    end

    % Reject CMYK JPEG before reading (imread may return 4 inverted channels)
    if isJpeg && isfield(info, 'NumberOfSamples') && isequal(info.NumberOfSamples, 4)
        error('dmGEL:imFile2Gray8:cmykJpeg', ...
            ['"%s" is a CMYK JPEG, which is not supported.\n', ...
             'Save it as RGB/grayscale (or as a CMYK TIFF) and import again.'], fileName);
    end
    if isTiff && any(strcmpi(photo, {'CIELab', 'ICCLab', 'ITULab'}))
        error('dmGEL:imFile2Gray8:labTiff', ...
            'L*a*b* TIFF ("%s") is not supported. Save it as RGB or grayscale.', fileName);
    end

    % --- Read (first frame only for multi-frame formats) -------------------
    try
        if isTiff || strcmp(fmt, 'gif')
            [I, map] = imread(fileName, 1);
        else
            [I, map] = imread(fileName);   % PNG alpha is a separate output and is not requested
        end
    catch ME
        error('dmGEL:imFile2Gray8:readFailed', 'Cannot read "%s":\n%s', fileName, ME.message);
    end
    if isempty(I)
        error('dmGEL:imFile2Gray8:empty', 'File "%s" contains no image data.', fileName);
    end
    I = I(:, :, :, 1);   % safety: some readers may return M-by-N-by-C-by-F

    % --- Indexed image: apply the palette ----------------------------------
    if ~isempty(map)
        I = ind2rgb(I, map);   % double RGB in [0,1]; handles 0-based uint8/uint16 indices
    end

    % --- Channels: CMYK, alpha ---------------------------------------------
    nCh = size(I, 3);
    if isTiff && strcmpi(photo, 'Separated')
        if nCh < 4
            error('dmGEL:imFile2Gray8:badSeparated', ...
                'TIFF "%s" is marked as Separated (CMYK) but has %d channel(s).', fileName, nCh);
        end
        if isfield(info, 'InkSet') && isequal(info.InkSet, 2)
            error('dmGEL:imFile2Gray8:notCmyk', ...
                'TIFF "%s" uses a non-CMYK ink set, which is not supported.', fileName);
        end
        I = scaleSignificantBits(I(:, :, 1:4), info);   % drop extra (alpha) samples
        I = applycform(I, makecform('cmyk2srgb'));
    else
        if isJpeg && nCh == 4
            % NumberOfSamples was missing but the data are 4-channel
            error('dmGEL:imFile2Gray8:cmykJpeg', ...
                '"%s" is a CMYK JPEG, which is not supported. Save it as RGB/grayscale.', fileName);
        end
        if nCh == 2
            I = I(:, :, 1);         % gray + alpha
        elseif nCh >= 4
            I = I(:, :, 1:3);       % RGB + alpha (+ extra samples)
        end
        if isempty(map)
            I = scaleSignificantBits(I, info);
        end
    end

    % --- Final conversion (shared with Workspace import) -------------------
    [K, Iview] = dmGEL.imArray2Gray8(I, varargin{:});
end

%% ------------------------------------------------------------------------
function I = scaleSignificantBits(I, info)
% Stretch integer data whose real bit depth is lower than its container
% (e.g. 12-bit samples in uint16) to the full class range.
    if ~(isa(I, 'uint8') || isa(I, 'uint16'))
        return
    end
    bps = [];
    if isfield(info, 'BitsPerSample') && ~isempty(info.BitsPerSample)
        bps = double(info.BitsPerSample(1));            % TIFF (per sample)
    elseif isfield(info, 'BitDepth') && isfield(info, 'NumberOfSamples') ...
            && ~isempty(info.BitDepth) && ~isempty(info.NumberOfSamples) && info.NumberOfSamples > 0
        bps = double(info.BitDepth) / double(info.NumberOfSamples);   % JPEG
    end
    containerBits = 8 * isa(I, 'uint8') + 16 * isa(I, 'uint16');
    if isempty(bps) || bps ~= round(bps) || bps <= 1 || bps >= containerBits
        return
    end
    maxVal = 2^bps - 1;
    if double(max(I(:))) > maxVal
        return   % data exceed the declared depth: trust the container
    end
    I = cast(round(double(I) * (double(intmax(class(I))) / maxVal)), class(I));
end
