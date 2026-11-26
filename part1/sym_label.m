function s = sym_label(c)
% SYM_LABEL  Printable name of a symbol (so spaces / line breaks are visible).
    switch c
        case 32,    s = 'SPACE';
        case 10,    s = 'LF(\n)';
        case 13,    s = 'CR(\r)';
        case 9,     s = 'TAB(\t)';
        case 65279, s = 'BOM';
        otherwise
            if c < 32
                s = sprintf('CTRL%d', c);
            else
                s = char(c);
            end
    end
end
