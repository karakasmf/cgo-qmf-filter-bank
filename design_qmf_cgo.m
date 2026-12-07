%DESIGN_QMF_CGO Prototype filter and QMF bank design with Chaos Game Optimization.
%   The coefficients of a linear-phase-free FIR low-pass prototype filter are
%   optimized with CGO. The M channels of the filter bank are obtained by
%   complex exponential modulation of the prototype:
%       h_k(n) = h(n) * exp(j*2*pi*(wp/2 + k*wp)*n),  k = 0..M-1
%   with passband edge wp = 1/(2M) and stopband edge ws = (1+RF)/(2M), where
%   RF is the roll-off factor (all frequencies normalized to pi rad/sample).
%
%   For every (M, RF, N) combination one file M_N_RF.mat is written to
%   ./results holding the struct "pp" with the coefficients, responses,
%   convergence history and the performance parameters listed in README.md.
clear; clc

here = fileparts(mfilename('fullpath'));
outDir = fullfile(here, 'results');
if ~exist(outDir, 'dir'), mkdir(outDir); end

% Design settings. The article reports two-channel banks; runs were made with
% N = 32 and RF = 0:0.1:2, and with N = 12, 16, 22, 24, 32, 48 and RF = 0:0.5:2.
Ms = 2;               % number of channels
RFs = 0:0.1:2;        % roll-off factors
Ns = 32;              % number of prototype coefficients
MaxIter = 1000;       % CGO iterations
Seed_Number = 25;     % CGO seeds

[Mg, RFg, Ng] = ndgrid(Ms, RFs, Ns);
for idx = 1:numel(Mg)
    rng('default');
    tic
    M = Mg(idx);
    RF = RFg(idx);
    Var_Number = Ng(idx);
    wp = 1/(2*M);
    ws = (1 + RF)/(2*M);
    hd = desired_response(wp, ws);

    CostFunction = @(x) cost_prototype(x, hd, wp, ws);
    [BestSeed, Conv_History] = cgo_optimize(CostFunction, Var_Number, MaxIter, Seed_Number);

    % Prototype response
    [h, w] = freqz(BestSeed, 1, 1024);
    h = abs(h);
    w = w/pi;

    % Filter bank by complex exponential modulation
    n = 1:Var_Number;
    x1_coeff = zeros(M, Var_Number);
    hxx = zeros(1024, M);
    wxx = zeros(1024, M);
    x1_coeff(1, :) = BestSeed.*exp(1i*2*(wp/2)*pi*n);
    [hxx(:, 1), wxx(:, 1)] = freqz(x1_coeff(1, :), 1, 1024);
    for k = 1:M-1
        x1_coeff(k+1, :) = x1_coeff(1, :).*exp(1i*2*wp*k*pi*n);
        [hxx(:, k+1), wxx(:, k+1)] = freqz(x1_coeff(k+1, :), 1, 1024);
    end
    wxx = wxx/pi;
    hxx = abs(hxx);

    pp = struct();
    pp.N = Var_Number;
    pp.M = M;
    pp.coeff = BestSeed;
    pp.RF = RF;
    pp.wp = wp;
    pp.ws = ws;
    pp.w = w;
    pp.h = h;
    pp.wxx = wxx;
    pp.hxx = hxx;
    pp.ch = Conv_History;
    pp.toc = toc;
    pp = add_metrics(pp, hd);

    save(fullfile(outDir, sprintf('%d_%d_%s.mat', M, Var_Number, ...
        strrep(num2str(RF), '.', ','))), 'pp');
end
