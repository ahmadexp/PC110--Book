# Appendix E — PC110 I/O Port Map

Recovered by disassembling the IBM 39H4551 system BIOS and cross-checking against the companion PC110 emulator. Two tiers: the standard PC cores (all integrated inside the VL82C420, confirmed by both die analysis and BIOS usage), and the VL82C420-specific configuration registers.

## Standard integrated cores (decap-confirmed, BIOS-driven)

| Ports | Block | Integrated core |
|---|---|---|
| 0x20/0x21, 0xA0/0xA1 | 8259 PIC pair (15 IRQs) | VL82C59 ×2 |
| 0x40–0x43 | 8254 PIT (timer-0 tick, timer-2 speaker) | VL82C54 |
| 0x60/0x61/0x64 | 8042-class keyboard controller + Port B | (KBC: M38813 via Pluto) |
| 0x70/0x71 | MC146818 RTC / CMOS | VL82C018 |
| 0x00–0x0F, 0xC0–0xDF | 8237 DMA (primary / secondary) | VL82C37 ×2 |
| 0x80–0x8F | DMA page registers | — |
| 0x92 | PS/2 system control A (A20, fast reset) | — |

## VL82C420-specific configuration registers

These are the chip's private control surface. The BIOS exercises them during POST; the emulator previously stubbed them. Register *addresses* and POST *write sequences* are recovered; exact bit-level semantics still need a live I/O trace.

| Port(s) | Role | BIOS-observed usage (POST) |
|---|---|---|
| 0x4F | Config latch / index | Writes indices 0x11, 0x66, 0x70, 0x0A, 0x1E, 0xB6, 0x8F, 0x65, 0xBF, 0xFF |
| 0x22 / 0x23 | Config index / data (unlock) | OUT 0x22←0x80, OUT 0x23←0x80 |
| 0x74 / 0x76 | SCAMP/VLSI index / data | OUT 0x74←0x80, then IN 0x76 (probe) |
| 0x8B | Config byte | OUT ←0x6F, 0x0A, 0x80, 0x70, 0x71; IN ×12 |
| 0x98 | Config | OUT ←0xBF; IN |
| 0xF1 | Chipset / MCU | OUT ←0x65 |
| 0x88, 0x89, 0x8A, 0x8C, 0x94 | Config bytes | read/written during POST |
| 0x15EA/0x15EB, 0x35EA/0x35EB | Extended indexed blocks | DX-addressed index/data probes |

## BIOS services observed (reachable code)

INT 10h (video, hands to the Chips 65535 VGA BIOS), INT 13h (disk), INT 15h (misc / APM 1.00.27), INT 16h (keyboard), INT 18h/19h/1Bh (bootstrap / break), INT 05h (print-screen), INT 4Bh.

## VGA BIOS (companion option ROM at C000:0)

Chips 65535 32 KB VGA BIOS, "Version 2.0.2", © 1994 Chips and Technologies; "CHIPS 65535 Flat Panel VGA". Entry C000:0003. Uses ports 0x42/0x43 (timing delays), 0x61, 0x70/0x71, and DX-addressed C&T extended CRTC registers (3Dx) for the 640×480 flat-panel path.
