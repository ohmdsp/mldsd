function x = chirp_signal(fs,duration,f0,f1,shape)
% CHIRP_SIGNAL  Tone that sweeps from f0 to f1 (Hz), with an amplitude of 1.
%   x = chirp_signal(fs, duration, f0, f1, shape) has sample rate fs (Hz) and lasts
%   duration seconds. shape is "linear" (default) or "quadratic", which starts
%   slowly and speeds up.
%
% Author: drohm
%-------------------------------------------------------------------------------
%-------------------------------------------------------------------------------
if nargin < 5, shape = "linear"; end
t = (0:round(duration*fs)-1)/fs;
if shape == "quadratic"
    cycles = f0*t + (f1 - f0)*t.^3/(3*duration^2);
else
    cycles = f0*t + (f1 - f0)*t.^2/(2*duration);
end
x = cos(2*pi*(cycles + rand));
end
