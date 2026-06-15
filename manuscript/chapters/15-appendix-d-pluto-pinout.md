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
