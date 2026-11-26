function results = part1_main(inputFile)
% PART1_MAIN  ECE452 Project Part 1 - Source coding of a .txt file.
%
%   part1_main                 -> asks you to choose a .txt file
%   part1_main('trial.txt')    -> uses the given file
%   R = part1_main(...)        -> also returns all results in a struct
%
%   Steps
%     1) probability, self-information of each symbol and entropy H
%     2) Shannon binary coding and Huffman coding:
%          dictionary, transmitted bit string, decoded symbols
%     3) average code length L, efficiency H/L, check H <= L < H+1
%     4) decoded text written to .txt files and compared with the input
%
%   All printed results are also saved (UTF-8) in output/part1_results.txt
%   No built-in coding functions (huffmandict, huffmanenco, ...) are used.

    % ------------------------------------------------------------------
    % 0) Input file and output folder
    % ------------------------------------------------------------------
    if nargin < 1 || isempty(inputFile)
        [f, p] = uigetfile('*.txt', 'Select the input text file');
        if isequal(f, 0)
            error('No file selected.');
        end
        inputFile = fullfile(p, f);
    end

    [~, baseName] = fileparts(inputFile);
    outDir = fullfile(pwd, 'output');
    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end

    MAX_SHOW_BITS = 2000;     % bits shown on screen (all bits go to files)
    MAX_SHOW_TEXT = 3000;     % characters of decoded text shown on screen

    fid = fopen(fullfile(outDir, 'part1_results.txt'), 'w', 'n', 'UTF-8');
    cleanup = onCleanup(@() fclose(fid));

    [txt, enc] = read_text_file(inputFile);
    N = numel(txt);

    fileInfo = dir(inputFile);
    fileBits = 8 * fileInfo.bytes;

    logf(fid, '=====================================================================\n');
    logf(fid, ' ECE452 Project Part 1 - Source Coding\n');
    logf(fid, '=====================================================================\n');
    logf(fid, 'Input file          : %s\n', inputFile);
    logf(fid, 'Encoding            : %s\n', enc);
    logf(fid, 'File size           : %d bytes (%d bits)\n', fileInfo.bytes, fileBits);
    logf(fid, 'Number of symbols N : %d characters\n', N);

    % ------------------------------------------------------------------
    % 1) Probability, self-information and entropy
    % ------------------------------------------------------------------
    [symbols, counts, probs, info, H] = symbol_stats(txt);
    K = numel(symbols);

    [~, ord] = sort(probs, 'descend');
    logf(fid, 'Distinct symbols K  : %d\n\n', K);
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, ' 1) PROBABILITY AND SELF-INFORMATION OF EACH SYMBOL\n');
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, '%-4s %-10s %-8s %-7s %-12s %-12s\n', ...
         '#', 'Symbol', 'Unicode', 'Count', 'P(x)', 'I(x) [bits]');
    for n = 1:K
        k = ord(n);
        logf(fid, '%-4d %-10s U+%04X  %-7d %-12.6f %-12.4f\n', ...
             n, sym_label(symbols(k)), symbols(k), counts(k), probs(k), info(k));
    end
    logf(fid, '\nSum of probabilities = %.6f\n', sum(probs));
    logf(fid, 'ENTROPY  H = sum P(x) I(x) = %.6f bits/symbol\n', H);
    logf(fid, 'Maximum entropy log2(K)    = %.6f bits/symbol\n\n', log2(K));

    % ------------------------------------------------------------------
    % 2) Coding and decoding with both codes
    % ------------------------------------------------------------------
    % Shannon binary code (counts are passed -> exact arithmetic)
    shDict = shannon_dict(symbols, counts);
    [shBits, ~] = shannon_encode(txt, shDict);
    shDecoded = shannon_decode(shBits, shDict);

    % Huffman code
    hfDict = huffman_dict(symbols, probs);
    [hfBits, ~] = huffman_encode(txt, hfDict);
    hfDecoded = huffman_decode(hfBits, hfDict);

    show_code_results(fid, 'SHANNON BINARY CODING', '2-a', shDict, shBits, ...
                      shDecoded, true, MAX_SHOW_BITS, MAX_SHOW_TEXT);
    show_code_results(fid, 'HUFFMAN CODING', '2-b', hfDict, hfBits, ...
                      hfDecoded, false, MAX_SHOW_BITS, MAX_SHOW_TEXT);

    % full bit strings are saved to files (they can be very long)
    write_text_file(fullfile(outDir, [baseName '_shannon_bits.txt']), shBits);
    write_text_file(fullfile(outDir, [baseName '_huffman_bits.txt']), hfBits);

    % ------------------------------------------------------------------
    % 3) Average length and efficiency
    % ------------------------------------------------------------------
    shL = sum(shDict.probs .* shDict.lengths);
    hfL = sum(hfDict.probs .* hfDict.lengths);
    shEff = H / shL;
    hfEff = H / hfL;
    fixedLen = max(1, ceil(log2(K)));    % fixed-length code for comparison

    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, ' 3) AVERAGE CODE LENGTH AND EFFICIENCY\n');
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, '%-28s %-14s %-14s\n', 'Quantity', 'Shannon', 'Huffman');
    logf(fid, '%-28s %-14.6f %-14.6f\n', 'Entropy H [bits/sym]', H, H);
    logf(fid, '%-28s %-14.6f %-14.6f\n', 'Average length L [bits/sym]', shL, hfL);
    logf(fid, '%-28s %-14.4f %-14.4f\n', 'Efficiency H/L [%]', 100*shEff, 100*hfEff);
    logf(fid, '%-28s %-14.4f %-14.4f\n', 'Redundancy 1-H/L [%]', 100*(1-shEff), 100*(1-hfEff));
    logf(fid, '%-28s %-14d %-14d\n', 'Total encoded bits', numel(shBits), numel(hfBits));
    logf(fid, '%-28s %-14.6f %-14.6f\n', 'Measured bits/symbol', numel(shBits)/N, numel(hfBits)/N);
    logf(fid, '%-28s %-14.4f %-14.4f\n', 'Compression vs file size', ...
         fileBits/numel(shBits), fileBits/numel(hfBits));
    logf(fid, '%-28s %-14.4f %-14.4f\n', 'Compression vs fixed code', ...
         fixedLen/shL, fixedLen/hfL);
    logf(fid, '(fixed-length code would need ceil(log2 K) = %d bits/symbol)\n\n', fixedLen);

    tol = 1e-12;
    shOK = (H <= shL + tol) && (shL < H + 1);
    hfOK = (H <= hfL + tol) && (hfL < H + 1);
    logf(fid, 'Check  H <= L < H + 1 :\n');
    logf(fid, '  Shannon: %.6f <= %.6f < %.6f  -> %s\n', H, shL, H + 1, pass_str(shOK));
    logf(fid, '  Huffman: %.6f <= %.6f < %.6f  -> %s\n', H, hfL, H + 1, pass_str(hfOK));
    logf(fid, '  Kraft sum (Shannon) = %.6f <= 1\n', sum(2.^(-shDict.lengths)));
    logf(fid, '  Kraft sum (Huffman) = %.6f <= 1\n\n', sum(2.^(-hfDict.lengths)));

    logf(fid, 'Comments:\n');
    if hfL < shL - tol
        logf(fid, ' - Huffman is shorter than Shannon by %.4f bits/symbol (%.2f%% fewer bits).\n', ...
             shL - hfL, 100*(shL - hfL)/shL);
    else
        logf(fid, ' - Huffman and Shannon give the same average length here.\n');
    end
    logf(fid, ' - Huffman is the optimum prefix code, so its L is the smallest possible\n');
    logf(fid, '   for symbol-by-symbol coding; Shannon rounds every length up to\n');
    logf(fid, '   ceil(log2(1/p)), which wastes up to 1 bit per symbol.\n');
    logf(fid, ' - Both codes satisfy the source coding theorem H <= L < H + 1.\n');
    logf(fid, ' - L can reach H exactly only if every probability is a power of 1/2.\n\n');

    % ------------------------------------------------------------------
    % 4) Output files and comparison with the input
    % ------------------------------------------------------------------
    hfOutFile = fullfile(outDir, [baseName '_huffman_decoded.txt']);
    shOutFile = fullfile(outDir, [baseName '_shannon_decoded.txt']);
    write_text_file(hfOutFile, hfDecoded, enc);
    write_text_file(shOutFile, shDecoded, enc);

    [hfSameChars, hfDiff] = compare_text(txt, hfDecoded);
    [shSameChars, shDiff] = compare_text(txt, shDecoded);
    [hfSameBytes, inBytes, hfBytes] = compare_files(inputFile, hfOutFile);
    [shSameBytes, ~,       shBytes] = compare_files(inputFile, shOutFile);

    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, ' 4) INPUT vs OUTPUT\n');
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, 'Input file : %s (%d bytes)\n', inputFile, inBytes);
    logf(fid, 'Huffman out: %s (%d bytes)\n', hfOutFile, hfBytes);
    logf(fid, 'Shannon out: %s (%d bytes)\n\n', shOutFile, shBytes);
    logf(fid, '%-34s %-10s %-10s\n', 'Check', 'Shannon', 'Huffman');
    logf(fid, '%-34s %-10s %-10s\n', 'Same number of characters', ...
         yes_no(numel(shDecoded) == N), yes_no(numel(hfDecoded) == N));
    logf(fid, '%-34s %-10d %-10d\n', 'Characters that differ', shDiff, hfDiff);
    logf(fid, '%-34s %-10s %-10s\n', 'Decoded text identical', yes_no(shSameChars), yes_no(hfSameChars));
    logf(fid, '%-34s %-10s %-10s\n\n', 'Output file byte-identical', yes_no(shSameBytes), yes_no(hfSameBytes));

    if hfSameBytes && shSameBytes
        logf(fid, 'RESULT: NO LOSS. Both output files are exactly the same as the input\n');
        logf(fid, '        file (every character, space, punctuation mark and line break).\n');
        logf(fid, '        Shannon and Huffman coding are LOSSLESS source codes.\n');
    else
        logf(fid, 'RESULT: a difference was found - see the table above.\n');
    end
    logf(fid, '\nAll results saved in: %s\n', outDir);

    % ------------------------------------------------------------------
    % Figure: probabilities and code lengths
    % ------------------------------------------------------------------
    plot_results(symbols, probs, info, shDict, hfDict, H, shL, hfL, outDir);

    % ------------------------------------------------------------------
    % Return everything (used later in Part 2)
    % ------------------------------------------------------------------
    results = struct('text', txt, 'encoding', enc, 'symbols', symbols, ...
        'counts', counts, 'probs', probs, 'info', info, 'H', H, ...
        'shannonDict', shDict, 'shannonBits', shBits, 'shannonL', shL, ...
        'shannonEff', shEff, 'huffmanDict', hfDict, 'huffmanBits', hfBits, ...
        'huffmanL', hfL, 'huffmanEff', hfEff, ...
        'lossless', hfSameBytes && shSameBytes);
