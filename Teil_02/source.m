function bitsequence = source(sequence_length, p)

    % Generate independent uniform samples between 0 and 1
    uniform_samples = rand(1, sequence_length);
    
    % A sample at or above p produces a '1'
    is_one = uniform_samples >= p;
    
    % Convert logical values to numeric zeros and ones
    bitsequence = double(is_one);

end