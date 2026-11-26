function write_text_file(fileName, txt, encoding)
% WRITE_TEXT_FILE  Write text to a file with the given encoding.
%
%   write_text_file(fileName, txt, encoding)   (default encoding 'UTF-8')
%
%   The file is opened in binary mode ('w', not 'wt') so line breaks are
%   written exactly as they appear in txt.

    if nargin < 3
        encoding = 'UTF-8';
    end
    fid = fopen(fileName, 'w', 'n', encoding);
    if fid == -1
        error('write_text_file:open', 'Cannot create file: %s', fileName);
    end
    fprintf(fid, '%s', txt);     % '%s' -> txt is written as is (no escapes)
    fclose(fid);
end
