# Chapter 6 — Decapping the 82C420

The VL82C420 was the hardest puzzle piece in the entire project, and for a long time it was the one that threatened to stop everything. It is the system controller — the chip that *is* the motherboard core — and it had no datasheet, an undocumented BGA package, and a proprietary internal bus. Net tracing and sibling-chip comparison (Chapter 5) got the team far, but not all the way. The remaining unknowns lived inside the package, where no scan or X-ray could fully reach.

So the project did the thing you do only when nothing else works: it opened the chips and looked at the bare silicon.

## Decapping, as a method of last resort

Decapping — chemically and/or thermally stripping a chip's package to expose the die — is destructive, finicky, and dangerous. It was never the first choice. It became necessary because public documentation for the needed form factor was simply absent, and outreach had been exhausted; at one point a former engineer checked old storage for surviving materials and found nothing.

The work was a collaboration. **Fred Nielsen / CLC** handled the photo-chemical, laser-assisted decapping workflows that removed the packaging without destroying the die. **John McMaster** provided high-resolution die imaging — the kind of microscope work that turns a square of silicon into a readable map of functional blocks. The same workflow was applied to three chips: the VL82C420 and IBM's two custom gate arrays, "Pluto" and "Bowman."

![The photo-chemical decapping workflow, applied to the VL82C420, Pluto, and Bowman.](images/vcf-2025/slide-022.png)

![The VL82C420's 256-ball BGA, imaged for the interposer reconstruction that mapped die pads to board nets.](images/repo/vl82c420_bga.png)

Decapping a part is only step one. To make the die useful you also have to correlate it with the package: which bond wire goes to which ball, and therefore which internal block connects to which board net. That meant **bond-wire and package correlation** plus, for the BGA, reconstructing the **interposer** — the little routing substrate between the die and the solder balls — from physical inspection and X-ray. Separating package sections by hand risked lifting internal features; overlapping structures were hard to read without CT-level imaging. Pattern repetition and routing logic provided the consistency checks that kept the inferred paths honest.

## What was inside the VL82C420

The die analysis revealed far more than expected, and it confirmed something the project had only suspected: the VL82C420 is not a clean-sheet design so much as a *whole AT motherboard's worth of standard chips*, integrated onto one die as licensed cores. The internal functional blocks line up with classic PC subsystems:

| Block | Core lineage | Function |
|---|---|---|
| Interrupt controllers (×2) | VL82C59 (8259) | 15-level cascaded PIC |
| DMA controllers (×2) | VL82C37 (8237) | 7-channel ISA/floppy DMA |
| Timer | VL82C54 (8254) | System tick, refresh, speaker |
| Real-time clock | VL82C018 (MC146818) | Clock/calendar + battery-backed CMOS |
| Memory controller | VLSI | FPM DRAM, RAS/CAS, up to 32 MB |
| ISA bridge | VLSI | Full ISA bus |
| ML-bus engine | VLSI (per patent) | The multiplex system controller |
| Power management | VLSI / Intel-licensed | SMI, STPCLK#, suspend/resume |

![Identifying the internal blocks of the VL82C420 from the die: PICs, DMA, timer, RTC, and glue.](images/vcf-2025/slide-027.png)

This is a remarkable consolidation for 1993: an 80486SL-class notebook chipset in 0.8 µm CMOS, mixed 3.3 V / 5 V, supporting a clock-doubled 486 up to 33 MHz and up to 32 MB of DRAM, with a design so integrated that VLSI advertised a complete system needing **as few as three external TTL parts**. The die confirmed, block for block, the integration that the BIOS would later be seen exercising through standard PC I/O ports (Chapter 9) — independent confirmation from two completely different directions.

## The ML bus: the chip's secret handshake

The one part of the VL82C420 with no external analog — nothing standard to compare it to — is its proprietary **Multiplexed Local (ML) Bus**, the interconnect it uses to talk to its companion chips. This is exactly where the patents earned their keep.

The ML bus exists to reduce companion-chip pin count. Instead of a wide dedicated bus, the controller **tri-states the CPU's own address bus** (by asserting `AHOLD`) and time-shares a portion of it — `A[25:2]` — to send two 16-bit address groups followed by one 16-bit data group over the same wires. Memory-I/O devices decode to 1 KB granularity; I/O-only devices decode to 4-byte granularity. The whole protocol is governed by just **five control signals**, recovered verbatim from US Patent 5,793,990:

| Signal | Direction | Function |
|---|---|---|
| `MLCLK` | out | 1× bus clock, synchronous to the CPU clock but separately gateable for power saving |
| `MLADS#` | out | Address strobe — controller is driving valid address/data on the CPU lines |
| `MLLBA#` | in | A device asserts it when it positively decodes its address |
| `MLRDY#` | in/out | Transfer complete / data valid; the controller can also use it to terminate an unacknowledged cycle |
| `Mpriority` | in | A higher-priority device can pre-empt or terminate a cycle |

On the PC110, those five lines are precisely the **`Bowman1–5`** net group running between the VL82C420 (balls N9, P9, R9, T9, T13) and the IBM "Bowman" gate array — meaning Bowman acts as an ML-bus device, with the multiplexed address and data riding the shared CPU bus. The fact that the inter-chip link is *exactly five lines* was the clue that connected the board-level net group to the patent-level protocol.

## The 256-ball map

Pulling the threads together — die blocks, interposer routing, net tracing, the patents, and cross-reference to the Intel 486SL datasheet (the VL82C420's closest architectural twin) — produced something that had never existed publicly: a **pinout for the VL82C420**. Of the 256 balls in the BGA (a 16×16 grid, rows A–T skipping I, O, Q), roughly **208 are active signals** and the rest are power, ground, or no-connect. About **95%** were identified, the holdouts being mostly the ML-bus lines (no standard to check against) and a handful of test/strap balls.

The confirmed groups include the full 486 local-bus interface, the DRAM controller (`RAM_A[0..11]`, four `RAS` lines, per-byte CAS, `WE#`), the integrated RTC (battery, sense, 32.768 kHz crystal), the clocks, the ISA/peripheral control set, and the inter-chip link. The complete recovered ball map is collected in Appendix B. It is, as far as anyone can tell, the first public VL82C420 pinout — a direct, durable output of cracking this one chip.

## The same momentum into the gate arrays

The interposer work was demanding — reading overlapping package structures by hand is the kind of task that wants CT imaging you don't have — but the payoff was disproportionate. Once the chipset's behavior became legible, the rest of the architecture started to align around it, because so many other nets are defined by what the chipset does with them.

The same decap-and-image momentum carried into IBM's custom gate arrays. **Bowman (U21)** turned out to be the main system-controller ASIC — the CPU-to-ISA bridge that absorbs ROM decode, interrupt aggregation, DMA handshaking, floppy, and the keyboard-MCU link. **Pluto (U35)** is the peripheral I/O controller, fanning the bus out to the keyboard, floppy, PCMCIA/CF detect, IrDA, RS-232, LCD power, docking, the modem, and BIOS flash control. The next chapter and the appendices give both chips their full treatment; here the important point is that the die work made them tractable. Full transistor-level reconstruction was left as future work, but pin-level system integration became complete enough to support schematic recovery and real modifications.

Decapping was the method of last resort. It was also the method that turned a blocked reverse-engineering effort into a finished one. With the silicon legible, the project could turn back to the rest of the machine — the supporting boards and the power system that explains why so many PC110s never turn on at all.
