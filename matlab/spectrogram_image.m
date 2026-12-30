function S = spectrogram_image(x,use_window)
% SPECTROGRAM_IMAGE  255 x 255 gray picture of a signal, for a neural network.
%   S = spectrogram_image(x, use_window) has time going across and frequency going
%   down, from 0 to half the sample rate. Values are magnitudes from 0 to 1. x needs
%   16,832 real samples (512-point FFT, 64 samples between columns). use_window = true
%   applies a Hamming window (default).
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
if nargin < 2, use_window = true; end
nfft = 512;  step = 64;  size_out = 255;
start = (0:size_out-1)*step;
if numel(x) < start(end) + nfft, error('spectrogram_image:length','x needs at least %d samples.', start(end) + nfft); end
x = x(:);
blocks = x((1:nfft).' + start);
if use_window
    blocks = blocks.*(.54 - .46*cos(2*pi*(0:nfft-1).'/(nfft-1)));
end
S = abs(fft(blocks));
S = S(1:size_out,:);
S = S/max(S(:));
end
