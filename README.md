# Archaeology of the IBM PC110

A book-length narrative and technical reference on the reverse-engineering of the IBM Palm Top PC110, built from the [Open-Source-PC110](https://github.com/ahmadexp/Open-Source-PC110) project.

## Structure

- `manuscript/README.md`: manuscript notes and workflow
- `manuscript/chapters/`: chapter and appendix sources in reading order
- `build/pc110-book.pdf`: the rendered book
- `build/pc110-book.md`: the merged single-file markdown
- `Makefile`: builds the merged markdown and PDF (`make pdf`)

## Contents

Front matter and "The Machine at a Glance" overview, then twelve chapters (the machine and its bridge-battery curse; sanding the 10-layer board; netlist and schematic reconstruction; decapping the VL82C420; the custom Bowman/Pluto ASICs; power, dock, modem, RAM, and storage; firmware archaeology; and what the work unlocks), followed by eleven reference appendices (chip inventory, VL82C420 ball map, Bowman & Pluto pinouts, I/O port map, ROM catalog with hashes, PCB statistics, the J5/J3 power connector, a repair field guide, a glossary & sources, and the modem-to-dock signal map).

## Source Material Used

The book draws on the full Open-Source-PC110 repository and its supporting research, including:

- The VCFMW 20 (2025) presentation "Archaeology of the IBM PC110" (figures and narrative arc).
- Component teardowns and analyses: VL82C420 (SCAMP IV), Bowman, Pluto, the Chips 65535, the ES488 audio chip, the M38223 / M38813 microcontrollers, and the SC414281PU4 / SDP3B FlashDisk trio.
- Firmware/ROM dumps and analyses: the 39H4551 system BIOS, the OKI font ROM, the power and keyboard MCUs, the modem (MN195001 / EN29F040A) flash, and the SanDisk storage firmware.
- Discovery notes: the system block diagram, power-on sequence, debug-header analysis, and the modem-to-dock signal trace.
- The VLSI SCAMP IV patent family (de-facto VL82C420 documentation) and die imagery via siliconpr0n / John McMaster.

Technical claims are tagged by confidence where the underlying research is inferential rather than directly measured.

## License

The underlying project is released under CC BY-NC 4.0 (Creative Commons Attribution-NonCommercial 4.0 International).
