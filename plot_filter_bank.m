function plot_filter_bank(resultFile)
%PLOT_FILTER_BANK Prototype and channel responses of a saved design.
%   plot_filter_bank('results/2_32_0,5.mat') plots the prototype filter, the
%   channel magnitude responses (linear and dB) and the convergence curve.
S = load(resultFile);
pp = S.pp;
info = sprintf('M = %d, RF = %g, wp = %g, ws = %g, N = %d', ...
    pp.M, pp.RF, pp.wp, pp.ws, pp.N);

figure
subplot(2, 2, 1), plot(pp.w, pp.h, 'LineWidth', 1.5), grid on
title('Prototype filter'), xlabel('Normalized frequency (\times\pi)'), ylabel('Magnitude')
subplot(2, 2, 2), plot(pp.wxx, pp.hxx, 'LineWidth', 1.5), grid on
title('Filter bank'), xlabel('Normalized frequency (\times\pi)'), ylabel('Magnitude')
subplot(2, 2, 3), plot(pp.wxx, mag2db(pp.hxx), 'LineWidth', 1.5), grid on
title('Filter bank (dB)'), xlabel('Normalized frequency (\times\pi)'), ylabel('Magnitude (dB)')
subplot(2, 2, 4), plot(pp.ch, 'LineWidth', 1.5), grid on
title('Convergence'), xlabel('Iteration'), ylabel('Best cost')
annotation('textbox', [0 0.95 1 0.05], 'String', info, 'EdgeColor', 'none', ...
    'HorizontalAlignment', 'center');
end
