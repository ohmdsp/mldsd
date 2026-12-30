function [x,use_window,info] = make_example(type,snr)
% MAKE_EXAMPLE  One random signal in noise, for training a signal classifier.
%   [x, use_window] = make_example(type, snr) makes 16,832 samples at 4000 Hz.
%   Use spectrogram_image(x, use_window) to turn it into a picture. type is
%     "chirp"   a chirp
%     "hop"     a frequency hopping signal
%     "cw"      neither of these
%   snr is the signal power over the noise power in the whole band, in dB. It isn't
%   used for "cw".
%
%   All types get noise and up to 6 other signals (tones, tones switched on and off,
%   and BPSK). Everything apart from the chirp or hopping signal is made the same way
%   for every type, so a network has to learn the signal itself and can't use some
%   other difference between the pictures.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
fs = 4000;
n = 16832;                                          % fills a 255 x 255 picture
top = .9*fs/2;                                      % highest frequency used
x = randn(1,n);                                     % noise, power of 1
info = struct('others',randi([0 6]),'tone',[],'tones',0);

%-Other signals, -10 to 12 dB
for i = 1:info.others
    f = 50 + (.8*fs/2 - 50)*rand;
    len = .3 + 3*rand;
    switch randi(3)
        case 1                                      % steady tone
            s = cos(2*pi*(f*(0:round(len*fs)-1)/fs + rand));
        case 2                                      % tone keyed on and off
            s = cos(2*pi*(f*(0:round(len*fs)-1)/fs + rand));
            key = rand(1,ceil(numel(s)/40)) > .4;   % 10 ms each
            s = s.*key(ceil((1:numel(s))/40));
        case 3                                      % BPSK
            rate = 20 + 130*rand;
            f = min(max(f, 50 + rate), top - rate);
            s = bpsk_signal(fs,len,f,rate,.2 + .8*rand);
    end
    x = place(x, s, -10 + 22*rand);
end

%-The signal to find
switch type
    case "chirp"
        f0 = max(400 + 100*randn, 50);
        f1 = min(1500 + 100*randn, top);
        shape = "linear";  if rand < .25, shape = "quadratic"; end
        len = min(max(.5 + .8*randn, .5), 4);
        x = place(x, chirp_signal(fs,len,f0,f1,shape), snr);
    case "hop"
        rate = 20 + 30*rand;
        bandwidth = min(max(1000 + 300*randn, 200), top - 100);
        fc = min(max(1000 + 100*randn, 50 + bandwidth/2), top - bandwidth/2);
        info.tones = randi([4 50]);
        len = min(max(1.8 + .5*randn, 1.8), 4);
        [s,info.tone] = hop_signal(fs,len,fc,bandwidth,info.tones,rate);
        x = place(x, s, snr);
    case "cw"
    otherwise
        error('make_example:type','type must be "chirp", "hop" or "cw".')
end

%-Some receivers don't pass the whole band, so filter one in five
if rand < .2
    x = bandpass_fir(x, .15 + .1*rand);
end
use_window = rand < .5;
end


%-Add a signal at a random time. It may be cut off at the end
function x = place(x,s,snr)
first = randi(floor(.75*numel(x)));
last = min(first + numel(s) - 1, numel(x));
x(first:last) = x(first:last) + sqrt(2*10^(snr/10))*s(1:last-first+1);
end

%-Remove a part of the band (edge, as a fraction of half the sample rate) at both ends
function y = bandpass_fir(x,edge)
k = -50:50;
ideal = @(w) w*sinc_(w*k);
h = (ideal(1-edge) - ideal(edge)).*(.54 + .46*cos(pi*k/50));
y = conv(x,h,'same');
end

function y = sinc_(t)
y = ones(size(t));
y(t~=0) = sin(pi*t(t~=0))./(pi*t(t~=0));
end
