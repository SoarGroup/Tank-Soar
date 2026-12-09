# Status, 8 December 2026 (evening): TankSoar

New repository: SoarGroup/tank-soar (public), on `main`.

**Environment.** Gridmap2D, copied from SoarGroup/Domains-Eaters-TankSoar at c33ad98.
- One fix: agents are seeded one by one. The old kernel `srand` call with no agent crashes Soar 9.6.5.
- `bin/TankSoar.jar` is built for Java 8.
- `scripts/TankSoar.bat <SoarSuite folder>` starts the GUI. The desktop launcher "Start TankSoar.bat" works on JL's PC with Soar 9.6.4.
- `run-headless.sh` runs games without the GUI; tested on Linux with Soar 9.6.5.
- TankSoar is not in the SoarSuite 9.6.4 or 9.6.5 downloads.

**Docs in the repository:**
- `docs/TankSoar-IO-and-Actions.md`: input-link, output-link and game rules from the code, with the places where the code differs from the tutorial.
- `english/tanksoar-environment.md`: the environment described in English.
- `docs/decisions.md`: eight decisions. Decision 7 was revised to L10-014 unchanged.
- `docs/conventions.md`: TS-001 to TS-015 for every TankSoar agent, MB-001 to MB-007 for mea-bot.
- `docs/grid-conventions-proposal.md`.

**Library:** v2.52 candidate in `Soar-library-dev/candidates`.
- Standing desireds: `^standing true` on a desireds structure, so achieving them does not end the task (World-Conventions L8-038).
- Not installed in `Soar/soar-library`, which is still v2.51.

**World-Conventions:**
- L8-038, standing desireds.
- L7-033 to L7-044, grids (accepted by JL):
  - cells;
  - static topology;
  - direct directional links, only on static or perceived cells;
  - matching hints;
  - changing state off cells when the task has look-ahead;
  - changing terrain;
  - cells may hold changing information when there is no look-ahead;
  - a perceived map stays in the world, marked `^perceived true` and shared by look-ahead;
  - unknown cells and when they are revised;
  - egocentric to absolute directions;
  - distance and steps;
  - a warning above 1,000 cells.

**mea-bot** (`agents/mea-bot`), written by hand from its English statement:
- six standing desireds (thresholds accepted by JL);
- a 14 x 14 perceived map;
- no look-ahead;
- 70 rules.

**mea-bot2** (`agents/mea-bot2`, local branch `mea-bot2`, commit e362737, not pushed): mea-bot with To-do rows 53 to 61, plus fixes found in test games. 108 rules. Generated 20:07 to 20:19, 8 Dec 2026, about 12 minutes including the 90-game evaluation.
- Rows 53-61: grid conformance, no slide when the enemy is 1-2 ahead, rwaves, a 10-turn memory of the enemy's direction (radar, incoming, rwaves), exploring toward unknown cells, shields by smell, nearby missile packs, radar by situation.
- Fixes from testing: blocked neighbours recorded as obstacles; exploring aims at frontier cells; detour when every step to a charger is blocked; searching when the enemy is close but unseen; firing by smell and sound; evading with no missiles; no forward moves toward an enemy within 2 cells.

Evaluation (row 62; 10 seeds, 300 turns; full table in `agents/mea-bot2/README.md`):

| Opponent | mea-bot won-lost-drawn | mea-bot2 won-lost-drawn |
|---|---|---|
| obscure-bot | 0-9-1 | 2-8-0 |
| mapping-bot | 2-6-0 (8 games) | 7-0-0 (7 games) |
| wander | 10-0-0 | 9-0-1 |
| simple-sound-bot | 7-3-0 | 10-0-0 |
| mea-bot2 vs mea-bot | | 5-3-2 |

- Collisions against obscure-bot: 6.7 to 1.2 a game. Wandering: about 60% to under 20% of turns.
- mapping-bot and simple-sound-bot stop themselves in many games; those results say little.
- obscure-bot still wins 8 of 10; mea-bot2's next improvements would be in the attack.

**Open.** JL, 8 Dec 2026: wait until the GitHub reorganization settles before pushing or writing to the PC. All items are recorded in the Soar – To-do list, rows 53 to 63.
- Rows 53 to 62: done in mea-bot2. mea-bot itself still to conform (row 53).
- Row 63: other open items:
  - install v2.52 on the PC;
  - selection-world shares `^perceived` objects in look-ahead (L7-040);
  - generator support for `Output for` lines, setting/map rules, the external wait, standing desireds and grids;
  - environment fix for the `^incoming`/`^rwaves` swap (TS-011).
