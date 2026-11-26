function [symbols, counts, probs, info, H] = symbol_stats(txt)
% SYMBOL_STATS  Probability, self-information and entropy of a text.
%
%   [symbols, counts, probs, info, H] = symbol_stats(txt)
%
%   symbols : 1xK distinct symbols (double codes of the characters)
%   counts  : 1xK number of times each symbol appears
%   probs   : 1xK probability       p_i = counts_i / N
%   info    : 1xK self-information  I_i = -log2(p_i)          [bits]
%   H       : entropy               H   = sum p_i * I_i        [bits/symbol]

    x = double(txt(:)');                       % every character as a number
    if isempty(x)
        error('symbol_stats:empty', 'The text is empty.');
    end

    [symbols, ~, idx] = unique(x);             % distinct symbols
    counts = accumarray(idx(:), 1)';           % occurrences of each symbol
    probs  = counts / numel(x);
    info   = -log2(probs);
    H      = sum(probs .* info);
end
