function [mu_N, sigma_N] = drain(bitsequence)
    
    mu_N = mean(bitsequence);

    sigma_N = std(bitsequence);

end
