function results = loop(sequence_length, p, loopsize, n, snrDB)
% Run complete transmissions and collect one BER and mean per run.
% p: probability of zero; n: positive odd repetition count.
% snrDB = Inf selects a noiseless channel. main_teil03 supplies the paths.

    if nargin < 4
        n = 1;
    end
    if nargin < 5
        snrDB = Inf;
    end

    validateattributes(sequence_length, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite'});
    validateattributes(p, {'numeric'}, ...
        {'scalar', 'real', '>=', 0, '<=', 1});
    validateattributes(loopsize, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite'});
    validateattributes(n, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite', 'odd'});

    ber_values = zeros(1, loopsize);
    error_counts = zeros(1, loopsize);
    mean_values = zeros(1, loopsize);
    std_values = zeros(1, loopsize);

    for run_index = 1:loopsize
        bits = source(sequence_length, p);
        encoded_bits = repencode(bits, n);
        y = modulate(encoded_bits, false);
        r = AWGN_channel(y, snrDB);
        detected_bits = demodulate(r, false);
        received_bits = repdecode(detected_bits, n);

        ber_values(run_index) = calcBER(bits, received_bits);
        error_counts(run_index) = sum(bits ~= received_bits);
        [mean_values(run_index), std_values(run_index)] = drain(received_bits);
    end

    results.total_bits = sequence_length * loopsize;
    results.total_errors = sum(error_counts);
    results.ber = results.total_errors / results.total_bits;
    results.ber_per_run = ber_values;
    results.mean_values = mean_values;
    results.std_values = std_values;
    results.n = n;
    results.snrDB = snrDB;
    results.last_sent_bits = bits;
    results.last_received_bits = received_bits;
end
