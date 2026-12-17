% Input: sampled real waveform, aligned to the first symbol.
% Output: row vector of detected bits.

function bhat = demodulate(r, showPlots)

    load('data.mat', 'tauS', 'tau0', 'tau1', 'debugPlots');

    % With one input, keep using the plot setting from data.mat.
    if nargin < 2
        showPlots = debugPlots;
    end

    r = reshape(r, 1, []);
    N = floor(numel(r) / tauS);

    if N == 0
        bhat = zeros(1, 0);
        return;
    end

    r = r(1:N * tauS);

    k = 0:(N * tauS - 1);
    c0 = cos(2 * pi * k / tau0);
    c1 = cos(2 * pi * k / tau1);

    v0 = r.*c0;
    v1 = r.*c1;

    V0 = reshape(v0, tauS, N);
    V1 = reshape(v1, tauS, N);

    z0 = sum(V0, 1);
    z1 = sum(V1, 1);

    difference = z1 - z0;
    bhat = difference > 0;

if showPlots
    figure(2);
    clf;

    subplot(7, 1, 1);
    plot(k, r);
    ylabel('r');

    subplot(7, 1, 2);
    plot(k, v0);
    ylabel('r*c0');

    subplot(7, 1, 3);
    stem(1:N, z0, 'filled');
    ylabel('z0');

    subplot(7, 1, 4);
    plot(k, v1);
    ylabel('r*c1');

    subplot(7, 1, 5);
    stem(1:N, z1, 'filled');
    ylabel('z1');

    subplot(7, 1, 6);
    stem(1:N, difference, 'filled');
    ylabel('z1-z0');

    subplot(7, 1, 7);
    stem(1:N, bhat, 'filled');
    ylim([-0.2 1.2]);
    ylabel('bhat');
    xlabel('Bit index');
end

end
