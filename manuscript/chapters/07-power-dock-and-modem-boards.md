# Chapter 7: Power, Dock, and Modem Boards

Once the mainboard mapping matured, attention shifted to the supporting boards:

- power supply board
- docking interface board
- internal modem board
- RAM expansion card

Each board used the same core workflow: identify parts, scan, remove layers, reconstruct routing, and merge results into the shared net knowledge base.

![Figure: Reverse-engineered PSU, docking, and modem board outputs.](images/vcf-2025/slide-041.png)

Compared with the mainboard, these boards were mechanically easier, but they solved key system-level unknowns. The power board in particular clarified why original charging behavior forced a tradeoff between operation and battery charging. That historical constraint explains why the bridge battery existed in the first place and where modern replacement designs could improve reliability.

Docking and modem analysis revealed one of the most interesting hidden stories: modem-to-dock paths that appeared to go nowhere at first were eventually identified as scanner-related lines for a specialized fax/scanner docking scenario. This detail was not obvious from normal user documentation, but it was present in the hardware design.

![Figure: Modem connector analysis revealing scanner/fax-oriented hidden capability.](images/vcf-2025/slide-045.png)

This phase also produced practical connector knowledge: complete pinout mapping for major interconnects and clearer boundaries for building modern-compatible docking accessories.

The boards also helped convert cryptic signal labels into meaningful names. Instead of opaque net tags, rails and enables could be identified by function, making fault analysis and repair substantially faster.

By this stage, the project had moved beyond "reverse engineer one board" into "recover an ecosystem." Peripheral boards were not side quests. They were the missing context that made the full architecture coherent.
