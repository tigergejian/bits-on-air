function out = main_teil04(snrDB, seed, showPlots)
% Run the offline single-frame experiment in Figure 2 of Teil 4.
    if nargin < 1, snrDB = Inf; end
    if nargin < 2, seed = 4; end
    if nargin < 3, showPlots = true; end
    root = fileparts(fileparts(mfilename('fullpath')));
    addpath(fullfile(root,'Teil_02'), fullfile(root,'Teil_03'));
    config = load(fullfile(root,'Teil_03','data.mat'), 'tauS');
    tauS = config.tauS;
    rng(seed);
    out.sent = [0 1 1 0 1 0 0 1];
    n = 3;
    pre = [1 1 1 0 0 0 1 0 0 1 0];
    post = 1-pre;
    framed = addkeys(repencode(out.sent,n),pre,post);
    y = modulate(framed,false);
    pads = randi([5*tauS 30*tauS],1,2);
    clean = [zeros(1,pads(1)) y zeros(1,pads(2))];
    % AWGN_channel measures its input power. Reference SNR to the active frame.
    recording = AWGN_channel(clean,snrDB + 10*log10(numel(y)/numel(clean)));
    pilotWave = modulate(pre,false);
    [aligned,out.skip,out.pilotStart] = symbolsync(recording,pilotWave,tauS);
    detected = demodulate(aligned,false);
    [encoded,out.first,out.last,score] = framesync(detected,pre,post);
    out.pads = pads;
    out.received = [];
    out.ber = NaN;
    if numel(encoded) == n*numel(out.sent)
        out.received = repdecode(encoded,n);
        out.ber = calcBER(out.sent,out.received);
    end
    fprintf('Padding [%d %d] samples; pilot at sample %d; skipped %d samples.\n',pads,out.pilotStart,out.skip);
    fprintf('Markers at symbols %d and %d; BER = %g.\n',out.first,out.last,out.ber);
    if showPlots
        figure('Name','Teil 4 - Synchronisation');
        tiledlayout(3,1);
        nexttile; plot(recording); xline(out.pilotStart); ylabel('Amplitude'); xlabel('Recording sample');
        nexttile; stem(score,'.'); xline(out.first); xline(out.last); ylabel('Preamble score'); xlabel('Candidate symbol index');
        nexttile; stem(out.sent,'o'); hold on;
        if ~isempty(out.received), plot(out.received,'x'); legend('Sent','Recovered'); end
        ylim([-0.2 1.2]); ylabel('Bit'); xlabel('Payload bit index');
    end
end
