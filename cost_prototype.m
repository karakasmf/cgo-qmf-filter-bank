function err = cost_prototype(solution, hd, wp, ws)
%COST_PROTOTYPE Four-term cost of the prototype filter:
%   squared error to hd + passband ripple + stopband ripple + magnitude at
%   the stopband edge ws. If the stopband has no peak, its minimum is used
%   as the ripple term.
[h, w] = freqz(solution, 1, 1024);
h = abs(h);
w = w/pi;
hd = hd';
[pr, loc2] = max(findpeaks(h(w < wp)));
if loc2 >= 1
    pr = abs(1 - max(pr));
else
    pr = 1 - max(h(w < wp));
end
[sr, loc1] = max(findpeaks(h(w > ws)));
if loc1 >= 1
    sr = abs(max(sr));
else
    sr = min(h(w > ws));
end
dif = sum((h - hd).^2);
[~, id] = min(abs(w - ws));
est = h(id);
err = sum([dif pr sr est]);
end
