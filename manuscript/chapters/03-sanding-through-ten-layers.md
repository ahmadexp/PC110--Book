# Chapter 3: Sanding Through Ten Layers

The PC110 mainboard is only about 1 mm thick, but internally it is dense: a 10-layer stackup with very thin dielectric and high complexity for its era. Copper thickness is on the order of tens of microns per layer, which made material removal and imaging precision critical. For a 1994-1995 design, the construction feels closer to much later HDI practice than to typical consumer boards of that time.

Initial ideas included cross-sections and X-ray interpretation. In practice, nonuniform board warping and internal waviness limited what those methods could reveal consistently. The result was clear: to recover full routing, the board had to be physically exposed layer by layer.

The process was brutally manual:

- rigidly fixture the board to reduce warping
- scan each stage with a flatbed scanner
- sand in controlled passes
- rescan, align, and repeat

![Figure: Layer-by-layer sanding workflow on sacrificial mainboards.](images/vcf-2025/slide-008.png)

Two lessons became critical:

- use respiratory protection; dust from old board materials is not safe
- scanner resolution above about 2000 DPI is often counterproductive for this workflow due to processing overhead and diminishing practical value

![Figure: Flatbed scanning setup used to capture each exposed layer.](images/vcf-2025/slide-011.png)

The hard transitions were between copper planes and delicate signal regions. Remove too little and data stays hidden; remove too much and traces disappear forever. That made pacing and inspection discipline essential.

At one point, fatigue led to trying a Dremel for speed. It caused unacceptable damage and forced continuation with a second board. Later, data from both boards was overlapped to recover missing details.

Total manual effort in sanding alone reached roughly 30 to 40 hours, not counting alignment and routing work. It was physically repetitive, error-prone, and mentally exhausting, but it turned invisible internals into readable evidence.

That evidence became the foundation for everything that followed.
