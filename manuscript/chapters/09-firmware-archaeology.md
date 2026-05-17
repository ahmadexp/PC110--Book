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
