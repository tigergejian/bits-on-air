function tx = send(bytes, Ns, tau0, tau1, pre, post, repetitions)

    % Check the repetition count and packet size.
    if ~ismember(repetitions, [1 3 5])
        error('Use 1, 3 or 5 repetitions.');
    end

    bytes = uint8(bytes(:).');

    if isempty(bytes) || length(bytes) > 32
        error('Each packet must contain 1 to 32 bytes.');
    end

    % Add the byte count at the front and a checksum at the end.
    packet = [uint8(length(bytes)) bytes];
    checksum = uint8(mod(sum(double(packet)), 256));
    packet = [packet checksum];

    % Repeat each bit, then add the preamble and postamble.
    bits = reshape(dec2bin(packet, 8).' - '0', 1, []);
    coded = repelem(bits, repetitions);
    frame = [pre coded post];

    % Create one sine wave for each bit value.
    n = (0:Ns - 1).';
    s0 = sin(2 * pi * n / tau0);
    s1 = sin(2 * pi * n / tau1);

    % Join the sine waves to form the transmit signal.
    tx = zeros(length(frame) * Ns, 1);

    for k = 1:length(frame)
        idx = (k - 1) * Ns + (1:Ns);

        if frame(k) == 0
            tx(idx) = s0;
        else
            tx(idx) = s1;
        end
    end

end
