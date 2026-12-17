function ber = calcBER(sent_bits, received_bits)

    sent_bits = sent_bits(:);
    received_bits = received_bits(:);

    N = numel(sent_bits);

    if N == 0 || numel(received_bits) ~= N
        error('Sqeuences must have the same nonzero length.');
    end

    errors = sum(sent_bits ~= received_bits);
    ber = errors / N;

end