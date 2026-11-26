function dict = huffman_dict(symbols, probs)
% HUFFMAN_DICT  Build a binary Huffman code table (own implementation).
%
%   dict = huffman_dict(symbols, probs)
%
%   symbols : 1xK vector of symbol codes (e.g. double(char) values)
%   probs   : 1xK probabilities (or counts - they are normalised here)
%
%   dict    : struct with fields
%       .symbols  1xK symbol codes   (sorted by decreasing probability)
%       .probs    1xK probabilities  (same order)
%       .codes    1xK cell array of codewords as char strings of '0'/'1'
%       .lengths  1xK codeword lengths
%
%   Algorithm: repeatedly merge the two least-probable nodes. Every leaf
%   that belongs to the first merged node gets a '1' added to the FRONT of
%   its codeword, every leaf of the second node gets a '0'. When only one
%   node (the root) is left, each leaf holds its complete codeword.

    symbols = symbols(:)';
    probs   = probs(:)' / sum(probs);       % make sure probabilities sum to 1
    K       = numel(symbols);

    % keep the table ordered from the most to the least probable symbol
    [probs, order] = sort(probs, 'descend');
    symbols        = symbols(order);

    codes = repmat({''}, 1, K);

    if K == 1
        % a source with one symbol still needs one bit per symbol
        codes{1} = '0';
    else
        nodeProb   = probs;              % probability of every active node
        nodeLeaves = num2cell(1:K);      % leaves (symbols) under every node

        while numel(nodeProb) > 1
            % find the two nodes with the smallest probabilities
            [~, idx] = sort(nodeProb, 'ascend');
            a = idx(1);                  % smallest       -> branch '1'
            b = idx(2);                  % second smallest -> branch '0'

            for leaf = nodeLeaves{a}
                codes{leaf} = ['1' codes{leaf}];
            end
            for leaf = nodeLeaves{b}
                codes{leaf} = ['0' codes{leaf}];
            end

            % replace the two nodes by their parent node
            keep           = true(1, numel(nodeProb));
            keep([a b])    = false;
            nodeProb       = [nodeProb(keep),   nodeProb(a) + nodeProb(b)];
            nodeLeaves     = [nodeLeaves(keep), {[nodeLeaves{a}, nodeLeaves{b}]}];
        end
    end

    dict.symbols = symbols;
    dict.probs   = probs;
    dict.codes   = codes;
    dict.lengths = cellfun(@numel, codes);
end
