tauS = 80;
tau0 = 20;
tau1 = 8;

debugPlots = true;

% Settings for the complete transmission experiment.
sequence_length = 1000;
p = 0.5;                    % Probability of sending a zero.
loopsize = 20;
n = 3;                      % Send each bit three times.
snrDB = -10;                % Noise level for the short demonstration.
snrValues = [-20 -15 -10 -5 0 10 20];

save('data.mat', 'tauS', 'tau0', 'tau1', 'debugPlots', ...
    'sequence_length', 'p', 'loopsize', 'n', 'snrDB', 'snrValues');
