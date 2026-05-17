# Chapter 4: Netlist at Scale

Once all layers were scanned, the work shifted from material removal to information reconstruction.

The first challenge was via classification. The board contained both through vias and blind vias that appeared and disappeared across layer transitions. Blind vias often looked "filled" in imaging, while through vias showed more variable internal appearance. Distinguishing these reliably was essential for later connectivity.

The numbers were significant:

- roughly 6000 vias total
- around 4000 blind vias
- around 2000 through vias
- approximately 44,000 traces reconstructed

After laying geometry, each net had to be named and interpreted. This is where electrical context mattered. A visually correct route is not enough; it must also make functional sense in power, control, timing, and bus topology.

Component identification was another bottleneck. Tiny passives and small packages often carried minimal marks. Candidate matching used part codes, time-period filtering, likely manufacturing geography, and live substitution tests where safe. In ambiguous cases, probabilities were narrowed by surrounding circuit behavior.

![Figure: Early KiCad reconstruction stage after importing board scans.](images/vcf-2025/slide-012.png)

Automation was explored but only partially useful. Variations in sanding depth, shading, and imaging artifacts required human judgment. In middle layers, blur from adjacent structures had to be interpreted carefully to avoid assigning traces to the wrong depth.

![Figure: Netlist naming and full-board connectivity consolidation in KiCad.](images/vcf-2025/slide-015.png)

By the end of this phase, the board stopped being a mystery object and started looking like a dataset: connected, queryable, and internally coherent. That transition enabled systematic chip mapping and schematic recreation.