end

% =====================================================================
% Local helper functions
% =====================================================================
function show_code_results(fid, name, num, dict, bits, decoded, isShannon, maxBits, maxText)
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, ' %s) %s\n', num, name);
    logf(fid, '---------------------------------------------------------------------\n');
    logf(fid, '(a) Dictionary (code table):\n');
    if isShannon
        logf(fid, '%-4s %-10s %-10s %-10s %-4s %s\n', '#', 'Symbol', 'P(x)', 'F(x)', 'l', 'Codeword');
        for k = 1:numel(dict.symbols)
            logf(fid, '%-4d %-10s %-10.6f %-10.6f %-4d %s\n', k, sym_label(dict.symbols(k)), ...
                 dict.probs(k), dict.cumProb(k), dict.lengths(k), dict.codes{k});
        end
    else
        logf(fid, '%-4s %-10s %-10s %-4s %s\n', '#', 'Symbol', 'P(x)', 'l', 'Codeword');
        for k = 1:numel(dict.symbols)
            logf(fid, '%-4d %-10s %-10.6f %-4d %s\n', k, sym_label(dict.symbols(k)), ...
                 dict.probs(k), dict.lengths(k), dict.codes{k});
        end
    end

    logf(fid, '\n(b) Transmitted binary code (%d bits):\n', numel(bits));
    nShow = min(numel(bits), maxBits);
    for s = 1:100:nShow
        logf(fid, '%s\n', bits(s:min(s + 99, nShow)));
    end
    if numel(bits) > maxBits
        logf(fid, '... (%d more bits - full string saved in the *_bits.txt file)\n', ...
             numel(bits) - maxBits);
    end

    logf(fid, '\n(c) Decoded symbols at the receiver (%d characters):\n', numel(decoded));
    logf(fid, '%s\n', decoded(1:min(end, maxText)));
    if numel(decoded) > maxText
        logf(fid, '... (text continues - full text saved in the decoded .txt file)\n');
    end
    logf(fid, '\n');
