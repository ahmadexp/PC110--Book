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
