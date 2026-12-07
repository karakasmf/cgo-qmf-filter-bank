function hd = desired_response(wp, ws)
%DESIRED_RESPONSE Ideal low-pass response with a linear transition band on
%the 1024-point grid (1:1024)/1024 (frequencies normalized to pi).
wd = 1/1024:1/1024:1;
hx1 = ones(1, length(find(wd < wp)));
hx2 = linspace(1, 0, length(find(wp <= wd & wd <= ws)));
hx3 = zeros(1, length(find(wd > ws)));
hd = [hx1, hx2, hx3];
end
