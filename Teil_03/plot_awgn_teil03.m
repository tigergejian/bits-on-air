function fig = plot_awgn_teil03(results)
% Show the actual signals from one run, with matching sample axes.

    fig = figure(4);
    clf(fig);
    set(fig, 'Name', 'Teil 3 - Signals through the AWGN channel', ...
        'NumberTitle', 'off', 'Position', [100 40 1400 1000]);
    layout = tiledlayout(fig, 6, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(layout, sprintf('One complete transmission: SNR = %g dB, n = %d', ...
        results.snrDB, results.n));
    bitIndex = 1:numel(results.b);
    k = 0:numel(results.y)-1;

    nexttile(layout);
    stem(bitIndex, results.b, 'filled');
    ylim([-0.2 1.2]);
    xlim([0.5 numel(results.b)+0.5]);
    ylabel('b');
    title('1. Original bits from source (horizontal axis: original bit index)');
    grid on;

    nexttile(layout);
    stairs(0:numel(results.encoded_bits), ...
        [results.encoded_bits results.encoded_bits(end)], 'LineWidth', 1.2);
    xlim([0 numel(results.encoded_bits)]);
    ylim([-0.2 1.2]);
    ylabel('Encoded bits');
    title('2. After repetition encoding (horizontal axis: transmitted symbol index)');
    grid on;

    cleanAxis = nexttile(layout);
    plot(k, results.y);
    ylabel('y');
    title('3. Modulated waveform before noise (horizontal axis: sample index k)');
    grid on;

    noiseAxis = nexttile(layout);
    plot(k, results.noise);
    ylabel('noise');
    title('4. AWGN added to the waveform (horizontal axis: sample index k)');
    grid on;

    receivedAxis = nexttile(layout);
    plot(k, results.r);
    ylabel('r = y + noise');
    title('5. Received waveform (horizontal axis: sample index k)');
    grid on;
    linkaxes([cleanAxis noiseAxis receivedAxis], 'x');
    xlim(receivedAxis, [k(1) k(end)]);

    nexttile(layout);
    stairs([bitIndex bitIndex(end)+1]-0.5, [results.b results.b(end)], ...
        'LineWidth', 1.2);
    hold on;
    stem(bitIndex, results.bhat, 'filled');
    hold off;
    ylim([-0.2 1.2]);
    xlim([0.5 numel(results.b)+0.5]);
    ylabel('b and bhat');
    xlabel('Original bit index');
    title(sprintf('6. After demodulation and decoding: %d / %d bit errors', ...
        results.error_count, numel(results.b)));
    legend('Sent', 'Recovered', 'Location', 'eastoutside');
    grid on;
end
