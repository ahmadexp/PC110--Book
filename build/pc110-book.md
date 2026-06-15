# About This Book

*Archaeology of the IBM PC110 — The Missing Documentation. A reverse-engineering field journal by **Ahmad Byagowi** and the Open-Source-PC110 contributors.*

This is the field journal of a multi-year effort to reverse-engineer one of the most charming and most fragile computers IBM ever built: the **Palm Top PC110**, a 486-class subnotebook released only in Japan in 1995. The machine was beautiful, dense, ahead of its time — and almost entirely undocumented. No service schematics were ever published in English. Several of its most important chips never had public datasheets at all. And a tiny internal battery, designed to make the machine more convenient, turned out to be a slow-acting acid bomb that has been quietly killing PC110s for three decades.

The project that this book describes set out to fix that, permanently, the only way that could not be undone by time: by reading the hardware itself, recording every fact, and publishing all of it. The team sanded a ten-layer motherboard down one copper layer at a time on a flatbed scanner; rebuilt the entire netlist and schematic in KiCad; decapped custom chips with lasers and acid; photographed bare silicon; dumped and disassembled five different firmware images; and recreated every board in the system as an open design.

The result — the [Open-Source-PC110 repository](https://github.com/ahmadexp/Open-Source-PC110) — is the most complete public technical record of the machine that exists. This book is the narrative and reference companion to that repository: the story of how the work was done, and a permanent, organized account of what it found.

## How this book is organized

The book runs in roughly the order the work happened, because the methods build on each other — you cannot name a net until you have traced the copper, and you cannot understand a chip's pins until you have both the board and the die.

- **Chapters 0–2** set the stage: the machine, why it dies, and the wall of missing documentation.
- **Chapters 3–5** are about *reading the board*: sanding it down, turning scans into a netlist, and the "Rosetta Stone" cross-referencing method used to identify unknown parts.
- **Chapter 6** goes inside the silicon — decapping, die imaging, and the deep reconstruction of the mysterious VLSI VL82C420 chipset and IBM's custom gate arrays.
- **Chapter 7** covers power, the docking station, the modem, the RAM module, and storage — the supporting boards, and the power-on sequence that explains most "dead" PC110s.
- **Chapter 8** is the schematic: how a layout was turned back into a readable, function-organized circuit diagram.
- **Chapter 9** is firmware archaeology: the system BIOS, the embedded microcontrollers, and the compression scheme that hid the setup program.
- **Chapters 10–11** are about what all of this unlocks, and the philosophy behind giving it away.
- The **appendices** are the dry reference material — full pinouts, the chip inventory, the I/O port map, ROM hashes, PCB statistics, and a consolidated repair field guide — collected so you never have to dig for a number.

## A note on sources and confidence

Almost everything in this book is *recovered* knowledge, not knowledge copied from a manufacturer's manual — because for many of these parts no manual survives. That changes how claims should be read. Throughout, the original research notes use confidence tags, and this book preserves that honesty:

- **Confirmed** — read directly from the board, the die, a ROM image, or a primary patent. These are facts.
- **Strongly inferred** — supported by multiple independent lines of evidence (e.g. a pin's behavior agrees with the firmware, the schematic, and an architectural twin chip).
- **Hypothesis** — the best current explanation, explicitly flagged as needing a meter, a scope, or a second board to confirm.

Where a number, a register value, or a pin assignment matters, it is given. Where something is genuinely unknown, this book says so rather than inventing an answer. That discipline is the whole point of technical archaeology: the goal is durable, checkable evidence that the next person can build on.

## The cast of silicon

The PC110 is built from a small, strange, multinational collection of chips. You will meet all of them in detail, but it helps to know the main characters up front:

| Designator | Part | Role |
|---|---|---|
| U76 | Intel 80486SX-33 (RIOS-marked BGA) | Main CPU |
| U61 | VLSI **VL82C420FC5** (SCAMP IV) | System controller / chipset — *no public datasheet* |
| U21 | **"Bowman"** (IBM/RIOS gate array) | System-controller ASIC, CPU-to-ISA bridge |
| U35 | **"Pluto"** (IBM/RIOS gate array) | Peripheral I/O controller |
| U51 | Chips & Technologies **F65535** | VGA / flat-panel display controller |
| U4 | ESS **ES488F** AudioDrive | Sound Blaster-compatible audio — *no public datasheet* |
| U6 | Mitsubishi **M38223E4HP** | Power-sense microcontroller |
| U67 | Mitsubishi **M38813E4HP** | Keyboard controller |
| U75 | NEC **µPD17137AGT** | TrackPoint / pointing controller |
| U59 | Intel **E28F002BXT** | System BIOS flash (IBM p/n 39H4551) |
| U36 | OKI **MSM538032E** | Japanese font mask ROM (IBM p/n 84G7940) |

The recurring names — *Bowman*, *Pluto*, *Rios* — are codenames found in the schematic and, as Chapter 9 reveals, baked into the firmware itself. They are the fingerprints of **RIOS Systems Co., Ltd.**, the Japanese design house that engineered the PC110 for IBM, and following them turned out to be one of the most satisfying threads in the whole investigation.

Turn the page, and let's start digging.


# The Machine at a Glance

Before the dig begins, it helps to have a map of the territory. The PC110 is, in one phrase, *a complete PC built from a few chips*: a 486 CPU, a single-chip AT chipset, a pair of custom gate arrays for glue logic, and a ring of peripheral controllers all hanging off one shared system bus. Everything in this book is, ultimately, an elaboration of the diagram below.

![High-level system block diagram of the IBM PC110, reconstructed from the recovered schematic, die analysis, and firmware dumps.](images/repo/block_diagram.png)

The architecture divides cleanly into seven subsystems, and the chapters that follow visit each of them in turn.

**1. Compute core.** The Intel 486SX-33 (U76) executes; the VLSI VL82C420 (U61) is the system chipset, integrating the classic AT peripheral set — RTC, DMA, interrupt controllers, and timer — into one package alongside the memory and bus controller. The two custom Ricoh/RIOS gate arrays, **Bowman** (U21) and **Pluto** (U35), supply the board-specific glue that steers everything else.

**2. Memory & storage.** DRAM (U28/U33/U42-adjacent) provides main memory; the Intel 28F002 flash (U59) holds the BIOS; and a small SanDisk FlashDisk subsystem provides the solid-state "disk." (That FlashDisk turns out to be three chips working together — its own story, told in Chapter 7.)

**3. Display.** The Chips & Technologies F65535 (U51) drives the 4.7-inch DSTN 640×480 panel, with the OKI font mask ROM (U36) supplying the Japanese glyphs that DOS/V renders in software.

**4. Audio.** The ESS ES488 (U4) is the Sound Blaster-compatible codec and mixer, fed by a discrete Yamaha YM3812 (OPL2) FM synthesizer, amplified to a speaker with digital volume control.

**5. Human input.** The Mitsubishi M38813 (U67) is the keyboard controller; the NEC µPD17137 (U75) drives the TrackPoint pointing stick.

**6. Power & clock.** The Mitsubishi M38223 (U6) is the power-management MCU — it runs the battery management, the power sequencing, and the front-panel status LCD even while the rest of the machine sleeps. The AV9154 (U63) generates the system clocks.

**7. I/O & expansion.** The SMC FDC37C665 (U22) is the Super-I/O (serial, parallel, floppy); the Ricoh RB5C396 (U74) is the dual PCMCIA controller; and a separate 14.4k modem daughtercard plugs in with its own flash and DSP.

Everything hangs off a shared 486-local / ISA-style bus — address, data, control, plus DMA and interrupt lines. The VL82C420 arbitrates that bus and provides the core PC timing, interrupt, and DMA services; Bowman and Pluto translate between the chipset and the board's specific peripherals; and the power MCU runs largely independently so it can manage the battery and the indicator LCD even when the main system is idle. Keep this picture in mind, and the rest of the book is the act of filling it in, one recovered net and one decapped die at a time.


# Chapter 0 — Prologue: Why "Archaeology"

Archaeology is not only for ruins in sand. It can happen on a workbench, under a stereo microscope, with a stack of flatbed scans where a circuit board used to be.

This project began with a simple, slightly angry question: *why are so many IBM PC110 laptops dead, and why are they so hard to bring back?* The machine itself is iconic — a tiny metal-clad notebook, still one of the smallest x86 computers IBM ever shipped, with a feel and a feature set that seem to belong to a later decade. It was released in Japan in 1995, and despite persistent rumors of an English or U.S. version, none ever reached the market. That combination — regional rarity plus missing documentation — made the PC110 both historically interesting and technically miserable to repair.

![The talk that this book grew out of: "Archaeology of the IBM PC110," presented at VCFMW 20 (2025).](images/vcf-2025/slide-001.png)

But this is not a nostalgia book. It is a book about *evidence*, reconstruction, and interpretation. Every damaged board, every unknown pin, every datasheet that turned out never to have existed became an artifact to be read. The work looked far less like ordinary repair and far more like field archaeology:

- **excavate** the layers — literally, in the case of a ten-layer board sanded down one copper plane at a time;
- **catalog** what is found — vias, traces, pads, packages, ROM bytes;
- **compare** fragments against related artifacts — sibling chipsets, other laptops of the era, the chip designers' own patents;
- **build** a coherent model — a netlist, a schematic, a pin map, a firmware map;
- **test** that model against reality — on a live board, with a scope, in an emulator.

That framing matters because it changes the goal. The team was not "just fixing one laptop." It was rebuilding knowledge that had genuinely vanished: board-level design intent, package-to-die mappings, firmware behavior, and the small engineering compromises that made a palmtop possible in 1995. A repaired laptop helps one owner. A recovered *schematic* helps everyone who will ever touch the platform.

## The real obstacle was not soldering

It is tempting to assume that restoring a 30-year-old laptop is mostly a test of soldering skill. For the PC110, it wasn't. The decisive obstacle was **information scarcity**.

Documentation was incomplete, scattered, or simply absent. What public information existed was fragmentary and frequently in Japanese, living on a handful of enthusiast pages and personal blogs. Several of the machine's most important chips — the VLSI VL82C420 system controller, the ESS ES488 audio chip, and IBM's two custom gate arrays — had **no accessible datasheet in the form used by the PC110**, and in some cases no datasheet at all. When a corroded trace vanished into an inner layer, or a power rail refused to come up, there was no canonical reference to consult. There was only the machine.

So the strategy inverted. Instead of waiting for missing archives to surface, the team treated the hardware as the primary source and generated new evidence directly from it. Every board became a document to be read. Every package had to be mapped through physical proof — copper scans, X-rays, die photographs, ROM dumps — rather than trusted from a manual.

It was slower than normal debugging. It was also the only approach that produced something permanent: once recovered and published, the knowledge could not be lost again.

## What you are holding

This book follows that path from first failure to working understanding. Along the way it gets specific — pinouts, register values, bus protocols, firmware entry points — because the whole value of the exercise is in the details that were missing. Where the original work was uncertain, this book stays uncertain too, and says why.

It is, in the end, a story about persistence, collaboration, and method, told from the bench up. The next chapter introduces the patient: a gorgeous little machine with a beautiful design and one quietly fatal flaw.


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


# Chapter 3 — Sanding Through Ten Layers

To read a circuit board, you have to see its copper. On a two-layer board you can see both sides at once. On the PC110, the copper you needed was buried inside a stack you could not see into — so the only reliable way in was to take the board apart, one micron-thin layer at a time, and photograph each one before destroying it to reach the next.

## A board built like it came from the future

The PC110 mainboard is roughly **1.0 mm thick** and packs **ten copper layers** into that millimetre. For a 1994–1995 design, that construction feels closer to much later high-density interconnect (HDI) practice than to the typical consumer board of its era. The dielectric between layers is very thin, the copper is on the order of tens of microns per layer (~70 µm), and the routing density is extreme.

The recovered layer stack-up, in order from top to bottom, is:

| # | Layer | Role |
|---|---|---|
| 1 | FC2 | Top |
| 2 | FC1 | Signal |
| 3 | IP1 | Power |
| 4 | IC1 | Signal |
| 5 | IC2 | Signal |
| 6 | IC3 | Signal |
| 7 | IC4 | Signal |
| 8 | IP2 | Ground |
| 9 | BC1 | Signal |
| 10 | BC2 | Bottom |

Six signal layers, two internal planes (one power, one ground), and the two outer layers. The finished board measures about **150.05 × 107.35 mm** — roughly 124 cm² of densely-routed real estate to recover, by hand.

![A 1 mm, ten-layer board — exposed and scanned one layer at a time on sacrificial mainboards.](images/vcf-2025/slide-008.png)

## The method: fixture, scan, sand, repeat

Cross-sectioning and X-ray were both considered first, because they are non-destructive in spirit. In practice, the board's own warp defeated them: nonuniform warping and internal waviness meant a single cross-section or X-ray plane could not cleanly resolve full routing across the whole board. X-ray remained invaluable for *specific* questions — finding BGA balls, reading an interposer — but it could not recover the complete layer-by-layer netlist.

So the work became brutally physical and methodical:

1. **Rigidly fixture** the board to fight the warp and keep the sanding plane flat.
2. **Scan** the current surface on a high-resolution flatbed scanner.
3. **Sand** in controlled passes with ultra-fine grit, removing a single layer's worth of material.
4. **Re-scan**, align to the previous image, and repeat — ten times down.

![The flatbed scanner became the primary instrument: each exposed layer captured as a flat, aligned image.](images/vcf-2025/slide-011.png)

It sounds simple. It is not. The hardest moments are the transitions between a solid copper plane and a delicate signal layer underneath it. Remove too little material and the layer's data stays hidden under copper haze; remove a hair too much and traces are gone forever, unrecoverable. Pacing and inspection discipline — stopping to scan and *look* before continuing — were the difference between data and loss.

## Two hard-won lessons

Two practical findings from this phase are worth stating plainly, because they save anyone repeating the work real grief:

- **Wear respiratory protection.** The dust from old composite board materials is not something you want in your lungs. This is non-negotiable bench safety, not optional.
- **More DPI is not better.** Scanner resolution much above roughly **2000 DPI** turned out to be counterproductive: the files balloon, processing slows to a crawl, and the extra "resolution" mostly captures noise and surface texture rather than useful routing detail. There is a sweet spot, and it is lower than instinct suggests.

## The Dremel detour

Hand-sanding is exhausting, and fatigue makes you reach for shortcuts. At one low point, a Dremel was tried to speed things up. It caused unacceptable, immediate damage — exactly the "remove too much and it's gone forever" failure, but faster. The lesson was expensive: the work continued on a **second sacrificial board**, sanded from the opposite side, and later the data from both boards was *overlapped* to recover details that one board alone had lost. Redundancy across two physically destroyed boards became part of the method rather than an accident.

## The cost, and the payoff

The sanding alone — not counting alignment, tracing, or any of the digital reconstruction that followed — came to roughly **30 to 40 hours** of repetitive, error-prone, mentally draining work. It is the least glamorous part of the entire project and arguably the most important: it is the step that turned invisible internal copper into flat, aligned, *readable* images.

Everything in the rest of this book — the netlist, the schematic, the pin maps, the firmware correlations — rests on the stack of layer scans produced here. With the board now existing as a set of images instead of a sealed object, the work could move from the physical world into the digital one. The next chapter is where those images become a netlist.


# Chapter 4 — Netlist at Scale

Once every layer had been scanned, the work changed character completely. The bench gave way to the screen. The problem was no longer *removing material* but *reconstructing information*: turning a stack of aligned copper images into a complete, queryable model of every electrical connection on the board.

This is where the PC110's density stops being an abstract boast and becomes a concrete, intimidating set of numbers.

## The scale of the thing

The recreated board's own statistics report tells the story better than prose can. On the mainboard alone:

| Metric | Count |
|---|---|
| Board area | 12,400 mm² (150.05 × 107.35 mm) |
| Total pads | 4,889 (4,860 SMD, 29 through-hole) |
| Total vias | 6,091 |
| — through vias | 2,407 |
| — blind / buried vias | 3,684 |
| Components | 934 (~487 front, ~447 back) |
| Traces reconstructed | ~44,000 |

Roughly **six thousand vias** and **forty-four thousand traces**, every one of which had to be classified, placed, and ultimately given a meaning. The original research notes round these to "about 6,000 vias, around 4,000 blind and 2,000 through, and approximately 44,000 traces" — the precise figures above are from the final KiCad recreation, and they agree closely.

## The via classification problem

The single hardest connectivity problem was telling vias apart. The board uses both **through vias** (top-to-bottom) and **blind/buried vias** (connecting only a subset of inner layers), and the two appear and disappear as you move down the layer stack.

The trouble is that they can *look* similar in a scan. Blind vias often appeared "filled" or solid in imaging, while through vias showed more variable internal appearance depending on the layer. Getting this classification right was essential: a misclassified via creates a phantom connection or breaks a real one, and either error propagates silently into the netlist. With nearly 3,700 blind vias on the board, even a small error rate would have meant thousands of wrong nets.

The drill table from the final recreation captures just how varied the via structure is — blind vias spanning specific layer pairs (FC2→FC1, BC1→BC2, FC2→IC2, IP1→BC2, and so on), each requiring the right start and stop layers to be inferred from which scans the via appeared in. This is the kind of detail that is invisible on a working board and absolutely central to understanding a corroded one.

## From geometry to meaning

Laying down the geometry — pads, traces, vias — was only half the job. Each net then had to be **named and interpreted**, and that required electrical reasoning, not just image tracing. A visually correct route is not necessarily a *sensible* one. A trace only earns a name when it makes functional sense in the context of power distribution, control flow, timing, and bus topology. Does this line behave like an address bit? Does that one fan out like a clock? Does this group of five lines look like a control bus between two chips?

![Importing the aligned scans into KiCad — the first stage of turning images into a netlist.](images/vcf-2025/slide-012.png)

Component identification was its own bottleneck. The board is covered in tiny passives and small packages, many carrying minimal or no legible marking. Candidate parts were narrowed using several converging clues: part-code fragments where visible, the manufacturing time period (a 1994–1995 board constrains which parts are even plausible), likely manufacturing geography, and — where safe — live substitution tests on a real board. When markings were ambiguous, the *surrounding circuit* often decided the matter: a part sitting between a rail and an op-amp input behaves like a sense resistor whether or not you can read its code.

![Net naming and full-board connectivity consolidation, done by hand in KiCad.](images/vcf-2025/slide-015.png)

## Why automation only went so far

It is natural to ask why this could not be largely automated — feed in the scans, get out a netlist. The team tried, and automation helped, but only partially. Variations in sanding depth, uneven shading, and imaging artifacts meant that human judgment was unavoidable. In the middle layers especially, blur "bleeding" from adjacent copper structures had to be interpreted carefully so that a trace was not assigned to the wrong depth. The board's HDI-like construction, which made it so hard to sand, also made it hard to algorithmically segment.

The honest summary is that this phase was a human reconstruction *assisted* by tools, not an automated extraction. That is slower, but it is also why the result is trustworthy: every net was looked at by a person who asked whether it made sense.

## The transition that mattered

By the end of this phase, something fundamental had changed. The board had stopped being a mysterious physical object and had become a **dataset** — connected, queryable, internally consistent. You could now ask it questions: *what connects to ball N9 of the chipset?* *Where does this rail go?* *Which chip drives this enable?* And it could answer.

That transition is the quiet turning point of the whole project. Everything downstream — systematic chip mapping, the schematic recreation in Chapter 8, the firmware correlations in Chapter 9 — depends on having a complete netlist to reason against. The next chapter is about the technique that made sense of the parts the netlist alone could not explain: cross-referencing fragments from many sources until the unknowns gave way.


# Chapter 5 — Rosetta Stone Engineering

A complete netlist tells you what connects to what. It does not tell you what those connections *mean* when one end disappears into a chip with no datasheet. Some of the PC110's most important parts were exactly that: pins on a black box. The only workable way forward was correlation — combining partial evidence from many independent sources until an unknown pin became constrained enough to identify.

The team called this the **"Rosetta Stone" method**, after the slab that let scholars read Egyptian hieroglyphs by setting them beside the same text in languages they already knew. Here, the "known languages" were sibling chips, other laptops of the same era, standard bus conventions, and live board behavior. Set enough of them beside an unknown pin and its meaning emerges.

## How it works in practice

The method is iterative and probabilistic rather than instant. You never get certainty in one step; you get progressively better models, each of which has to survive consistency checks:

- *Does this proposed route require a via that doesn't exist?* If so, the model is wrong.
- *Does the pin's behavior match its supposed bus role and direction* — input vs output, address vs data vs control?
- *Does live board behavior support the mapping* when you actually probe it?

A good hypothesis *repeats* — it keeps agreeing with new evidence. A bad one breaks pattern quickly, usually the moment you check it against a second source. The discipline is to keep testing rather than to fall in love with a guess.

![Cross-validating against an AST Ascentia 910N — a different laptop using the same VL82C420 family.](images/vcf-2025/slide-032.png)

## Three case studies

**The CPU and VGA packages.** The 486SX and the Chips 65535 are documented parts, but not always in the *package* the PC110 uses. Bridging the gap meant comparing known package and pinout information for those chips against the physical mapping evidence from the board scans, reconciling the documented logical pinout with the actual ball/pad layout in front of you.

**The VL82C420, via its cousins.** The chipset had no datasheet, but it was not unique to the PC110. The same VL82C420/VL82C144 family appeared in other machines — notably the Japan-only **IBM ThinkPad 230Cs** and the **AST Ascentia** notebook family (Quanta-built). Cross-validating the PC110's chipset behavior against those related designs constrained many otherwise-ambiguous pins. A pin that does the same thing on three different boards is almost certainly doing that thing on the PC110 too.

![Recovering the ES488 pinout by buying an old ISA sound card built around the same chip and tracing it.](images/vcf-2025/slide-038.png)

**The ES488, via an ISA sound card.** This is the most satisfying example because the "Rosetta Stone" was something you could buy. The ESS ES488 audio chip had no public datasheet, so the team purchased an **old ISA sound card based on the same ES488** and carefully traced every connection from the standardized, well-documented ISA bus fingers to the chip's pins. Because the ISA bus pinout is completely known, tracing the card backward revealed almost the entire ES488 pinout — and, as a bonus, *also* nailed down the ISA-side bus pinout on the PC110 mainboard itself. One cheap surplus card resolved two unknowns at once.

## The "turtle" hack, finally explained

One of the most pleasing results was the resolution of a long-discussed piece of PC110 folklore: a Japanese **RAM-expansion "turtle" hack** that enthusiasts had been doing for years without anyone publicly explaining *why* it worked.

By tracing the memory-control lines and comparing them against the behavior of related DRAM-controller designs, the mysterious extra connection at the heart of the hack was identified as a **`RAS3` path** — a fourth row-address-strobe line providing additional memory-bank control. With the chipset's DRAM controller able to address more banks than the stock machine populated, the "turtle" mod was simply wiring up a bank the designers had left on the table. A folk remedy became a documented feature.

## Reading the whole machine this way

The same method, applied across the board, gradually turned the PC110's subsystems from guesses into maps. The graphics path is a good illustration of how much falls into place once you can read the nets. The **Chips & Technologies F65535** (U51) sits at the crossroads of five buses at once: it takes pixel commands from the 486 over the local bus, stores them in its *own* dedicated framebuffer DRAM, and then scans that memory out **twice in parallel** — through an integrated RAMDAC to an external VGA monitor, and through a flat-panel formatter to the internal DSTN LCD — all clocked by the AV9154 synthesizer and orchestrated through the Bowman gate array. None of that is written down anywhere; all of it was recovered net by net and confirmed against how a 65535-class controller is *supposed* to behave.

The broader lesson is the encouraging one. You can recover high-value system knowledge even when the official documentation is gone for good — provided you combine independent evidence streams and keep validating each inference against hardware reality. The black boxes do not have to stay black.

The biggest black box of all, though, would not yield to net tracing and cousins alone. To finish the VL82C420 and the custom gate arrays, the team had to go all the way down to the silicon. That is the next chapter.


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


# Chapter 7 — Power, Dock, and Modem Boards

With the mainboard mapped and the chipset cracked, attention turned to the rest of the ecosystem: the power supply board, the docking station, the internal modem, the RAM expansion module, and the storage path. Each used the same core workflow — identify parts, scan, remove layers, reconstruct routing, merge into the shared net knowledge base — but each also answered a system-level question the mainboard alone could not. And one of them, the power board, holds the explanation for the single most common PC110 complaint of all: *it won't turn on.*

## Why a "dead" PC110 is usually not dead

The most important thing this phase produced is not a board layout. It is an understanding of the **power-on sequence**, recovered jointly from the firmware of the **U6 power-sense microcontroller** (a Mitsubishi M38223E4HP, running firmware that identifies itself as *"M3822X POWER SENSE MICON FIRMWARE Rev 8 (C) 1995 RIOS SYSTEMS CO.,LTD."*) and from the mainboard/PSU schematics.

The thirty-second mental model is this: **a PC110 is never truly "off"** while a charged battery or adapter is attached. A small always-on standby supply keeps U6 alive in a deep-sleep STOP mode. U6 watches the power button and, through its analog-to-digital converter, watches the battery. When you press power, U6 wakes, *checks that the battery is healthy*, and only then drives its enable outputs to switch on the main ~10.5 V rail that feeds every downstream regulator. A 74HC74 latch holds the power state, and U6 handshakes with the system to confirm bring-up.

The consequence is the key insight for anyone holding a "dead" unit: **if the battery or its sensing path looks unhealthy, U6 refuses to turn the machine on — by design.** A flat pack, a blown fuse, a bad sense resistor, a missing reference voltage, or a cracked board-to-board connector can all make a perfectly repairable PC110 appear completely dead, because the supervisor never even attempts to power up. The machine isn't broken; it's *declining to start*.

The full step-by-step sequence (standby → wake → battery health check → main-rail enable → handshake → display enable) and a complete troubleshooting tree are given in Appendix I, the repair field guide. The headline points worth carrying forward:

- **Check the standby rail first.** No standby supply means U6 cannot run, and the machine is genuinely, totally dead until that rail is restored.
- **Check fuse F5 (2.5 A) and the battery current-sense path.** These feed the health check that gates power-up.
- **Watch the main enable line (U6's P52).** If it never goes high on a button press, U6 woke and *refused* — look at the analog sense inputs and the voltage reference. If it goes high but nothing happens, the fault is downstream in the switch transistors.

## The PSU front-end, decoded

Reverse-engineering the PSU board's analog front-end turned a cluster of anonymous op-amps into a legible **battery fuel-gauge**. A JRC quad op-amp (plus one more section) conditions battery voltage and current into four of U6's A-D channels across the J5/J3 inter-board connector:

- **AN4** measures the **main bus voltage** (the ~10.5 V rail, divided down) — and because battery and adapter share that node, one channel covers both sources.
- **AN0, AN3, AN1** measure **battery current** at different points and gains — a low-side sense across a 0.1 Ω shunt at two gains, plus a high-side difference amplifier on the battery rail.

That arrangement is exactly what you need for coulomb counting and charge termination on a Li-ion pack, and it explains the *why* behind the bridge battery: the original power board could not charge the main pack while running, so the bridge cell existed to span battery swaps. Understanding this is what makes a *better, safer* replacement power board possible — which is one of the futures Chapter 10 describes.

![The recovered PSU, docking, and modem board outputs — recreated as open KiCad designs.](images/vcf-2025/slide-041.png)

## The docking station: where the floppy actually lives

The docking station looked mechanically simpler than the mainboard, and it was — but it resolved several lingering net mysteries. The biggest surprise: the PC110's **floppy disk controller is the Pluto gate array on the mainboard, but the drive interface itself lives in the dock.** The dock's floppy connector carries the full classic interface (`FDC_RDATA#`, `FDC_WDATA#`, `FDC_STEP#`, `FDC_DIR#`, `FDC_TRK0`, `FDC_INDEX#`, `FDC_WGATE#`, and the rest), routing back to Pluto's FDD pins, with the work split between Pluto and Bowman.

The dock also clarified Pluto's `EN_RS232` pin: it gates the dock's RS-232 line drivers, so Pluto controls when the docked serial port is actually powered and live. And the dock-detect/handshake lines were confirmed against Pluto's dock-I/O pins. The dock, in other words, is best understood as an *extension of Pluto's I/O fan-out* rather than a separate device.

## The modem, and a fax engine used as half a modem

The internal modem board is built around a single chip, the **Panasonic/Matsushita MN195001** — and a closer reading of its datasheet revealed that it is not a plain modem at all. It is a complete **single-chip fax engine**: a DSP modem core *plus* an on-chip fax-machine peripheral controller, with hardware blocks for a document scanner, a thermal print head, paper-feed motors, and an eye-pattern diagnostic monitor. The PC110 uses only half of it — the DSP modem, over the telephone line. Every one of the fax mechanical peripherals is absent from the machine, so a large block of the chip's pins simply sits idle. The board also carries a companion line module, an **Eon EN29F040A** 512 KiB flash holding the firmware (bannered *"RIOS Ver 1.04"*), and SRAM. Pluto drives the modem's serial control bus, tapping a data line on pin 75 — a pin the schematic had labeled `NM192_VSDA`, which the cross-check corrects to **MN195**.

![The modem connector's "extra" pins: idle fax-engine I/O routed out to the docking station.](images/vcf-2025/slide-045.png)

The most intriguing discovery in this phase came from modem-to-dock paths that appeared, at first, to go nowhere. Tracing them end to end — from the MN195001 pins, through the motherboard's J8 modem connector, across the J13 docking connector, to the dock's own connectors — showed exactly what they are: a handful of the chip's **idle fax-engine lines**, brought out to the dock. They are a spare GPIO bit (S11), an external interrupt (IRQ1), an eye-pattern diagnostic clock (ADCK), a thermal-plotter data line (VPDA), and two explicitly reserved connector pins. None of them is needed for the modem to work.

It is tempting to read these as a "hidden scanner/fax accessory," and an earlier pass framed them that way — but the honest conclusion, after searching both English and Japanese sources, is more sober: **no shipping peripheral, from IBM or anyone else, was ever built to use them.** The dock IBM actually sold added only standard PC ports (external floppy, VGA, PS/2, serial, parallel). These pins are best understood as spare, expansion, or factory-test access — the natural by-product of using a full fax-engine chip as a plain modem and routing a few of its leftover lines somewhere convenient. The complete end-to-end signal map is given in Appendix K.

## The RAM module and the turtle, confirmed

The 16 MB RAM expansion module closed the loop on the "turtle" hack from Chapter 5. The module (eight HM51W1788 DRAMs wired 32-bit-wide) brings out two identity straps, `ID0` and `ID1`, which Pluto samples so firmware can size installed memory; on the stock module both are tied low through 0 Ω jumpers. The module's DRAM control lines include `RAS2` and `RAS3` — confirming, from a completely different board, the extra row-strobe path that the turtle mod exploits. Folklore and silicon agree.

## Storage: a soldered-down SanDisk, hiding a 68000

The storage path produced one of the most satisfying chip-identification results in the project, because it resolved a house-marked mystery part into a complete three-chip subsystem. The PC110's built-in solid-state "disk" is a **SanDisk FlashDisk**, soldered to the mainboard, made of:

- **U42 — `SC414281PU4`**, the house-marked controller, identified as a **SanDisk/SunDisk SDP3B FlashDisk controller** with an embedded **Motorola 68000** core. On its host side it presents a textbook PC-Card/PCMCIA-ATA socket interface (`HD0..15`, `SA0..10`, `CE1/CE2`, `OE/WE/IORD/IOWR/REG`, `RDY/WAIT/INPACK`, `BVD1/2`) — so the 486 talks to it as though it were a flash card plugged into a slot, even though it is soldered down, reached through the Ricoh RB5C396 PC-Card controller.
- **U27 — Atmel `AT29LV512`** (64 KiB flash), which is the controller's **firmware ROM** — *not* the user's data. Dumping it yields a complete little 68000 program: a 68k vector table (reset PC `0x042C`, supervisor stack `0x00FF95FE`), embedded PCMCIA card-information-structure data, an ATA "Identify Drive" template, and ATA command handlers (read, write, erase, identify, wear-level, and more), all stamped *"Rev 1.21, COPYRIGHT (C) 1993,1994,1995 SUNDISK CORPORATION."* Being flash rather than mask ROM is what let SanDisk field-update the controller — hence a revision number.
- **U41 — `SDLB-4`**, the SunDisk **flash storage array** — the raw NAND that actually holds the sectors and files. It is wired point-to-point to U42's serial flash bus (`SI/SO/SCLK/CS/PD`). U42 exposes a *second* bank (`SCLK0`, `SO2/SO3`) that this board leaves unpopulated — which neatly explains the repo's note that the internal disk is fitted on "only a few models": cheaper SKUs populate the controller and firmware but omit the storage array.

So the PC110's disk is itself a tiny embedded computer: U42 is the brain, U27 its firmware, U41 the data. It is a useful reminder of how much hidden depth this machine packs — even the "drive" runs a 68000 — and a clean example of recovering a part's identity from how it is wired *and* from what its companion ROM says about itself.

## From side quests to ecosystem

By the end of this phase the project had quietly changed its own scope. It was no longer "reverse-engineer one board." The peripheral boards were not side quests; they were the missing context that made the full architecture coherent — the floppy that lives in the dock, the charging limitation that explains the bridge battery, the scanner path hiding in the modem connector, the RAM straps that Pluto reads. Just as importantly, this work converted cryptic net labels into meaningful function names across the whole system, which is exactly what makes the schematic in the next chapter readable instead of opaque.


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


# Chapter 10 — What This Work Unlocked

Reverse engineering earns its keep when it changes what can be built next. A repaired laptop is a nice afternoon; a recovered *platform* is a foundation. By the end of the dig, the PC110 had stopped being a dead-end restoration target and had become something you can design *for* again.

## From sealed object to open platform

The raw deliverables are, on their own, the thing that makes everything else possible. The project produced and published:

- **Recreated KiCad schematics and PCB layouts for every board** in the system — the 10-layer mainboard, the 4-layer PSU, the keyboard membrane, the docking station, the modem, and the 16 MB RAM module — plus the keyboard flex.
- **The first public VL82C420 pinout**, the Bowman and Pluto pin maps, and the system I/O port map.
- **ROM dumps** for the BIOS, the font mask ROM, the power and keyboard MCUs, the modem flash, and the storage controller — with hashes.
- **Optical scans, X-rays, and die photographs** of the boards and the custom chips.

Those artifacts turn previously impossible questions into ordinary engineering tasks.

![The recovered data opens a fan of redesign directions, from faithful remakes to modern reimaginings.](images/vcf-2025/slide-069.png)

## Repair, with real confidence

The most immediate payoff is diagnostic. With schematics, pin maps, and an understanding of the power-on sequence, board-level repair moves from intuition to method. A technician facing a corroded "dead" unit can now follow the standby rail, check the battery-sense path, watch the main enable line, and know *what each node is supposed to do* — the exact questions that used to be unanswerable (Chapter 1) and are now answered in Appendix I. The bridge-battery corrosion that killed so many machines is still nasty, but it is no longer a mystery; it is a traceable fault on a known net.

## Better than original

Several of the futures the data unlocks are genuine improvements over the 1995 machine, not just faithful repairs:

- **A safer power board.** Understanding *why* the bridge battery existed — the original PSU could not charge the main pack while running — means a replacement power design can remove the single component most responsible for killing PC110s, or at least make it non-corrosive and serviceable.
- **Memory and feature expansion.** The recovered `RAS3` bank-control path (the "turtle" hack) and the RAM-module ID straps mean expansion can be designed deliberately rather than discovered by folklore.
- **An audio upgrade.** The ES488 audio chip shares its 52-pin QFP footprint and most of its pinout with the later, 16-bit **ES1488**. A swap is mechanically a drop-in; getting true 16-bit audio additionally needs a second DMA channel, which the recovered Bowman/Pluto analysis lets a designer evaluate honestly rather than guess at.
- **Less destructive remakes.** Many of the original BGA dependencies can be reduced by substituting known, equivalent package mappings where they exist — so a redesign can be more reproducible and *less destructive to the dwindling stock of original hardware*. You no longer have to sacrifice a donor machine to make progress.

![Modding directions, including SBC-assisted and Vortex86-based recreation paths.](images/vcf-2025/slide-070.png)

## New machines from old knowledge

Because the platform is now legible, it can be reinterpreted. The recovered architecture supports compatibility-preserving modernization: keep the external identity and the original architectural cues while introducing updated compute or support logic where the reverse-engineered interfaces now make that feasible. The documented directions range from the faithful to the playful — alternative form factors built on the same logic platform, custom docks and accessory boards, **Vortex86-based recreations**, **single-board-computer-assisted recreations** for education, and an accompanying **PC110 emulator** that can run the recovered BIOS and serve as a safe development target for replacement firmware. (The repository's replacement-BIOS skeleton, Chapter 9, is meant to grow up inside exactly that emulator.) There is even a small mascot to the experimentation — a "tinyllama" board among the prototypes — a reminder that this is as much a playground as an archive.

## The repository as continuity infrastructure

Perhaps the most strategically important outcome is the least flashy. The repository now functions as **continuity infrastructure**: the scans, routing data, pin notes, ROM dumps, and supporting references all live in one open place. If the original contributors step away — as people eventually do — the next person can continue *from evidence rather than rumor*. Knowledge that was previously trapped in one or two heads, or on a few aging blogs in another language, is now durable, versioned, and checkable.

The work is also still live. The project has run a fundraiser to produce and test the next iteration of the recreated mainboard as a physically assembled PCB — the step that closes the loop from "we redrew it" to "we built it and it runs." That transition, from documentation to working silicon, is where a reverse-engineering project becomes a manufacturing one.

A project that started as rescue work for a few failing laptops ended as an open technical platform for repair, study, and invention. The final chapter is about the people who made that happen, and the philosophy that led them to give it all away.


# Chapter 11 — Acknowledgments and Philosophy

This work was never a solo achievement, and it would be dishonest to present it as one. Technical archaeology on this scale is a team sport: it needs people who can decap a chip without destroying it, people who can read a die, people who can coax a ROM out of an undocumented microcontroller, people who can trace forty thousand wires without losing their minds, people who know the history, and people who can tell the story so that new contributors find their way in.

## The people

The reverse-engineering effort depended on a distributed group of collaborators, each of whom carried a part of the work:

- **Kevin Moonlight** — microcontroller ROM extraction, firmware work, board tracing, and sustained technical collaboration. Much of Chapter 9 exists because of this work.
- **Mike Lycett** — organization, hardware sourcing, coordinating the effort, running the fundraiser, and promoting the project so it reached the people who could help.
- **Nick Rogers** — debugging and verification, the unglamorous checking that keeps a reconstruction honest.
- **John McMaster** — high-resolution die imaging and technical consultation; the die photographs that made the VL82C420, Pluto, and Bowman legible.
- **Fred Nielsen / CLC** — the decapping and silicon-prep workflows that exposed those dies in the first place.
- **Eric** — reverse-engineering tips and methods.
- **Jeff Geerling** and the broader video and writing community — coverage that brought new contributors and preserved context around the work, including the LGR vlog from VCFMW and the Hackaday feature.
- The **Japanese and wider retro-computing community** — including the enthusiasts behind sources like Taka's blog, who shared findings, photographs, and momentum, often years before this project began.

And, as on every long project, the quiet contributors: family support and community patience through what was a slow, iterative, occasionally maddening effort.

![Crediting the collaborators and the community that made the work possible.](images/vcf-2025/slide-074.png)

## A name recovered: RIOS Systems

One acknowledgment is owed not to a collaborator but to the original engineers, whose fingerprints the project kept finding. The custom-chip codenames in the schematic — *Bowman*, *Pluto*, *Rios* — turned out to be more than labels. The power-sense firmware banners itself *"(C) 1995 RIOS SYSTEMS CO.,LTD."* The keyboard firmware banners itself *"(C) Copyright 1992-1995 RIOS Systems Co.,Ltd."* The chipset carries RIOS markings. Independent evidence, from three different places, points to **RIOS Systems Co., Ltd.** — the Japanese design house that engineered the PC110 for IBM — as the authors of the machine's custom silicon and code.

There is something fitting about a reverse-engineering project ending by *re-attributing* the work to the people who did it the first time. Part of preservation is remembering who built the thing.

## The press, and why visibility mattered

The project benefited from wider visibility that was not vanity — it was function. Being featured on **Hackaday** ("Reverse Engineering The IBM PC110, One PCB At A Time"), presented at **VCFMW 20**, and covered by creators like Jeff Geerling and LGR did the thing open projects most need: it brought in people with the specific, rare skills the work required, and it preserved context that would otherwise have evaporated. Decapping expertise, die-imaging gear, and Japanese-language sources do not find a project on their own. Telling the story is part of doing the work.

## The license

The repository is released under **Creative Commons Attribution-NonCommercial 4.0 (CC BY-NC 4.0)**: free to share and to build upon, with attribution, for non-commercial use. The intent is to keep the knowledge open and reusable for the restorers, students, and tinkerers it was recovered for, while the project creator reserves separate rights for commercial use. The point of the license is the same as the point of the project — to keep the platform alive in the hands of the community.

## The philosophy

The deepest reason for all of this is also the simplest, and it was the last slide of the talk that started this book:

> **If you love something, set it free.**

In this context, "free" means publishing the hard-won evidence so the platform can outlive any one person, lab, or timeline. A restored laptop on a shelf is a private victory that dies with its owner. An open schematic, an open pinout, an open ROM dump — those turn an isolated rescue into shared capability. They let the next person start from where this team finished, instead of from zero, in another language, three decades after the manuals were lost.

That is how old machines keep living: not by being hoarded, but by being *known*. The PC110 was a beautiful, fragile, almost-forgotten little computer. It is now one of the best-documented machines of its kind — and that documentation belongs to everyone who cares to use it.

Thank you for reading. The appendices that follow are the reference material — the pinouts, the port map, the ROM catalog, and the repair field guide — so that the numbers are always at hand. *Have fun.*


# Appendix A — Chip Inventory (Mainboard BOM)

The principal active devices on the PC110 mainboard, with reference designators, parts, packages, and roles as recovered by the project. Codenamed parts (Bowman, Pluto) are IBM/RIOS custom gate arrays with no public part number. "No datasheet" means no public datasheet exists in the form used by the PC110.

| Ref | Part | Package | Role | Notes |
|---|---|---|---|---|
| U76 | Intel 80486SX-33 | BGA256 | Main CPU, local-bus master | RIOS markings; SL-class power management |
| U61 | VLSI VL82C420FC5 | BGA256 | SCAMP IV system controller | **No datasheet** — see Ch. 6 / App. B |
| U21 | "Bowman" | ~144-pin QFP | System-controller ASIC / CPU-to-ISA bridge | Custom RIOS gate array — see App. C |
| U35 | "Pluto" | 100-pin QFP | Peripheral I/O controller | Custom RIOS gate array — see App. D |
| U51 | Chips & Technologies F65535 | BGA169 | VGA / flat-panel display controller | Shares chip ID with 65530 |
| U28 / U33 | Mitsubishi M5M4V16160 | — | DRAM / video framebuffer | 1M×16 fast-page parts |
| U63 | ICS AV9154A | — | Clock generator / synthesizer | Feeds dot clock + CPU clock |
| U36 | OKI MSM538032E | SOP44 | Japanese font mask ROM | IBM p/n 84G7940 — see App. F |
| U59 | Intel E28F002BXT | TSOP40 | System BIOS flash (256 KiB) | IBM p/n 39H4551 — see App. F |
| U4 | ESS ES488F | QFP52 | AudioDrive (SB/SB Pro audio) | **No datasheet** |
| U10 | Yamaha YM3812 (OPL2) | — | FM synthesizer | Discrete FM music source |
| U46 | Yamaha YM3014B | — | Serial DAC for YM3812 | |
| U12 | National LM4861 | — | ~1 W mono speaker amplifier | |
| U48 | Dallas DS1669 | — | Digital "Dallastat" volume control | |
| U74 | Ricoh RB5C396 | BGA256 | PCMCIA / PC-Card bridge | |
| U22 | SMC FDC37C665IR | — | Super-I/O (FDC, serial, parallel) | |
| U42 | SC414281PU4 (SanDisk SDP3B) | 100-pin | FlashDisk (PC-Card ATA) controller | Embedded Motorola 68000 core |
| U27 | Atmel AT29LV512 | TSOP32 | SDP3B controller firmware (64 KiB) | Rev 1.21; flash, field-updatable |
| U41 | SunDisk "SDLB-4" | 28-pin | FlashDisk raw NAND storage array | The actual disk data; only on some models |
| U6 | Mitsubishi M38223E4HP | QFP80 | Power-sense microcontroller | 740 core; OTP or mask variant |
| U67 | Mitsubishi M38813E4HP | QFP64 | Keyboard controller | 740 core; OTP or mask variant |
| U75 | NEC µPD17137AGT | — | TrackPoint / pointing controller | Mask ROM, not yet decoded |
| U7, U49, U72 | Hitachi HD151015 | — | Bidirectional bus switch / 5 V<->3.3 V translator | |
| U54 | 74HC74 | — | Power-state latch (dual D flip-flop) | |
| U70 | TI TPS2201 | — | PCMCIA dual-slot power switch | |

## Board variants

The PC110 shipped in at least two production variants relevant to repair and dumping:

- **U6 / U67 ROM type.** Some boards use OTP/EPROM versions of the power and keyboard MCUs (readable); others use mask-ROM versions (not electrically readable). Boards observed with U6 as EPROM but U41 as mask ROM; none observed with U6 mask ROM and U41 not.
- **Storage fitment.** The built-in FlashDisk is three chips: the SDP3B controller (U42), its firmware flash (U27), and the storage array (U41). The controller exposes a second flash bank (unpopulated here), and cheaper SKUs omit the storage array entirely — consistent with the internal disk being present on "only a few models."

## Peripheral-board principal devices

| Board | Key devices |
|---|---|
| PSU | JRC "7064" quad op-amp front-end; main-rail switch transistors (Q4/Q5/Q22); 0.1 Ω current shunt (R7/R8); 2.5 A fuse (F5); J421 FET (U13) |
| Docking station | DS14C535 RS-232 transceiver, LT1237, 74HCT244 buffer; full floppy interface connector |
| Modem | Panasonic MN195001 single-chip **fax engine** (128-pin QFP, used as a phone-line modem only); line module 681000; Eon EN29F040A flash (IC11); SRAM (IC12) |
| RAM module | 8× HM51W1788 DRAM (32-bit wide); ID0/ID1 straps |
| Storage | SanDisk/SunDisk SDP3B FlashDisk: SC414281PU4 controller (U42, 68000) + AT29LV512 firmware (U27) + SDLB-4 array (U41) |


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


# Appendix D — Pluto (U35) Pinout

U35 "Pluto" is the PC110's peripheral I/O controller: a 100-pin custom RIOS gate array that hangs off the ISA-style local bus and fans it out to the keyboard, floppy, PCMCIA/CF detect, IrDA, RS-232, LCD power, docking, modem, RAM-module ID, and BIOS flash control. Confirmed cross-module against the docking, modem, and RAM-module schematics. Some pin *names* (pins 50, 55–57, 74) are placeholders from the reverse-engineering effort.

## Complete pin map (by number)

| # | Name | | # | Name | | # | Name | | # | Name |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | FF_D0 | | 26 | CF_CD2 | | 51 | Bowman_IO1 | | 76 | Dev_OE |
| 2 | FF_2D | | 27 | CF_CD1 | | 52 | Bowman_IO2 | | 77 | EN_RS232 |
| 3 | FF_2CLK | | 28 | Dock_Detect1 | | 53 | BIOS_WR_EN | | 78 | FF_1A |
| 4 | GND | | 29 | Dock_Detect2 | | 54 | BIOS_SA17 | | 79 | FDC_O (Pluto_ESS_AEN) |
| 5 | LCD_IO | | 30 | PS2_IO | | 55 | Pluto_55 | | 80 | NC |
| 6 | AEN | | 31 | RAM_ID0 | | 56 | Pluto_56 | | 81 | IRDA_O |
| 7 | VCC | | 32 | RAM_ID1 | | 57 | Pluto_57 | | 82 | NC |
| 8 | SA0 | | 33 | SD0 | | 58 | Pluto_IOW (FDC_IOW) | | 83 | PSU_IO (EN_LCD_VAA) |
| 9 | SA1 | | 34 | SD1 | | 59 | NC | | 84 | NC |
| 10 | SA2 | | 35 | SD2 | | 60 | KB_CCS | | 85 | NC |
| 11 | SA3 | | 36 | SD3 | | 61 | KB_CNTR# | | 86 | IOR# |
| 12 | SA4 | | 37 | GND | | 62 | CPU_STPCLK# | | 87 | GND |
| 13 | GND | | 38 | VCC | | 63 | GND | | 88 | VCC |
| 14 | VCC | | 39 | SD4 | | 64 | VCC | | 89 | IOW# |
| 15 | SA5 | | 40 | SD5 | | 65 | CLK | | 90 | FF_2Q# |
| 16 | SA6 | | 41 | SD6 | | 66 | KB_RESET# | | 91 | NC |
| 17 | SA7 | | 42 | SD7 | | 67 | PWRGD | | 92 | NC |
| 18 | SA8 | | 43 | KB_SPKDN | | 68 | FDD_IO1 | | 93 | LCD_IO (LCD_STNDBY) |
| 19 | SA9 | | 44 | KB_SPKUP | | 69 | FDD_IO2 | | 94 | NC |
| 20 | SA10 | | 45 | FF_1CLK | | 70 | FDD_IO3 | | 95 | VCC |
| 21 | SA11 | | 46 | FF_1A | | 71 | FDD_IO4 | | 96 | NC |
| 22 | SA12 | | 47 | NC | | 72 | FF_1Q | | 97 | VCC |
| 23 | SA13 | | 48 | IRDA_EN | | 73 | FF_2Q | | 98 | NC |
| 24 | SA14 | | 49 | NC | | 74 | PNET7_SENSE | | 99 | NC |
| 25 | SA15 | | 50 | PWR_ON_SENSE | | 75 | MN195_VSDA (modem) | | 100 | NC |

## Functional summary

- **Local-bus slave:** `SD0–7`, `SA0–15`, `IOR#`, `IOW#`, `AEN`.
- **Keyboard subsystem:** `KB_CCS` (chip select), `KB_CNTR#`, `KB_RESET#`, `KB_SPKUP/DN`, `PS2_IO`.
- **Floppy:** `FDD_IO1–4` plus `FDC_IOW` strobe — drive interface lives in the dock (App. C/Ch. 7).
- **Removable storage / docking:** `CF_CD1/2` (CompactFlash detect), `Dock_Detect1/2`.
- **Comms:** `EN_RS232` (gates dock serial drivers), `IRDA_O` + `IRDA_EN`, `MN195_VSDA` (modem control bus).
- **Display & power:** `CPU_STPCLK#`, `PWRGD`, `PWR_ON_SENSE`, `EN_LCD_VAA`, `LCD_STNDBY`.
- **BIOS:** `BIOS_WR_EN` (flash write-enable) and `BIOS_SA17` (high address bit / bank select).
- **RAM module:** `RAM_ID0`/`RAM_ID1` — reads the module identity straps so firmware can size memory.
- **Inter-ASIC:** `Bowman_IO1/2`; offloaded latching via external 74-series flip-flops (`FF_*`, to U30/U40/U45/U53).

## Power & unused

| Function | Pins |
|---|---|
| VCC | 7, 14, 38, 64, 88, 95, 97 |
| GND | 4, 13, 37, 63, 87 |
| NC | 47, 49, 59, 80, 82, 84, 85, 91, 92, 94, 96, 98, 99, 100 |

*Note: pin 75 was labeled `NM192_VSDA` in the original schematic; cross-check against the modem board (Panasonic MN195001) shows this is almost certainly `MN195_VSDA` — a transcription fix.*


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


# Appendix G — PCB Statistics (Recreated Boards)

The PC110 was recreated as six KiCad boards (plus the keyboard flex). Statistics below are from the recreated layouts and give a sense of each board's complexity. The mainboard's 10-layer, 6,000-via construction is extraordinary for a 1995 design.

## Layer counts

| Board | Layers | Size |
|---|---|---|
| Mainboard | 10 | 150.05 × 107.35 mm |
| PSU | 4 | 72.31 × 44.96 mm |
| Keyboard membrane | 2 + 2 | — |
| Docking station | 4 | — |
| Modem | 6 | 64.61 × 58.91 mm |
| RAM module (16 MB) | 4 | 41.46 × 41.60 mm, 0.6 mm thick |

## Mainboard layer stack-up

| # | Layer | Role | | # | Layer | Role |
|---|---|---|---|---|---|---|
| 1 | FC2 | Top | | 6 | IC3 | Signal |
| 2 | FC1 | Signal | | 7 | IC4 | Signal |
| 3 | IP1 | Power | | 8 | IP2 | Ground |
| 4 | IC1 | Signal | | 9 | BC1 | Signal |
| 5 | IC2 | Signal | | 10 | BC2 | Bottom |

## Mainboard counts

| Metric | Value |
|---|---|
| Area | 12,400 mm² |
| Pads | 4,889 (4,860 SMD, 29 THT) |
| Vias — total | 6,091 |
| — through | 2,407 |
| — blind / buried | 3,684 |
| Components | 934 (~487 front, ~447 back) |
| Traces (reconstructed) | ~44,000 |

## PSU board counts

| Metric | Value |
|---|---|
| Area | 2,702 mm² |
| Pads | 708 (688 SMD, 20 THT) |
| Vias (all through) | 212 |
| Components | 258 |

## Modem board counts

| Metric | Value |
|---|---|
| Area | 3,495 mm² |
| Pads | 758 (735 SMD, 23 THT) |
| Vias (all through) | 344 |
| Components | 211 |

## RAM module counts

| Metric | Value |
|---|---|
| Area | 1,724 mm² |
| Pads | 312 SMD |
| Vias (all through) | 152 |
| Components | 22 |

*Recreated in KiCad 9.0 with the Alternate KiCad Library (AKL). The mainboard's via drill table includes blind vias spanning many different layer pairs — a key reason it had to be sanded and scanned rather than X-rayed in a single plane.*


# Appendix H — J5 / J3 Power Connector & Sense Channels

J5 (mainboard) and J3 (PSU board) are the same 40-pin board-to-board connector, mated pin-for-pin. They carry the analog battery-sense lines, the digital power-control/handshake lines, and the power rails between the two boards.

## Numbering caveat

Pins 1–20 (first row) are numbered identically on both boards. Pins 21–40 (second row) are numbered in opposite directions: **J5 pin = 61 − J3 pin** (e.g. P63 = J3-21 = J5-40). The net *names* are the ground truth. J3 (PSU side) labels every pin and is used as authoritative below.

## Reconciled pin map (signal pins)

| J3 | J5 | Net | Class | Function |
|---|---|---|---|---|
| 1 | 1 | M38_P60 / AN0 | MCU analog | A-D ch0 — battery current (PSU op-amp U6C) |
| 2 | 2 | M38_P61 / AN1 | MCU analog | A-D ch1 — battery current, ×20 diff-amp (U6D) |
| 16 | 16 | U54_VCC | power | supply to U54 (74HC74 power-state latch) |
| 17 | 17 | U54_1D | logic | latch D-input |
| 18 | 18 | M38_P52 / RTP0 | MCU digital out | **Main power enable** → Q4 → PWR_IN_10v5 |
| 19 | 19 | M38_P20 | MCU digital I/O | request/handshake (bidirectional) |
| 21 | 40 | M38_P63 / AN3 | MCU analog | A-D ch3 — battery current diff-amp (U7A+U6A) |
| 27 | 34 | M38_P64 / AN4 | MCU analog | A-D ch4 — **main bus voltage** (U6B) |
| 30 | 31 | M38_VREF | MCU analog ref | A-D reference voltage |
| 34 | 27 | U21_131 | logic | control/status to system controller (Bowman) |
| 35 | 26 | F65_ENAVEE | logic | enable VEE (LCD negative-bias supply) |
| 36 | 25 | U54_1Q | logic | latch Q-output |
| 38 | 23 | M38_P53 / RTP1 | MCU digital out | second enable → Q31/Q33 |
| 39 | 22 | M38_P21 | MCU digital out | handshake / control output |

Remaining pins carry power rails (PNET1/4/5, ground, dock-power return) and component-named pass-through nets.

## The four A-D sense channels (what each measures)

The PSU board conditions battery voltage and current through a JRC "7064" quad op-amp (plus one section of U7A) into U6's A-D converter. The current-sense element is a 0.1 Ω shunt (R7‖R8) in the main battery path, with a 2.5 A fuse (F5) setting full scale.

| Ch | MCU pin | Op-amp | Measures | Confidence |
|---|---|---|---|---|
| AN4 | P64 | U6B (non-inv.) | **Bus voltage** of PWR_IN_10v5 (÷4 then ×~1.33 → ~3.5 V at 10.5 V in) | High — fully traced |
| AN3 | P63 | U7A + U6A diff-amp | Battery current across the 0.1 Ω shunt | High |
| AN0 | P60 | U6C (×20, inv.) | Battery current, higher gain + offset (bidirectional charge/discharge) | High |
| AN1 | P61 | U6D (×20 diff-amp) | Independent battery-rail (high-side) current | Medium-high — netlist-verified topology |
| VREF | — | — | A-D reference, RC-filtered (R6 470 Ω + C1 150 nF) | High |

The set is a classic battery fuel-gauge: one bus-voltage channel (battery and adapter share the PWR_IN_10v5 node, so no separate pack-voltage channel is needed) plus current sensing at several points and gains for wide-range coulomb counting and charge termination.

## Key control transistors

- **P52** drives Q4 ("8LR") via R2 (470 kΩ); Q4's collector gates the Q5/Q22 ("8C") transistor bank that switches the main PWR_IN_10v5 rail. P52 is the hard main-power enable.
- **P53** drives Q31 ("W6") → R87 → Q33 ("BLR").
- **P20/P21** have back-to-back diode clamps (Q28) at the connector for ESD/level protection.


# Appendix I — Repair Field Guide: Power-On & "Won't Power On"

Derived from the U6 power-sense MCU firmware (M38223E4HP, "RIOS POWER SENSE MICON Rev 8") and the mainboard (J5) / PSU (J3) schematics. This is the practical, bench-side companion to Chapter 7.

**Confidence key:** [C] verified from firmware/schematic · [I] strongly inferred · [V] assumption — verify on the bench.

## The 30-second mental model

The PC110 is **never fully "off"** while a charged battery or adapter is attached. A tiny standby supply keeps the U6 power MCU alive in STOP (sleep). U6 watches the power button and the battery (via its A-D converter). On power-press, U6 wakes, checks the battery is healthy, and **only then** drives its enable outputs (P52/P53) across J5→J3 to switch on the main ~10.5 V rail (PWR_IN_10v5), which feeds every downstream regulator. A 74HC74 latch (U54) holds the power state; U6 handshakes with the system on P20/P21. Break any link and the machine appears dead or powers up partially.

## The power-on sequence

**Phase A — Standby ("off").** A source attached → PWR_IN bus live → standby regulator powers U6 VCC. [C] U6 boots, configures ports, and enters STOP at `$CD00`. [C] Only wake interrupts are armed. Main rail is OFF (P52/P53 low). [C]

**Phase B — Wake (button press).** The power button pulls U6's INT3 input (P5.1), waking it from STOP. [C] Firmware classifies the wake reason (routines `$CCFC/$CD03/$CD0D`) into a startup-mode code — which is why a brief vs. held press, or adapter-insert vs. button, can behave differently. [C]

**Phase C — Battery / source health check (the gatekeeper).** U6 runs an A-D scan (`$D74F`): AN4 = bus voltage, AN0/AN3/AN1 = battery current. [C] **If the reading is below threshold, U6 refuses to assert the enables and returns to STOP.** [I] *This is the #1 reason a PC110 with a flat/dead battery won't turn on even though it "should."*

**Phase D — Main rail on.** U6 runs its power-enable routine (`$D056`: `seb 2,P5; seb 3,P5`) → P52 and P53 go HIGH. [C] P52 (J5-18/J3-18) → R2 → Q4 → gates the Q5/Q22 bank → PWR_IN_10v5 switches ON. [C] U54 latches the state. [I] Downstream regulators (5 V, VCC, etc.) come up. [I]

**Phase E — Handshake & housekeeping.** U6 handshakes with the system on P2.0/P2.1, validating a `0x5A` sync byte (`$CAD3…`, `$C983–$CBF2`). [C] Later, F65_ENAVEE (J5-26/J3-35) enables the LCD VEE bias so the display lights. [I] U6 then runs its monitor loop (battery gauging, charge control, suspend/resume). On power-off it runs `$D05B` (P52/P53 low → rail off) and re-enters STOP. [C]

## Signal cheat-sheet (off vs on)

| Signal | Off/standby | After power-on |
|---|---|---|
| U6 VCC (standby) | **present** [V] | present |
| M38_P52 (J5-18/J3-18) | low | **high** |
| M38_P53 (J3-38) | low | **high** |
| PWR_IN_10v5 | off* | **~10.5 V** |
| 5 V | off | 5 V |
| M38_P20/P21 | idle | handshake activity |
| AN4 / P64 (J3-27) | ~ Vbus/4 | ~ Vbus/4 |
| F65_ENAVEE (J3-35) | low | high (at display-on) |

*Present if the adapter feeds it directly; switched for battery.

## Troubleshooting — completely dead (no reaction to button)

Work the chain in order; stop at the first break.

1. **Source & standby first.** Confirm the battery/adapter delivers voltage. **Check fuse F5 (2.5 A)** — a blown F5 kills the battery path. [C] Then measure **U6 VCC (standby)**: no standby supply = U6 can't run = totally dead. [V]
2. **Is U6 alive?** With standby present, U6 should oscillate (XIN/XOUT) and sit in STOP. No clock → bad crystal or U6.
3. **Button reaches U6?** Press while monitoring U6 P5.1/INT3 — the line should move. [C] No edge → button, pull-up, or trace open.
4. **Does U6 try to turn on?** Watch P52 (J5-18/J3-18) on press:
   - **P52 never goes high** → U6 woke but **refused** (battery/health gate) or U6/firmware fault. Check the A-D inputs: **VREF present? AN4 ~ Vbus/4?** A dead VREF or shorted sense op-amp makes U6 read "battery bad" and abort. [C]
   - **P52 goes high but nothing happens** → fault is downstream (step 5).
5. **Main-rail switch.** With P52 high, check Q4 turns on and the Q5/Q22 bank passes PWR_IN_10v5. A failed Q4 / R2 / Q5 / Q22 leaves the rail off despite a good enable. [C]
6. **The J5<->J3 connector.** Re-seat it; check continuity of P52, P53, GND, and PWR/PNET pins. A dirty/cracked board-to-board connector breaks the enable or sense path and mimics a dead board.

## Troubleshooting — partial power / dies / no display

| Symptom | Likely area | Checks |
|---|---|---|
| Rail comes up then drops after ~1 s | U54 latch not holding, or U6 read a fault and ran power-down (`$D05B`) | Scope P52: if it pulses high→low, U6 aborted — check AN4/VREF and battery current sense; check U54 |
| Runs on adapter only, not battery | Battery path | F5, U13 (J421), shunt R7/R8, battery contacts |
| Runs on battery only, not adapter | Adapter/dock input | Dock_PWR_IN−, steering diodes, bus OR-ing |
| Powers up, no display | LCD bias | F65_ENAVEE should go high; check VEE generator |
| Powers up, won't talk / hangs early | Handshake | Activity on P2.0/P2.1; UART on U6 port P4 |
| Won't charge / bad gauge | Current sensing | R7/R8 shunt, PSU op-amps (7064 U6A–D / U7A), AN0/AN1/AN3, VREF |
| Random no-boot, intermittent | Connector / standby | Re-seat J5/J3; verify standby rail solid under load |

## Key test points

F5 (check first) · U6 VCC/standby (must be live when "off") · U6 P5.1/INT3 (power button) · P52 = J5-18/J3-18 (main enable, goes high to turn on) · P53 = J3-38 · PWR_IN_10v5 · VREF = J3-30 and AN4/P64 = J3-27 (A-D ref & bus sense) · P2.0/P2.1 = J3-19/39 (handshake) · F65_ENAVEE = J3-35 (LCD bias) · U54 (power-state latch).

## Firmware anchors (for deep debug)

Reset/entry `$C046`; STOP/sleep `$CD00` (deep-sleep setup `$D0D6`); power ON `$D056`; power OFF `$D05B`; wake-reason classify `$CCFC/$CD03/$CD0D`; A-D scan / channel select `$D74F`; P2.0/P2.1 handshake + `0x5A` sync `$CAD3`, `$C983–$CBF2`.

## Caveats

Downstream regulator topology (which DC-DC makes 5 V / standby / VEE) and exact thresholds were not fully traced from the two sheets and should be confirmed against a known-good unit. Some firmware paths run through indirect jump tables a static trace can't fully follow.


# Appendix J — Glossary & Sources

## Glossary

**APM** — Advanced Power Management; the PC110 BIOS implements APM 1.00.27.

**BGA** — Ball Grid Array; a package with solder balls underneath instead of leads. Hard to probe and re-document; the 486, VL82C420, and RB5C396 are BGAs here.

**Blind / buried via** — a plated hole connecting only a subset of inner layers, invisible from outside. The mainboard has ~3,684 of them.

**Bowman** — codename for the IBM/RIOS custom system-controller ASIC (U21); CPU-to-ISA bridge and glue logic.

**Bridge battery** — the small internal NiMH cell that spanned main-battery swaps. Its KOH leakage is the leading cause of PC110 death.

**CIS** — Card Information Structure; the metadata tuples a PCMCIA card presents to the host.

**Decapping** — chemically/thermally removing a chip's package to expose the die for imaging.

**DSTN** — Dual-Scan Twisted Nematic; the passive-matrix colour LCD technology used for the internal display. Its polarizers degrade with age.

**HDI** — High-Density Interconnect; advanced PCB construction with thin layers and small vias. The PC110's 10-layer, 1 mm board is HDI-like, unusually so for 1995.

**Interposer** — the routing substrate between a die and its package balls; reconstructing it maps die pads to BGA balls.

**KOH** — potassium hydroxide; the corrosive electrolyte the bridge battery leaks.

**LZW** — Lempel–Ziv–Welch compression; the scheme the BIOS uses to pack the Easy-Setup region.

**MELPS 740 / 740 core** — Mitsubishi's 6502-compatible MCU core (with extra bit instructions) used by the M38223 and M38813.

**ML Bus** — Multiplexed Local Bus; the VL82C420's proprietary 5-signal interconnect to its companion chips, defined in US Patent 5,793,990.

**Netlist** — the complete list of electrical connections (nets) on a board.

**OTP / EPROM vs mask ROM** — one-time-programmable or UV-erasable memory (electrically readable) versus factory-programmed mask ROM (generally not readable). PC110 MCUs ship in both variants.

**Pluto** — codename for the IBM/RIOS custom peripheral-I/O ASIC (U35).

**RAS / CAS** — Row/Column Address Strobe; DRAM control signals. `RAS3` is the extra bank-control line behind the "turtle" RAM hack.

**RIOS Systems Co., Ltd.** — the Japanese design house that engineered the PC110 for IBM; named in the chipset markings and the firmware banners.

**SCAMP IV** — VLSI's single-chip 486SL notebook chipset family (VL82C420 + VL82C144 + VL82C146).

**Super-I/O** — a chip integrating floppy, serial, and parallel controllers (SMC FDC37C665IR here).

**Turtle hack** — a Japanese-community RAM-expansion mod, explained by the recovered `RAS3` bank-control path.

**Via** — a plated hole connecting copper between PCB layers.

## Primary sources & links

- **Open-Source-PC110 repository** — https://github.com/ahmadexp/Open-Source-PC110 (schematics, layouts, scans, X-rays, ROM dumps, die images, analysis notes).
- **PC110 emulator** — https://github.com/ahmadexp/PC110-EMU
- **VL82C420 patents** (de-facto datasheet): US 5,793,990 (ML bus + block diagram), US 5,715,467 (event-driven power management), US 5,561,772, US 5,805,901, US 5,655,142, US 5,652,847, US 5,958,055 — all VLSI Technology, Jirgal/Evoy/Potts, filed around the June 1993 SCAMP IV launch.
- **Die images** — John McMaster / siliconpr0n: VL82C420 (`rios:vl82c420fc5-c`), Pluto (`rios:z10s10922-00`), Bowman (`rios:63g33f1017`), D17137AGT (`nec:d17137agt`).
- **Predecessor VLSI datasheets** (architectural lineage, on bitsavers): SCAMP II (VL82C316/323, Oct 1992), VL82C114 Combination I/O (Mar 1993), SCAMP (VL82C310/311, Jan 1992).
- **Intel 486SL datasheet** — architectural twin used to identify ~95% of the VL82C420 balls.

## Press & community

- Hackaday: "Reverse Engineering The IBM PC110, One PCB At A Time" (2025).
- VCFMW 20 (2025): "Archaeology of the IBM PC110" talk (the basis for this book's figures).
- Jeff Geerling (YouTube) reverse-engineering episode; LGR VCFMW20 vlog.
- Taka's blog (garakutaen.sakura.ne.jp): PC110 PCB pattern/layout work, new PSU and docking PCB, X-ray photos of the internal LSI.
- Community references: IBM Palm Top PC 110 (Wikipedia); PC110 Miraheze wiki; Dan Basterfield's PC110 pages; ThinkWiki PC110.

## License

The repository and its contents are released under **Creative Commons Attribution-NonCommercial 4.0 International (CC BY-NC 4.0)**. Share and adapt with attribution, non-commercially. The project creator reserves separate commercial rights.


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


