# Appendix I — Repair Field Guide: Power-On & "Won't Power On"

Derived from the U6 power-sense MCU firmware (M38223E4HP, "RIOS POWER SENSE MICON Rev 8") and the mainboard (J5) / PSU (J3) schematics. This is the practical, bench-side companion to Chapter 7.

**Confidence key:** [C] verified from firmware/schematic · [I] strongly inferred · [V] assumption — verify on the bench.

## The 30-second mental model

The PC110 is **never fully "off"** while a charged battery or adapter is attached. A tiny standby supply keeps the U6 power MCU alive in STOP (sleep). U6 watches the power button and the battery (via its A-D converter). On power-press, U6 wakes, checks the battery is healthy, and **only then** drives its enable outputs (P52/P53) across J5→J3 to switch on the main ~10.5 V rail (PWR_IN_10v5), which feeds every downstream regulator. A 74HC74 latch (U54) holds the power state; U6 handshakes with the system on P20/P21. Break any link and the machine appears dead or powers up partially.

## The power-on sequence

**Phase A — Standby ("off").** A source attached → PWR_IN bus live → standby regulator powers U6 VCC. [C] U6 boots, configures ports, and enters STOP at `$CD00`. [C] Only wake interrupts are armed. Main rail is OFF (P52/P53 low). [C]

**Phase B — Wake (button press).** The power button pulls U6's INT3 input (P5.1), waking it from STOP. [C] Firmware classifies the wake reason (routines `$CCFC/$CD03/$CD0D`) into a startup-mode code — which is why a brief vs. held press, or adapter-insert vs. button, can behave differently. [C]

**Phase C — Battery / source health check (the gatekeeper).** U6 runs an A-D scan (`$D74F`): AN4 = bus voltage, AN0/AN3/AN1 = battery current. [C] **If the reading is below threshold, U6 refuses to assert the enables and returns to STOP.** [I] *This is the #1 reason a PC110 with a flat/dead battery won't turn on even though it "should."*

**Phase D — Main rail on.** U6 runs its power-enable routine (`$D056`: `seb 2,P5; seb 3,P5`) → P52 and P53 go HIGH. [C] P52 (J5-18/J3-18) → R2 → Q4 → gates the Q5/Q22 bank → PWR_IN_10v5 switches ON. [C] U54 latches the state. [I] Downstream regulators (5 V, VCC, etc.) come up. [I]

**Phase E — Handshake & housekeeping.** U6 handshakes with the system on P2.0/P2.1, validating a `0x5A` sync byte (`$CAD3…`, `$C983–$CBF2`). [C] Later, F65_ENAVEE (J5-26/J3-35) enables the LCD VEE bias so the display lights. [I] U6 then runs its monitor loop (battery gauging, charge control, suspend/resume). On power-off it runs `$D05B` (P52/P53 low → rail off) and re-enters STOP. [C]

## Signal cheat-sheet (off vs on)

| Signal | Off/standby | After power-on |
|---|---|---|
| U6 VCC (standby) | **present** [V] | present |
| M38_P52 (J5-18/J3-18) | low | **high** |
| M38_P53 (J3-38) | low | **high** |
| PWR_IN_10v5 | off* | **~10.5 V** |
| 5 V | off | 5 V |
| M38_P20/P21 | idle | handshake activity |
| AN4 / P64 (J3-27) | ~ Vbus/4 | ~ Vbus/4 |
| F65_ENAVEE (J3-35) | low | high (at display-on) |

*Present if the adapter feeds it directly; switched for battery.

## Troubleshooting — completely dead (no reaction to button)

Work the chain in order; stop at the first break.

1. **Source & standby first.** Confirm the battery/adapter delivers voltage. **Check fuse F5 (2.5 A)** — a blown F5 kills the battery path. [C] Then measure **U6 VCC (standby)**: no standby supply = U6 can't run = totally dead. [V]
2. **Is U6 alive?** With standby present, U6 should oscillate (XIN/XOUT) and sit in STOP. No clock → bad crystal or U6.
3. **Button reaches U6?** Press while monitoring U6 P5.1/INT3 — the line should move. [C] No edge → button, pull-up, or trace open.
4. **Does U6 try to turn on?** Watch P52 (J5-18/J3-18) on press:
   - **P52 never goes high** → U6 woke but **refused** (battery/health gate) or U6/firmware fault. Check the A-D inputs: **VREF present? AN4 ~ Vbus/4?** A dead VREF or shorted sense op-amp makes U6 read "battery bad" and abort. [C]
   - **P52 goes high but nothing happens** → fault is downstream (step 5).
5. **Main-rail switch.** With P52 high, check Q4 turns on and the Q5/Q22 bank passes PWR_IN_10v5. A failed Q4 / R2 / Q5 / Q22 leaves the rail off despite a good enable. [C]
6. **The J5<->J3 connector.** Re-seat it; check continuity of P52, P53, GND, and PWR/PNET pins. A dirty/cracked board-to-board connector breaks the enable or sense path and mimics a dead board.

## Troubleshooting — partial power / dies / no display

| Symptom | Likely area | Checks |
|---|---|---|
| Rail comes up then drops after ~1 s | U54 latch not holding, or U6 read a fault and ran power-down (`$D05B`) | Scope P52: if it pulses high→low, U6 aborted — check AN4/VREF and battery current sense; check U54 |
| Runs on adapter only, not battery | Battery path | F5, U13 (J421), shunt R7/R8, battery contacts |
| Runs on battery only, not adapter | Adapter/dock input | Dock_PWR_IN−, steering diodes, bus OR-ing |
| Powers up, no display | LCD bias | F65_ENAVEE should go high; check VEE generator |
| Powers up, won't talk / hangs early | Handshake | Activity on P2.0/P2.1; UART on U6 port P4 |
| Won't charge / bad gauge | Current sensing | R7/R8 shunt, PSU op-amps (7064 U6A–D / U7A), AN0/AN1/AN3, VREF |
| Random no-boot, intermittent | Connector / standby | Re-seat J5/J3; verify standby rail solid under load |

## Key test points

F5 (check first) · U6 VCC/standby (must be live when "off") · U6 P5.1/INT3 (power button) · P52 = J5-18/J3-18 (main enable, goes high to turn on) · P53 = J3-38 · PWR_IN_10v5 · VREF = J3-30 and AN4/P64 = J3-27 (A-D ref & bus sense) · P2.0/P2.1 = J3-19/39 (handshake) · F65_ENAVEE = J3-35 (LCD bias) · U54 (power-state latch).

## Firmware anchors (for deep debug)

Reset/entry `$C046`; STOP/sleep `$CD00` (deep-sleep setup `$D0D6`); power ON `$D056`; power OFF `$D05B`; wake-reason classify `$CCFC/$CD03/$CD0D`; A-D scan / channel select `$D74F`; P2.0/P2.1 handshake + `0x5A` sync `$CAD3`, `$C983–$CBF2`.

## Caveats

Downstream regulator topology (which DC-DC makes 5 V / standby / VEE) and exact thresholds were not fully traced from the two sheets and should be confirmed against a known-good unit. Some firmware paths run through indirect jump tables a static trace can't fully follow.
