# Appendix G — PCB Statistics (Recreated Boards)

The PC110 was recreated as six KiCad boards (plus the keyboard flex). Statistics below are from the recreated layouts and give a sense of each board's complexity. The mainboard's 10-layer, 6,000-via construction is extraordinary for a 1995 design.

## Layer counts

| Board | Layers | Size |
|---|---|---|
| Mainboard | 10 | 150.05 × 107.35 mm |
| PSU | 4 | 72.31 × 44.96 mm |
| Keyboard membrane | 2 + 2 | — |
| Docking station | 4 | — |
| Modem | 6 | 64.61 × 58.91 mm |
| RAM module (16 MB) | 4 | 41.46 × 41.60 mm, 0.6 mm thick |

## Mainboard layer stack-up

| # | Layer | Role | | # | Layer | Role |
|---|---|---|---|---|---|---|
| 1 | FC2 | Top | | 6 | IC3 | Signal |
| 2 | FC1 | Signal | | 7 | IC4 | Signal |
| 3 | IP1 | Power | | 8 | IP2 | Ground |
| 4 | IC1 | Signal | | 9 | BC1 | Signal |
| 5 | IC2 | Signal | | 10 | BC2 | Bottom |

## Mainboard counts

| Metric | Value |
|---|---|
| Area | 12,400 mm² |
| Pads | 4,889 (4,860 SMD, 29 THT) |
| Vias — total | 6,091 |
| — through | 2,407 |
| — blind / buried | 3,684 |
| Components | 934 (~487 front, ~447 back) |
| Traces (reconstructed) | ~44,000 |

## PSU board counts

| Metric | Value |
|---|---|
| Area | 2,702 mm² |
| Pads | 708 (688 SMD, 20 THT) |
| Vias (all through) | 212 |
| Components | 258 |

## Modem board counts

| Metric | Value |
|---|---|
| Area | 3,495 mm² |
| Pads | 758 (735 SMD, 23 THT) |
| Vias (all through) | 344 |
| Components | 211 |

## RAM module counts

| Metric | Value |
|---|---|
| Area | 1,724 mm² |
| Pads | 312 SMD |
| Vias (all through) | 152 |
| Components | 22 |

*Recreated in KiCad 9.0 with the Alternate KiCad Library (AKL). The mainboard's via drill table includes blind vias spanning many different layer pairs — a key reason it had to be sanded and scanned rather than X-rayed in a single plane.*
