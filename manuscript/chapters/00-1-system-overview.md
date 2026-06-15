# The Machine at a Glance

Before the dig begins, it helps to have a map of the territory. The PC110 is, in one phrase, *a complete PC built from a few chips*: a 486 CPU, a single-chip AT chipset, a pair of custom gate arrays for glue logic, and a ring of peripheral controllers all hanging off one shared system bus. Everything in this book is, ultimately, an elaboration of the diagram below.

![High-level system block diagram of the IBM PC110, reconstructed from the recovered schematic, die analysis, and firmware dumps.](images/repo/block_diagram.png)

The architecture divides cleanly into seven subsystems, and the chapters that follow visit each of them in turn.

**1. Compute core.** The Intel 486SX-33 (U76) executes; the VLSI VL82C420 (U61) is the system chipset, integrating the classic AT peripheral set — RTC, DMA, interrupt controllers, and timer — into one package alongside the memory and bus controller. The two custom Ricoh/RIOS gate arrays, **Bowman** (U21) and **Pluto** (U35), supply the board-specific glue that steers everything else.

**2. Memory & storage.** DRAM (U28/U33/U42-adjacent) provides main memory; the Intel 28F002 flash (U59) holds the BIOS; and a small SanDisk FlashDisk subsystem provides the solid-state "disk." (That FlashDisk turns out to be three chips working together — its own story, told in Chapter 7.)

**3. Display.** The Chips & Technologies F65535 (U51) drives the 4.7-inch DSTN 640×480 panel, with the OKI font mask ROM (U36) supplying the Japanese glyphs that DOS/V renders in software.

**4. Audio.** The ESS ES488 (U4) is the Sound Blaster-compatible codec and mixer, fed by a discrete Yamaha YM3812 (OPL2) FM synthesizer, amplified to a speaker with digital volume control.

**5. Human input.** The Mitsubishi M38813 (U67) is the keyboard controller; the NEC µPD17137 (U75) drives the TrackPoint pointing stick.

**6. Power & clock.** The Mitsubishi M38223 (U6) is the power-management MCU — it runs the battery management, the power sequencing, and the front-panel status LCD even while the rest of the machine sleeps. The AV9154 (U63) generates the system clocks.

**7. I/O & expansion.** The SMC FDC37C665 (U22) is the Super-I/O (serial, parallel, floppy); the Ricoh RB5C396 (U74) is the dual PCMCIA controller; and a separate 14.4k modem daughtercard plugs in with its own flash and DSP.

Everything hangs off a shared 486-local / ISA-style bus — address, data, control, plus DMA and interrupt lines. The VL82C420 arbitrates that bus and provides the core PC timing, interrupt, and DMA services; Bowman and Pluto translate between the chipset and the board's specific peripherals; and the power MCU runs largely independently so it can manage the battery and the indicator LCD even when the main system is idle. Keep this picture in mind, and the rest of the book is the act of filling it in, one recovered net and one decapped die at a time.
