# Appendix F — ROM & Flash Image Catalog

Every firmware/ROM image recovered by the project, with size, role, identifying banner, and hashes (as published in the repository). Hashes let anyone verify they are working with the same images this book describes.

## System BIOS — Intel E28F002BXT (U59)

| Field | Value |
|---|---|
| Role | IBM PC110 main/system BIOS flash |
| IBM part number | 39H4551 |
| Size | 262,144 bytes (256 KiB) |
| SHA-256 | `232101c88466f311bcc32fbc215a4d7569f695ce19f9c07ca67ce2aee5232312` |
| MD5 | `6de4281a58509438a2773365ba6b1371` |
| Banners | "IBM VGA Compatible BIOS", "Chips 65535 VGA 32KB BIOS Version 2.0.2", "APM BIOS 1.00.27", "RIOS", "39H4551", dated 11/08/95 |
| Structure | Boot block + LZW payload (0x00000), Chips 65535 VGA BIOS (0x20000), IBM system BIOS (0x30000); reset tail `EA 5B E0 00 F0` at 0x3FFF0 |

The compressed 0x00000 region (LZW, 9→12 bit codes, LSB-first) decompresses to 143,335 bytes containing the Easy-Setup UI.

## Font mask ROM — OKI MSM538032E (U36)

| Field | Value |
|---|---|
| Role | IBM PC110 Japanese/system font mask ROM (DOS/V) |
| IBM part number | 84G7940 |
| Size | 1,048,576 bytes (1 MiB) |
| SHA-256 | `9829fdb8281c12022dc3b77686044ed1a5213ab526ce4329f2841cd64171784c` |
| MD5 | `8a160b1ad6dc7a64c086456eaa4e54a6` |
| Header | `55 AA 10 CB`, label `FONT`, "© IBM 1990, 1995", dated 03/23/95 |

Contains seven font sets — SBCS (single-byte, JIS X 0201) at 12/16/19/24 px and DBCS (double-byte, JIS X 0208, ~6,800 kanji) at 12/16/24 px. The PC110 has no hardware kanji video; DOS/V renders Japanese in software from this ROM.

## Power-sense MCU — Mitsubishi M38223E4HP (U6)

| Field | Value |
|---|---|
| Role | Power-sequencing / sense microcontroller, 740 core |
| Size | 16,254 bytes (0x3F7E), mapped at 0xC000 |
| SHA-256 | `96c6e37cfa52f30b303db70c2036cbf21e6e1bb638c5eb11343ab161db3c9cc0` |
| MD5 | `f9a32ab6985b5cc71100b789b98fb10a` |
| Banner | "M3822X POWER SENSE MICON FIRMWARE Rev 8 (C) 1995 RIOS SYSTEMS CO.,LTD." |
| Reset vector | $FFFC/$FFFD → $E6B1 (note: last 130 bytes of some dumps truncated) |

## Keyboard MCU — Mitsubishi M38813E4HP (U67)

| Field | Value |
|---|---|
| Role | Keyboard controller, 740 / MELPS 740 core |
| Size | 16,255 bytes (0x3F7F), mapped 0xC081–0xFFFF |
| SHA-256 | `b29761a2fd39abd9c9419ca73b03beb6c41bc52102e2a7429d1f023f82a2a2b8` |
| MD5 | `835fc971bf700ddcc834ef5ba904aaa2` |
| Banner | "MELPS 740 Series Keyboard Firmware Version 1.1 (C) Copyright 1992-1995 RIOS Systems Co.,Ltd." |
| Vectors | RESET $FFFC→$C208; IRQ/BRK $FFFE→$E49E; active peripheral vectors $FFF0→$C0DB, $FFF6→$D088 |

## Modem board flash — Eon EN29F040A (IC11)

| Field | Value |
|---|---|
| Role | Modem firmware for the MN195001 fax engine (which has no on-chip program store) |
| Size | 524,288 bytes (512 KiB); ~ 49.5% programmed, remainder erased `0xFF` |
| SHA-256 | `add4cb4a3d17f2216ea97e7078f0ce820d25e07a4fadf2103d565f8c95f6ecb4` |
| MD5 | `a9f38ef86fba9d31285308fd71a6072b` |
| SHA-1 | `90f681f2af63310d49cbaa9ec15b3f7965fbe79a` |
| CPU | Big-endian Panasonic MN-series core; flash mapped at top of 16 MB space (`0xF80000–0xFFFFFF`) |
| Reset | Vector `0xFFFFFC` → `0x00FF0001` (file `0x70001`) → boot/banner code |
| Vectors | 64-entry table; only the reset path and one interrupt are live; the other 62 are parked on a stub |
| Banners | "RIOS Ver 1.04" (offset 0), "RIOS SYSTEMS Co.,Ltd.", "PANASONIC MN195001", "PROGRAM LOADER Ver.1.00" |
| Notes | ~18 independently-versioned DSP/protocol sub-modules; high-entropy waveform tables at `0x20000`; **no `AT` command strings** (the Hayes/AT personality is host-side) |

## Built-in FlashDisk — three chips (U42 / U27 / U41)

The internal solid-state disk is a soldered-down SanDisk FlashDisk: a controller (U42), its firmware ROM (U27), and the storage array (U41). The dumped image below is the **firmware**, not the user's data — the data lives in U41 and would need decoding through the SDP3B flash-translation layer.

**U42 — SC414281PU4** = SanDisk/SunDisk **SDP3B FlashDisk controller**, embedded Motorola 68000. Host side: a PC-Card / PCMCIA-ATA socket interface, reached via the Ricoh RB5C396. Flash side: a serial flash bus to U41 (a second bank, `SCLK0`/`SO2`/`SO3`, is unpopulated on this board).

**U27 — Atmel AT29LV512** = the controller's firmware ROM:

| Field | Value |
|---|---|
| Role | SDP3B controller firmware (the brain, not the disk data) |
| Size | 65,536 bytes (64 KiB); ~ first 44 KiB used, tail erased |
| SHA-256 | `5afcad8a361404bd7da0cf13b64e343876991442ac045a309f76781bbfc84610` |
| MD5 | `5b71767d855e07ee49049b5afd27b7cd` |
| SHA-1 | `ab42eb6aa914cb70dbfa378f5ef5d46fdbad6557` |
| CPU | Motorola 68000, big-endian; reset PC `0x042C`; initial SSP `0x00FF95FE` |
| Strings | "SunDisk", "SDP3B-0", "Rev 1.21", "COPYRIGHT (C) 1993,1994,1995 SUNDISK CORPORATION" |
| Structure | 68k vector table `0x0000–0x03FF`; ATA command dispatch; PCMCIA CIS at `0x5242`; Identify-Drive template at `0x53A6` |

**U41 — SunDisk "SDLB-4"** = the raw NAND storage array (the actual disk). Not dumped here; wired point-to-point to U42's serial flash bus (`SI/SO/SCLK/CS/PD`).

## TrackPoint MCU — NEC µPD17137AGT (U75)

Mask ROM. Imaged optically (die photographs via John McMaster / siliconpr0n) but not yet electrically dumped or decoded.

## Tooling note

The Mitsubishi 740-family MCUs require 740-aware disassembly. Tools used include `m740dasm` and a custom Ghidra build with MELPS 740 support; stock 6502/65C02 disassemblers desync on 740-only opcodes (`BRA`, `SEB/CLB/BBS/BBC`).
