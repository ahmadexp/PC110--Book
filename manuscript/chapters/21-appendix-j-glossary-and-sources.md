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
