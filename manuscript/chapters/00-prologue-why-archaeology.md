# Chapter 0 — Prologue: Why "Archaeology"

Archaeology is not only for ruins in sand. It can happen on a workbench, under a stereo microscope, with a stack of flatbed scans where a circuit board used to be.

This project began with a simple, slightly angry question: *why are so many IBM PC110 laptops dead, and why are they so hard to bring back?* The machine itself is iconic — a tiny metal-clad notebook, still one of the smallest x86 computers IBM ever shipped, with a feel and a feature set that seem to belong to a later decade. It was released in Japan in 1995, and despite persistent rumors of an English or U.S. version, none ever reached the market. That combination — regional rarity plus missing documentation — made the PC110 both historically interesting and technically miserable to repair.

![The talk that this book grew out of: "Archaeology of the IBM PC110," presented at VCFMW 20 (2025).](images/vcf-2025/slide-001.png)

But this is not a nostalgia book. It is a book about *evidence*, reconstruction, and interpretation. Every damaged board, every unknown pin, every datasheet that turned out never to have existed became an artifact to be read. The work looked far less like ordinary repair and far more like field archaeology:

- **excavate** the layers — literally, in the case of a ten-layer board sanded down one copper plane at a time;
- **catalog** what is found — vias, traces, pads, packages, ROM bytes;
- **compare** fragments against related artifacts — sibling chipsets, other laptops of the era, the chip designers' own patents;
- **build** a coherent model — a netlist, a schematic, a pin map, a firmware map;
- **test** that model against reality — on a live board, with a scope, in an emulator.

That framing matters because it changes the goal. The team was not "just fixing one laptop." It was rebuilding knowledge that had genuinely vanished: board-level design intent, package-to-die mappings, firmware behavior, and the small engineering compromises that made a palmtop possible in 1995. A repaired laptop helps one owner. A recovered *schematic* helps everyone who will ever touch the platform.

## The real obstacle was not soldering

It is tempting to assume that restoring a 30-year-old laptop is mostly a test of soldering skill. For the PC110, it wasn't. The decisive obstacle was **information scarcity**.

Documentation was incomplete, scattered, or simply absent. What public information existed was fragmentary and frequently in Japanese, living on a handful of enthusiast pages and personal blogs. Several of the machine's most important chips — the VLSI VL82C420 system controller, the ESS ES488 audio chip, and IBM's two custom gate arrays — had **no accessible datasheet in the form used by the PC110**, and in some cases no datasheet at all. When a corroded trace vanished into an inner layer, or a power rail refused to come up, there was no canonical reference to consult. There was only the machine.

So the strategy inverted. Instead of waiting for missing archives to surface, the team treated the hardware as the primary source and generated new evidence directly from it. Every board became a document to be read. Every package had to be mapped through physical proof — copper scans, X-rays, die photographs, ROM dumps — rather than trusted from a manual.

It was slower than normal debugging. It was also the only approach that produced something permanent: once recovered and published, the knowledge could not be lost again.

## What you are holding

This book follows that path from first failure to working understanding. Along the way it gets specific — pinouts, register values, bus protocols, firmware entry points — because the whole value of the exercise is in the details that were missing. Where the original work was uncertain, this book stays uncertain too, and says why.

It is, in the end, a story about persistence, collaboration, and method, told from the bench up. The next chapter introduces the patient: a gorgeous little machine with a beautiful design and one quietly fatal flaw.
