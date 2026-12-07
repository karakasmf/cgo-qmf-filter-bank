%COLLECT_RESULTS Summary table of all designs in ./results.
%   Reads every results/*.mat written by design_qmf_cgo.m and writes the
%   design settings and performance parameters to results/summary.xlsx.
clear; clc
here = fileparts(mfilename('fullpath'));
resultsDir = fullfile(here, 'results');

names = {'M', 'N', 'time_s', 'RF', 'wp', 'ws', 'Ep', 'Et', 'Es', 'pr', 'sr', ...
    'Asl', 'As', 'diff', 'corr', 'pre', 'pae', 'p2pre'};
fields = {'M', 'N', 'toc', 'RF', 'wp', 'ws', 'Ep', 'Et', 'Es', 'pr', 'sr', ...
    'Asl', 'As', 'diff', 'corr', 'pre', 'pae', 'p2pre'};

files = dir(fullfile(resultsDir, '*_*_*.mat'));
T = cell(numel(files) + 1, numel(names));
T(1, :) = names;
for k = 1:numel(files)
    S = load(fullfile(resultsDir, files(k).name));
    for f = 1:numel(fields)
        T{k+1, f} = S.pp.(fields{f});
    end
end
writecell(T, fullfile(resultsDir, 'summary.xlsx'));
