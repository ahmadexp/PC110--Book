# Chapter 5 — Rosetta Stone Engineering

A complete netlist tells you what connects to what. It does not tell you what those connections *mean* when one end disappears into a chip with no datasheet. Some of the PC110's most important parts were exactly that: pins on a black box. The only workable way forward was correlation — combining partial evidence from many independent sources until an unknown pin became constrained enough to identify.

The team called this the **"Rosetta Stone" method**, after the slab that let scholars read Egyptian hieroglyphs by setting them beside the same text in languages they already knew. Here, the "known languages" were sibling chips, other laptops of the same era, standard bus conventions, and live board behavior. Set enough of them beside an unknown pin and its meaning emerges.

## How it works in practice

The method is iterative and probabilistic rather than instant. You never get certainty in one step; you get progressively better models, each of which has to survive consistency checks:

- *Does this proposed route require a via that doesn't exist?* If so, the model is wrong.
- *Does the pin's behavior match its supposed bus role and direction* — input vs output, address vs data vs control?
- *Does live board behavior support the mapping* when you actually probe it?

A good hypothesis *repeats* — it keeps agreeing with new evidence. A bad one breaks pattern quickly, usually the moment you check it against a second source. The discipline is to keep testing rather than to fall in love with a guess.

![Cross-validating against an AST Ascentia 910N — a different laptop using the same VL82C420 family.](images/vcf-2025/slide-032.png)

## Three case studies

**The CPU and VGA packages.** The 486SX and the Chips 65535 are documented parts, but not always in the *package* the PC110 uses. Bridging the gap meant comparing known package and pinout information for those chips against the physical mapping evidence from the board scans, reconciling the documented logical pinout with the actual ball/pad layout in front of you.

**The VL82C420, via its cousins.** The chipset had no datasheet, but it was not unique to the PC110. The same VL82C420/VL82C144 family appeared in other machines — notably the Japan-only **IBM ThinkPad 230Cs** and the **AST Ascentia** notebook family (Quanta-built). Cross-validating the PC110's chipset behavior against those related designs constrained many otherwise-ambiguous pins. A pin that does the same thing on three different boards is almost certainly doing that thing on the PC110 too.

![Recovering the ES488 pinout by buying an old ISA sound card built around the same chip and tracing it.](images/vcf-2025/slide-038.png)

**The ES488, via an ISA sound card.** This is the most satisfying example because the "Rosetta Stone" was something you could buy. The ESS ES488 audio chip had no public datasheet, so the team purchased an **old ISA sound card based on the same ES488** and carefully traced every connection from the standardized, well-documented ISA bus fingers to the chip's pins. Because the ISA bus pinout is completely known, tracing the card backward revealed almost the entire ES488 pinout — and, as a bonus, *also* nailed down the ISA-side bus pinout on the PC110 mainboard itself. One cheap surplus card resolved two unknowns at once.

## The "turtle" hack, finally explained

One of the most pleasing results was the resolution of a long-discussed piece of PC110 folklore: a Japanese **RAM-expansion "turtle" hack** that enthusiasts had been doing for years without anyone publicly explaining *why* it worked.

By tracing the memory-control lines and comparing them against the behavior of related DRAM-controller designs, the mysterious extra connection at the heart of the hack was identified as a **`RAS3` path** — a fourth row-address-strobe line providing additional memory-bank control. With the chipset's DRAM controller able to address more banks than the stock machine populated, the "turtle" mod was simply wiring up a bank the designers had left on the table. A folk remedy became a documented feature.

## Reading the whole machine this way

The same method, applied across the board, gradually turned the PC110's subsystems from guesses into maps. The graphics path is a good illustration of how much falls into place once you can read the nets. The **Chips & Technologies F65535** (U51) sits at the crossroads of five buses at once: it takes pixel commands from the 486 over the local bus, stores them in its *own* dedicated framebuffer DRAM, and then scans that memory out **twice in parallel** — through an integrated RAMDAC to an external VGA monitor, and through a flat-panel formatter to the internal DSTN LCD — all clocked by the AV9154 synthesizer and orchestrated through the Bowman gate array. None of that is written down anywhere; all of it was recovered net by net and confirmed against how a 65535-class controller is *supposed* to behave.

The broader lesson is the encouraging one. You can recover high-value system knowledge even when the official documentation is gone for good — provided you combine independent evidence streams and keep validating each inference against hardware reality. The black boxes do not have to stay black.

The biggest black box of all, though, would not yield to net tracing and cousins alone. To finish the VL82C420 and the custom gate arrays, the team had to go all the way down to the silicon. That is the next chapter.
