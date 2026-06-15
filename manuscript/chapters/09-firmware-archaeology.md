# Chapter 9 — Firmware Archaeology

Hardware reconstruction opened a door that had been locked the whole time: the code. A schematic tells you what the wires *can* do; the firmware tells you what the machine actually *does* with them. The PC110 runs code in at least five places — the system BIOS, a power-sense MCU, a keyboard MCU, a pointing-device MCU, and the modem board — and recovering them was the final layer of the dig.

## The system BIOS (IBM 39H4551)

The main BIOS lives in an Intel **E28F002BXT**, a 256 KiB boot-block flash. The dumped image (262,144 bytes) matches a known public PC110 BIOS inventory exactly, and it identifies itself unambiguously: **IBM part number 39H4551**, RIOS Systems 1993–94, dated 11/08/95, with APM 1.00.27. The image is not one linear program — it is a layered container:

| File range | Maps to | Contents |
|---|---|---|
| `0x00000–0x1FFFF` | — | Boot block / header, then a **compressed payload** |
| `0x20000–0x2FFFF` | C000:0 | **Chips 65535 VGA BIOS** ("Version 2.0.2", 1994) |
| `0x30000–0x3FFFF` | F000:0 | **IBM 39H4551 system BIOS** (64 KiB) |
| `0x3FFF0` | FFFF:0 | Reset tail `EA 5B E0 00 F0` = `JMP F000:E05B` |

A recursive-descent 16-bit disassembly, starting from that reset entry and following every direct call and jump, reached **4,919 instructions across 169 subroutines** in the F000 system BIOS, annotated with port names, BIOS-service interrupts, and string cross-references.

### The BIOS confirms the silicon — again

The most valuable output of the disassembly is the **I/O port map**, because it independently re-confirms the decap findings from Chapter 6 from a completely different angle. The BIOS drives all the standard PC cores at their canonical addresses: the 8259 PIC pair at `0x20/0x21` and `0xA0/0xA1`, the 8254 timer at `0x40–0x43`, the 8042-class keyboard controller at `0x60/0x61/0x64`, the MC146818 RTC at `0x70/0x71`, and the dual 8237 DMA controllers at `0x00–0x0F` and `0xC0–0xDF`. Every one of those corresponds to a block the die analysis found integrated inside the VL82C420. Two methods, decapping and disassembly, arriving at the same architecture is exactly the kind of convergence that makes a reconstruction trustworthy.

The disassembly also recovered something the decap could not: the **VL82C420-specific configuration registers**, the chip's private control surface. The BIOS programs the chipset largely through a `0x4F` config-latch/index port, into which POST writes a specific sequence of indices (`0x11, 0x66, 0x70, 0x0A, 0x1E, 0xB6, 0x8F, 0x65, 0xBF, 0xFF`), plus direct config writes to ports `0x22/0x23` (unlock), `0x8B`, `0x98`, `0xF1`, and a SCAMP-style indexed pair at `0x74/0x76`. The exact *semantics* of each register (which bit sets DRAM timing, which sets a decode window) still need a live I/O trace to pin down, but the register *addresses and the POST write sequence* are now documented — directly actionable data for the companion PC110 emulator, which previously had to stub these ports.

### Cracking the compressed region

The largest unexplained part of the flash was the ~88 KB high-entropy block at the start of the image. Entropy near 7.6–7.8 bits/byte is the unmistakable signature of *compression*, not code — but with no standard container header (not gzip, zip, LZH, or anything recognizable), it looked like a custom scheme that might never give up its contents.

It did. The decompressor was in the ROM all along. The head of the region is an *uncompressed* loader: an option-ROM header, a jump to a small routine that relocates itself into RAM, and then a call into a decoder. Reading that decoder's machine code revealed it to be **LZW** — classic compress-style LZW, LSB-first, codes growing from 9 to 12 bits, with CLEAR/END codes at 0x100/0x101 and the standard KwKwK edge case handled. Reimplementing the algorithm from the parameters read out of the code produced a standalone unpacker that **decompressed the region bit-for-bit: 143,335 bytes** of valid x86 plus the complete **Easy-Setup** user interface.

Out fell the whole setup program: the menu (`Config`, `Date/Time`, `Password`, `Start up`, `Test`, `Restart`), the device list (`SystemBoard`, `Memory`, `PCMCIA-1/2`, `Infrared 1/2`, `Pointing Device`, `Font Window`, and more), the diagnostics strings (`Device ID`, `Error No`, `FRU No`), and IBM's 1992–1995 copyright. The last unknown region of the flash was now fully accounted for. The 256 KiB image is, at last, completely mapped: boot block plus LZW loader/payload, the Chips 65535 VGA BIOS, and the IBM system BIOS.

## The embedded microcontrollers

Beyond the main BIOS, the PC110 hides several small microcontrollers, all from Mitsubishi's **740 family** (a 6502-compatible core with extra bit-manipulation instructions). They were not equally easy to extract.

![The embedded-controller inventory: which ROMs were recoverable, and how.](images/vcf-2025/slide-066.png)

| Designator | Part | Role | ROM status |
|---|---|---|---|
| U6 | M38223E4HP | Power sequencing / sense | **Extracted** |
| U67 | M38813E4HP | Keyboard controller | **Extracted** |
| U75 | µPD17137AGT | TrackPoint controller | Mask ROM — imaged optically, not yet decoded |