end

function [same, nDiff] = compare_text(a, b)
    same = isequal(a, b);
    if numel(a) == numel(b)
        nDiff = sum(a ~= b);
    else
        m = min(numel(a), numel(b));
        nDiff = sum(a(1:m) ~= b(1:m)) + abs(numel(a) - numel(b));
    end
end

function [same, nA, nB] = compare_files(f1, f2)
    fa = fopen(f1, 'r');  a = fread(fa, inf, '*uint8');  fclose(fa);
    fb = fopen(f2, 'r');  b = fread(fb, inf, '*uint8');  fclose(fb);
    same = isequal(a, b);
    nA = numel(a);
    nB = numel(b);
end

function s = pass_str(ok)
    if ok, s = 'SATISFIED'; else, s = 'NOT satisfied'; end
end

function s = yes_no(ok)
    if ok, s = 'YES'; else, s = 'NO'; end
end

function plot_results(symbols, probs, info, shDict, hfDict, H, shL, hfL, outDir)
    [p, ord] = sort(probs, 'descend');
    sym  = symbols(ord);
    I    = info(ord);
    [~, iS] = ismember(sym, shDict.symbols);
    [~, iH] = ismember(sym, hfDict.symbols);
    K = numel(sym);
    labels = arrayfun(@sym_label, sym, 'UniformOutput', false);

    fig = figure('Name', 'Part 1 - Source coding', 'Color', 'w', ...
                 'Position', [100 100 1100 700]);

    subplot(2, 1, 1);
    bar(1:K, p, 'FaceColor', [0.2 0.45 0.75]);
    title(sprintf('Symbol probabilities (K = %d, H = %.4f bits/symbol)', K, H));
    ylabel('P(x)');  xlim([0 K + 1]);  grid on;
    set(gca, 'XTick', 1:K, 'XTickLabel', labels, 'XTickLabelRotation', 90, 'FontSize', 7);

    subplot(2, 1, 2);
    plot(1:K, I, 'k-', 'LineWidth', 1.5);  hold on;
    plot(1:K, shDict.lengths(iS), 'rs-', 'LineWidth', 1.0, 'MarkerSize', 4);
    plot(1:K, hfDict.lengths(iH), 'bo-', 'LineWidth', 1.0, 'MarkerSize', 4);
    hold off;  grid on;  xlim([0 K + 1]);
    xlabel('Symbols (sorted by decreasing probability)');
    ylabel('bits');
    title(sprintf('Self-information vs codeword length  (L_{Shannon} = %.4f, L_{Huffman} = %.4f)', shL, hfL));
    legend('I(x) = -log_2 P(x)', 'Shannon length', 'Huffman length', 'Location', 'northwest');
    set(gca, 'XTick', 1:K, 'XTickLabel', labels, 'XTickLabelRotation', 90, 'FontSize', 7);

    saveas(fig, fullfile(outDir, 'part1_figure.png'));
end
