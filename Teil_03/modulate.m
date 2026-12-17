function y = modulate(b, showPlots)

load('data.mat', 'tauS', 'tau0', 'tau1', 'debugPlots');

% With one input, keep using the plot setting from data.mat.
if nargin < 2
    showPlots = debugPlots;
end

b = reshape(b, 1, []);

N = numel(b);

if N == 0
    y = zeros(1, 0);
    return;
end

B = repmat(b, tauS, 1);
bLong = reshape(B, 1, []);

k = 0:(N * tauS - 1);
c0 = cos(2 * pi * k / tau0);
c1 = cos(2 * pi * k / tau1);

y0 = (1 - bLong) .* c0;
y1 = bLong .* c1;

y = y0 + y1;

if showPlots
    figure(1);
    clf;

    subplot(5, 1, 1);
    stem(1:N, b, 'filled');
    ylim([-0.2 1.2]);
    ylabel('b');

    subplot(5, 1, 2);
    plot(k, bLong, 'b.');
    ylim([-0.2 1.2]);
    ylabel('bLong');

    subplot(5, 1, 3);
    plot(k, y0);
    ylabel('y0');

    subplot(5, 1, 4);
    plot(k, y1);
    ylabel('y1');

    subplot(5, 1, 5);
    plot(k, y);
    ylabel('y');
    xlabel('Sample index k');
end



end
