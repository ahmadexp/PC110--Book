# Chapter 2 — The Documentation Void

The first technical wall was not corrosion. It was the silence where the documentation should have been.

A normal repair starts with a service manual and a schematic. For the PC110, neither exists in public. There is no English service documentation, no board schematic, and — for several of the most important chips — no datasheet of any kind that matches the parts actually used. The machine was a single-region product from a company that has long since left the PC business, built around custom silicon and repackaged parts that were obsolete within a few years of shipping. The paper trail simply evaporated.

## Two kinds of chip

Cataloguing the board's silicon split it cleanly into two groups, and the split defined the whole strategy.

**The anchors** — parts that could be identified and that had usable public information, even if not always for the exact package:

| Designator | Part | Function |
|---|---|---|
| U76 | Intel 80486SX-33 | Main CPU (RIOS-marked BGA) |
| U51 | Chips & Technologies F65535 | VGA / flat-panel display controller |
| U74 | Ricoh RB5C396 | PCMCIA / PC-Card bridge |
| U22 | SMC FDC37C665IR | Super-I/O (floppy, serial, parallel) |
| U42 | SC414281PU4 | Storage / memory controller |
| U63 | ICS AV9154A | Clock generator |
| U28/U33 | Mitsubishi M5M4V16160 | DRAM / video memory |
| U59 | Intel E28F002BXT | BIOS flash |

**The black boxes** — parts that were either custom, or commercially obsolete with no surviving documentation in the right form:

| Designator | Part | Why it was a problem |
|---|---|---|
| U61 | VLSI VL82C420 (SCAMP IV) | The system chipset. **No datasheet was ever published.** Used here in a hard-to-document BGA. |
| U4 | ESS ES488F AudioDrive | Sound chip. ESS never released a public datasheet and treated it as obsolete quickly. |
| U21 | "Bowman" | IBM/RIOS custom gate array — codename only, no part number, no docs. |
| U35 | "Pluto" | IBM/RIOS custom gate array — same situation. |
| U75 | NEC µPD17137AGT | Pointing-device MCU with mask ROM — not externally readable. |

![Chasing the VL82C420 led through dead ends, near-misses, and old engineers' empty storage boxes.](images/vcf-2025/slide-021.png)

The black boxes were not minor support chips. The VL82C420 *is* the motherboard core. Bowman and Pluto are the glue that holds the whole architecture together. Without understanding them, the machine could not be understood at all.

## The patent-as-datasheet discovery

The VL82C420 deserves a special mention here because chasing it produced one of the project's most important methodological insights — one that recurs throughout the book.

A conventional, published VL82C420 datasheet **does not exist anywhere in the public record.** VLSI Technology's Portable Systems Division (Tempe, Arizona) launched the SCAMP IV chipset in **October 1993**, right as VLSI was exiting the PC-chipset business. No databook covering it was ever scanned; every major datasheet archive — bitsavers, the DatasheetArchive, DOS Days, The Retro Web — has the same gap. Bitsavers' VLSI collection simply stops at the VL82C114, dated March 1993, a few months short of SCAMP IV. Outreach to former engineers turned up sympathy and empty storage boxes.

And yet the chip's real engineering documentation *does* survive — in the places its designers filed to protect it. The VL82C420's authors patented its architecture the same week the chip was announced. **US Patent 5,793,990** ("Multiplex address/data bus with multiplex system controller and method therefor"), filed 11 June 1993 by VLSI's James Jirgal, David Evoy, and Walter Potts, contains the real internal block diagrams, the full bus protocol, the signal-level definitions, and the timing diagrams. It is, functionally, the datasheet — written by the people who built the chip. A whole family of companion patents covers the power management, the interrupt mapping, and the rest of the chipset.

The lesson generalizes: **when the datasheet is gone, the patents written by the chip's own designers are often the deepest surviving authoritative source.** Chapter 6 uses that source, plus die photographs, to reconstruct the VL82C420 in detail.

## The strategy that fell out of the void

Because the archives were not coming, the method had to change. The team stopped treating documentation as something to *find* and started treating the machine as something to *read*. The plan that emerged was deliberately bottom-up:

1. **Reconstruct the physical layers** — expose and scan every copper layer of the board.
2. **Rebuild connectivity** — turn those scans into a complete netlist: every via, trace, and pad.
3. **Map the unknown packages** — identify mystery chips by cross-referencing related systems, sibling parts, and (where necessary) the bare die.
4. **Validate against live behavior** — confirm the reconstructed model on real, working boards.

It was slower than waiting for a manual to appear. But unlike a found manual, the output of this process could be *published*, *checked*, and *reused* — and it would never go missing again. The next three chapters are that bottom-up process, starting with the most physical step of all: sanding a one-millimetre board down to nothing.
