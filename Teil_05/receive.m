function [bytesHat, startSample, E0, E1, frameHat] = receive(rx, Ns, tau0, tau1, pre, post, repetitions)

    % Leave the outputs empty if no valid packet is found.
    bytesHat = uint8([]);
    startSample = [];
    E0 = [];
    E1 = [];
    frameHat = [];
    bestScore = 0.7;

    rx = rx(:) - mean(rx);

    % Try every possible sample offset within one symbol.
    for skip = 0:Ns - 1
        [detected, energy0, energy1] = detectbits(rx(skip + 1:end), Ns, tau0, tau1);
        strength = (energy1 - energy0) ./ (energy0 + energy1 + eps);

        % Look for the preamble, allowing one wrong bit.
        for k = 1:length(detected) - length(pre) + 1
            if sum(detected(k:k + length(pre) - 1) ~= pre) > 1
                continue;
            end

            first = k + length(pre);

            if first + 8 * repetitions - 1 > length(detected)
                continue;
            end

            % Decode the first byte to find the number of data bytes.
            repeatedLength = detected(first:first + 8 * repetitions - 1);
            lengthBits = sum(reshape(repeatedLength, repetitions, []), 1) > repetitions / 2;
            byteCount = bin2dec(char(lengthBits + '0'));

            if byteCount < 1 || byteCount > 32
                continue;
            end

            % Include one length byte and one checksum byte.
            codedLength = (byteCount + 2) * 8 * repetitions;
            postStart = first + codedLength;
            last = postStart + length(post) - 1;

            % Check that the full packet and its postamble are present.
            if last > length(detected)
                continue;
            end

            if sum(detected(postStart:last) ~= post) > 1
                continue;
            end

            % Use majority voting, then turn each group of 8 bits into a byte.
            coded = detected(first:postStart - 1);
            bits = sum(reshape(coded, repetitions, []), 1) > repetitions / 2;
            packet = uint8(bin2dec(char(reshape(bits, 8, []).' + '0'))).';

            % Reject the packet if the checksum does not match.
            checksum = mod(sum(double(packet(1:end - 1))), 256);

            if checksum ~= double(packet(end))
                continue;
            end

            % Keep the valid packet with the clearest preamble and postamble.
            preScore = mean(strength(k:first - 1) .* (2 * pre - 1));
            postScore = mean(strength(postStart:last) .* (2 * post - 1));
            score = (preScore + postScore) / 2;

            if score > bestScore
                bestScore = score;
                bytesHat = packet(2:end - 1);
                startSample = skip + (k - 1) * Ns + 1;
                E0 = energy0(k:last);
                E1 = energy1(k:last);
                frameHat = detected(k:last);
            end
        end
    end

end
