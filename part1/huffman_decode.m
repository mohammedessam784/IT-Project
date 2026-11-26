function [txt, nInvalid] = huffman_decode(bits, dict)
% HUFFMAN_DECODE  Decode a bit stream with a prefix code table (tree walk).
%
%   [txt, nInvalid] = huffman_decode(bits, dict)
%
%   bits     : char string of '0'/'1'  OR  numeric/logical vector of 0/1
%   dict     : code table made by huffman_dict (the receiver knows it)
%
%   txt      : decoded symbols as a char row vector
%   nInvalid : number of times the bits led to a path that is not in the
%              code tree (0 for an error-free stream). Useful in Part 2,
%              when channel errors may corrupt the bits.
%
%   Method: the code tree is rebuilt from the table. Starting at the root,
%   each bit moves to the left (0) or right (1) child. When a leaf is
%   reached its symbol is output and the walk restarts at the root.

    % ---- accept both bit formats --------------------------------------
    if ischar(bits)
        b = (bits(:)' == '1');
    else
        b = logical(bits(:)');
    end

    % ---- build the code tree -----------------------------------------
    % child(n,1) = node reached with bit 0, child(n,2) = with bit 1
    % leafIdx(n) = index of the symbol stored at node n (0 = internal node)
    maxNodes = 1 + sum(dict.lengths);
    child    = zeros(maxNodes, 2);
    leafIdx  = zeros(maxNodes, 1);
    nNodes   = 1;                           % node 1 is the root

    for k = 1:numel(dict.symbols)
        node = 1;
        code = dict.codes{k};
        for j = 1:numel(code)
            br = (code(j) == '1') + 1;      % 1 for '0', 2 for '1'
            if child(node, br) == 0
                nNodes = nNodes + 1;
                child(node, br) = nNodes;
            end
            node = child(node, br);
        end
        leafIdx(node) = k;
    end

    % ---- walk the tree ------------------------------------------------
    out      = zeros(1, numel(b));          % at most one symbol per bit
    nOut     = 0;
    nInvalid = 0;
    node     = 1;

    for i = 1:numel(b)
        node = child(node, b(i) + 1);
        if node == 0                        % path not in the tree
            nInvalid = nInvalid + 1;
            node = 1;                       % resynchronise at the root
            continue;
        end
        if leafIdx(node) > 0                % reached a leaf -> output symbol
            nOut       = nOut + 1;
            out(nOut)  = dict.symbols(leafIdx(node));
            node       = 1;
        end
    end

    if node ~= 1
        warning('huffman_decode:trailingBits', ...
                'The bit stream ended in the middle of a codeword.');
    end

    txt = char(out(1:nOut));
end
