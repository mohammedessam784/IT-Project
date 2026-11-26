function [bitStr, bitVec] = huffman_encode(txt, dict)
% HUFFMAN_ENCODE  Encode a text (or any symbol sequence) with a code table.
%
%   [bitStr, bitVec] = huffman_encode(txt, dict)
%
%   txt    : char row vector (or numeric vector of symbol codes)
%   dict   : code table made by huffman_dict
%
%   bitStr : transmitted binary code as a char string, e.g. '0110100...'
%   bitVec : the same bits as a numeric row vector of 0/1 (ready to be
%            split into packets / channel coded in Part 2)
%
%   Each symbol is replaced by its codeword and the codewords are joined.

    symIn = double(txt(:)');

    % position of every input symbol inside the code table
    [found, idx] = ismember(symIn, dict.symbols);
    if ~all(found)
        bad = symIn(find(~found, 1));
        error('huffman_encode:unknownSymbol', ...
              'Symbol U+%04X is not in the dictionary.', bad);
    end

    % concatenate the codewords ('' in front keeps the result a char even
    % when the text is empty)
    bitStr = ['' dict.codes{idx}];
    bitVec = double(bitStr - '0');
end
