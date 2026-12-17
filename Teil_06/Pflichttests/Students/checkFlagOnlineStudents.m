function [flagPositions, flagValues, lastFlagPosition] = checkFlagOnlineStudents(symbolDecision, flagExtendedNRZI, samplesPerSymDur, flagPositions, flagValues, lastFlagPosition, origin, frameSize)

% Build the template for three flags.
numberOfFlags = 3;
flagExtendedNRZI = [flagExtendedNRZI repmat(flagExtendedNRZI(samplesPerSymDur+1:end), 1, numberOfFlags - 1)];
threshholdCorr = length(flagExtendedNRZI)*0.5;

bytesToNextFlag = 10;
minDistanceToNextFlag = samplesPerSymDur*8*bytesToNextFlag;

% Use sample positions within this buffer.
if origin > 0
    flagPositionsLocal = flagPositions - origin * frameSize;
    lastFlagPositionLocal = lastFlagPosition - origin * frameSize;
else
    flagPositionsLocal = -inf;
    lastFlagPositionLocal = -inf;
end

% Match the flag in either polarity.
flag = 2 * flagExtendedNRZI(:) - 1;
[z, lags] = xcorr(symbolDecision(:), flag);
keep = lags >= 0 & lags <= numel(symbolDecision) - numel(flag);
positions = lags(keep) + 1;
scores = abs(z(keep));

% Keep the strongest match in each flag sequence.
for k = 1:numel(scores)
    position = positions(k);
    if scores(k) <= threshholdCorr || position <= lastFlagPositionLocal
        continue
    end

    if position - lastFlagPositionLocal > minDistanceToNextFlag
        flagPositionsLocal(end+1) = position;
        flagValues(end+1) = scores(k);
    elseif scores(k) > flagValues(end)
        flagPositionsLocal(end) = position;
        flagValues(end) = scores(k);
    end
    lastFlagPositionLocal = position;
end

% Convert back to positions in the full recording.
if ~isempty(flagPositionsLocal) && flagPositionsLocal(1) == -inf
    flagPositionsLocal(1) = [];
end

flagPositions = flagPositionsLocal + origin * frameSize;
lastFlagPosition = lastFlagPositionLocal + origin * frameSize;
