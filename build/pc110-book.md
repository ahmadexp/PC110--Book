# The Journey of Reservse Engineering the IBM PC110

The missing Documentation

Author: Ahmad Byagowi

# Chapter 0: Prologue - Why Archaeology

Archaeology is not only for ruins in sand. It can also happen on a workbench.

This project began with a simple question: why are so many IBM PC110 laptops dead, and why are they so hard to restore? The machine itself is iconic: a tiny metal-clad notebook, still one of IBM's smallest designs ever shipped, with controls that feel unusually modern for the mid-1990s.

The model was released in Japan in 1995, and no English or U.S. retail release ever materialized. That combination of regional rarity and missing documentation made the platform historically important and technically difficult at the same time.

![Figure: VCFMW presentation cover for the PC110 reverse-engineering story.](images/vcf-2025/slide-001.png)

But this story is not about nostalgia alone. It is about evidence, reconstruction, and interpretation. Every damaged board, every unknown pin, every missing datasheet became an artifact. The process looked less like ordinary repair and more like technical archaeology:

- excavate the layers
- catalog what is found
- compare fragments with related artifacts
- build a coherent model
- test the model against reality

That framing mattered. We were not "just fixing one laptop." We were rebuilding knowledge that had vanished with time: board-level intent, package mappings, firmware behavior, and design tradeoffs.

The key obstacle was not soldering skill. It was information scarcity. Documentation was incomplete or missing. Some public information was available only in fragments, and often in Japanese. Several major chips had no accessible datasheets in the forms used by the PC110. In multiple places, the only practical path was to generate new evidence directly from hardware.

This book follows that path from first failure to working understanding. It is a story about persistence, collaboration, and method, told from the bench up.


# Chapter 1: The Machine and the Curse

The IBM PC110 is easy to admire and difficult to keep alive.

Its compact form factor, metal enclosure, and high integration made it feel ahead of its time. The machine combined an Intel 486SX-class CPU, CHIPS 65535 VGA, dual PCMCIA capability, and CompactFlash storage in a palm-sized package. It also used a camcorder battery ecosystem tied to early Sony lithium-ion packs, which was innovative for portability in the mid-1990s.

![Figure: The IBM PC110 and the archaeology framing that guided the project.](images/vcf-2025/slide-002.png)

The hidden weakness was the bridge battery. To support battery swaps without immediate shutdown, the system used a small nickel-metal hydride source that could keep the machine alive for roughly two minutes during pack changes. Decades later, this turned into a failure engine. Potassium hydroxide leakage migrated through wiring and board structures by capillary action, spreading far beyond the battery area.

![Figure: The bridge-battery failure mode and corrosion path that kills many units.](images/vcf-2025/slide-004.png)

The damage pattern was brutal:

- corrosion across vias and traces
- lifted solder mask and damaged packages
- destruction of nearby flex cables
- cascading board failure over time

This was not the only age-related problem. DSTN display polarizers also degraded, making good screens increasingly rare. But the bridge battery chemistry was the major board killer and the reason many PC110 units became "parts machines."

Repair attempts often stalled because technicians could not answer basic board-level questions with confidence:

- what is this node supposed to do?
- where does this buried via actually connect?
- is a failure in power sequencing, firmware, or bus routing?

Without schematics and authoritative maps, each repair became guesswork. That reality defined the project scope: before large-scale restoration could succeed, the platform itself had to be reverse-engineered.

The journey started with one principle: if the documentation does not exist, create it.


# Chapter 2: The Documentation Void

The first technical wall was not hardware damage. It was the absence of reliable reference material.

Some components were straightforward. Others were effectively black boxes. The PC110 used BGA-packaged parts where public documentation often described only other package types. In several critical cases, even related datasheets were missing:

- VLSI `VL82C420` (SCAMP 4 family) in a hard-to-document form
- ESS `ESS488` audio device with scarce pin-level documentation
- custom ASIC blocks (including Bowman and Pluto contexts)

At the same time, several key devices were identifiable and became anchors for reconstruction:

- Intel 80486SX CPU
- CHIPS 65535 graphics controller
- Ricoh `RB5C396` PCMCIA bridge
- SMC `FDC37C665IR` Super I/O
- `SC414281PU4` storage controller

![Figure: `VL82C420` research dead ends and missing-documentation context.](images/vcf-2025/slide-021.png)

Known-good information existed for select devices, such as some controller families and logic patterns, but this was not enough to reconstruct system behavior end to end.

The practical consequence was severe: when a trace was eaten by corrosion or a power rail failed to enable, there was no canonical schematic to consult. Community knowledge helped, especially from enthusiast posts and Japanese sources, but it was fragmented and incomplete.

This forced a change in method. Instead of waiting for missing archives to appear, we treated the machine itself as the primary source. Every board became a document to be read directly. Every package had to be mapped through physical evidence.

