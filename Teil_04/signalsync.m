function [offset, score, starts] = signalsync(a, b)
% Score each complete placement of the reference b in the recording a.
    
    a = double(a(:).');
    b = double(b(:).');
    
    if isempty(b) || numel(a) < numel(b)
        error('The reference must be nonempty and fit in the recording.');
    end

    [corrValues, lags] = xcorr(a, b);
    valid = lags >= 0 & lags <= numel(a) - numel(b);
    starts = lags(valid) + 1;
    score = corrValues(valid);
    [~, peak] = max(score);
    offset = starts(peak);
end
