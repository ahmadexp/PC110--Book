# Appendix K — Modem (MN195001) to Dock Signal Map

The PC110's internal modem is built on the **Panasonic/Matsushita MN195001**, a single-chip *fax engine* (DSP modem core + a fax-machine peripheral controller). The PC110 uses only the phone-line modem; the fax-mechanism blocks (scanner, thermal plotter, paper motors, eye-pattern monitor) are unused. A few of those idle lines, plus two reserved pins, are routed out to the docking station. This appendix traces them end to end. No shipping accessory was ever built to use them — they are best read as spare / expansion / test points.

## The chip's relevant pin groups (from the MN195001 datasheet)

**Fax peripheral (document path) — unused mechanically in the PC110:**

| Symbol | Pin | I/O | Function |
|---|---|---|---|
| VPST | 86 | O | Plotter data clock |
| VPCK | 87 | O | Plotter sync burst clock |
| VPDA | 88 | O | Plotter (thermal print-head) data |
| V8CK | 94 | O | Scanner clock |
| VSCK | 95 | I | Scanner data input clock |
| VSDA | 96 | I | Scanner data |
| VIR | 97 | O | Scanner input ready |
| VSEN | 98 | I | Scanner data input enable |
| SH1–4 | 85–82 | O | Thermal-head control |
| MTA1–4 / MTB1–4 | 92–89 / 81–78 | O | Motor A / B control |
| MOT | 93 | O | Motor sync |

**Eye-pattern monitor (modem diagnostics):** ADCK (pin 21, data clock), EYSY (22, sync), EQMD (20, data).

**GPIO / interrupts:** S0–S15 (pins 46–61, general-purpose I/O; S11 = pin 57); IRQ1–4 (pins 67–70).

> Note the `V*` prefix means *video/fax document path* (scanner + plotter), **not** a voice codec — correcting an earlier reading.

## End-to-end map: chip → J8 → J13 → dock

The path is: **MN195001 → J8 "Modem-Connector" (motherboard) → J13 Docking-Station Connector → J1–J4 Dock Connectors.**

| Signal | MN195001 pin / function | J8 pin | Motherboard net | J13 pin | Dock net |
|---|---|---|---|---|---|
| Reserved 1 | connector reserved | 23 | Modem_RSRVD1 | 42 | Modem_RSRVD1 |
| Reserved 2 | connector reserved | 24 | Modem_RSRVD2 | 41 | Modem_RSRVD2 |
| GPIO | 57 — S11 (general-purpose I/O) | 22 | Modem_S11 | 58 | MN195_S11 |
| Eye clock | 21 — ADCK (eye-pattern data clock) | 21 | Modem_ADCK# | 59 | MN195_ADCK# |
| Interrupt | 67 — IRQ1 (external interrupt) | 20 | Modem_IRQ1# | 60 | MN195_IRQ1# |
| Plotter data | 88 — VPDA (thermal print-head data) | 19 | Modem_VPDA# | 52 | MN195_VPDA# |

Three more fax lines reach J8 but stay local (not carried to the dock): VPCK# (J8-18), VSDA# (J8-17), VSEN# (J8-16).

## Normal modem interface (host-facing, on J8)

These are the signals the system actually needs to operate the modem — the USART serial channel plus the telephone-line handshake:

| J8 pin | Signal | J8 pin | Signal |
|---|---|---|---|
| 3 | U1RD# | 9 | RTS1# |
| 4 | DCD1# | 10 | RXD1 |
| 5 | RI1# | 11 | TXD1 |
| 6 | DTR1# | 2, 25 | VCC |
| 7 | DSR1 | 1, 13, 14, 26 | GND |
| 8 | CTS1# | | |

## Errata caught by the cross-check

- The modem sheet labels J8 pin 16's net `MN192_VSEN#`; VSEN is pin 98 of the **MN195001**, so it should read `MN195_VSEN#`. (Pluto pin 75's `NM192_VSDA` is the same transcription error.)
- The IC11 firmware ROM's own embedded `PANASONIC MN195001` string settles the part number; see Appendix F for the full IC11 image analysis.
