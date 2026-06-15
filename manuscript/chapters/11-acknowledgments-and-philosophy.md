# Chapter 11 — Acknowledgments and Philosophy

This work was never a solo achievement, and it would be dishonest to present it as one. Technical archaeology on this scale is a team sport: it needs people who can decap a chip without destroying it, people who can read a die, people who can coax a ROM out of an undocumented microcontroller, people who can trace forty thousand wires without losing their minds, people who know the history, and people who can tell the story so that new contributors find their way in.

## The people

The reverse-engineering effort depended on a distributed group of collaborators, each of whom carried a part of the work:

- **Kevin Moonlight** — microcontroller ROM extraction, firmware work, board tracing, and sustained technical collaboration. Much of Chapter 9 exists because of this work.
- **Mike Lycett** — organization, hardware sourcing, coordinating the effort, running the fundraiser, and promoting the project so it reached the people who could help.
- **Nick Rogers** — debugging and verification, the unglamorous checking that keeps a reconstruction honest.
- **John McMaster** — high-resolution die imaging and technical consultation; the die photographs that made the VL82C420, Pluto, and Bowman legible.
- **Fred Nielsen / CLC** — the decapping and silicon-prep workflows that exposed those dies in the first place.
- **Eric** — reverse-engineering tips and methods.
- **Jeff Geerling** and the broader video and writing community — coverage that brought new contributors and preserved context around the work, including the LGR vlog from VCFMW and the Hackaday feature.
- The **Japanese and wider retro-computing community** — including the enthusiasts behind sources like Taka's blog, who shared findings, photographs, and momentum, often years before this project began.

And, as on every long project, the quiet contributors: family support and community patience through what was a slow, iterative, occasionally maddening effort.

![Crediting the collaborators and the community that made the work possible.](images/vcf-2025/slide-074.png)

## A name recovered: RIOS Systems

One acknowledgment is owed not to a collaborator but to the original engineers, whose fingerprints the project kept finding. The custom-chip codenames in the schematic — *Bowman*, *Pluto*, *Rios* — turned out to be more than labels. The power-sense firmware banners itself *"(C) 1995 RIOS SYSTEMS CO.,LTD."* The keyboard firmware banners itself *"(C) Copyright 1992-1995 RIOS Systems Co.,Ltd."* The chipset carries RIOS markings. Independent evidence, from three different places, points to **RIOS Systems Co., Ltd.** — the Japanese design house that engineered the PC110 for IBM — as the authors of the machine's custom silicon and code.

There is something fitting about a reverse-engineering project ending by *re-attributing* the work to the people who did it the first time. Part of preservation is remembering who built the thing.

## The press, and why visibility mattered

The project benefited from wider visibility that was not vanity — it was function. Being featured on **Hackaday** ("Reverse Engineering The IBM PC110, One PCB At A Time"), presented at **VCFMW 20**, and covered by creators like Jeff Geerling and LGR did the thing open projects most need: it brought in people with the specific, rare skills the work required, and it preserved context that would otherwise have evaporated. Decapping expertise, die-imaging gear, and Japanese-language sources do not find a project on their own. Telling the story is part of doing the work.

## The license

The repository is released under **Creative Commons Attribution-NonCommercial 4.0 (CC BY-NC 4.0)**: free to share and to build upon, with attribution, for non-commercial use. The intent is to keep the knowledge open and reusable for the restorers, students, and tinkerers it was recovered for, while the project creator reserves separate rights for commercial use. The point of the license is the same as the point of the project — to keep the platform alive in the hands of the community.

## The philosophy

The deepest reason for all of this is also the simplest, and it was the last slide of the talk that started this book:

> **If you love something, set it free.**

In this context, "free" means publishing the hard-won evidence so the platform can outlive any one person, lab, or timeline. A restored laptop on a shelf is a private victory that dies with its owner. An open schematic, an open pinout, an open ROM dump — those turn an isolated rescue into shared capability. They let the next person start from where this team finished, instead of from zero, in another language, three decades after the manuals were lost.

That is how old machines keep living: not by being hoarded, but by being *known*. The PC110 was a beautiful, fragile, almost-forgotten little computer. It is now one of the best-documented machines of its kind — and that documentation belongs to everyone who cares to use it.

Thank you for reading. The appendices that follow are the reference material — the pinouts, the port map, the ROM catalog, and the repair field guide — so that the numbers are always at hand. *Have fun.*
