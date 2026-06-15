# Appendix H — J5 / J3 Power Connector & Sense Channels

J5 (mainboard) and J3 (PSU board) are the same 40-pin board-to-board connector, mated pin-for-pin. They carry the analog battery-sense lines, the digital power-control/handshake lines, and the power rails between the two boards.

## Numbering caveat

Pins 1–20 (first row) are numbered identically on both boards. Pins 21–40 (second row) are numbered in opposite directions: **J5 pin = 61 − J3 pin** (e.g. P63 = J3-21 = J5-40). The net *names* are the ground truth. J3 (PSU side) labels every pin and is used as authoritative below.

## Reconciled pin map (signal pins)

| J3 | J5 | Net | Class | Function |
|---|---|---|---|---|
| 1 | 1 | M38_P60 / AN0 | MCU analog | A-D ch0 — battery current (PSU op-amp U6C) |
| 2 | 2 | M38_P61 / AN1 | MCU analog | A-D ch1 — battery current, ×20 diff-amp (U6D) |
| 16 | 16 | U54_VCC | power | supply to U54 (74HC74 power-state latch) |
| 17 | 17 | U54_1D | logic | latch D-input |
| 18 | 18 | M38_P52 / RTP0 | MCU digital out | **Main power enable** → Q4 → PWR_IN_10v5 |
| 19 | 19 | M38_P20 | MCU digital I/O | request/handshake (bidirectional) |
| 21 | 40 | M38_P63 / AN3 | MCU analog | A-D ch3 — battery current diff-amp (U7A+U6A) |
| 27 | 34 | M38_P64 / AN4 | MCU analog | A-D ch4 — **main bus voltage** (U6B) |
| 30 | 31 | M38_VREF | MCU analog ref | A-D reference voltage |
| 34 | 27 | U21_131 | logic | control/status to system controller (Bowman) |
| 35 | 26 | F65_ENAVEE | logic | enable VEE (LCD negative-bias supply) |
| 36 | 25 | U54_1Q | logic | latch Q-output |
| 38 | 23 | M38_P53 / RTP1 | MCU digital out | second enable → Q31/Q33 |
| 39 | 22 | M38_P21 | MCU digital out | handshake / control output |

Remaining pins carry power rails (PNET1/4/5, ground, dock-power return) and component-named pass-through nets.

## The four A-D sense channels (what each measures)

The PSU board conditions battery voltage and current through a JRC "7064" quad op-amp (plus one section of U7A) into U6's A-D converter. The current-sense element is a 0.1 Ω shunt (R7‖R8) in the main battery path, with a 2.5 A fuse (F5) setting full scale.

| Ch | MCU pin | Op-amp | Measures | Confidence |
|---|---|---|---|---|
| AN4 | P64 | U6B (non-inv.) | **Bus voltage** of PWR_IN_10v5 (÷4 then ×~1.33 → ~3.5 V at 10.5 V in) | High — fully traced |
| AN3 | P63 | U7A + U6A diff-amp | Battery current across the 0.1 Ω shunt | High |
| AN0 | P60 | U6C (×20, inv.) | Battery current, higher gain + offset (bidirectional charge/discharge) | High |
| AN1 | P61 | U6D (×20 diff-amp) | Independent battery-rail (high-side) current | Medium-high — netlist-verified topology |
| VREF | — | — | A-D reference, RC-filtered (R6 470 Ω + C1 150 nF) | High |

The set is a classic battery fuel-gauge: one bus-voltage channel (battery and adapter share the PWR_IN_10v5 node, so no separate pack-voltage channel is needed) plus current sensing at several points and gains for wide-range coulomb counting and charge termination.

## Key control transistors

- **P52** drives Q4 ("8LR") via R2 (470 kΩ); Q4's collector gates the Q5/Q22 ("8C") transistor bank that switches the main PWR_IN_10v5 rail. P52 is the hard main-power enable.
- **P53** drives Q31 ("W6") → R87 → Q33 ("BLR").
- **P20/P21** have back-to-back diode clamps (Q28) at the connector for ESD/level protection.
