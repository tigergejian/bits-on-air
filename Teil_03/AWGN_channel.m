function [r, noise] = AWGN_channel(y, snrDB)
% Add real white Gaussian noise to a real sampled waveform.
% snrDB is signal power / noise power in dB; Inf means no noise.
% This implements measured signal power without requiring a toolbox.

    validateattributes(y, {'double'}, {'real', 'finite'});
    validateattributes(snrDB, {'numeric'}, {'real', 'scalar', 'nonnan'});
    if (~isvector(y) && ~isempty(y)) || snrDB == -Inf
        error('Use a real signal vector and a finite SNR or positive Inf.');
    end

    if isempty(y) || snrDB == Inf
        noise = zeros(size(y));
        r = y;
        return;
    end

    signalPower = mean(y(:).^2);
    snrLinear = 10^(snrDB / 10);
    noisePower = signalPower / snrLinear;

    noise = sqrt(noisePower) * randn(size(y));
    r = y + noise;
end
