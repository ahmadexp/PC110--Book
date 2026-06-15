# Appendix B — VL82C420 (U61) Ball Map

The VL82C420FC5 is a 256-ball BGA (16×16 grid, rows A–T skipping I/O/Q, columns 1–16). Of 256 balls, ~208 are active signals; the rest are power, ground, or no-connect. About 95% are identified, mainly by cross-reference to the Intel 486SL datasheet (architectural twin), the VLSI patents, die analysis, and direct net tracing. This is, as far as is known, the first public VL82C420 pinout. Confidence: balls below are read directly from the recreated schematic (**confirmed**) unless noted.

## 486 local-bus interface

| Ball | Pin name | Net |
|---|---|---|
| N2 | CPU_ADS# | CPU_ADS# |
| L1 | CPUBE0# | CPU_BE0# |
| L4 | CPUBE1# | CPU_BE1# |
| K3 | CPUBE2# | CPU_BE2# |
| K2 | CPUBE3# | CPU_BE3# |
| L2 | CPUWR# | W/R# |
| L6 | CPURDY# | CPU_RDY# |
| M2 | CPUKEN# | CPU_KEN# |
| M3 | CPUBRDY# | CPU_BRDY# |
| L5 | CPU_AHOLD | CPU_AHOLD |
| M4 | CPU_LDEV# | CPU_LDEV# |
| T7 | CPU_DC# | CPU_DC# |
| H3 | CPU_A20M# | CPU_A20M# |
| E1 | CPU_STPCLK# | CPU_STPCLK# |
| F2 | CPU_SMI# | CPU_SMI# |
| G3 | CPU_NMI | CPU_NMI |

Plus the full `CPU_A[2..31]` and `CPU_D[0..31]` busses on the A/B/C-row balls.

## Clocks, RTC, reset, power

| Ball | Pin name | Net |
|---|---|---|
| K1 | Chipset_CPU_CLK | CPUCLK out |
| R2 | CPU2XCLK | Chipset_2XCPU_CLK |
| R15 | CLOCK_IN | Chipset_CLK |
| H16 | PCMCIA_CLK | PCMCIA_CLK |
| T11 | RTCBAT | RTC battery |
| P10 | RTCBAT_Sense | RTC battery sense |
| R11 | RTCOSCI | 32.768 kHz crystal in |
| P11 | RTCOSCO | 32.768 kHz crystal out |
| M11 | PS/RCLR# | Power-sense / RAM-clear |
| N13 | RESET | System reset |
| R10 | PWRGD | Power-good |
| P13 | PWRGD_P13 | Power-good (2nd) |
| T14 | TP1 | Test point (likely ONCE#-class) |

## ISA / peripheral control

| Ball | Pin name | Net |
|---|---|---|
| J14 | IOW# | IOW# |
| J15 | IOR# | IOR# |
| F13 | MEMR# | MEMR# |
| G14 | MEMW# | MEMW# |
| J16 | IOCS16# | IOCS16# |
| F12 | SBHE# | PCMCIA_SBHE# |
| G16 | AEN | AEN |
| E14 | REFRESH# | PCMCIA_REFRESH |
| N11 | FDCTC | Chipset_FDC_TC |
| G15 | BIOS_CE# | Chipset_BIOS_CE# |

## Inter-chip ML-bus link to Bowman (U21)

The five `Chipset_IO` balls form the ML-bus control group (`Bowman1–5`), connecting to the Bowman gate array. See Chapter 6 for the ML-bus protocol.

| Ball | Pin name | Net | → U21 pin |
|---|---|---|---|
| N9 | Chipset I/O 1 | Bowman1 | 45 |
| P9 | Chipset I/O 2 | Bowman2 | 40 |
| R9 | Chipset I/O 3 | Bowman3 | 39 (via R149, 33 Ω) |
| T9 | Chipset I/O 4 | Bowman4 | 52 |
| T13 | Chipset I/O 5 | Bowman5 | 130 |

## DRAM controller

Pins include `RAM_A[0..11]` (multiplexed row/column address), `RAM_RAS0–3` (four bank selects — `RAS3` is the "turtle" expansion path), per-byte `UCASU#/UCASL#/LCASU#/LCASL#`, and `RAM_WE#`. Supports up to 32 MB.

## Notable resolved unknowns

| Former label | Ball(s) | Resolution |
|---|---|---|
| UNKNOWN1 / UNKNOWN2 | R13 / N12 | Real signals, routed through the HD151015 bus switch onto the device-address/select bus; system-control / GPIO-class (high-confidence hypothesis) |
| UNKNOWN3 / UNKNOWN4 | R8 / N8 | Pull-up strap inputs (`PullDN1/2`) setting chipset config/test mode; sit inboard of the ML-bus balls |

## Configuration registers (observed via BIOS)

The BIOS programs the chipset through a `0x4F` index/latch plus direct config ports. See Appendix E for the port-level detail. Register *semantics* (which bit does what) remain to be mapped via live I/O trace.

*Confidence note: the groups above are visually verified from the single-sheet schematic. A handful of corner balls (`A14/B14/C14/A15`) are likely VCC; the ML-bus 1:1 signal assignment and the ring/modem-resume wake input remain open questions.*