The strategy became:

1. reconstruct physical layers
2. rebuild connectivity
3. map unknown packages using cross-platform comparisons
4. validate by live behavior on real boards

It was slower than traditional debugging, but it had one major advantage: once recovered, the knowledge could be published and reused by everyone.


# Chapter 3: Sanding Through Ten Layers

The PC110 mainboard is only about 1 mm thick, but internally it is dense: a 10-layer stackup with very thin dielectric and high complexity for its era. Copper thickness is on the order of tens of microns per layer, which made material removal and imaging precision critical. For a 1994-1995 design, the construction feels closer to much later HDI practice than to typical consumer boards of that time.

Initial ideas included cross-sections and X-ray interpretation. In practice, nonuniform board warping and internal waviness limited what those methods could reveal consistently. The result was clear: to recover full routing, the board had to be physically exposed layer by layer.

The process was brutally manual:

- rigidly fixture the board to reduce warping
- scan each stage with a flatbed scanner
- sand in controlled passes
- rescan, align, and repeat

![Figure: Layer-by-layer sanding workflow on sacrificial mainboards.](images/vcf-2025/slide-008.png)

Two lessons became critical:

- use respiratory protection; dust from old board materials is not safe
- scanner resolution above about 2000 DPI is often counterproductive for this workflow due to processing overhead and diminishing practical value

![Figure: Flatbed scanning setup used to capture each exposed layer.](images/vcf-2025/slide-011.png)

The hard transitions were between copper planes and delicate signal regions. Remove too little and data stays hidden; remove too much and traces disappear forever. That made pacing and inspection discipline essential.

At one point, fatigue led to trying a Dremel for speed. It caused unacceptable damage and forced continuation with a second board. Later, data from both boards was overlapped to recover missing details.

Total manual effort in sanding alone reached roughly 30 to 40 hours, not counting alignment and routing work. It was physically repetitive, error-prone, and mentally exhausting, but it turned invisible internals into readable evidence.

That evidence became the foundation for everything that followed.


# Chapter 4: Netlist at Scale

Once all layers were scanned, the work shifted from material removal to information reconstruction.

The first challenge was via classification. The board contained both through vias and blind vias that appeared and disappeared across layer transitions. Blind vias often looked "filled" in imaging, while through vias showed more variable internal appearance. Distinguishing these reliably was essential for later connectivity.

The numbers were significant:

- roughly 6000 vias total
- around 4000 blind vias
- around 2000 through vias
- approximately 44,000 traces reconstructed

After laying geometry, each net had to be named and interpreted. This is where electrical context mattered. A visually correct route is not enough; it must also make functional sense in power, control, timing, and bus topology.

Component identification was another bottleneck. Tiny passives and small packages often carried minimal marks. Candidate matching used part codes, time-period filtering, likely manufacturing geography, and live substitution tests where safe. In ambiguous cases, probabilities were narrowed by surrounding circuit behavior.

![Figure: Early KiCad reconstruction stage after importing board scans.](images/vcf-2025/slide-012.png)

Automation was explored but only partially useful. Variations in sanding depth, shading, and imaging artifacts required human judgment. In middle layers, blur from adjacent structures had to be interpreted carefully to avoid assigning traces to the wrong depth.

![Figure: Netlist naming and full-board connectivity consolidation in KiCad.](images/vcf-2025/slide-015.png)

By the end of this phase, the board stopped being a mystery object and started looking like a dataset: connected, queryable, and internally coherent. That transition enabled systematic chip mapping and schematic recreation.


# Chapter 5: Rosetta Stone Engineering

Some chips were documented. Some were not. The only workable strategy was correlation across multiple partial sources.

This became the project's "Rosetta Stone" method: combine known fragments from different boards, packages, and systems until unknown pins become constrained enough to identify.

Examples:

- CPU and VGA package differences were bridged by comparing known package information with physical mapping evidence.
- `VL82C420` understanding improved by cross-validating against related systems such as the ThinkPad 230CS and the Ascentia 910N family context.
- `ESS488` pins were inferred using ISA sound card implementations and bus-trace reasoning.

![Figure: Cross-validation against AST Ascentia 910N helped map `VL82C420` behavior.](images/vcf-2025/slide-032.png)

![Figure: `ESS488` pinout recovery by tracing an ISA sound card implementation.](images/vcf-2025/slide-038.png)

This method does not produce instant certainty. It produces progressively better models. Each inference must survive consistency checks:

- does the route require a missing via?
- does pin behavior match bus role and direction?
- does live board behavior support the mapping?

A good model repeats. A bad one breaks pattern quickly.

One striking result was confirmation of a long-discussed Japanese RAM expansion "turtle" hack. By tracing and comparing memory-control lines, the previously mysterious connection was identified as a `RAS3` path for additional bank control, matching behavior seen in related designs.

