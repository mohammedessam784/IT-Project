function txt = shannon_decode(bits, dict)
% SHANNON_DECODE  Decode a Shannon-coded bit stream (codeword look-up).
%
%   txt = shannon_decode(bits, dict)
%
%   bits : char string of '0'/'1' or numeric 0/1 vector
%   dict : code table made by shannon_dict
%
%   Method: bits are collected one by one into a buffer. Because the
%   Shannon code is a prefix code, as soon as the buffer equals one of the
%   codewords that codeword is complete: its symbol is output and the
%   buffer is emptied.

    if ~ischar(bits)
        bits = char(double(bits(:)') + '0');
    end

    codeMap = containers.Map(dict.codes, num2cell(dict.symbols));
    maxLen  = max(dict.lengths);

    out      = zeros(1, numel(bits));
    nOut     = 0;
    startPos = 1;                          % first bit of the current codeword

    for i = 1:numel(bits)
        word = bits(startPos:i);
        if isKey(codeMap, word)
            nOut      = nOut + 1;
            out(nOut) = codeMap(word);
            startPos  = i + 1;
        elseif numel(word) >= maxLen
            error('shannon_decode:invalid', 'Invalid codeword at bit %d.', startPos);
        end
    end

    if startPos <= numel(bits)
        warning('shannon_decode:trailingBits', ...
                'The bit stream ended in the middle of a codeword.');
    end

    txt = char(out(1:nOut));
end
