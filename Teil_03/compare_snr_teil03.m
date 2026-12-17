function comparison = compare_snr_teil03(n)
% Compare +10, -10 and -20 dB using identical bits and noise samples.
% Only the noise amplitude changes. Default n comes from data.mat.

    projectFolder = fileparts(mfilename('fullpath'));
    oldFolder = pwd;
    oldPath = path;
    oldRandomState = rng;
    cleanup = onCleanup(@() restoreEnvironment(oldFolder, oldPath, oldRandomState));
    cd(projectFolder);
    addpath(fullfile(fileparts(projectFolder), 'Teil_02'), '-end');
    if ~isfile('data.mat')
        createDefaultData;
    end
    settings = load('data.mat');
    if nargin < 1
        n = settings.n;
    end
    validateattributes(n, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite', 'odd'});

    %% Generate one message and one clean waveform for all three cases.
    rng(3);
    b = source(8, settings.p);
    encoded_bits = repencode(b, n);
    y = modulate(encoded_bits, false);
    snrValues = [10 -10 -20];
    noiseState = rng;
    received = zeros(numel(snrValues), numel(y));
    noises = zeros(size(received));
    recovered = zeros(numel(snrValues), numel(b));
    errorCounts = zeros(numel(snrValues), 1);
    noiseRMS = zeros(numel(snrValues), 1);

    for index = 1:numel(snrValues)
        % Replay the same random draws, then scale them for this SNR.
        rng(noiseState);
        [r, noise] = AWGN_channel(y, snrValues(index));
        detected_bits = demodulate(r, false);
        bhat = repdecode(detected_bits, n);

        received(index,:) = r;
        noises(index,:) = noise;
        recovered(index,:) = bhat;
        errorCounts(index) = sum(b ~= bhat);
        noiseRMS(index) = sqrt(mean(noise.^2));
    end

    comparison.snrDB = snrValues;
    comparison.n = n;
    comparison.b = b;
    comparison.encoded_bits = encoded_bits;
    comparison.y = y;
    comparison.noise = noises;
    comparison.r = received;
    comparison.bhat = recovered;
    comparison.summary = table(snrValues(:), noiseRMS, errorCounts, ...
        errorCounts/numel(b), 'VariableNames', ...
        {'SNR_dB', 'Noise_RMS', 'Bit_errors', 'BER_in_this_example'});

    %% One row per SNR: waveform on the left, recovered bits on the right.
    fig = figure(5);
    clf(fig);
    set(fig, 'Name', 'Teil 3 - SNR comparison', 'NumberTitle', 'off', ...
        'Position', [70 40 1500 1000]);
    layout = tiledlayout(fig, 3, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(layout, sprintf('Same 8 bits, same random noise pattern, repetition n = %d', n), ...
        'FontSize', 18);
    subtitle(layout, 'Waveforms: first 3 original bits, SAME amplitude scale. Bit panels: all 8 bits.', ...
        'FontSize', 12);

    sampleCount = min(numel(y), 3*n*settings.tauS);
    k = 0:sampleCount-1;
    commonLimit = max(2, ceil(max(abs(received(:,1:sampleCount)), [], 'all')/5)*5);
    bitIndex = 1:numel(b);
    cleanColor = [0.95 0.65 0.15];
    receivedColor = [0.20 0.65 0.95];
    correctColor = [0.20 0.75 0.50];
    errorColor = [1.00 0.30 0.28];

    for index = 1:numel(snrValues)
        nexttile(layout, 3*index-2, [1 2]);
        plot(k, received(index,1:sampleCount), 'Color', receivedColor, 'LineWidth', 0.9);
        hold on;
        plot(k, y(1:sampleCount), 'Color', cleanColor, 'LineWidth', 1.0);
        hold off;
        xlim([0 sampleCount-1]);
        ylim([-commonLimit commonLimit]);
        ylabel('Amplitude');
        xlabel('Sample index k');
        title(sprintf('%+g dB: received waveform (noise RMS = %.2f)', ...
            snrValues(index), noiseRMS(index)), 'FontSize', 14);
        legend('Received r', 'Clean reference y', 'Location', 'northeast', ...
            'Orientation', 'horizontal');
        grid on;

        nexttile(layout, 3*index);
        stairs([bitIndex bitIndex(end)+1]-0.5, [b b(end)], ...
            'Color', cleanColor, 'LineWidth', 1.4);
        hold on;
        stem(bitIndex, recovered(index,:), 'filled', 'Color', correctColor, ...
            'MarkerSize', 6, 'LineWidth', 1.1);
        wrong = recovered(index,:) ~= b;
        if any(wrong)
            plot(bitIndex(wrong), recovered(index,wrong), 'x', ...
                'Color', errorColor, 'MarkerSize', 14, 'LineWidth', 2.6);
        end
        hold off;
        ylim([-0.25 1.35]);
        xlim([0.5 numel(b)+0.5]);
        xticks(bitIndex);
        yticks([0 1]);
        xlabel('Original bit index');
        ylabel('Bit value');
        title(sprintf('%d / %d bits wrong', errorCounts(index), numel(b)), 'FontSize', 14);
        if any(wrong)
            legend('Sent', 'Recovered', 'Wrong bit', 'Location', 'southoutside', ...
                'Orientation', 'horizontal');
        else
            legend('Sent', 'Recovered', 'Location', 'southoutside', ...
                'Orientation', 'horizontal');
        end
        grid on;
    end

    % Keep the exported scientific plot readable in either desktop theme.
    background = [0.08 0.08 0.08];
    foreground = [0.92 0.92 0.92];
    set(fig, 'Color', background);
    set(findall(fig, 'Type', 'axes'), 'Color', background, ...
        'XColor', foreground, 'YColor', foreground, 'GridColor', [0.5 0.5 0.5]);
    set(findall(fig, 'Type', 'text'), 'Color', foreground);
    set(findall(fig, 'Type', 'legend'), 'Color', background, 'TextColor', foreground);

    outputFolder = fullfile(projectFolder, 'output');
    if ~isfolder(outputFolder)
        mkdir(outputFolder);
    end
    exportgraphics(fig, fullfile(outputFolder, 'teil03_snr_comparison.png'), ...
        'Resolution', 160, 'BackgroundColor', background);
    savefig(fig, fullfile(outputFolder, 'teil03_snr_comparison.fig'));
    save(fullfile(outputFolder, 'teil03_snr_comparison.mat'), 'comparison');
    disp(comparison.summary);
    fprintf('Sent bits: ');
    fprintf('%d ', b);
    fprintf('\n');
    for index = 1:numel(snrValues)
        fprintf('%+g dB:    ', snrValues(index));
        fprintf('%d ', recovered(index,:));
        fprintf('\n');
    end
    fprintf('Comparison shown in Figure 5 and saved in: %s\n', outputFolder);
end

function createDefaultData
    init_teil03;
end

function restoreEnvironment(oldFolder, oldPath, oldRandomState)
    cd(oldFolder);
    path(oldPath);
    rng(oldRandomState);
end
