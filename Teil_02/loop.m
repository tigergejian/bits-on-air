function mean_values = loop(sequence_length, p, loopsize)

    % Allocate storage for the sample means
    mean_values = zeros(1, loopsize);
    
    % Generate and analyse a new sequence in every iteration
    for run_index = 1:loopsize
    
        bits = source(sequence_length, p);
    
        [mu_N, ~] = drain(bits);
    
        mean_values(run_index) = mu_N;
    
    end
    
    % Display the distribution of the sample means
    figure;
    hist(mean_values, 20);
    
    xlim([0, 1]);
    xlabel('Sample mean');
    ylabel('Number of sequences');
    title('Histogram of sample means');

end