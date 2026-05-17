# Chapter 6: Decapping the 82C420

The `VL82C420` chipset was the hardest puzzle piece in the entire project.

Public documentation for the needed form factor was effectively absent. Network searches, professional outreach, and personal contacts produced near misses but no definitive archive. At one point, a former engineer checked old storage for materials; nothing survived.

So the project moved to direct silicon-level analysis with collaborators:

- chemical and laser-assisted decapping workflows
- high-resolution die imaging
- bond-wire and package correlation
- interposer reconstruction from physical inspection and X-ray

![Figure: Photo-chemical decapping workflow used on `VL82C420`, Pluto, and Bowman.](images/vcf-2025/slide-022.png)

This work revealed far more than expected. Internal functional blocks aligned with classic PC subsystems, including controllers for interrupts, DMA, timing, and RTC-related behavior. With die observations plus board connectivity, many previously unknown pins could be assigned with confidence.

The recovered integration map matched a highly consolidated design, including:

- 2x interrupt-controller-class blocks (`VL82C59` lineage)
- 2x DMA-controller-class blocks (`VL82C37` lineage)
- 1x timer-class block (`VL82C54` lineage)
- 1x RTC-class block (`VL82C018` lineage)
- additional integrated gate-array logic

![Figure: Internal `VL82C420` block identification from die analysis.](images/vcf-2025/slide-027.png)

Interposer mapping was especially demanding. Separating package sections by hand risked lifting internal features, and overlapping structures were difficult to read without CT-level imaging. Even then, pattern repetition and routing logic provided consistency checks for inferred paths.

The result was not only a better pin map. It turned a blocked reverse-engineering effort into a tractable one. Once the chipset behavior became legible, the rest of the system architecture started to align.

The same momentum carried into analysis of custom gate arrays and related support logic. Full transistor-level reconstruction was left as future work, but pin-level system integration became complete enough to support schematic recovery and practical modifications.

Decapping was never the first choice. It was the method of last resort that made the rest of the book possible.