A crucial detail explains why some of these could be read at all: the PC110 shipped in at least two variants. In some boards U6 and U67 are **OTP/EPROM** versions of the chip, whose internal program can be read back with the right approach; in others they are **mask-ROM** versions, which generally cannot be read electrically at all. Recovery was only possible on the OTP/EPROM units.

### How the ROMs came out

Extraction was not a simple "stick it in a programmer" job, because no datasheet for these exact parts survives. The 38000-series documentation specifies a special programming adapter (a PCA4738H-class part) and a non-obvious trick: the chip's normal VCC pin is *not* powered; instead a different pin (P40) feeds VCC to power *only the internal PROM*, with another pin grounded, and the programmer configured as if reading an M5M27C256 EPROM with the ROM mapped to a specific window (0x4080–0x7FFD). Getting the keyboard MCU to read reliably took extra trial and error — pulling an address line high through a 10 kΩ resistor rather than tying it directly to VCC was the difference between garbage and a clean dump. Early attempts produced invalid-looking data until the pin ordering and read assumptions were corrected; visual binary analysis (does the dump *look* structurally plausible?) was used to confirm a good read.

### What the dumps said

The recovered images are rich with confirming detail, and they delivered the project's best attribution lead. Both MCUs banner themselves as RIOS Systems firmware:

- The **power-sense MCU (U6)**: *"M3822X POWER SENSE MICON FIRMWARE Rev 8 (C) 1995 RIOS SYSTEMS CO.,LTD."* Its firmware is a classic battery/power state-machine: it sits in STOP mode, wakes on the power button, runs a multi-channel A-D scan of the battery, gates power-up on the result, drives the main-rail enables, and handshakes with the system using a `0x5A` sync byte. Its reset vector, vector table, A-D scan routine, and power-on/power-off entry points were all located (and are referenced in the repair guide in Appendix I).
- The **keyboard MCU (U67)**: *"MELPS 740 Series Keyboard Firmware Version 1.1 (C) Copyright 1992-1995 RIOS Systems Co.,Ltd."* It scans the key matrix, presents an 8042-style host interface to the CPU through Pluto, drives the lock LEDs and the speaker, and carries an auxiliary serial path for the pointing device.

![A rendered block of the recovered font ROM: the single-byte (JIS X 0201) ASCII/katakana set, proof the bitmaps decode correctly.](images/repo/font_sbcs16.png)

That recurring copyright — **RIOS Systems Co., Ltd.** — is the same name attached to the chipset markings and the custom-ASIC codenames. Finding it baked into two independent firmware images is the strongest evidence the project has for *who actually engineered* the PC110's custom silicon and code. The fingerprints all point to one Japanese design house.

### A bonus from the power MCU: the signature pad

Disassembling U6 turned up an unexpected feature: the firmware implements a **resistive signature/touch pad**. It alternately drives the X and Y axes of a resistive panel, reads the opposite rail through dedicated A-D channels (discarding eight conversions each time to let the signal settle), normalizes and filters the coordinates, and packs them into a three-byte packet that it ships to the Bowman ASIC on request. The pin mapping, the ADC channel selection, and the code behavior all agree — making this one of the highest-confidence parts of the entire firmware analysis, and a small feature of the machine that had never been documented.

![ROM extraction setup and the binary-validation workflow used to confirm good dumps.](images/vcf-2025/slide-067.png)

### The modem's firmware, and a second 68000-style core

The microcontrollers above are not the only firmware in the machine. The internal modem board carries its own 512 KiB flash (the Eon EN29F040A, "IC11"), because the MN195001 fax engine has no on-chip program store and boots entirely from external memory. Analyzing that image identifies it as a **big-endian Panasonic MN-series core**, with the flash mapped at the very top of a 16 MB address space (`0xF80000–0xFFFFFF`). The proof of the mapping is clean: the reset vector at `0xFFFFFC` points to `0x00FF0001`, which lands precisely on the boot code that emits the firmware's `"RIOS Ver 1.04"` banner. Of the 64-entry vector table, only the reset path and a single interrupt handler are actually implemented — the other 62 vectors are parked on a do-nothing stub, consistent with a machine that uses only the modem half of a fax chip. The image is roughly half-programmed, carries about eighteen independently-versioned sub-module stamps (the V.29 / V.27ter / V.21 modulators, demodulators, framers, and so on), and — tellingly — contains **no `AT` command strings at all**: the Hayes/AT personality lives host-side in DOS software, and this ROM speaks a binary, table-driven protocol over the chip's serial link. Its embedded `"PANASONIC MN195001"` string also independently confirms the modem chip's identity. Appendix F catalogs the image; Appendix K maps its connector path.

## What firmware archaeology produced

Not every target was fully solved — the TrackPoint controller's mask ROM remains a harder problem, decodable only optically, and several register-level semantics still want a live trace. But the platform moved decisively from *"opaque controller behavior"* to *"tractable reverse-engineering target,"* which is usually the decisive step for a preservation project.

The phase created value on two timescales. Immediately, it gives repairers a real understanding of control behavior — what the power MCU is actually waiting for, what the keyboard MCU is doing. Over the long term, it opens the door to genuine reimplementation: a replacement BIOS, replacement controller firmware, and an emulator accurate enough to develop against. The repository even includes a buildable, freestanding C++ **replacement BIOS skeleton** — reset stub, the recovered VL82C420 init sequence, staged POST, and interrupt-service entry points — explicitly meant to be debugged in the emulator before anyone dares flash hardware. The dig had reached the bottom; now the question was what could be *built* with everything that had been brought up. That is the next chapter.
