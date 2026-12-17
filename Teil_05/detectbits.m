function [bitsHat, E0, E1] = detectbits(r, Ns, tau0, tau1)

    % Count the complete symbols in the recording.
    r = r(:);
    numSymbols = floor(length(r) / Ns);

    % Create sine and cosine references for both frequencies.
    n = (0:Ns - 1).';
    c0 = cos(2 * pi * n / tau0);
    s0 = sin(2 * pi * n / tau0);
    c1 = cos(2 * pi * n / tau1);
    s1 = sin(2 * pi * n / tau1);

    % Measure the strength of each frequency, one symbol at a time.
    E0 = zeros(1, numSymbols);
    E1 = zeros(1, numSymbols);

    for k = 1:numSymbols
        idx = (k - 1) * Ns + (1:Ns);
        segment = r(idx);

        E0(k) = sum(segment .* c0)^2 + sum(segment .* s0)^2;
        E1(k) = sum(segment .* c1)^2 + sum(segment .* s1)^2;
    end

    % Choose the bit with the stronger frequency component.
    bitsHat = double(E1 > E0);

end