The broader lesson was practical: you can recover high-value system knowledge even when official documentation is lost, as long as you combine independent evidence streams and keep validating against hardware reality.


# Chapter 6: Decapping the 82C420

The `VL82C420` chipset was the hardest puzzle piece in the entire project.

Public documentation for the needed form factor was effectively absent. Network searches, professional outreach, and personal contacts produced near misses but no definitive archive. At one point, a former engineer checked old storage for materials; nothing survived.

So the project moved to direct silicon-level analysis with collaborators:

- chemical and laser-assisted decapping workflows
- high-resolution die imaging
- bond-wire and package correlation
- interposer reconstruction from physical inspection and X-ray

![Figure: Photo-chemical decapping workflow used on `VL82C420`, Pluto, and Bowman.](images/vcf-2025/slide-022.png)

This work revealed far more than expected. Internal functional blocks aligned with classic PC subsystems, including controllers for interrupts, DMA, timing, and RTC-related behavior. With die observations plus board connectivity, many previously unknown pins could be assigned with confidence.

The recovered integration map matched a highly consolidated design, including:

- 2x interrupt-controller-class blocks (`VL82C59` lineage)
- 2x DMA-controller-class blocks (`VL82C37` lineage)
- 1x timer-class block (`VL82C54` lineage)
- 1x RTC-class block (`VL82C018` lineage)
- additional integrated gate-array logic

![Figure: Internal `VL82C420` block identification from die analysis.](images/vcf-2025/slide-027.png)

Interposer mapping was especially demanding. Separating package sections by hand risked lifting internal features, and overlapping structures were difficult to read without CT-level imaging. Even then, pattern repetition and routing logic provided consistency checks for inferred paths.

The result was not only a better pin map. It turned a blocked reverse-engineering effort into a tractable one. Once the chipset behavior became legible, the rest of the system architecture started to align.

The same momentum carried into analysis of custom gate arrays and related support logic. Full transistor-level reconstruction was left as future work, but pin-level system integration became complete enough to support schematic recovery and practical modifications.

Decapping was never the first choice. It was the method of last resort that made the rest of the book possible.


# Chapter 7: Power, Dock, and Modem Boards

Once the mainboard mapping matured, attention shifted to the supporting boards:

- power supply board
- docking interface board
- internal modem board
- RAM expansion card

Each board used the same core workflow: identify parts, scan, remove layers, reconstruct routing, and merge results into the shared net knowledge base.

![Figure: Reverse-engineered PSU, docking, and modem board outputs.](images/vcf-2025/slide-041.png)

Compared with the mainboard, these boards were mechanically easier, but they solved key system-level unknowns. The power board in particular clarified why original charging behavior forced a tradeoff between operation and battery charging. That historical constraint explains why the bridge battery existed in the first place and where modern replacement designs could improve reliability.

Docking and modem analysis revealed one of the most interesting hidden stories: modem-to-dock paths that appeared to go nowhere at first were eventually identified as scanner-related lines for a specialized fax/scanner docking scenario. This detail was not obvious from normal user documentation, but it was present in the hardware design.

![Figure: Modem connector analysis revealing scanner/fax-oriented hidden capability.](images/vcf-2025/slide-045.png)

This phase also produced practical connector knowledge: complete pinout mapping for major interconnects and clearer boundaries for building modern-compatible docking accessories.

The boards also helped convert cryptic signal labels into meaningful names. Instead of opaque net tags, rails and enables could be identified by function, making fault analysis and repair substantially faster.

By this stage, the project had moved beyond "reverse engineer one board" into "recover an ecosystem." Peripheral boards were not side quests. They were the missing context that made the full architecture coherent.


# Chapter 8: Rebuilding the Schematic

Normally, hardware design flows from schematic to PCB layout.

This project ran in reverse: layout first, schematic second.

After reconstructing connectivity, the system was redrawn into readable schematic pages, organized by function:

- clock tree
- CPU and chipset core
- graphics and memory control
- BIOS and storage paths
- audio chain
- Super I/O and external interfaces
- microcontroller-managed subsystems
- expansion and docking connectivity
- power sequencing and regulation

In practice, these pages covered the full machine boundary: FDD/serial/LPT via Super I/O, PCMCIA and CF storage paths, IRDA and docking connectivity, keyboard/PS2 control, and ASIC glue logic.

![Figure: Subsystem-first schematic extraction workflow.](images/vcf-2025/slide-046.png)

This reorganization did more than improve readability. It exposed behavior.

Examples from the reconstructed pages included:

- debug-related CPU hooks and timing paths
- memory expansion opportunities via recovered control lines
- BIOS-enable failures that explain "powers on, no display" cases
- analog audio routing choices that help explain output quality limits

