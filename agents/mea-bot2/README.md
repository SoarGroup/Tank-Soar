# mea-bot2

The second version of mea-bot. It was written by hand on 8 December 2026 from `english-input.txt`, which is
mea-bot's English with the improvements of Soar – To-do rows 53 to 61 (marked [new]) and with the fixes the first
test games showed were needed (marked [new, from testing]).

| File | Contents |
|---|---|
| `english-input.txt` | The English statement. |
| `mea-bot2.soar` | Loader: the shared library from `../../../Soar-Lean-Agents/Soar/soar-library` (v2.52 or later, L8-038), `chunk never`, `production optimize-attribute cell 196` (L7-036), the rules and the map. |
| `mea-bot2-rules.soar` | The rules (107 productions; with `map-grid.soar`, 108). |
| `map-grid.soar` | The 14 x 14 map, written by `make_map.py`: cells `^type cell ^x ^y`, direct neighbour links, map and cells `^perceived true` (L7-033 to L7-040). |
| `trace-turns.soar` | Optional one-line-per-turn trace. |

## What changed from mea-bot

| To-do row | Change |
|---|---|
| 53 | Grid conformance: `^type cell`, the map's width and height, the matching hint, and cells recorded only while unknown, never revised (L7-041), including the tank's own cell. |
| 54 | Slide only toward an enemy 3 or more cells ahead, and not when an enemy is within 2 cells by smell. |
| 55 | Radar waves: turn toward them, or move forward when they come from ahead. |
| 56, 59 | A memory of the direction of the last sign of an enemy (radar, incoming missile, radar waves), kept 10 turns (`^enemy-memory ^direction ^expires ^updated`); the tank faces that direction and moves forward. |
| 57 | Exploring: one step toward the nearest unknown cell. |
| 58 | Shields on when an enemy is within 2 cells by smell. |
| 60 | A missile pack seen within 2 cells while searching becomes the target. |
| 61 | Radar off while recharging energy and below 200 energy; range 10 at 600 energy or more, 6 below. |

Fixes from the first test games, against obscure-bot:
- **Walls beside or behind the tank.** The radar sees only ahead, so the nearest unknown cell was often a wall beside the tank; the tank went back and forth. A neighbouring cell that blocks the tank is now recorded as an obstacle (unless an enemy is within 2 cells), exploring aims at unknown cells next to known open cells, and when no step can be taken but one lies to the left or right, the tank turns that way.
- **Stuck on the way to a charger.** With every step toward the charger blocked, no operator applied and the tank waited for up to 78 turns. A detour operator now moves it to any open side.
- **No action with the enemy close but unseen.** Destroying an enemy the radar does not show now uses the search operators; with the enemy within 2 cells and its sound ahead, the tank fires without the radar; with no missiles, it moves away from the sound.
- **Collisions.** Moving forward toward a sound or a remembered direction is skipped while an enemy is within 2 cells by smell.

## Evaluation (To-do row 62; 8 Dec 2026)

Library v2.52 candidate, Soar 9.6.5, headless, default map, 300 turns or 50 points, seeds 1 to 10. Our tank played
red. A game is left out when the opponent's agent stopped itself and the game ended without a score (mapping-bot:
2 games for mea-bot, 3 for mea-bot2). simple-sound-bot stopped itself during most games (6 of 10 for mea-bot, 10 of
10 for mea-bot2); its games still ended with a score, but they say little.

| Opponent | Bot | Games | Won / lost / drawn | Mean score (ours : theirs) | Deaths per game | Collisions per game | Hits per game, shielded / not | Turns wandering | Turns waiting |
|---|---|---|---|---|---|---|---|---|---|
| obscure-bot | mea-bot | 10 | 0 / 9 / 1 | -1.9 : 19.6 | 1.8 | 6.7 | 4.9 / 3.3 | 56% | 12% |
| obscure-bot | mea-bot2 | 10 | 2 / 8 / 0 | 0.1 : 18.8 | 1.6 | 1.2 | 4.9 / 3.1 | 16% | 6% |
| mapping-bot | mea-bot | 8 | 2 / 6 / 0 | -1.6 : 10.9 | 0.9 | 0.8 | 2.4 / 1.5 | 67% | 5% |
| mapping-bot | mea-bot2 | 7 | 7 / 0 / 0 | 1.9 : -0.3 | 0.3 | 0.0 | 0.7 / 0.7 | 19% | 3% |
| wander | mea-bot | 10 | 10 / 0 / 0 | 19.1 : -10.2 | 0.2 | 2.1 | 0 / 0 | 65% | 6% |
| wander | mea-bot2 | 10 | 9 / 0 / 1 | 17.5 : -9.7 | 0.0 | 0.0 | 0 / 0 | 17% | 2% |
| simple-sound-bot | mea-bot | 10 | 7 / 3 / 0 | -0.7 : 2.8 | 0.5 | 0.7 | 0.8 / 0.9 | 62% | 2% |
| simple-sound-bot | mea-bot2 | 10 | 10 / 0 / 0 | 1.0 : 0.0 | 0.3 | 0.0 | 0.7 / 0.8 | 18% | 5% |
| mea-bot (blue) | mea-bot2 | 10 | 5 / 3 / 2 | 10.7 : 2.4 | 1.0 | 4.2 | 1.3 / 1.6 | 17% | 13% |

Hits and collisions are counted from the turn trace: health down 400 is an unshielded hit, energy down 250 or more a
shielded hit, health down 100 a collision, health back to 1000 at a new place a death.

Summary:
- mea-bot2 beats mea-bot head to head (5 wins, 3 losses, 2 draws) and does better against mapping-bot and
  simple-sound-bot.
- Collisions fall from 6.7 to 1.2 a game against obscure-bot, and to none against the other tutorial bots.
- Wandering falls from about 60% of turns to under 20%; exploring and following signs take its place.
- obscure-bot still wins 8 of 10. Its hits on mea-bot2 are about the same as on mea-bot (about 8 a game), and
  mea-bot2 fires little. The next improvements would be in the attack: facing the enemy after a sign, and keeping
  the enemy in the radar's centre.

## Generation time

Measured with the clock: from 20:06:57 (the start of the work on mea-bot2) to 20:18:47 EST on 8 December 2026,
when the evaluation series was complete, about 12 minutes. That covers the English, the rules, the fixes from the
test games and the 90 evaluation games. The README and the To-do updates came after.

## Converted 9 December 2026

Converted to World-Conventions L7-045 to L7-048 (input interpretation, the view, `^self`): see `../CONVERSION-2026-12-09.md` and `../common/tank-world.soar`. The rule counts and results above are from before the conversion.
