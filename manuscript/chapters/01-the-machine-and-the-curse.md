# Chapter 1: The Machine and the Curse

The IBM PC110 is easy to admire and difficult to keep alive.

Its compact form factor, metal enclosure, and high integration made it feel ahead of its time. The machine combined an Intel 486SX-class CPU, CHIPS 65535 VGA, dual PCMCIA capability, and CompactFlash storage in a palm-sized package. It also used a camcorder battery ecosystem tied to early Sony lithium-ion packs, which was innovative for portability in the mid-1990s.

![Figure: The IBM PC110 and the archaeology framing that guided the project.](images/vcf-2025/slide-002.png)

The hidden weakness was the bridge battery. To support battery swaps without immediate shutdown, the system used a small nickel-metal hydride source that could keep the machine alive for roughly two minutes during pack changes. Decades later, this turned into a failure engine. Potassium hydroxide leakage migrated through wiring and board structures by capillary action, spreading far beyond the battery area.

![Figure: The bridge-battery failure mode and corrosion path that kills many units.](images/vcf-2025/slide-004.png)

The damage pattern was brutal:

- corrosion across vias and traces
- lifted solder mask and damaged packages
- destruction of nearby flex cables
- cascading board failure over time

This was not the only age-related problem. DSTN display polarizers also degraded, making good screens increasingly rare. But the bridge battery chemistry was the major board killer and the reason many PC110 units became "parts machines."

Repair attempts often stalled because technicians could not answer basic board-level questions with confidence:

- what is this node supposed to do?
- where does this buried via actually connect?
- is a failure in power sequencing, firmware, or bus routing?

Without schematics and authoritative maps, each repair became guesswork. That reality defined the project scope: before large-scale restoration could succeed, the platform itself had to be reverse-engineered.

The journey started with one principle: if the documentation does not exist, create it.
