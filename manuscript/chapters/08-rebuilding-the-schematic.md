# Chapter 8 — Rebuilding the Schematic

Normally, hardware design flows one way: an engineer draws a schematic, then a layout tool turns that schematic into a PCB. This project ran the river backwards. The layout came first — recovered from sanded scans — and the schematic had to be reconstructed *from* it. Layout first, schematic second.

That inversion is more than a curiosity. A netlist tells you that net 1,742 connects ball N9 of U61 to pin 45 of U21, but a netlist is not something a human can *understand*. A schematic, organized by function, is. The goal of this phase was to turn the queryable-but-opaque netlist of Chapter 4 into a readable circuit diagram that a repair technician — or a future redesigner — could actually reason with.

## Fifteen sheets, organized by function

After connectivity was reconstructed, the system was redrawn into hierarchical schematic pages, each covering one functional subsystem. The recreated mainboard schematic is organized into fifteen sheets:

| Page | Sheet | Covers |
|---|---|---|
| 1 | Root | Index of all sheets |
| 2 | Clock | Local oscillator and clock distribution tree |
| 3 | Processor | CPU and debug pins |
| 4 | Chipset | VL82C420 SCAMP IV "north bridge" |
| 5 | VGA | Video controller and video RAM |
| 6 | Memory | Internal memory bank and RAM-expansion connector |
| 7 | ROM | BIOS flash and font mask ROM |
| 8 | ASIC | Bowman and Pluto, the "south bridge" |
| 9 | Super I/O | Floppy, parallel, and serial ports |
| 10 | Power | Power controller, PSU connector, status LCD, touchpad |
| 11 | PCMCIA | PC-Card controller and related power switching |
| 12 | Audio | Sound controller, FM synthesizer, analog amplifier |
| 13 | Storage | Internal flash and CompactFlash interface |
| 14 | Keyboard | Keyboard controller and TrackPoint controller |
| 15 | Docking | Docking station and internal modem connector |

Taken together, these sheets cover the entire machine boundary — every external interface and every internal subsystem. The reorganization did more than improve readability. **Grouping by function exposed behavior.** Patterns that were invisible in a flat net list jumped out once related signals shared a page: the debug hooks on the processor sheet, the recovered memory-expansion control lines on the memory sheet, the BIOS-enable logic on the ROM sheet, the analog audio routing choices that explain the machine's modest output quality.

## The single-sheet trick

There is a clever, very practical technique buried in this work that deserves its own mention, because it solved a real tooling problem and doubles as a quality-assurance method.

KiCad cannot select components across multiple hierarchical sheets simultaneously. That sounds like a minor annoyance until you realize what it prevents: you cannot ask the schematic to highlight *every* component at once and then check the layout to see if anything was left unmapped. On a 934-component board recovered by hand, "did I account for every part?" is exactly the question you most need to answer.

The fix was to compile **all fifteen sheets onto a single enormous schematic page**. With everything on one sheet, you *can* select all components at once, switch to the layout, and see the highlight light up every placed part — front and back. Any component on the board that does *not* light up is one the schematic missed. The combined single-sheet schematic (a genuinely beautiful, slightly absurd artifact in its own right) turned an impossible audit into a glance.

![The subsystem-first extraction workflow: reading function out of recovered connectivity.](images/vcf-2025/slide-046.png)

## A bidirectional audit

Reconstruction is error-prone, so the schematic and layout were reconciled against each other in both directions until they converged. Schematic-to-layout: does every symbol have a matching footprint, correctly connected? Layout-to-schematic: does every placed part and every routed net appear, correctly, on a sheet? Mismatches — a missed part, a misread net, a wrong pin — surfaced as the two views were cross-checked, and were corrected. The process effectively became a continuous audit rather than a one-shot drawing exercise, and that is why the final schematic can claim to reflect the physical PCB signal-for-signal.

![The combined full-system view, used as the master cross-check against the layout.](images/vcf-2025/slide-065.png)

## The debug interface the schematic revealed

One of the more intriguing things the processor sheet exposed was a pair of **CPU debug headers** and a JTAG test-access port, all tied directly to the 80486SX (not to the chipset) and buffered through 74LVT125 logic with 33 Ω series resistors. These are not user features; they are a development/bring-up interface from the original 1994–95 engineering effort.

The headers are a textbook **HOLD-method 486 in-circuit-emulator interface**. The signal selection gives it away: `HOLD`/`HLDA`/`AHOLD` to float the CPU off its bus so an emulator can take over (the only way to ICE a *soldered* BGA CPU); `BRDY#`/`BLAST#` for cycle control; and — the real tell — `EADS#`, `FLUSH#`, and `KEN#` for cache coherency, which you only break out when you intend to modify memory behind a running, caching CPU. There is a JTAG TAP (`TCK`, `TDI`, `TMS`, `TDO`) for boundary scan as well. The full pinouts, and a design for a modern homebrew debug pod (a JTAG-first path with OpenOCD, plus an MCU/FPGA run-control option), are documented in the repository; this is exactly the kind of latent capability that becomes usable again only once the schematic exists.

## From intuition to diagnosis

The final schematic set is two things at once: a technical reference and a piece of design history. It captures *what* the board does, and it preserves *how* a team of engineers in the mid-1990s balanced complexity, cost, and integration under savage physical constraints — a millimetre-thick board with no room to spare.

For restoration work, this was the turning point the whole project had been building toward. With an accurate, function-organized schematic in hand, repair stops being a matter of intuition and becomes a matter of diagnosis. You can follow a rail from its source, find where a corroded net is supposed to go, and reason about whether a symptom points at power, firmware, or bus routing. The next chapter takes the same investigative spirit into the last unexplored territory: the code.