As pages were linked and validated against layout highlights, missed parts and mismatches were found and corrected. The workflow effectively became a bidirectional audit: schematic-to-layout and layout-to-schematic until both converged.

![Figure: Combined full-system schematic view used for final cross-checking.](images/vcf-2025/slide-065.png)

The final schematic set was both technical reference and design history. It captured what the board does, and also how engineers of that era balanced complexity, cost, and integration under tight physical constraints.

For restoration work, this was the turning point. Repairs could move from intuition to diagnosis.


# Chapter 9: Firmware Archaeology

Hardware reconstruction opened the door to firmware work.

The platform used multiple microcontrollers, including controllers for power behavior, keyboard/PS2 interaction, and pointing input. Not all firmware was equally recoverable:

- some variants were one-time programmable and could be dumped with the right pin strategy
- one trackpoint-related controller used mask ROM, making direct readout much harder

The key controller set included:

- `M38223` for power sequencing
- `M3881` for keyboard and PS/2 handling
- `D17137AGT` for TrackPoint control

![Figure: Embedded microcontroller inventory and ROM status summary.](images/vcf-2025/slide-066.png)

The extraction process depended on precise pin knowledge from earlier schematic work. Early attempts produced invalid-looking data until pin ordering and read assumptions were corrected. Visual binary analysis helped identify when dumps were structurally plausible.

![Figure: ROM extraction setup and binary validation workflow for controller firmware.](images/vcf-2025/slide-067.png)

Eventually, usable firmware images were obtained for key controllers. Recovered strings and metadata confirmed versioning and internal naming, providing new historical anchors for the platform.
In concrete terms, ROM extraction succeeded for `M38223` and `M3881`, while `D17137AGT` remained a harder target due to mask-ROM constraints.

This phase created two outcomes:

1. practical repair value today (better understanding of control behavior)
2. long-term research potential (disassembly, reimplementation, replacement firmware)

Not every firmware target was solved fully, but the project moved from "opaque controller behavior" to "tractable reverse-engineering target." That is often the decisive step for preservation-oriented hardware projects.


# Chapter 10: What This Work Unlocked

Reverse engineering is valuable when it changes what can be built next.

This project did exactly that.

With package mappings, schematics, and dumps in place, the PC110 platform became a foundation for future engineering rather than a dead-end restoration target. Paths now visible include:

- board-level repair with real diagnostic confidence
- improved power board replacements
- memory and feature expansions
- sound subsystem upgrades (for example, pin-compatible ESS-family improvements)
- new board variants that preserve behavior while avoiding unnecessary donor sacrifice
- alternative form factors for the same logic platform
- custom docks and accessory boards
- emulator-assisted or SBC-assisted recreations for education and experimentation

![Figure: Future-oriented board redesign directions unlocked by recovered data.](images/vcf-2025/slide-069.png)

A key strategic insight was that many original BGA dependencies can be reduced by using known equivalent package mappings where available. That enables redesigns that are more reproducible and less destructive to remaining hardware stock.

Another direction is compatibility-preserving modernization: retain external identity and original architecture cues while introducing updated compute modules or support logic where reverse-engineered interfaces now make that feasible.

![Figure: Modding direction examples including Vortex86-based recreation paths.](images/vcf-2025/slide-070.png)

Equally important, the repo now functions as continuity infrastructure:

- scans
- routing data
- pin notes
- ROM dumps
- supporting datasheets and references

If original contributors step away, others can continue from evidence, not rumor.

The project started as rescue work for failing laptops. It ended as an open technical platform for repair, study, and invention.


# Chapter 11: Acknowledgments and Philosophy

This work was never a solo achievement.

The reverse-engineering effort depended on a distributed team of collaborators who contributed verification, decapping, imaging, firmware extraction, board tracing, historical context, and public amplification. The project also depended on family support and community patience during a long, iterative effort.

Contributors and supporters mentioned in the source presentation include:

- Kevin (firmware work, tracing, and sustained technical collaboration)
- Mike (organization, hardware sourcing, and project support)
- Nick (debugging and verification)
- John McMaster (die imaging support)
- Fred / CLC (decapping workflows)
- Eric (reverse-engineering tips and methods)
- Jeff Geerling (coverage and presentation support)
- Japanese and broader retro-computing community members who shared findings and momentum

The project also benefited from wider community visibility, including feature coverage that brought new contributors and preserved context around the work.

![Figure: Presentation acknowledgments for collaborators and community supporters.](images/vcf-2025/slide-074.png)

The final philosophy is simple:

If you love something, set it free.

In this context, "free" means publishing the hard-won evidence so the platform can outlive any one person, lab, or timeline. Open technical archaeology turns isolated restoration wins into shared capability.

That is how old machines keep living.


