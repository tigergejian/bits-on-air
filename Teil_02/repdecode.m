function decoded_bits = repdecode(received_bits, n)

    if n < 1 || n ~= floor(n) || mod(n, 2) == 0
        error('n must be a positive odd integer.');
    end
    
    if mod(numel(received_bits), n) ~= 0
        error('The received length must be a multiple of n.');
    end
    
    % Each column contains one received codeword
    received_blocks = reshape(received_bits, n, []);
    
    % Calculate the fraction of ones in each codeword
    fraction_of_ones = mean(received_blocks, 1);
    
    % Decide which bit occurs more often
    decoded_bits = double(fraction_of_ones > 0.5);

end