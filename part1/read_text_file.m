function [txt, encoding] = read_text_file(fileName)
% READ_TEXT_FILE  Read a whole .txt file exactly as it is (no lines removed).
%
%   [txt, encoding] = read_text_file(fileName)
%
%   The file is read as UTF-8 (works for English and Arabic). If the bytes
%   are not valid UTF-8 (the decoder then gives the replacement character
%   U+FFFD) the file is read again as Windows-1256, the usual Arabic ANSI
%   encoding. Spaces, punctuation, tabs and line breaks (LF or CR LF) are
%   all kept as normal symbols.

    encoding = 'UTF-8';
    txt = read_with(fileName, encoding);

    if any(txt == char(65533))
        encoding = 'windows-1256';
        txt = read_with(fileName, encoding);
        warning('read_text_file:encoding', ...
                'File is not valid UTF-8; it was read as %s.', encoding);
    end
end

function txt = read_with(fileName, encoding)
    fid = fopen(fileName, 'r', 'n', encoding);
    if fid == -1
        error('read_text_file:open', 'Cannot open file: %s', fileName);
    end
    txt = fread(fid, inf, '*char')';
    fclose(fid);
end
