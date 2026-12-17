% Set the signal parameters and audio devices.
fs = 22044;
Ns = 80;
tau0 = 8;
tau1 = 20;
repetitions = 3;

pre = [1 1 1 0 0 0 1 0 0 1 0];
post = 1 - pre;

inputName = 'MacBook Air Microphone (Core Audio)';
outputName = 'MacBook Air Speakers (Core Audio)';

% Read the text and convert it to bytes and bits.
text = input('Enter text to send: ', 's');
bytes = unicode2native(text, 'UTF-8');

if isempty(bytes)
    error('Please enter some text.');
end

bits = reshape(dec2bin(bytes, 8).' - '0', 1, []);
fprintf('Bytes: ');
fprintf('%d ', bytes);
fprintf('\nBits: ');
fprintf('%d', bits);
fprintf('\n');

% Send up to 32 bytes at a time.
receivedBytes = uint8([]);

for first = 1:32:length(bytes)
    last = min(first + 31, length(bytes));
    packet = bytes(first:last);
    tx = send(packet, Ns, tau0, tau1, pre, post, repetitions);

    % Start recording before playing the signal.
    inputID = audiodevinfo(1, inputName);
    recorder = audiorecorder(fs, 16, 1, inputID);
    record(recorder);
    pause(0.3);

    fprintf('Sending packet %d...\n', ceil(first / 32));

    try
        playsound(tx, fs, outputName);
    catch err
        stop(recorder);
        rethrow(err);
    end

    pause(0.1);
    stop(recorder);
    rx = getaudiodata(recorder, 'double');

    % Find and decode the packet in the recording.
    [packetReceived, startSample, E0, E1, detected] = receive(rx, Ns, tau0, tau1, pre, post, repetitions);

    % Plot the signals and the detected bits.
    figure(1);

    subplot(2, 2, 1);
    plot((0:length(tx) - 1) / fs, tx);
    title('Transmit signal');
    xlabel('Time (s)');
    ylabel('Amplitude');

    subplot(2, 2, 2);
    plot((0:length(rx) - 1) / fs, rx);

    if ~isempty(startSample)
        xline((startSample - 1) / fs);
    end

    title('Microphone recording');
    xlabel('Time (s)');
    ylabel('Amplitude');

    subplot(2, 2, 3);
    cla;

    if ~isempty(E0)
        plot(E0);
        hold on;
        plot(E1);
        hold off;
        legend('E0', 'E1');
    end

    title('Frequency detection');
    xlabel('Symbol');

    subplot(2, 2, 4);
    stairs(detected);
    ylim([-0.2 1.2]);
    title('Detected frame bits');
    xlabel('Symbol');
    ylabel('Bit');
    drawnow;

    % Save the latest recording and result.
    if ~exist('output', 'dir')
        mkdir('output');
    end

    save('output/last_transmission.mat', 'tx', 'rx', 'fs', 'startSample', 'packetReceived');
    audiowrite('output/last_recording.wav', rx, fs, 'BitsPerSample', 16);

    % Add this packet to the received message.
    if isempty(packetReceived)
        error('Packet %d failed. Check the speakers, microphone and volume, then try again.', ceil(first / 32));
    end

    receivedBytes = [receivedBytes packetReceived];
end

% Convert all received bytes back to text.
receivedText = native2unicode(receivedBytes, 'UTF-8');
fprintf('\nReceived text: %s\n', receivedText);

if isequal(bytes, receivedBytes)
    fprintf('Success: all received bytes match.\n');
else
    fprintf('Warning: the received bytes differ from the transmitted bytes.\n');
end
