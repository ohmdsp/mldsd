function x = bpsk_signal(fs,duration,fc,rate,rolloff)
% BPSK_SIGNAL  BPSK signal carrying random bits, with the power of a tone of amplitude 1.
%   x = bpsk_signal(fs, duration, fc, rate, rolloff) sends rate bits per second at
%   carrier fc (Hz), with square-root raised cosine pulses. rolloff is from 0 to 1,
%   and the signal is rate*(1 + rolloff) wide.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
n = round(duration*fs);
per_bit = fs/rate;                                  % need not be a whole number
span = 6;                                           % pulse length, bits each side
bits = 2*randi([0 1],1,ceil(n/per_bit) + 2*span) - 1;
s = zeros(1,n);
for k = 1:numel(bits)
    center = (k - span)*per_bit;
    i = max(1,ceil(center - span*per_bit)) : min(n,floor(center + span*per_bit));
    s(i) = s(i) + bits(k)*pulse((i - center)/per_bit, rolloff);
end
x = s.*cos(2*pi*(fc*(0:n-1)/fs + rand));
end

%-Square-root raised cosine, t in bits, unit energy per bit
function h = pulse(t,b)
t = t + 1e-8;                                       % the small shift avoids 0/0
h = (sin(pi*t*(1-b)) + 4*b*t.*cos(pi*t*(1+b)))./(pi*t.*(1 - (4*b*t).^2));
end
