function make_dataset(folder,opts)
% MAKE_DATASET  Folders of spectrogram pictures for training a signal classifier.
%   make_dataset(folder) makes the folders chirp, cw and hop inside folder, with
%   gray 255 x 255 JPEG pictures of each type (see MAKE_EXAMPLE). TF_DSD_Tutorial.ipynb
%   reads these folders. File names give the signal-to-noise ratio and a number:
%   posex_n3.52db_17.jpg is -3.52 dB.
%
%   Options:
%     Count   pictures of each type (5000)
%     SNR     lowest and highest signal-to-noise ratio, in dB ([-7 12])
%     Seed    makes the same pictures again. Use a different one for the training
%             and test pictures (1)
%
%   Example:
%     make_dataset("multi/train", Count=5000, Seed=1)
%     make_dataset("multi/test",  Count=1000, Seed=2)
%
%   No toolboxes needed.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
arguments
    folder (1,1) string
    opts.Count (1,1) double {mustBeInteger,mustBePositive} = 5000
    opts.SNR (1,2) double = [-7 12]
    opts.Seed (1,1) double {mustBeInteger,mustBeNonnegative} = 1
end
types = ["chirp" "cw" "hop"];
for type = types                                    % don't mix with older pictures
    if ~isempty(dir(fullfile(folder,type,'*.jpg')))
        error('make_dataset:exists','%s already has pictures. Choose another folder.', fullfile(folder,type))
    end
end
old = rng(opts.Seed,'twister');
restore = onCleanup(@() rng(old));
for type = types
    out = fullfile(folder,type);
    if ~isfolder(out), mkdir(out), end
    for i = 1:opts.Count
        snr = opts.SNR(1) + diff(opts.SNR)*rand;
        [x,use_window] = make_example(type,snr);
        if type == "cw"
            name = sprintf('negex_%d.jpg',i);
        else
            name = sprintf('posex_%sdb_%d.jpg', strrep(sprintf('%.2f',snr),'-','n'), i);
        end
        imwrite(spectrogram_image(x,use_window), fullfile(out,name), 'Quality',95)
    end
    fprintf('%s: %d pictures\n', out, opts.Count)
end
end
