function [aligned, skip, pilotStart] = symbolsync(r, pilotWave, tauS)

    pilotStart = signalsync(r, pilotWave);

    skip = mod(pilotStart - 1, tauS);

    nSymbols = floor((numel(r) - skip) / tauS);

    aligned = reshape(r(skip + (1:nSymbols*tauS)), 1, []);

end