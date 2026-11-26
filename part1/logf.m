function logf(fid, fmt, varargin)
% LOGF  Print to the Command Window and also to the results file.
    fprintf(1, fmt, varargin{:});
    if fid > 0
        fprintf(fid, fmt, varargin{:});
    end
end
