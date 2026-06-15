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
