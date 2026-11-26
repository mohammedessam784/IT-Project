function [bitStr, bitVec] = shannon_encode(txt, dict)
% SHANNON_ENCODE  Encode a text with the Shannon code table.
%
%   [bitStr, bitVec] = shannon_encode(txt, dict)
%
%   txt    : char row vector
%   dict   : code table made by shannon_dict
%   bitStr : transmitted binary code as a char string of '0'/'1'
%   bitVec : the same bits as a numeric 0/1 row vector

    symIn = double(txt(:)');
    [found, idx] = ismember(symIn, dict.symbols);
    if ~all(found)
        error('shannon_encode:unknownSymbol', 'Text has a symbol that is not in the dictionary.');
    end

    bitStr = ['' dict.codes{idx}];
    bitVec = double(bitStr - '0');
end
