function playsound(x, fs, outputName)

    % Use the laptop speakers unless another output is given.
    if nargin < 3
        outputName = 'MacBook Air Speakers (Core Audio)';
    end

    outputID = audiodevinfo(0, outputName);

    % Lower the volume and add a short silence at both ends.
    x = 0.2 * x(:);
    pad = zeros(round(0.3 * fs), 1);
    x = [pad; x; pad];

    % Wait until the whole signal has finished playing.
    player = audioplayer(x, fs, 16, outputID);
    playblocking(player);

end
