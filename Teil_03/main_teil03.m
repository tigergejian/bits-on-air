function results = main_teil03(snrDB, n)
% Run and plot the complete Teil 3 transmission workflow.
% Examples: results = main_teil03; results = main_teil03(-10, 3);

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
        snrDB = settings.snrDB;
    end
    if nargin < 2
        n = settings.n;
    end
    validateattributes(snrDB, {'numeric'}, {'scalar', 'real', 'nonnan'});
    validateattributes(n, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite', 'odd'});
    rng(3);                 % Keep the short example repeatable.

    b = source(100, settings.p);
    encoded_bits = repencode(b, n);
    y = modulate(encoded_bits, true);
    [r, noise] = AWGN_channel(y, snrDB);
    detected_bits = demodulate(r, true);
    bhat = repdecode(detected_bits, n);
    [meanValue, stdValue] = drain(bhat);
    ber = calcBER(b, bhat);

    results.b = b;
    results.encoded_bits = encoded_bits;
    results.y = y;
    results.noise = noise;
    results.r = r;
    results.detected_bits = detected_bits;
    results.bhat = bhat;
    results.ber = ber;
    results.error_count = sum(b ~= bhat);
    results.mean_value = meanValue;
    results.std_value = stdValue;
    results.snrDB = snrDB;
    results.n = n;
    results.tauS = settings.tauS;

    workflowFigure = plot_workflow_teil03(results);
    signalFigure = plot_awgn_teil03(results);

    results.statistics = loop(settings.sequence_length, settings.p, ...
        settings.loopsize, n, snrDB);
    fprintf('\nTeil 3: SNR = %g dB, repetition n = %d\n', snrDB, n);
    disp(table(b(:), bhat(:), 'VariableNames', {'Sent', 'Received'}));
    fprintf('Short example: %d / %d bit errors, BER = %.6f\n', ...
        results.error_count, numel(b), ber);
    fprintf('Loop experiment: %d / %d bit errors, BER = %.6f\n', ...
        results.statistics.total_errors, results.statistics.total_bits, ...
        results.statistics.ber);

    outputFolder = fullfile(projectFolder, 'output');
    if ~isfolder(outputFolder)
        mkdir(outputFolder);
    end
    exportgraphics(workflowFigure, fullfile(outputFolder, 'teil03_workflow.png'), ...
        'Resolution', 150);
    exportgraphics(signalFigure, fullfile(outputFolder, 'teil03_awgn_demo.png'), ...
        'Resolution', 150);
    save(fullfile(outputFolder, 'teil03_demo.mat'), 'results');
    fprintf('Figures 1-4 are ready. Saved plots: %s\n', outputFolder);
end

function createDefaultData
    init_teil03;
end

function restoreEnvironment(oldFolder, oldPath, oldRandomState)
    cd(oldFolder);
    path(oldPath);
    rng(oldRandomState);
end
