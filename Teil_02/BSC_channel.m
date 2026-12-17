function channel_bit_sequence = BSC_channel(bit_sequence, q)
    
    if q < 0 || q > 1

        error('q must be between 0 and 1.');

    end

    random_values = rand(size(bit_sequence));

    flip = random_values < q;
    
    channel_bit_sequence = double(xor(bit_sequence, flip));

end