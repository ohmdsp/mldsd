function [x,tone] = hop_signal(fs,duration,fc,bandwidth,tones,rate)
% HOP_SIGNAL  Frequency hopping signal carrying random bits, with an amplitude of 1.
%   x = hop_signal(fs, duration, fc, bandwidth, tones, rate) jumps to a new
%   frequency for each bit, rate times per second. The frequency is picked at random
%   from equally spaced tones (all equally likely) that cover bandwidth, centered at
%   fc. Each bit moves it up or down by rate/2 (binary FSK). All in Hz.
%
%   [x,tone] = hop_signal(...) also gives the number of the tone used for each hop.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
per_hop = round(fs/rate);                           % samples in each hop
hops = ceil(duration*fs/per_hop);
tone = randi(tones,1,hops);
bit = randi([0 1],1,hops);
centers = fc + linspace(-bandwidth/2,bandwidth/2,tones);
f = centers(tone) + (bit - .5)*rate;
t = (0:per_hop-1).'/fs;
x = cos(2*pi*(t*f + rand(1,hops)));                 % one hop in each column
x = x(1:round(duration*fs));
end
