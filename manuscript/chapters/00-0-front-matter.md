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
