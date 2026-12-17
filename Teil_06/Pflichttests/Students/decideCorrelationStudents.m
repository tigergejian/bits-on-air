function symbolDecision = decideCorrelationStudents(samplesf0, samplesf1, ...
    fsample, fsymbol, f0, f1, samplesPerSymDur)

    % Use the same time grid as the course filters.
    t = linspace(0, 1/fsymbol, samplesPerSymDur).';
    ref0 = exp(1j * 2*pi*f0*t);
    ref1 = exp(1j * 2*pi*f1*t);
    
    % Compare each filtered channel with its own reference.
    [z0, lags] = xcorr(samplesf0(:), ref0);
    z1 = xcorr(samplesf1(:), ref1);
    keep = lags >= 0 & lags < numel(samplesf0);
    a0 = abs(z0(keep));
    a1 = abs(z1(keep));
    
    % Scale each decision by the stronger correlation at that sample.
    peak = max(a0, a1);
    symbolDecision = zeros(size(a0));
    active = peak > 0;
    symbolDecision(active) = (a1(active) - a0(active)) ./ peak(active);

end
