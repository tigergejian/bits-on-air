function encoded_bits = repencode(bit_sequence, n)

    if n < 1 || n ~= floor(n) || mod(n, 2) == 0
        error('n must be a positive odd integer.');
    end
    
    % Arrange the input bits in one row
    bit_sequence = reshape(bit_sequence, 1, []);
    
    % Each column contains n copies of one input bit
    bit_matrix = repmat(bit_sequence, n, 1);
    
    % Read the columns consecutively into one row
    encoded_bits = reshape(bit_matrix, 1, []);

end