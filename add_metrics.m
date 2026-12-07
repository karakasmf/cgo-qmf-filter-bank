function pp = add_metrics(pp, hd)
%ADD_METRICS Performance parameters of the prototype filter and the bank.
%   Prototype (h, w):
%     Ep    passband error energy           Es    stopband energy
%     Et    (median transition magnitude - 0.707)^2, NaN if RF = 0
%     diff  squared error to the desired response
%     corr  1 - correlation with the desired response
%     pr    passband ripple                 sr    stopband ripple
%     Asl   -20*log10(sr) (dB)              As    attenuation at ws (dB)
%   Filter bank (hxx):
%     pre   peak reconstruction error (dB), max of 10*log10(sum_k |H_k|^2)
%     pae   peak amplitude, max of sqrt(sum_k |H_k|^2)
%     p2pre peak-to-peak reconstruction error of sqrt(sum_k |H_k|^2)
h = pp.h;
w = pp.w;
wp = pp.wp;
ws = pp.ws;
hxx = pp.hxx;

pp.Ep = sum((1 - h(w < wp)).^2);
pp.Es = sum(h(w > ws).^2);
ht = h(w > wp & w < ws);
if isempty(ht)          % RF = 0: no transition band
    pp.Et = NaN;
else
    pp.Et = (median(ht) - 0.707).^2;
end
pp.diff = sum((h - hd').^2);
cor = corrcoef(hd, h);
pp.corr = 1 - cor(1, 2);

total = sum(hxx.^2, 2);
pp.pre = max(10*log10(total));
pp.pae = max(sqrt(total));
pp.p2pre = max(sqrt(total)) - min(sqrt(total));

[pr, loc2] = max(findpeaks(h(w < wp)));
if loc2 >= 1
    pp.pr = abs(1 - pr);
else
    pp.pr = 1 - max(h(w < wp));
end
[sr, loc1] = max(findpeaks(h(w > ws)));
if loc1 >= 1
    pp.sr = abs(sr);
else
    pp.sr = min(h(w > ws));
end
pp.Asl = -20*log10(pp.sr);
[~, id] = min(abs(w - ws));
pp.As = -20*log10(h(id));
end
