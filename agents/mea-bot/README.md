# mea-bot

The first TankSoar tank built from English. It was written by hand on 8 December 2026 from
`english-input.txt`, following the TankSoar conventions (`../../docs/conventions.md`) and the
World-Conventions. A generator would later be made to produce the same agent.

| File | Contents |
|---|---|
| `english-input.txt` | The English statement (thresholds accepted by JL). |
| `mea-bot.soar` | Loader: the shared library from `../../../Soar-Lean-Agents/Soar/soar-library`, which assumes the two repositories are side by side; then `chunk never` and the rules. **Needs library v2.52 or later** (standing desireds, L8-038). With v2.51 the task ends the first time every desired holds. |
| `mea-bot-rules.soar` | The rules (69 productions; with `map-grid.soar`, 70), listed below. |
| `map-grid.soar` | The 14 x 14 map with neighbour links (TS-010), written by `make_map.py`. |
| `trace-turns.soar` | Optional one-line-per-turn trace, used in the tests below. |

The rules:
- **Initialization:** six standing desireds, a table of directions, the map.
- **Elaborations:**
  - the tank's cell and the cells its radar lines cover;
  - what the radar sees, as map cells;
  - which desireds are achieved, and the focus (the first unachieved desired);
  - the target cell and the step toward it.
- **Task operators:** one per turn, each carrying the turn's `^clock`:
  - dodge, go-to-target, recharge, follow-sound, wander, fire, slide and face-enemy, with indifferent preferences;
  - leave-charger, with a best preference;
  - wait-turn, with a worst preference.
- **Rules that fire with the selected task operator:** shields, radar, radar range, and recording cells on the map.

## Tests (8 Dec 2026; library v2.52 candidate, Soar 9.6.5, headless, default map, 300 turns)

mea-bot played red; the other tank played blue.

| Opponent | Seed | Score (mea-bot : opponent) |
|---|---|---|
| obscure-bot | 1 | 20 : 20 (draw) |
| obscure-bot | 2 | -3 : 21 |
| obscure-bot | 3 | -15 : 33 |
| mapping-bot | 1 | -1 : 13 |
| mapping-bot | 2 | -9 : 22 |
| wander | 2 | 11 : -6 |
| wander | 3 | 27 : -15 |

The conventions work in TankSoar:
- **One command every turn** (TS-001, TS-005): 300 task operators in 300 turns.
- **No turn lost to command clean-up** under L10-014 (TS-004): the library's removal of an answered command and the next command fall in the same decision cycle.
- **No command errors.**
- **The map is filled** and the chargers are found and used: go-to-target, then recharge.
- **Shields absorb most hits.** Against obscure-bot, seed 3: 7 hits with shields up, 2 without.

Weaknesses seen in the turn traces, against obscure-bot:
1. **Collisions.** 6 to 10 times a game, mostly while sliding sideways toward an enemy seen in the side column: the cell is free, but the other tank moves into it in the same turn (-100 health each time).
2. **Little attack.** About two thirds of the turns go to wandering in search of the enemy (190 to 206 of 300), and only 5 to 18 to firing.
3. **Unshielded hits.** A missile fired from the next cell hits at once, before the incoming sensor can show it.

An earlier version moved toward a sound, where the English says to turn toward it; it lost more health to collisions. It was corrected to follow the English before these tests.

## Converted 9 December 2026

Converted to World-Conventions L7-045 to L7-048 (input interpretation, the view, `^self`): see `../CONVERSION-2026-12-09.md` and `../common/tank-world.soar`. The rule counts and results above are from before the conversion.
