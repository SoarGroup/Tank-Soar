# mea-bot3

mea-bot2 with attack improvements (Soar – To-do rows 64 to 69), written by hand on 8 December 2026 from
`english-input.txt`, where the changes from mea-bot2 are marked [new].

| File | Contents |
|---|---|
| `english-input.txt` | The English statement. |
| `mea-bot3.soar` | Loader: the shared library from `../../../Soar-Lean-Agents/Soar/soar-library` (v2.52 or later, L8-038), `chunk never`, `production optimize-attribute cell 196`, the rules and the map. |
| `mea-bot3-rules.soar` | The rules (114 productions; with `map-grid.soar`, 115). |
| `map-grid.soar` | The 14 x 14 map, written by `make_map.py`. |
| `trace-turns.soar` | Optional one-line-per-turn trace. |

## What changed from mea-bot2

| To-do row | Change |
|---|---|
| 64 | Fire whenever the enemy is in the centre of the radar and a missile is in stock, whatever the focus (best preference). mea-bot2 fired only with the focus on destroying the enemy. |
| 65 | A missile coming from ahead, with a missile in stock and at least 100 energy for the shields: fire straight back instead of dodging. |
| 66 | A missile coming from the left or right, under the same conditions: turn toward that side at once. |
| 67 | The enemy 1 or 2 cells ahead in a side column: move backward, if open, to open the range for a slide. |
| 68 | Missiles threshold 3 -> 5; with an enemy near, missiles rank before energy (`^ranked` objects; the focus is the lowest rank). |
| 69 | Radar range 10 while an enemy is near, whatever the energy (at least 200); range 6 otherwise below 600 energy. |

## Evaluation (8 Dec 2026)

Library v2.52 candidate, Soar 9.6.5, headless, default map, 300 turns or 50 points, seeds 1 to 10, our tank red.
All three bots were rerun with the same seeds (mea-bot and mea-bot2 reproduce their earlier results).

New measure (To-do row 70): **hits landed and taken** come from the environment's score log (log4j INFO for
`gridmap2d.players.Player`: every missile hit is a score change naming the missile's owner). Missiles fired are the
fire and return-fire operators in the turn trace. Games where the opponent stopped itself before the end are left out
(mapping-bot: 2 for mea-bot, 3 for mea-bot2, 4 for mea-bot3).

| Opponent | Bot | Games | Won / lost / drawn | Mean score (ours : theirs) | Fired | Hits landed | Hits taken | Deaths | Collisions |
|---|---|---|---|---|---|---|---|---|---|
| obscure-bot | mea-bot | 10 | 0 / 9 / 1 | -1.9 : 19.6 | 6.8 | 4.7 | 10.2 | 1.8 | 6.7 |
| obscure-bot | mea-bot2 | 10 | 2 / 8 / 0 | 0.1 : 18.8 | 12.9 | 6.6 | 10.5 | 1.6 | 1.2 |
| obscure-bot | mea-bot3 | 10 | **7 / 3 / 0** | **20.7 : 15.1** | 24.2 | **17.0** | 14.8 | 1.5 | 0.3 |
| mapping-bot | mea-bot | 8 | 2 / 6 / 0 | -1.6 : 10.9 | 4.1 | 2.5 | 5.5 | 0.9 | 0.8 |
| mapping-bot | mea-bot2 | 7 | 7 / 0 / 0 | 1.9 : -0.3 | 2.1 | 1.9 | 1.7 | 0.3 | 0.0 |
| mapping-bot | mea-bot3 | 6 | 3 / 2 / 1 | 6.7 : 8.3 | 11.5 | 6.8 | 7.7 | 0.7 | 0.2 |
| wander | mea-bot | 10 | 10 / 0 / 0 | 19.1 : -10.2 | 10.5 | 6.6 | 0.0 | 0.2 | 2.1 |
| wander | mea-bot2 | 10 | 9 / 0 / 1 | 17.5 : -9.7 | 14.1 | 5.9 | 0.0 | 0.0 | 0.0 |
| wander | mea-bot3 | 10 | 8 / 0 / 2 | 15.8 : -8.8 | 11.8 | 5.2 | 0.0 | 0.0 | 0.6 |
| simple-sound-bot | mea-bot | 10 | 7 / 3 / 0 | -0.7 : 2.8 | 2.7 | 1.5 | 2.6 | 0.5 | 0.7 |
| simple-sound-bot | mea-bot2 | 10 | 10 / 0 / 0 | 1.0 : 0.0 | 2.3 | 1.5 | 2.0 | 0.3 | 0.0 |
| simple-sound-bot | mea-bot3 | 10 | 8 / 2 / 0 | 6.9 : 6.6 | 8.9 | 5.7 | 6.1 | 0.5 | 0.1 |

Head to head (the first bot red):

| Game | Won / lost / drawn | Mean score | Hits landed : taken |
|---|---|---|---|
| mea-bot3 vs mea-bot | 8 / 2 / 0 | 16.7 : -0.1 | 8.8 : 5.2 |
| mea-bot3 vs mea-bot2 | 5 / 5 / 0 | 8.3 : 8.0 | 7.2 : 7.1 |
| mea-bot2 vs mea-bot | 5 / 3 / 2 | 10.7 : 2.4 | 6.3 : 4.2 |

Summary:
- Against obscure-bot, mea-bot3 wins 7 of 10 (mea-bot2: 2, mea-bot: 0). It lands 17 hits a game against 6.6 for
  mea-bot2, from about twice as many shots, so most of the gain is more shots, with a better hit rate too (70% of shots
  against 51%).
- It takes more hits (14.8 against 10.5): returning fire instead of dodging trades hits. Against obscure-bot the
  trade pays.
- Against the weaker tutorial bots the games are closer than with mea-bot2 (more fights, more hits both ways), and
  mea-bot3 against mea-bot2 is even, 5 to 5. mapping-bot and simple-sound-bot stop themselves in many games.

## Generation time

Measured with the clock: 20:29:57 to 20:34:29 EST on 8 December 2026, about 5 minutes. That covers the To-do rows, the
rules, the hits-landed measure and the 150 evaluation games. The English, this README and the record-keeping came
after.

## Converted 9 December 2026

Converted to World-Conventions L7-045 to L7-048 (input interpretation, the view, `^self`): see `../CONVERSION-2026-12-09.md` and `../common/tank-world.soar`. The rule counts and results above are from before the conversion.
