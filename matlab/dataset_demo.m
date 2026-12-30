% Script: dataset_demo.m
%
% Shows examples of the pictures made by make_dataset, from weak to strong signals.
% Time goes across and frequency goes down.
%
% No toolboxes needed.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
clear; close all
rng(3)
types = ["chirp" "hop" "cw"];
snr = [-7 -3 1 5 10];                               % dB

figure('Position',[60 60 1200 760])
tiledlayout(numel(types),numel(snr),'TileSpacing','compact')
for type = types
    for s = snr
        [x,use_window] = make_example(type,s);
        nexttile
        imagesc(spectrogram_image(x,use_window))
        axis image off
        if type == "cw", title('cw (other signals only)'), else, title(sprintf('%s, %d dB',type,s)), end
    end
end
colormap gray
