# Appendix C — Bowman (U21) Pinout

U21 "Bowman" is the PC110's main system-controller ASIC: a ~144-pin custom RIOS gate array that bridges the 80486SX local bus to a 16-bit ISA-style system bus and absorbs most of the machine's glue logic (ROM decode, interrupt aggregation, DMA handshaking, floppy, keyboard-MCU link, audio glue, power sequencing). No public datasheet exists; pin functions below are read from the recreated schematic.

## CPU local bus (80486SX interface)

| Signal | Pin(s) | Notes |
|---|---|---|
| CPUA2–CPUA25 | 10–17, 19–27, 29–35 | CPU address bus (A0/A1 handled as byte-enables) |
| CPU_ADS# | 49 | Address strobe |
| CPU_MIO# | 50 | Memory / I/O select |
| CPU_DC# | 41 | Data / Control |
| CPU_WR# | 42 | Write / Read |
| CPU_RDY# | 134 | Cycle ready |
| CPU_INTR | 133 | Maskable interrupt to CPU |
| CPU_RESET | 46 | CPU reset |
| CPUCLK | 38 | CPU clock |

## 16-bit ISA-style system bus

| Signal | Pin(s) |
|---|---|
| SA0–SA15 | 55–63, 65–71 |
| SD0–SD7 | 96, 95, 94, 93, 92, 91, 89, 88 |
| IOR# | 112 |
| IOW# | 113 |
| AEN | 114 |
| MEMCS16# | 119 |
| LDEV# | 43 |
| ADDHI | 124 |
| DS3# | 123 |

## Interrupt aggregation (8259-class)

| IRQ | Pin | | IRQ | Pin |
|---|---|---|---|---|
| IRQ2 | 87 | | IRQ10 | 78 |
| IRQ3 | 85 | | IRQ11 | 77 |
| IRQ4 | 84 | | IRQ12 | 76 |
| IRQ5 | 83 | | IRQ14 | 75 |
| IRQ7 | 81 | | IRQ15 | 74 |
| IRQ9 | 79 | | KB_IRQ1 | 86 |
| ESS_IRQ1 | 118 | | | |

## DMA & floppy

| Signal | Pin | | Signal | Pin |
|---|---|---|---|---|
| FINTR | 82 | | PDACK# | 121 |
| FDRQ | 115 | | ESS_DACK# | 122 |
| PDRQ | 117 | | FDD_IO | 125 |
| DACK# | 120 | | | |

## ROM / BIOS decode

| Signal | Pin(s) |
|---|---|
| ROMA12–ROMA19 | 9, 7, 6, 5, 4, 3, 2, 143 |
| ROMCE# | 142 |

## Keyboard / PM MCU link (to U67 M38813)

| Signal | Pin(s) |
|---|---|
| M38_IO1–M38_IO12 | 97, 98, 101, 102, 103, 104, 105, 106, 107, 110, 111, 139 |
| KB_RESET# | 48 |
| KB_SCRLED# | 53 |

## Power, clocks, housekeeping

| Signal | Pin | | Signal | Pin |
|---|---|---|---|---|
| PWRGD_IN | 141 | | 24MHz | 40 |
| PWRGD | 47 | | 32kHz | 51 |
| PSU_IO1 | 131 | | VolUP | 127 |
| PSU_IO2 | 138 | | VolDN | 128 |
| Pluto_IO | 129 | | Chipset_IO1–5 | 45, 140, 39, 52, 130 |

## Power rails

| Rail | Pins |
|---|---|
| VCC / VCC2 | 1, 18, 36, 37, 54, 72, 73, 90, 99, 108, 109, 126, 144 |
| GND | 8, 28, 44, 64, 80, 100, 116, 136 |
| NC | 132, 135, 137 |

## Open questions

- Bowman exposes only `SD0..7` (8-bit) yet performs the documented 16-bit bus expansion; the high-byte / `MEMCS16#` steering likely happens via `ADDHI`, the `Chipset_IO*` lines, or in concert with Pluto.
- The exact division of labor over the `Bowman_IO`/`Pluto_IO` inter-ASIC link is not fully mapped.
- Bowman/Pluto are project codenames; true RIOS part markings would require silk/laser-mark reads from die or X-ray.
