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
