# Quadrature Filter Bank Design with Chaos Game Optimization (MATLAB)

MATLAB code for designing the FIR prototype filter of an M-channel quadrature
filter bank with the Chaos Game Optimization (CGO) algorithm. The channels are
obtained by complex exponential modulation of the prototype. Only source code is
included: no result files or figures.

## Method

- Prototype: FIR low-pass filter with N coefficients searched in [-1, 1].
- Band edges (normalized to π rad/sample): passband edge wp = 1/(2M), stopband
  edge ws = (1 + RF)/(2M), where RF is the roll-off factor.
- Desired response: 1 below wp, linear ramp across the transition band, 0
  above ws (`desired_response.m`).
- Cost (`cost_prototype.m`): squared error to the desired response + passband
  ripple + stopband ripple + magnitude at the stopband edge.
- Optimizer: CGO with 25 seeds and 1000 iterations (`cgo_optimize.m`).
- Filter bank: h_k(n) = h(n) · exp(j·2π·(wp/2 + k·wp)·n), k = 0 … M−1.

Performance parameters stored for every design (`add_metrics.m`):

| Prototype | Filter bank |
|---|---|
| Ep: passband error energy | pre: peak reconstruction error (dB) |
| Es: stopband energy | pae: peak amplitude of the overall response |
| Et: transition-band term, (median − 0.707)² | p2pre: peak-to-peak reconstruction error |
| pr, sr: passband and stopband ripple | |
| Asl: −20·log10(sr) (dB); As: attenuation at ws (dB) | |
| diff: squared error; corr: 1 − correlation with the desired response | |

## Files

```
design_qmf_cgo.m    design over a grid of M, RF and N; writes results/M_N_RF.mat
cgo_optimize.m      CGO search loop
cost_prototype.m    four-term cost of the prototype filter
desired_response.m  desired low-pass response
add_metrics.m       performance parameters of the prototype and the bank
collect_results.m   summary of all designs to results/summary.xlsx
plot_filter_bank.m  prototype, channel responses and convergence of a design
```

## Requirements

MATLAB (R2019b or newer) with the Signal Processing Toolbox (`freqz`,
`findpeaks`) and the Statistics and Machine Learning Toolbox (`unifrnd`).

## Usage

```matlab
design_qmf_cgo                         % settings at the top of the script
collect_results
plot_filter_bank('results/2_32_0,5.mat')
```

The default settings (M = 2, N = 32, RF = 0:0.1:2) are one of the runs behind
the article. A second run used N = 12, 16, 22, 24, 32 and 48 with RF = 0:0.5:2.
For RF = 0 the transition band is empty and Et is NaN.

## Corrections to the original research code

- The modulation frequencies were written as constants (0.25/2 and 0.25), which
  is correct only for M = 2. They now follow wp = 1/(2M). Two-channel results
  are unchanged.
- The transition-band term used `median(h(ws>w>wp))`, which MATLAB evaluates as
  `(ws>w)>wp` and which selects the whole region below ws. It now selects
  `w > wp & w < ws`. This is a reported parameter only; the cost function does
  not use it.
- When the stopband had no peak, Asl was computed from an empty variable. It is
  now computed from the stored stopband ripple.

## Citation

If you use this code, please cite:

- M. F. Karakaş, F. Latifoğlu, "Complex exponential modulated quadrature filter
  bank design based on chaos game optimization algorithm", *The European Journal
  of Research and Development*, 3(3), 14–30, 2023.
  doi:[10.56038/ejrnd.v3i3.274](https://doi.org/10.56038/ejrnd.v3i3.274)
- M. F. Karakaş, *Biyomedikal sinyallerin işlenmesine ve sınıflandırılmasına
  yönelik filtre tasarım yöntemlerinin geliştirilmesi* (Development of filter
  design methods for processing and classifying biomedical signals), PhD thesis,
  Erciyes University, Kayseri, 2024. Advisor: F. Latifoğlu.

and the CGO algorithm: S. Talatahari, M. Azizi, "Chaos Game Optimization: a
novel metaheuristic algorithm", *Artificial Intelligence Review* 54 (2021)
917–1004. doi:10.1007/s10462-020-09867-w

## License

MIT License for the code written for this project (see `LICENSE`). The CGO
search loop is third-party code; see `THIRD_PARTY_NOTICES.md`.
