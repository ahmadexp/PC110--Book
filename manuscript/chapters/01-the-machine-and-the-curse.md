# Chapter 1 — The Machine and the Curse

The IBM PC110 is easy to admire and difficult to keep alive. Almost everything about it was a small act of defiance against what a 1995 portable was supposed to be, and almost every one of those clever decisions is now thirty years old and showing it.

![The patient: a palm-sized, metal-clad x86 PC, and the "archaeology" framing that guided the work.](images/vcf-2025/slide-002.png)

## A palm-sized x86 PC

Open a PC110 and the density is the first thing that hits you. IBM and its Japanese design partner, **RIOS Systems Co., Ltd.**, packed a complete, AT-compatible PC into something that genuinely sits on your palm. The headline ingredients:

- an **Intel 80486SX-class CPU**, running at 33 MHz, in a BGA package carrying RIOS markings;
- a **Chips & Technologies F65535** single-chip VGA / flat-panel controller driving an internal **640×480 dual-scan passive (DSTN) colour LCD** and an external monitor simultaneously;
- a **VLSI VL82C420 "SCAMP IV"** system controller — effectively the whole AT motherboard core (DMA, timers, interrupt controllers, real-time clock, DRAM control, ISA bridge) integrated into one chip;
- two of IBM/RIOS's own **custom gate arrays** ("Bowman" and "Pluto") gluing the rest together;
- **dual PCMCIA** capability and, unusually for 1995, a **CompactFlash slot** used as the primary disk;
- **Sound Blaster-compatible audio** (an ESS ES488 paired with a Yamaha OPL2 FM synthesizer);
- a TrackPoint-style pointing stick, an infrared port, an internal modem option, and a docking connector.

Two design choices stand out as genuinely forward-thinking. First, **storage was a CompactFlash card** rather than a spinning disk — a decision that, by accident, made the machine semi-future-proof; a PC110 can still be given fresh "drives" today for a few dollars. Second, **the main battery was a standard Sony camcorder pack** rather than a proprietary brick. The same class of cell is still sold today. In an era of expensive, unobtainable proprietary batteries, choosing a camcorder cell was almost subversive.

It is worth pausing on how forward these choices were. Solid-state storage replacing hard disks, and the deliberate use of a commodity battery standard, were not mainstream ideas in 1995. The PC110's engineers were optimizing for size, longevity, and serviceability in ways that read as surprisingly modern.

## The fatal flaw: the bridge battery

Then there is the part that kills them.

The PC110's internal power supply could not charge the main battery while the system was running — a limitation we take entirely for granted as solved today. To let users swap battery packs without the machine instantly dying, IBM added a small internal **bridge battery**: a nickel-metal-hydride cell that could keep the system alive for roughly **two minutes** during a pack change.

![The bridge battery: a convenience feature in 1995, a slow-acting board-killer by now.](images/vcf-2025/slide-004.png)

It was a sensible idea in 1995. It became a time bomb. As the NiMH bridge cell ages and fails, it **leaks potassium hydroxide (KOH)** — a strongly alkaline, highly corrosive electrolyte. KOH does not stay where it leaks. It wicks along wiring and through board structures by capillary action, spreading far beyond the battery compartment and quietly eating the machine from the inside.

The damage pattern is brutal and familiar to anyone who has opened a dead unit:

- corrosion across vias and traces, often on *inner* layers where it is invisible;
- lifted solder mask and attacked component packages;
- destroyed flex cables near the battery area;
- and a slow, cascading board failure that can take a working machine to a "parts unit" over months.

This is, by a wide margin, the leading cause of death for otherwise-restorable PC110s. The cruel irony is that a feature added to make the machine *more* convenient is the single reason so many of them ended up in landfill.

## The other slow failures

The bridge battery is the headline killer, but it is not the only age-related problem. The **DSTN display's polarizers degrade** over time — the adhesive and polarizing film cloud, bubble, and discolour — so a genuinely good PC110 screen is increasingly rare regardless of whether the board survived. Old electrolytic and the small RTC backup cell add their own failure modes. But none of these spread like the bridge battery's KOH, which is why corrosion remediation dominates any serious restoration.

## Why repair kept stalling

Faced with a corroded board, a competent technician can reflow joints, replace passives, and patch traces. What they could not do, before this project, was answer the questions that actually matter on a dense multilayer design:

- *What is this node supposed to do?*
- *Where does this buried via actually connect, three layers down?*
- *Is this fault in power sequencing, in firmware, or in bus routing?*

Without schematics and authoritative package maps, every repair became guesswork, and guesswork on a ten-layer board with thousands of blind vias is a good way to turn a sick machine into a dead one. The machine's very integration — the thing that made it special — also made it opaque.

That reality set the entire scope of the project. Before large-scale restoration could ever be reliable, the platform itself had to be reverse-engineered: the copper read, the chips identified, the firmware dumped, the schematic rebuilt. Repair had to become *diagnosis* instead of *intuition*.

The journey started from a single operating principle, which is as good a summary of this whole book as any:

> **If the documentation does not exist, create it.**
