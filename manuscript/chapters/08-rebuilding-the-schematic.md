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
