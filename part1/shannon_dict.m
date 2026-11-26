function dict = shannon_dict(symbols, weights)
% SHANNON_DICT  Build a Shannon binary code table (own implementation).
%
%   dict = shannon_dict(symbols, weights)
%
%   symbols : 1xK vector of symbol codes
%   weights : 1xK symbol counts (exact integer arithmetic is used) or
%             probabilities (floating point arithmetic is used)
%
%   Shannon binary coding:
%     1) sort the symbols by decreasing probability p1 >= p2 >= ... >= pK
%     2) cumulative probability  F_i = p1 + ... + p_(i-1)   (F_1 = 0)
%     3) codeword length         l_i = ceil( log2(1/p_i) )
%     4) codeword = first l_i bits of the binary fraction of F_i
%
%   dict has the same fields as the one made by huffman_dict
%   (.symbols, .probs, .codes, .lengths) plus .cumProb (F_i).

    symbols = symbols(:)';
    weights = weights(:)';
    K       = numel(symbols);

    [w, order] = sort(weights, 'descend');
    symbols    = symbols(order);

    useInt = all(w == round(w));          % counts -> exact computation
    if useInt
        N = sum(w);                        % p_i = w_i / N, F_i = C_i / N
    else
        w = w / sum(w);
        N = 1;
    end

    codes   = cell(1, K);
    cumProb = zeros(1, K);
    C       = 0;                           % cumulative weight before symbol i

    for i = 1:K
        % ---- codeword length l_i = ceil(-log2 p_i) --------------------
        if useInt
            % smallest l with 2^(-l) <= w_i/N   <=>   2^l * w_i >= N
            L = 0;
            while (2^L) * w(i) < N
                L = L + 1;
            end
        else
            L = ceil(-log2(w(i)) - 1e-12); % tolerance for exact powers of 2
        end
        L = max(L, 1);                     % at least one bit (K = 1 case)

        % ---- first L bits of the binary fraction of F_i = C/N ---------
        code = blanks(L);
        r    = C;
        for j = 1:L
            r = 2 * r;                     % shift the fraction left by 1 bit
            if r >= N
                code(j) = '1';
                r = r - N;
            else
                code(j) = '0';
            end
        end

        codes{i}   = code;
        cumProb(i) = C / N;
        C          = C + w(i);
    end

    dict.symbols = symbols;
    dict.probs   = w / N;
    dict.codes   = codes;
    dict.lengths = cellfun(@numel, codes);
    dict.cumProb = cumProb;
end
