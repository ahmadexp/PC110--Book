# Chapter 3 — Sanding Through Ten Layers

To read a circuit board, you have to see its copper. On a two-layer board you can see both sides at once. On the PC110, the copper you needed was buried inside a stack you could not see into — so the only reliable way in was to take the board apart, one micron-thin layer at a time, and photograph each one before destroying it to reach the next.

## A board built like it came from the future

The PC110 mainboard is roughly **1.0 mm thick** and packs **ten copper layers** into that millimetre. For a 1994–1995 design, that construction feels closer to much later high-density interconnect (HDI) practice than to the typical consumer board of its era. The dielectric between layers is very thin, the copper is on the order of tens of microns per layer (~70 µm), and the routing density is extreme.

The recovered layer stack-up, in order from top to bottom, is:

| # | Layer | Role |
|---|---|---|
| 1 | FC2 | Top |
| 2 | FC1 | Signal |
| 3 | IP1 | Power |
| 4 | IC1 | Signal |
| 5 | IC2 | Signal |
| 6 | IC3 | Signal |
| 7 | IC4 | Signal |
| 8 | IP2 | Ground |
| 9 | BC1 | Signal |
| 10 | BC2 | Bottom |

Six signal layers, two internal planes (one power, one ground), and the two outer layers. The finished board measures about **150.05 × 107.35 mm** — roughly 124 cm² of densely-routed real estate to recover, by hand.

![A 1 mm, ten-layer board — exposed and scanned one layer at a time on sacrificial mainboards.](images/vcf-2025/slide-008.png)

## The method: fixture, scan, sand, repeat

Cross-sectioning and X-ray were both considered first, because they are non-destructive in spirit. In practice, the board's own warp defeated them: nonuniform warping and internal waviness meant a single cross-section or X-ray plane could not cleanly resolve full routing across the whole board. X-ray remained invaluable for *specific* questions — finding BGA balls, reading an interposer — but it could not recover the complete layer-by-layer netlist.

So the work became brutally physical and methodical:

1. **Rigidly fixture** the board to fight the warp and keep the sanding plane flat.
2. **Scan** the current surface on a high-resolution flatbed scanner.
3. **Sand** in controlled passes with ultra-fine grit, removing a single layer's worth of material.
4. **Re-scan**, align to the previous image, and repeat — ten times down.

![The flatbed scanner became the primary instrument: each exposed layer captured as a flat, aligned image.](images/vcf-2025/slide-011.png)

It sounds simple. It is not. The hardest moments are the transitions between a solid copper plane and a delicate signal layer underneath it. Remove too little material and the layer's data stays hidden under copper haze; remove a hair too much and traces are gone forever, unrecoverable. Pacing and inspection discipline — stopping to scan and *look* before continuing — were the difference between data and loss.

## Two hard-won lessons

Two practical findings from this phase are worth stating plainly, because they save anyone repeating the work real grief:

- **Wear respiratory protection.** The dust from old composite board materials is not something you want in your lungs. This is non-negotiable bench safety, not optional.
- **More DPI is not better.** Scanner resolution much above roughly **2000 DPI** turned out to be counterproductive: the files balloon, processing slows to a crawl, and the extra "resolution" mostly captures noise and surface texture rather than useful routing detail. There is a sweet spot, and it is lower than instinct suggests.

## The Dremel detour

Hand-sanding is exhausting, and fatigue makes you reach for shortcuts. At one low point, a Dremel was tried to speed things up. It caused unacceptable, immediate damage — exactly the "remove too much and it's gone forever" failure, but faster. The lesson was expensive: the work continued on a **second sacrificial board**, sanded from the opposite side, and later the data from both boards was *overlapped* to recover details that one board alone had lost. Redundancy across two physically destroyed boards became part of the method rather than an accident.

## The cost, and the payoff

The sanding alone — not counting alignment, tracing, or any of the digital reconstruction that followed — came to roughly **30 to 40 hours** of repetitive, error-prone, mentally draining work. It is the least glamorous part of the entire project and arguably the most important: it is the step that turned invisible internal copper into flat, aligned, *readable* images.

Everything in the rest of this book — the netlist, the schematic, the pin maps, the firmware correlations — rests on the stack of layer scans produced here. With the board now existing as a set of images instead of a sealed object, the work could move from the physical world into the digital one. The next chapter is where those images become a netlist.
