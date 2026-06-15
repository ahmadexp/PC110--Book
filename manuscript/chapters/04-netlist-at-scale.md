# Chapter 4 — Netlist at Scale

Once every layer had been scanned, the work changed character completely. The bench gave way to the screen. The problem was no longer *removing material* but *reconstructing information*: turning a stack of aligned copper images into a complete, queryable model of every electrical connection on the board.

This is where the PC110's density stops being an abstract boast and becomes a concrete, intimidating set of numbers.

## The scale of the thing

The recreated board's own statistics report tells the story better than prose can. On the mainboard alone:

| Metric | Count |
|---|---|
| Board area | 12,400 mm² (150.05 × 107.35 mm) |
| Total pads | 4,889 (4,860 SMD, 29 through-hole) |
| Total vias | 6,091 |
| — through vias | 2,407 |
| — blind / buried vias | 3,684 |
| Components | 934 (~487 front, ~447 back) |
| Traces reconstructed | ~44,000 |

Roughly **six thousand vias** and **forty-four thousand traces**, every one of which had to be classified, placed, and ultimately given a meaning. The original research notes round these to "about 6,000 vias, around 4,000 blind and 2,000 through, and approximately 44,000 traces" — the precise figures above are from the final KiCad recreation, and they agree closely.

## The via classification problem

The single hardest connectivity problem was telling vias apart. The board uses both **through vias** (top-to-bottom) and **blind/buried vias** (connecting only a subset of inner layers), and the two appear and disappear as you move down the layer stack.

The trouble is that they can *look* similar in a scan. Blind vias often appeared "filled" or solid in imaging, while through vias showed more variable internal appearance depending on the layer. Getting this classification right was essential: a misclassified via creates a phantom connection or breaks a real one, and either error propagates silently into the netlist. With nearly 3,700 blind vias on the board, even a small error rate would have meant thousands of wrong nets.

The drill table from the final recreation captures just how varied the via structure is — blind vias spanning specific layer pairs (FC2→FC1, BC1→BC2, FC2→IC2, IP1→BC2, and so on), each requiring the right start and stop layers to be inferred from which scans the via appeared in. This is the kind of detail that is invisible on a working board and absolutely central to understanding a corroded one.

## From geometry to meaning

Laying down the geometry — pads, traces, vias — was only half the job. Each net then had to be **named and interpreted**, and that required electrical reasoning, not just image tracing. A visually correct route is not necessarily a *sensible* one. A trace only earns a name when it makes functional sense in the context of power distribution, control flow, timing, and bus topology. Does this line behave like an address bit? Does that one fan out like a clock? Does this group of five lines look like a control bus between two chips?

![Importing the aligned scans into KiCad — the first stage of turning images into a netlist.](images/vcf-2025/slide-012.png)

Component identification was its own bottleneck. The board is covered in tiny passives and small packages, many carrying minimal or no legible marking. Candidate parts were narrowed using several converging clues: part-code fragments where visible, the manufacturing time period (a 1994–1995 board constrains which parts are even plausible), likely manufacturing geography, and — where safe — live substitution tests on a real board. When markings were ambiguous, the *surrounding circuit* often decided the matter: a part sitting between a rail and an op-amp input behaves like a sense resistor whether or not you can read its code.

![Net naming and full-board connectivity consolidation, done by hand in KiCad.](images/vcf-2025/slide-015.png)

## Why automation only went so far

It is natural to ask why this could not be largely automated — feed in the scans, get out a netlist. The team tried, and automation helped, but only partially. Variations in sanding depth, uneven shading, and imaging artifacts meant that human judgment was unavoidable. In the middle layers especially, blur "bleeding" from adjacent copper structures had to be interpreted carefully so that a trace was not assigned to the wrong depth. The board's HDI-like construction, which made it so hard to sand, also made it hard to algorithmically segment.

The honest summary is that this phase was a human reconstruction *assisted* by tools, not an automated extraction. That is slower, but it is also why the result is trustworthy: every net was looked at by a person who asked whether it made sense.

## The transition that mattered

By the end of this phase, something fundamental had changed. The board had stopped being a mysterious physical object and had become a **dataset** — connected, queryable, internally consistent. You could now ask it questions: *what connects to ball N9 of the chipset?* *Where does this rail go?* *Which chip drives this enable?* And it could answer.

That transition is the quiet turning point of the whole project. Everything downstream — systematic chip mapping, the schematic recreation in Chapter 8, the firmware correlations in Chapter 9 — depends on having a complete netlist to reason against. The next chapter is about the technique that made sense of the parts the netlist alone could not explain: cross-referencing fragments from many sources until the unknowns gave way.
